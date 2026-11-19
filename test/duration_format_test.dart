import 'package:flutter_test/flutter_test.dart';
import 'package:midip/core/utils/duration_format.dart';

void main() {
  test('formats durations as m:ss', () {
    expect(formatDuration(const Duration(minutes: 2, seconds: 3)), '2:03');
    expect(formatDuration(const Duration(minutes: 5, seconds: 6)), '5:06');
    expect(formatDuration(const Duration(minutes: 3, seconds: 59)), '3:59');
  });

  test('shows a placeholder for unknown durations', () {
    expect(formatDuration(null), '--:--');
  });
}
