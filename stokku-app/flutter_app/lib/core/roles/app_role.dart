import "package:flutter/material.dart";

/// Definisi peran pengguna (Role) beserta metadata tampilan dan hak aksesnya.
enum AppRole {
  admin(
    key: "admin",
    shortTitle: "Admin",
    displayName: "Admin Pesanan",
    headerSubtitle: "Admin Pesanan",
    loginDescription: "Pesanan & faktur",
    defaultUserName: "Rina Amelia",
    defaultInitials: "RA",
    defaultView: "invoices",
    icon: Icons.receipt_long_outlined,
    avatarBgColor: Color(0xFFE0F2FE),
    avatarFgColor: Color(0xFF0284C7),
  ),
  manager(
    key: "manager",
    shortTitle: "Manager",
    displayName: "Manager",
    headerSubtitle: "Akun Manager",
    loginDescription: "Statistik & laba",
    defaultUserName: "Budi Santoso",
    defaultInitials: "BS",
    defaultView: "dashboard",
    icon: Icons.analytics_outlined,
    avatarBgColor: Color(0xFFEFF6FF),
    avatarFgColor: Color(0xFF2563EB),
  ),
  gudang(
    key: "gudang",
    shortTitle: "Gudang",
    displayName: "Staf Gudang",
    headerSubtitle: "Staf Gudang",
    loginDescription: "Produk & reject",
    defaultUserName: "Bambang Gudang",
    defaultInitials: "GD",
    defaultView: "products",
    icon: Icons.inventory_2_outlined,
    avatarBgColor: Color(0xFFFEF3C7),
    avatarFgColor: Color(0xFFD97706),
  );

  const AppRole({
    required this.key,
    required this.shortTitle,
    required this.displayName,
    required this.headerSubtitle,
    required this.loginDescription,
    required this.defaultUserName,
    required this.defaultInitials,
    required this.defaultView,
    required this.icon,
    required this.avatarBgColor,
    required this.avatarFgColor,
  });

  final String key;
  final String shortTitle;
  final String displayName;
  final String headerSubtitle;
  final String loginDescription;
  final String defaultUserName;
  final String defaultInitials;
  final String defaultView;
  final IconData icon;
  final Color avatarBgColor;
  final Color avatarFgColor;

  /// Hak akses: mengelola produk (tambah, edit, hapus) & input barang reject.
  bool get canManageProducts => this == AppRole.gudang;

  /// Hak akses: mengubah harga modal/jual produk.
  bool get canEditPrice => this == AppRole.manager;

  /// Hak akses: membuat, memperbarui status, mencetak, dan menghapus faktur.
  bool get canManageInvoices => this == AppRole.admin;

  /// Hak akses: melihat menu daftar faktur.
  bool get canViewInvoices => this == AppRole.admin || this == AppRole.manager;

  /// Hak akses: melihat menu statistik bisnis.
  bool get canViewStatistics => this == AppRole.manager;

  /// Hak akses: melihat harga modal (HPP) dan nilai inventaris.
  bool get canViewCost => this == AppRole.manager;

  /// Mengonversi string role ("admin" | "manager" | "gudang") ke [AppRole].
  static AppRole fromKey(String key) {
    for (final role in AppRole.values) {
      if (role.key == key) return role;
    }
    return AppRole.admin;
  }

  /// Menyesuaikan view aktif saat berpindah role agar tidak berada di menu terlarang.
  String resolveAllowedView(String currentView) {
    if (this == AppRole.admin &&
        (currentView == "statistics" || currentView == "add")) {
      return "invoices";
    }
    if (this == AppRole.gudang &&
        (currentView == "statistics" || currentView == "invoices")) {
      return "products";
    }
    if (this == AppRole.manager && currentView == "add") {
      return "dashboard";
    }
    return currentView;
  }

  /// Menghitung inisial pengguna untuk avatar profil.
  String initialsFor(String userName) {
    final parts =
        userName.trim().split(" ").where((p) => p.isNotEmpty).toList();
    if (parts.length >= 2) {
      return "${parts[0][0]}${parts[1][0]}".toUpperCase();
    }
    if (parts.isNotEmpty) {
      final first = parts[0];
      return first.substring(0, first.length >= 2 ? 2 : 1).toUpperCase();
    }
    return defaultInitials;
  }
}
