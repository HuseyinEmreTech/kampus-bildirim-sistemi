import 'package:campus_app/mobil/shared/date_format.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 12, 21, 15, 30);

  test('relativeTime_underOneMinute_returnsNow', () {
    expect(relativeTime(DateTime(2026, 12, 21, 15, 29, 40), now), 'Şimdi');
  });

  test('relativeTime_underOneHour_returnsMinutes', () {
    expect(relativeTime(DateTime(2026, 12, 21, 15, 5), now), '25 dk önce');
  });

  test('relativeTime_sameDay_returnsHours', () {
    expect(relativeTime(DateTime(2026, 12, 21, 9, 30), now), '6 sa önce');
  });

  test('relativeTime_yesterday_returnsDun', () {
    expect(relativeTime(DateTime(2026, 12, 20, 23, 50), now), 'Dün');
  });

  test('relativeTime_withinWeek_returnsDays', () {
    expect(relativeTime(DateTime(2026, 12, 18, 8), now), '3 gün önce');
  });

  test('relativeTime_olderThanWeek_returnsDate', () {
    expect(relativeTime(DateTime(2026, 12, 1), now), '01.12.2026');
  });

  test('relativeTime_future_returnsNow', () {
    expect(relativeTime(DateTime(2026, 12, 21, 16), now), 'Şimdi');
  });

  test('dateGroupOf_byCalendarDay_returnsGroup', () {
    expect(dateGroupOf(DateTime(2026, 12, 21, 0, 5), now), DateGroup.today);
    expect(
      dateGroupOf(DateTime(2026, 12, 20, 23, 59), now),
      DateGroup.yesterday,
    );
    expect(dateGroupOf(DateTime(2026, 12, 15, 12), now), DateGroup.thisWeek);
    expect(dateGroupOf(DateTime(2026, 12, 14, 12), now), DateGroup.older);
  });

  test('dateGroup_labels_areTurkish', () {
    expect(DateGroup.values.map((g) => g.label), [
      'Bugün',
      'Dün',
      'Bu hafta',
      'Daha eski',
    ]);
  });
}
