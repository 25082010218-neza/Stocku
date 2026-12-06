import "package:flutter/material.dart";
import "../../core/roles/app_role.dart";
import "../../core/utils/stokku_formatters.dart";
import "../../models.dart";
import "../../widgets/metric_card.dart";

/// Halaman Ringkasan Inventaris & peringatan stok menipis.
class DashboardView extends StatelessWidget {
  const DashboardView({
    super.key,
    required this.role,
    required this.products,
    required this.onViewAllProducts,
    required this.onEditPrice,
  });

  final AppRole role;
  final List<Product> products;
  final VoidCallback onViewAllProducts;
  final ValueChanged<Product> onEditPrice;

  @override
  Widget build(BuildContext context) {
    final totalStock = products.fold<int>(0, (sum, p) => sum + p.stock);
    final totalSKU = products.length;
    final lowStockItems = products.where((p) => p.stock <= p.minStock).toList();
    final inventoryValue =
        products.fold<int>(0, (sum, p) => sum + (p.cost * p.stock));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final cardWidth = (constraints.maxWidth - 48) / 4;
            return Wrap(
              spacing: 16,
              runSpacing: 16,
              children: [
                MetricCard(
                  width: cardWidth.clamp(220, 300),
                  title: "Stok Layak Jual",
                  value: "$totalStock pcs",
                  icon: Icons.layers_outlined,
                  iconColor: const Color(0xFF2563EB),
                  bgColor: const Color(0xFFEFF6FF),
                ),
                MetricCard(
                  width: cardWidth.clamp(220, 300),
                  title: "Jumlah Produk",
                  value: "$totalSKU SKU",
                  icon: Icons.inventory_2_outlined,
                  iconColor: const Color(0xFF0284C7),
                  bgColor: const Color(0xFFE0F2FE),
                ),
                MetricCard(
                  width: cardWidth.clamp(220, 300),
                  title: "Stok Menipis / Kritis",
                  value: "${lowStockItems.length} Produk",
                  icon: Icons.warning_amber_rounded,
                  iconColor: lowStockItems.isNotEmpty
                      ? const Color(0xFFDC2626)
                      : const Color(0xFF16A34A),
                  bgColor: lowStockItems.isNotEmpty
                      ? const Color(0xFFFEF2F2)
                      : const Color(0xFFF0FDF4),
                ),
                if (role.canViewCost)
                  MetricCard(
                    width: cardWidth.clamp(220, 300),
                    title: "Nilai Inventaris (Modal)",
                    value: StokkuFormatters.formatCompactRupiah(inventoryValue),
                    icon: Icons.account_balance_wallet_outlined,
                    iconColor: const Color(0xFF7C3AED),
                    bgColor: const Color(0xFFF5F3FF),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 28),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE2E8F0)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.02),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Row(
                    children: [
                      Icon(
                        Icons.notification_important_outlined,
                        color: Color(0xFFEA580C),
                        size: 20,
                      ),
                      SizedBox(width: 8),
                      Text(
                        "Perlu Segera Diperhatikan (Stok Menipis)",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                    ],
                  ),
                  TextButton.icon(
                    onPressed: onViewAllProducts,
                    icon: const Text(
                      "Semua Produk",
                      style: TextStyle(fontSize: 13),
                    ),
                    label: const Icon(Icons.arrow_forward_rounded, size: 16),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (lowStockItems.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(
                    child: Text(
                      "Seluruh stok produk berada dalam batas aman.",
                      style: TextStyle(color: Color(0xFF64748B)),
                    ),
                  ),
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: lowStockItems.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final item = lowStockItems[index];
                    final isCritical = item.stock <= (item.minStock / 2);
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 4,
                        horizontal: 8,
                      ),
                      leading: CircleAvatar(
                        backgroundColor: isCritical
                            ? const Color(0xFFFEE2E2)
                            : const Color(0xFFFEF3C7),
                        child: Icon(
                          isCritical
                              ? Icons.error_outline_rounded
                              : Icons.warning_amber_rounded,
                          color: isCritical
                              ? const Color(0xFFDC2626)
                              : const Color(0xFFD97706),
                          size: 20,
                        ),
                      ),
                      title: Text(
                        item.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                      subtitle: Text(
                        "SKU: ${item.sku} · Min: ${item.minStock} pcs · Sisa: ${item.stock} pcs",
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: isCritical
                                  ? const Color(0xFFFEF2F2)
                                  : const Color(0xFFFFFBEB),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: isCritical
                                    ? const Color(0xFFFCA5A5)
                                    : const Color(0xFFFDE68A),
                              ),
                            ),
                            child: Text(
                              isCritical ? "Kritis" : "Menipis",
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: isCritical
                                    ? const Color(0xFFDC2626)
                                    : const Color(0xFFB45309),
                              ),
                            ),
                          ),
                          if (role.canEditPrice) ...[
                            const SizedBox(width: 8),
                            IconButton(
                              icon: const Icon(Icons.edit_outlined, size: 18),
                              tooltip: "Ubah Harga",
                              onPressed: () => onEditPrice(item),
                            ),
                          ],
                        ],
                      ),
                    );
                  },
                ),
            ],
          ),
        ),
      ],
    );
  }
}
