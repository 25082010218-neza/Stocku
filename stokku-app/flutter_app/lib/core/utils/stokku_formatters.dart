import "package:flutter/material.dart";

/// Kumpulan helper pemformatan mata uang Rupiah, nama bulan, dan status faktur.
class StokkuFormatters {
  StokkuFormatters._();

  static String formatRupiah(int value) {
    final s = value.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) {
        buffer.write(".");
      }
      buffer.write(s[i]);
    }
    return "Rp ${buffer.toString()}";
  }

  static String formatCompactRupiah(int value) {
    if (value >= 1000000) {
      final jt = (value / 1000000).toStringAsFixed(1);
      return "Rp $jt jt";
    }
    return formatRupiah(value);
  }

  static String getMonthName(int month) {
    const months = [
      "",
      "Januari",
      "Februari",
      "Maret",
      "April",
      "Mei",
      "Juni",
      "Juli",
      "Agustus",
      "September",
      "Oktober",
      "November",
      "Desember",
    ];
    return (month >= 1 && month <= 12) ? months[month] : "Bulan $month";
  }

  static String getShortMonthName(int month) {
    const months = [
      "",
      "Jan",
      "Feb",
      "Mar",
      "Apr",
      "Mei",
      "Jun",
      "Jul",
      "Agu",
      "Sep",
      "Okt",
      "Nov",
      "Des",
    ];
    return (month >= 1 && month <= 12) ? months[month] : "$month";
  }

  /// Normalisasi status faktur ("paid" | "unpaid" | "credit") beserta label & warnanya.
  static InvoiceStatusStyle invoiceStatusStyle(String rawStatus) {
    final statusLower = rawStatus.toLowerCase();
    if (statusLower == "paid" || statusLower == "lunas") {
      return const InvoiceStatusStyle(
        normalizedKey: "paid",
        label: "Lunas",
        uppercaseLabel: "LUNAS",
        color: Color(0xFF16A34A),
        bgColor: Color(0xFFF0FDF4),
      );
    }
    if (statusLower == "credit" || statusLower == "kredit") {
      return const InvoiceStatusStyle(
        normalizedKey: "credit",
        label: "Kredit",
        uppercaseLabel: "KREDIT",
        color: Color(0xFF2563EB),
        bgColor: Color(0xFFEFF6FF),
      );
    }
    return const InvoiceStatusStyle(
      normalizedKey: "unpaid",
      label: "Belum Lunas",
      uppercaseLabel: "BELUM LUNAS",
      color: Color(0xFFD97706),
      bgColor: Color(0xFFFFFBEB),
    );
  }
}

class InvoiceStatusStyle {
  const InvoiceStatusStyle({
    required this.normalizedKey,
    required this.label,
    required this.uppercaseLabel,
    required this.color,
    required this.bgColor,
  });

  final String normalizedKey;
  final String label;
  final String uppercaseLabel;
  final Color color;
  final Color bgColor;

  bool get isPaid => normalizedKey == "paid";
}
