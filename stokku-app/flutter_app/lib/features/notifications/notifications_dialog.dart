import "package:flutter/material.dart";
import "../../core/utils/stokku_formatters.dart";
import "../../models.dart";

/// Dialog riwayat perubahan harga produk untuk dipantau Manager & Admin.
Future<void> showNotificationsDialog({
  required BuildContext context,
  required List<NotificationItem> notifications,
}) {
  return showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFFEF3C7),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.history_rounded, color: Color(0xFFD97706)),
          ),
          const SizedBox(width: 12),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Riwayat Perubahan Harga",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              Text(
                "Dapat dipantau oleh Manager & Admin",
                style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
              ),
            ],
          ),
        ],
      ),
      content: SizedBox(
        width: 440,
        height: 380,
        child: notifications.isEmpty
            ? const Center(child: Text("Belum ada riwayat perubahan"))
            : ListView.separated(
                itemCount: notifications.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final item = notifications[index];
                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 4,
                    ),
                    leading: const CircleAvatar(
                      backgroundColor: Color(0xFFEFF6FF),
                      child: Icon(
                        Icons.price_change_outlined,
                        color: Color(0xFF2563EB),
                        size: 18,
                      ),
                    ),
                    title: Text(
                      item.product,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 2),
                        Text(
                          "${item.actor} mengubah harga: ${StokkuFormatters.formatRupiah(item.oldPrice)} ➔ ${StokkuFormatters.formatRupiah(item.newPrice)}",
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF334155),
                          ),
                        ),
                        Text(
                          item.date,
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFF94A3B8),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text("Tutup"),
        ),
      ],
    ),
  );
}
