import "package:flutter/material.dart";
import "../../core/utils/stokku_formatters.dart";
import "../../models.dart";

/// Formulir tambah produk baru lengkap dengan kalkulator HPP bahan baku (khusus Role Gudang).
class AddProductForm extends StatefulWidget {
  const AddProductForm({super.key, this.onProductAdded});

  final ValueChanged<Product>? onProductAdded;

  @override
  State<AddProductForm> createState() => _AddProductFormState();
}

class _AddProductFormState extends State<AddProductForm> {
  final _nameCtrl = TextEditingController();
  final _skuCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _minStockCtrl = TextEditingController(text: "5");
  final _initialStockCtrl = TextEditingController(text: "10");
  final _rejectCtrl = TextEditingController(text: "0");
  String _category = "Sembako";

  final List<IngredientItem> _ingredients = [];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _skuCtrl.dispose();
    _priceCtrl.dispose();
    _minStockCtrl.dispose();
    _initialStockCtrl.dispose();
    _rejectCtrl.dispose();
    super.dispose();
  }

  int get _calculatedHpp {
    if (_ingredients.isEmpty) return 0;
    return _ingredients.fold<int>(0, (sum, i) => sum + i.totalCost);
  }

  int get _saleableStock {
    final initial = int.tryParse(_initialStockCtrl.text) ?? 0;
    final reject = int.tryParse(_rejectCtrl.text) ?? 0;
    return (initial - reject).clamp(0, 999999);
  }

  void _addIngredientDialog() {
    final nameCtrl = TextEditingController();
    final qtyCtrl = TextEditingController(text: "1");
    final costCtrl = TextEditingController();
    String unit = "pcs";

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text(
            "Tambah Bahan Baku",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          content: SizedBox(
            width: 340,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: InputDecoration(
                    labelText: "Nama Bahan",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: qtyCtrl,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: "Jumlah",
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    DropdownButton<String>(
                      value: unit,
                      items: ["pcs", "kg", "gram", "liter", "pak"]
                          .map((u) => DropdownMenuItem(value: u, child: Text(u)))
                          .toList(),
                      onChanged: (val) {
                        if (val != null) setDialogState(() => unit = val);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: costCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: "Biaya per Satuan (Rp)",
                    prefixText: "Rp ",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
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
              onPressed: () {
                final name = nameCtrl.text.trim();
                final qty = double.tryParse(qtyCtrl.text) ?? 1;
                final cost = int.tryParse(costCtrl.text) ?? 0;
                if (name.isNotEmpty && cost > 0) {
                  setState(() {
                    _ingredients.add(
                      IngredientItem(
                        name: name,
                        quantity: qty,
                        unit: unit,
                        unitCost: cost,
                      ),
                    );
                  });
                  Navigator.pop(ctx);
                }
              },
              child: const Text("Tambahkan"),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Formulir Produk Baru",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          const Text(
            "Khusus Admin Stok untuk menambahkan SKU dan menghitung HPP otomatis",
            style: TextStyle(color: Color(0xFF64748B), fontSize: 13),
          ),
          const SizedBox(height: 24),

          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _nameCtrl,
                  decoration: InputDecoration(
                    labelText: "Nama Produk",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: TextField(
                  controller: _skuCtrl,
                  decoration: InputDecoration(
                    labelText: "SKU (Kode Produk)",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _category,
                  decoration: InputDecoration(
                    labelText: "Kategori",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  items: ["Sembako", "Minuman", "Makanan Ringan", "Umum"]
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _category = val);
                  },
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: TextField(
                  controller: _priceCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: "Harga Jual (Rp)",
                    prefixText: "Rp ",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _minStockCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: "Batas Stok Minimum",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: TextField(
                  controller: _initialStockCtrl,
                  keyboardType: TextInputType.number,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    labelText: "Stok Awal",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: TextField(
                  controller: _rejectCtrl,
                  keyboardType: TextInputType.number,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    labelText: "Barang Reject / Rusak",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 32),

          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Komposisi Bahan & Perhitungan HPP",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                        Text(
                          "HPP = Σ (Jumlah bahan × Biaya per satuan)",
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                    OutlinedButton.icon(
                      onPressed: _addIngredientDialog,
                      icon: const Icon(Icons.add_rounded, size: 16),
                      label: const Text("Tambah Bahan"),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (_ingredients.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Center(
                      child: Text(
                        "Belum ada bahan baku ditambahkan. Klik 'Tambah Bahan' di atas.",
                        style: TextStyle(
                          color: Color(0xFF94A3B8),
                          fontSize: 13,
                        ),
                      ),
                    ),
                  )
                else
                  Column(
                    children: _ingredients.map((item) {
                      return ListTile(
                        dense: true,
                        title: Text(
                          item.name,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          "${item.quantity} ${item.unit} @ ${StokkuFormatters.formatRupiah(item.unitCost)}",
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              StokkuFormatters.formatRupiah(item.totalCost),
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.close_rounded,
                                size: 16,
                                color: Colors.red,
                              ),
                              onPressed: () =>
                                  setState(() => _ingredients.remove(item)),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                const Divider(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "HPP / Modal Satuan Otomatis:",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      StokkuFormatters.formatRupiah(_calculatedHpp),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2563EB),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Stok Layak Jual:",
                      style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
                    ),
                    Text(
                      "$_saleableStock pcs",
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Nilai Inventaris:",
                      style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
                    ),
                    Text(
                      StokkuFormatters.formatRupiah(
                        _calculatedHpp * _saleableStock,
                      ),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF16A34A),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 28),

          Align(
            alignment: Alignment.centerRight,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2563EB),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 16,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () {
                final name = _nameCtrl.text.trim();
                final sku = _skuCtrl.text.trim().toUpperCase();
                final price = int.tryParse(_priceCtrl.text) ?? 0;
                final minStock = int.tryParse(_minStockCtrl.text) ?? 5;
                final initialStock = int.tryParse(_initialStockCtrl.text) ?? 10;
                final reject = int.tryParse(_rejectCtrl.text) ?? 0;
                final saleableStock = (initialStock - reject).clamp(0, 999999);
                final cost =
                    _calculatedHpp > 0 ? _calculatedHpp : (price * 0.7).round();

                if (name.isNotEmpty && sku.isNotEmpty && price > 0) {
                  final newProd = Product(
                    id: DateTime.now().millisecondsSinceEpoch,
                    name: name,
                    sku: sku,
                    category: _category,
                    cost: cost,
                    price: price,
                    stock: saleableStock,
                    rejectStock: reject,
                    minStock: minStock,
                  );
                  if (widget.onProductAdded != null) {
                    widget.onProductAdded!(newProd);
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          "$name ($sku) [Min: $minStock, Reject: $reject] berhasil ditambahkan!",
                        ),
                      ),
                    );
                  }
                }
              },
              icon: const Icon(Icons.check_rounded),
              label: const Text(
                "Simpan Produk ke Inventaris",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
