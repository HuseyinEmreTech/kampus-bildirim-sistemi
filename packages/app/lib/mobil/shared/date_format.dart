/// Tarihi telefonun saatine göre gün.ay.yıl biçiminde yazar
/// (ek paket kullanmamak için elle).
String formatDate(DateTime date) {
  final local = date.toLocal();
  final day = local.day.toString().padLeft(2, '0');
  final month = local.month.toString().padLeft(2, '0');
  return '$day.$month.${local.year}';
}

/// Bir gün içindeki dakika ve saat sınırları, haftanın kaç günü "bu hafta".
const _minutesPerHour = 60;
const _hoursPerDay = 24;
const _lastWeekDay = 6;

/// Bildirimin ne zaman geldiğini kısa söyler: "Şimdi", "25 dk önce",
/// "6 sa önce", "Dün", "3 gün önce"; bir haftadan eskiyse tarih.
/// [now] verilir ki test sabit bir ana göre çalışsın.
String relativeTime(DateTime date, DateTime now) {
  final local = date.toLocal();
  final elapsed = now.difference(local);
  if (elapsed.inMinutes < 1) return 'Şimdi';
  final days = _calendarDaysBetween(local, now);
  if (days == 0 && elapsed.inHours < _hoursPerDay) {
    if (elapsed.inMinutes < _minutesPerHour) {
      return '${elapsed.inMinutes} dk önce';
    }
    return '${elapsed.inHours} sa önce';
  }
  if (days == 1) return 'Dün';
  if (days <= _lastWeekDay) return '$days gün önce';
  return formatDate(local);
}

/// Listede başlık altında toplanan zaman dilimleri.
enum DateGroup {
  today('Bugün'),
  yesterday('Dün'),
  thisWeek('Bu hafta'),
  older('Daha eski');

  const DateGroup(this.label);

  final String label;
}

/// Takvim gününe göre grup: bugün, dün, son bir hafta, daha eski.
DateGroup dateGroupOf(DateTime date, DateTime now) {
  final days = _calendarDaysBetween(date.toLocal(), now);
  if (days <= 0) return DateGroup.today;
  if (days == 1) return DateGroup.yesterday;
  if (days <= _lastWeekDay) return DateGroup.thisWeek;
  return DateGroup.older;
}

/// Saatleri yok sayıp iki tarih arasındaki gün farkı.
int _calendarDaysBetween(DateTime earlier, DateTime later) {
  final from = DateTime(earlier.year, earlier.month, earlier.day);
  final to = DateTime(later.year, later.month, later.day);
  return to.difference(from).inDays;
}
