import 'package:flutter/material.dart';

extension DateTimeExt on DateTime {
  String toTimeLabel() =>
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';

  String toDateLabel() => '$year/$month/$day';
}

extension DoubleExt on double {
  String toNtd() => 'NT\$${toStringAsFixed(0)}';
  String toKwh() => '${toStringAsFixed(1)} kWh';
}

extension IntExt on int {
  String toMinuteLabel() {
    if (this < 60) return '$this 分鐘';
    final h = this ~/ 60;
    final m = this % 60;
    return m == 0 ? '$h 小時' : '$h 小時 $m 分';
  }
}

extension ContextExt on BuildContext {
  double get screenWidth => MediaQuery.of(this).size.width;
  double get screenHeight => MediaQuery.of(this).size.height;
  ThemeData get theme => Theme.of(this);
  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get textTheme => Theme.of(this).textTheme;
}
