import 'package:flutter_test/flutter_test.dart';
import 'package:planner_app/domain/utils/content_utils.dart';

DateTime atKst(int year, int month, int day, int hour, int minute) {
  return DateTime.utc(year, month, day, hour, minute)
      .subtract(const Duration(hours: 9));
}

void main() {
  test('목요일 06:00 전은 지난주 목요일 06:00이다', () {
    final start = weeklyResetStart(atKst(2026, 11, 26, 5, 59));
    expect(start, DateTime(2026, 11, 19, 6));
  });

  test('목요일 06:00부터 이번 주다', () {
    final start = weeklyResetStart(atKst(2026, 11, 26, 6, 0));
    expect(start, DateTime(2026, 11, 26, 6));
  });

  test('화요일은 직전 목요일 06:00이다', () {
    final start = weeklyResetStart(atKst(2026, 11, 24, 15, 0));
    expect(start, DateTime(2026, 11, 19, 6));
  });

  test('다음 주 수요일은 그 주 목요일 06:00이다', () {
    final start = weeklyResetStart(atKst(2026, 12, 2, 10, 0));
    expect(start, DateTime(2026, 11, 26, 6));
  });
}
