import 'package:flutter/material.dart';

import '../../../shared/app_theme.dart';
import '../data/report_list_item.dart';

/// Kategori ve durumun ekranda görünen adı ve rengi; kart ve detay ortak kullanır.
String categoryLabel(ReportCategory category) => switch (category) {
  ReportCategory.ariza => 'Arıza',
  ReportCategory.temizlik => 'Temizlik',
  ReportCategory.guvenlik => 'Güvenlik',
  ReportCategory.diger => 'Diğer',
};

Color categoryColor(ReportCategory category) => switch (category) {
  ReportCategory.ariza => const Color(0xFFFF7A45),
  ReportCategory.temizlik => const Color(0xFF14B8A6),
  ReportCategory.guvenlik => const Color(0xFF7C5CFC),
  ReportCategory.diger => const Color(0xFF64748B),
};

IconData categoryIcon(ReportCategory category) => switch (category) {
  ReportCategory.ariza => Icons.build_rounded,
  ReportCategory.temizlik => Icons.cleaning_services_rounded,
  ReportCategory.guvenlik => Icons.shield_rounded,
  ReportCategory.diger => Icons.more_horiz_rounded,
};

/// Durum etiketindeki noktanın rengi: yeni mavi, üstlenildi kehribar,
/// çözüldü yeşil.
Color statusColor(ReportStatus status) => switch (status) {
  ReportStatus.yeni => campusSeedColor,
  ReportStatus.ustlenildi => campusAmber,
  ReportStatus.cozuldu => campusGreen,
};

String statusLabel(ReportStatus status) => switch (status) {
  ReportStatus.yeni => 'Yeni',
  ReportStatus.ustlenildi => 'Üstlenildi',
  ReportStatus.cozuldu => 'Çözüldü',
};
