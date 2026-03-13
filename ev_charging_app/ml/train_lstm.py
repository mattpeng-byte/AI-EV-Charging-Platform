"""
LSTM Queue Prediction Model — Training Script
=============================================
Model: LSTM → predict queue wait minutes for next 60 min (12 × 5-min slots)
Input:  [batch, 12 time_steps, 4 features]
         features: [available_ports, wait_minutes, hour_of_day, day_of_week]
Output: [batch, 12]  — predicted wait minutes per slot

After training, exports to TensorFlow Lite for on-device inference.
Place the output file at: assets/models/lstm_queue.tflite
"""

import numpy as np
import pandas as pd
import torch
import torch.nn as nn
from torch.utils.data import Dataset, DataLoader
from sklearn.preprocessing import MinMaxScaler
import json
import os

# ─── Config ────────────────────────────────────────────────────────────────

TIME_STEPS   = 12
FEATURES     = 4   # available_ports, wait_minutes, hour_of_day, day_of_week
OUTPUT_STEPS = 12
HIDDEN_SIZE  = 64
NUM_LAYERS   = 2
BATCH_SIZE   = 64
EPOCHS       = 50
LR           = 1e-3
DEVICE       = "cuda" if torch.cuda.is_available() else "cpu"

# ─── Synthetic data generator (replace with real OCPP data) ────────────────

def generate_synthetic_data(n_stations=20, days=90):
    """Generate synthetic queue data for training demo."""
    rows = []
    for station_id in range(n_stations):
        total_ports = np.random.choice([2, 4, 6, 8])
        for day in range(days):
            for hour in range(24):
                for minute in [0, 5, 10, 15, 20, 25, 30, 35, 40, 45, 50, 55]:
                    # Peak hours: 8-10, 12-13, 17-20
                    is_peak = hour in [8, 9, 12, 18, 19]
                    base_demand = 0.7 if is_peak else 0.3
                    demand = np.clip(np.random.normal(base_demand, 0.15), 0, 1)
                    available = max(0, int(total_ports * (1 - demand)))
                    wait = max(0, int((total_ports - available) * 8 +
                                     np.random.normal(0, 3)))
                    rows.append({
                        'station_id': station_id,
                        'day_of_week': day % 7,
                        'hour_of_day': hour,
                        'available_ports': available,
                        'wait_minutes': wait,
                    })
    return pd.DataFrame(rows)


# ─── Dataset ───────────────────────────────────────────────────────────────

class QueueDataset(Dataset):
    def __init__(self, df: pd.DataFrame, scaler: MinMaxScaler):
        feature_cols = ['available_ports', 'wait_minutes',
                        'hour_of_day', 'day_of_week']
        data = scaler.fit_transform(df[feature_cols].values)
        self.X, self.y = [], []
        for i in range(len(data) - TIME_STEPS - OUTPUT_STEPS):
            self.X.append(data[i:i + TIME_STEPS])
            # Target: raw wait_minutes for next OUTPUT_STEPS (unscaled)
            self.y.append(
                df['wait_minutes'].values[i + TIME_STEPS:i + TIME_STEPS + OUTPUT_STEPS]
            )
        self.X = torch.tensor(np.array(self.X), dtype=torch.float32)
        self.y = torch.tensor(np.array(self.y), dtype=torch.float32)

    def __len__(self):
        return len(self.X)

    def __getitem__(self, idx):
        return self.X[idx], self.y[idx]


# ─── Model ─────────────────────────────────────────────────────────────────

class LSTMQueuePredictor(nn.Module):
    def __init__(self):
        super().__init__()
        self.lstm = nn.LSTM(
            input_size=FEATURES,
            hidden_size=HIDDEN_SIZE,
            num_layers=NUM_LAYERS,
            batch_first=True,
            dropout=0.2,
        )
        self.fc = nn.Sequential(
            nn.Linear(HIDDEN_SIZE, 32),
            nn.ReLU(),
            nn.Linear(32, OUTPUT_STEPS),
            nn.ReLU(),   # wait time ≥ 0
        )

    def forward(self, x):
        out, _ = self.lstm(x)
        return self.fc(out[:, -1, :])


# ─── Training ──────────────────────────────────────────────────────────────

def train():
    print(f"Device: {DEVICE}")
    df = generate_synthetic_data()
    scaler = MinMaxScaler()
    dataset = QueueDataset(df, scaler)

    train_size = int(0.8 * len(dataset))
    val_size = len(dataset) - train_size
    train_ds, val_ds = torch.utils.data.random_split(
        dataset, [train_size, val_size]
    )
    train_dl = DataLoader(train_ds, batch_size=BATCH_SIZE, shuffle=True)
    val_dl   = DataLoader(val_ds, batch_size=BATCH_SIZE)

    model = LSTMQueuePredictor().to(DEVICE)
    optimizer = torch.optim.Adam(model.parameters(), lr=LR)
    criterion = nn.HuberLoss()
    scheduler = torch.optim.lr_scheduler.StepLR(optimizer, step_size=20, gamma=0.5)

    best_val_loss = float('inf')
    for epoch in range(EPOCHS):
        model.train()
        train_loss = 0
        for X, y in train_dl:
            X, y = X.to(DEVICE), y.to(DEVICE)
            pred = model(X)
            loss = criterion(pred, y)
            optimizer.zero_grad()
            loss.backward()
            nn.utils.clip_grad_norm_(model.parameters(), 1.0)
            optimizer.step()
            train_loss += loss.item()
        scheduler.step()

        model.eval()
        val_loss = 0
        with torch.no_grad():
            for X, y in val_dl:
                X, y = X.to(DEVICE), y.to(DEVICE)
                val_loss += criterion(model(X), y).item()

        avg_train = train_loss / len(train_dl)
        avg_val   = val_loss / len(val_dl)
        print(f"Epoch {epoch+1:3d}/{EPOCHS} | Train: {avg_train:.3f} | Val: {avg_val:.3f}")

        if avg_val < best_val_loss:
            best_val_loss = avg_val
            torch.save(model.state_dict(), 'ml/lstm_best.pt')

    print(f"\nBest val loss: {best_val_loss:.4f}")
    # Save scaler params for inference
    scaler_params = {
        'scale_': scaler.scale_.tolist(),
        'min_':   scaler.min_.tolist(),
        'data_min_': scaler.data_min_.tolist(),
        'data_max_': scaler.data_max_.tolist(),
    }
    with open('ml/scaler_params.json', 'w') as f:
        json.dump(scaler_params, f)
    print("Saved scaler_params.json")
    return model, scaler


# ─── TFLite Export ─────────────────────────────────────────────────────────

def export_to_tflite(model: LSTMQueuePredictor):
    """Export PyTorch model → ONNX → TensorFlow → TFLite."""
    import subprocess
    model.eval()
    dummy = torch.zeros(1, TIME_STEPS, FEATURES)

    # 1. Export to ONNX
    torch.onnx.export(
        model, dummy, 'ml/lstm_queue.onnx',
        input_names=['input'],
        output_names=['output'],
        dynamic_axes={'input': {0: 'batch'}, 'output': {0: 'batch'}},
        opset_version=12,
    )
    print("Exported: ml/lstm_queue.onnx")

    # 2. ONNX → TF SavedModel
    subprocess.run([
        'python', '-m', 'tf2onnx.convert',
        '--onnx', 'ml/lstm_queue.onnx',
        '--output', 'ml/lstm_queue_tf',
        '--opset', '12',
    ], check=True)

    # 3. TF SavedModel → TFLite (with quantization for 60% compression)
    import tensorflow as tf
    converter = tf.lite.TFLiteConverter.from_saved_model('ml/lstm_queue_tf')
    converter.optimizations = [tf.lite.Optimize.DEFAULT]
    converter.target_spec.supported_types = [tf.float16]
    tflite_model = converter.convert()

    os.makedirs('assets/models', exist_ok=True)
    with open('assets/models/lstm_queue.tflite', 'wb') as f:
        f.write(tflite_model)
    print("Exported: assets/models/lstm_queue.tflite")
    print(f"Model size: {len(tflite_model) / 1024:.1f} KB")


if __name__ == '__main__':
    model, scaler = train()
    export_to_tflite(model)
