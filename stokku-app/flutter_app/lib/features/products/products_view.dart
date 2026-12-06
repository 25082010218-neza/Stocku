import "package:flutter/material.dart";
import "../../core/roles/app_role.dart";
import "../../core/utils/stokku_formatters.dart";
import "../../models.dart";

/// Halaman Daftar Produk dengan pencarian, filter kategori, dan aksi sesuai role.
class ProductsView extends StatelessWidget {
  const ProductsView({
    super.key,
    required this.role,
    required this.products,
    required this.searchQuery,
    required this.selectedCategory,
    required this.onSearchChanged,
    required this.onCategoryChanged,
    required this.onNavigateAddProduct,
    required this.onRecordReject,
    required this.onEditProduct,
    required this.onDeleteProduct,
    required this.onEditPrice,
  });

  final AppRole role;
  final List<Product> products;
  final String searchQuery;
  final String selectedCategory;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<String> onCategoryChanged;
  final VoidCallback onNavigateAddProduct;
  final ValueChanged<Product> onRecordReject;
  final ValueChanged<Product> onEditProduct;
  final ValueChanged<Product> onDeleteProduct;
  final ValueChanged<Product> onEditPrice;

  @override
  Widget build(BuildContext context) {
    final query = searchQuery.toLowerCase().trim();
    final filtered = products.where((p) {
      final matchesQuery = query.isEmpty ||
          p.name.toLowerCase().contains(query) ||
          p.sku.toLowerCase().contains(query) ||
          p.category.toLowerCase().contains(query);
      final matchesCategory =
          selectedCategory == "Semua" || p.category == selectedCategory;
      return matchesQuery && matchesCategory;
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Search & Add Button
        Row(
          children: [
            Expanded(
              child: TextField(
                decoration: InputDecoration(
                  hintText:
                      "Cari berdasarkan nama produk, SKU, atau kategori...",
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: Color(0xFF94A3B8),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                  ),
                ),
                onChanged: onSearchChanged,
              ),
            ),
            const SizedBox(width: 16),
            if (role.canManageProducts)
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2563EB),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: onNavigateAddProduct,
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text(
                  "Tambah Produk",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
          ],
        ),

        const SizedBox(height: 16),

        // Category Filter Chips
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children:
                ["Semua", "Sembako", "Minuman", "Makanan Ringan"].map((cat) {
              final isSel = selectedCategory == cat;
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: FilterChip(
                  selected: isSel,
                  label: Text(cat),
                  labelStyle: TextStyle(
                    fontSize: 13,
                    fontWeight: isSel ? FontWeight.bold : FontWeight.w500,
                    color: isSel ? Colors.white : const Color(0xFF475569),
                  ),
                  backgroundColor: Colors.white,
                  selectedColor: const Color(0xFF2563EB),
                  checkmarkColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                    side: BorderSide(
                      color: isSel
                          ? const Color(0xFF2563EB)
                          : const Color(0xFFE2E8F0),
                    ),
                  ),
                  onSelected: (_) => onCategoryChanged(cat),
                ),
              );
            }).toList(),
          ),
        ),

        const SizedBox(height: 20),

        // Product List Container
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: filtered.isEmpty
              ? const Padding(
                  padding: EdgeInsets.all(48.0),
                  child: Center(
                    child: Text(
                      "Tidak ada produk yang cocok dengan pencarian.",
                      style: TextStyle(color: Color(0xFF64748B)),
                    ),
                  ),
                )
              : ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) =>
                      const Divider(height: 1, color: Color(0xFFF1F5F9)),
                  itemBuilder: (context, index) => _ProductRow(
                    item: filtered[index],
                    role: role,
                    onRecordReject: () => onRecordReject(filtered[index]),
                    onEditProduct: () => onEditProduct(filtered[index]),
                    onDeleteProduct: () => onDeleteProduct(filtered[index]),
                    onEditPrice: () => onEditPrice(filtered[index]),
                  ),
                ),
        ),
      ],
    );
  }
}

class _ProductRow extends StatelessWidget {
  const _ProductRow({
    required this.item,
    required this.role,
    required this.onRecordReject,
    required this.onEditProduct,
    required this.onDeleteProduct,
    required this.onEditPrice,
  });

  final Product item;
  final AppRole role;
  final VoidCallback onRecordReject;
  final VoidCallback onEditProduct;
  final VoidCallback onDeleteProduct;
  final VoidCallback onEditPrice;

  @override
  Widget build(BuildContext context) {
    final isCritical = item.stock <= (item.minStock / 2);
    final isLow = item.stock <= item.minStock;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.inventory_2_outlined,
              color: Color(0xFF2563EB),
              size: 22,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  "${item.sku} · ${item.category}",
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                StokkuFormatters.formatRupiah(item.price),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
              if (role.canViewCost)
                Text(
                  "Modal: ${StokkuFormatters.formatRupiah(item.cost)}",
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF94A3B8),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 24),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                children: [
                  Text(
                    "${item.stock} pcs",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: isCritical
                          ? const Color(0xFFFEF2F2)
                          : isLow
                              ? const Color(0xFFFFFBEB)
                              : const Color(0xFFF0FDF4),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      isCritical
                          ? "Kritis"
                          : isLow
                              ? "Menipis"
                              : "Aman",
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: isCritical
                            ? const Color(0xFFDC2626)
                            : isLow
                                ? const Color(0xFFB45309)
                                : const Color(0xFF16A34A),
                      ),
                    ),
                  ),
                ],
              ),
              if (item.rejectStock > 0)
                Text(
                  "Reject: ${item.rejectStock}",
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFFDC2626),
                  ),
                ),
            ],
          ),
          if (role.canManageProducts) ...[
            const SizedBox(width: 8),
            IconButton(
              icon: const Icon(
                Icons.warning_amber_rounded,
                size: 20,
                color: Color(0xFFDC2626),
              ),
              tooltip: "Tambah Barang Reject",
              onPressed: onRecordReject,
            ),
            IconButton(
              icon: const Icon(
                Icons.edit_outlined,
                size: 20,
                color: Color(0xFF2563EB),
              ),
              tooltip: "Edit Data Produk",
              onPressed: onEditProduct,
            ),
            IconButton(
              icon: const Icon(
                Icons.delete_outline_rounded,
                size: 20,
                color: Color(0xFFDC2626),
              ),
              tooltip: "Hapus Produk",
              onPressed: onDeleteProduct,
            ),
          ],
          if (role.canEditPrice) ...[
            const SizedBox(width: 8),
            IconButton(
              icon: const Icon(
                Icons.edit_outlined,
                size: 20,
                color: Color(0xFF2563EB),
              ),
              tooltip: "Ubah Harga",
              onPressed: onEditPrice,
            ),
          ],
        ],
      ),
    );
  }
}
