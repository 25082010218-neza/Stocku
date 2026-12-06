import "package:flutter/material.dart";
import "../../core/roles/app_role.dart";
import "../../models.dart";

/// Dialog Edit Data Produk (Khusus Role Gudang).
Future<void> showEditProductDialog({
  required BuildContext context,
  required AppRole role,
  required Product product,
  required VoidCallback onSaved,
}) {
  if (!role.canManageProducts) return Future.value();

  final nameCtrl = TextEditingController(text: product.name);
  final skuCtrl = TextEditingController(text: product.sku);
  final categoryCtrl = TextEditingController(text: product.category);
  final stockCtrl = TextEditingController(text: product.stock.toString());
  final rejectCtrl = TextEditingController(text: product.rejectStock.toString());
  final minStockCtrl = TextEditingController(text: product.minStock.toString());
  final priceCtrl = TextEditingController(text: product.price.toString());
  final costCtrl = TextEditingController(text: product.cost.toString());

  return showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.edit_note_rounded, color: Color(0xFF2563EB)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Edit Data Produk",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                Text(
                  "Role: Gudang · ${product.name}",
                  style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                ),
              ],
            ),
          ),
        ],
      ),
      content: SizedBox(
        width: 440,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(
                  labelText: "Nama Produk",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: skuCtrl,
                      decoration: const InputDecoration(
                        labelText: "Kode SKU",
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: categoryCtrl,
                      decoration: const InputDecoration(
                        labelText: "Kategori",
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: stockCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: "Stok Layak Jual (pcs)",
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: rejectCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: "Stok Reject (pcs)",
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: minStockCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: "Batas Min. Stok",
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: priceCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: "Harga Jual (Rp)",
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: costCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "Harga Modal / HPP (Rp)",
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text("Batal"),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF2563EB),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          onPressed: () {
            final newName = nameCtrl.text.trim();
            final newSku = skuCtrl.text.trim().toUpperCase();
            final newCat = categoryCtrl.text.trim();
            final newStock = int.tryParse(stockCtrl.text) ?? product.stock;
            final newReject =
                int.tryParse(rejectCtrl.text) ?? product.rejectStock;
            final newMinStock =
                int.tryParse(minStockCtrl.text) ?? product.minStock;
            final newPrice = int.tryParse(priceCtrl.text) ?? product.price;
            final newCost = int.tryParse(costCtrl.text) ?? product.cost;

            if (newName.isNotEmpty && newSku.isNotEmpty) {
              product.name = newName;
              product.sku = newSku;
              if (newCat.isNotEmpty) product.category = newCat;
              product.stock = newStock;
              product.rejectStock = newReject;
              product.minStock = newMinStock;
              product.price = newPrice;
              product.cost = newCost;
              Navigator.pop(ctx);
              onSaved();
            }
          },
          child: const Text("Simpan Perubahan"),
        ),
      ],
    ),
  );
}

/// Dialog Input Barang Reject (Khusus Role Gudang).
Future<void> showRecordRejectDialog({
  required BuildContext context,
  required AppRole role,
  required Product product,
  required ValueChanged<String> onError,
  required ValueChanged<int> onRecorded,
}) {
  if (!role.canManageProducts) return Future.value();

  final rejectAddCtrl = TextEditingController(text: "1");
  final reasonCtrl = TextEditingController();

  return showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFFEF2F2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.warning_amber_rounded,
              color: Color(0xFFDC2626),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Tambah Barang Reject",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                Text(
                  product.name,
                  style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                ),
              ],
            ),
          ),
        ],
      ),
      content: SizedBox(
        width: 380,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Column(
                    children: [
                      const Text(
                        "Stok Layak Jual",
                        style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "${product.stock} pcs",
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const VerticalDivider(),
                  Column(
                    children: [
                      const Text(
                        "Reject Saat Ini",
                        style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "${product.rejectStock} pcs",
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFDC2626),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: rejectAddCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: "Jumlah Barang Reject Ditambahkan (pcs)",
                hintText: "Contoh: 2",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: const Icon(
                  Icons.add_circle_outline_rounded,
                  color: Color(0xFFDC2626),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: reasonCtrl,
              decoration: InputDecoration(
                labelText: "Alasan Kerusakan / Catatan",
                hintText: "Contoh: Kemasan sobek, bocor, kadaluarsa",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              "* Stok layak jual akan otomatis berkurang sesuai jumlah reject.",
              style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text("Batal"),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFDC2626),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          onPressed: () {
            final qty = int.tryParse(rejectAddCtrl.text) ?? 0;
            if (qty <= 0) {
              onError("Jumlah barang reject harus lebih dari 0");
              return;
            }
            if (qty > product.stock) {
              onError(
                "Jumlah reject tidak boleh melebihi stok tersedia (${product.stock} pcs)!",
              );
              return;
            }
            product.stock -= qty;
            product.rejectStock += qty;
            Navigator.pop(ctx);
            onRecorded(qty);
          },
          child: const Text("Simpan Barang Reject"),
        ),
      ],
    ),
  );
}

/// Dialog Ubah Harga Modal & Harga Jual Produk (Khusus Role Manager).
Future<void> showEditPriceDialog({
  required BuildContext context,
  required AppRole role,
  required Product product,
  required void Function(int oldCost, int newCost, int oldPrice, int newPrice)
      onPriceUpdated,
}) {
  if (!role.canEditPrice) return Future.value();

  final costController = TextEditingController(text: product.cost.toString());
  final priceController = TextEditingController(text: product.price.toString());

  return showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.edit_note_rounded, color: Color(0xFF2563EB)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Ubah Harga Produk",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                Text(
                  product.name,
                  style: const TextStyle(fontSize: 13, color: Color(0xFF64748B)),
                ),
              ],
            ),
          ),
        ],
      ),
      content: SizedBox(
        width: 380,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: costController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: "Harga Modal / HPP (Rp)",
                prefixText: "Rp ",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: priceController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: "Harga Jual (Rp)",
                prefixText: "Rp ",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text("Batal"),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF2563EB),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          onPressed: () {
            final newCost = int.tryParse(costController.text) ?? product.cost;
            final newPrice =
                int.tryParse(priceController.text) ?? product.price;
            if (newCost > 0 && newPrice > 0) {
              final oldCost = product.cost;
              final oldPrice = product.price;
              product.cost = newCost;
              product.price = newPrice;
              Navigator.pop(ctx);
              onPriceUpdated(oldCost, newCost, oldPrice, newPrice);
            }
          },
          child: const Text("Simpan Perubahan"),
        ),
      ],
    ),
  );
}

/// Dialog Konfirmasi Hapus Produk (Khusus Role Gudang).
Future<void> showConfirmDeleteProductDialog({
  required BuildContext context,
  required AppRole role,
  required Product product,
  required VoidCallback onConfirmDelete,
}) {
  if (!role.canManageProducts) return Future.value();

  return showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFFEF2F2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.delete_outline_rounded,
              color: Color(0xFFDC2626),
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              "Hapus Produk",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      content: SizedBox(
        width: 380,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Apakah Anda yakin ingin menghapus produk \"${product.name}\" (${product.sku})?",
              style: const TextStyle(fontSize: 14, color: Color(0xFF334155)),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.info_outline_rounded,
                    size: 18,
                    color: Color(0xFF64748B),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      "Kategori: ${product.category} · Stok: ${product.stock} pcs",
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text("Batal"),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFDC2626),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          onPressed: () {
            Navigator.pop(ctx);
            onConfirmDelete();
          },
          child: const Text("Hapus Produk"),
        ),
      ],
    ),
  );
}
