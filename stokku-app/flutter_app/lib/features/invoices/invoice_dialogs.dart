import "package:flutter/material.dart";
import "../../core/roles/app_role.dart";
import "../../core/utils/stokku_formatters.dart";
import "../../models.dart";

/// Dialog Buat Faktur Baru (Khusus Role Admin).
Future<void> showCreateInvoiceDialog({
  required BuildContext context,
  required AppRole role,
  required List<Product> products,
  required int existingInvoiceCount,
  required ValueChanged<Invoice> onInvoiceCreated,
}) {
  if (!role.canManageInvoices) return Future.value();

  final customerCtrl = TextEditingController();
  final contactCtrl = TextEditingController();
  String paymentType = "cash";
  DateTime dueDate = DateTime.now().add(const Duration(days: 14));

  final lines = <InvoiceLine>[
    if (products.isNotEmpty)
      InvoiceLine(
        productId: products.first.id,
        productName: products.first.name,
        quantity: 1,
        unitPrice: products.first.price,
      ),
  ];

  return showDialog(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (context, setDialogState) {
        final total = lines.fold<int>(0, (sum, l) => sum + l.subtotal);

        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            "Buat Faktur Baru",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: SizedBox(
            width: 520,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: customerCtrl,
                    decoration: InputDecoration(
                      labelText: "Nama Pelanggan / Toko",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: contactCtrl,
                    decoration: InputDecoration(
                      labelText: "Nomor Kontak / WhatsApp",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Text(
                        "Status Faktur: ",
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      ChoiceChip(
                        label: const Text("Lunas"),
                        selected: paymentType == "cash",
                        onSelected: (_) =>
                            setDialogState(() => paymentType = "cash"),
                      ),
                      const SizedBox(width: 8),
                      ChoiceChip(
                        label: const Text("Belum Lunas"),
                        selected: paymentType == "unpaid",
                        onSelected: (_) =>
                            setDialogState(() => paymentType = "unpaid"),
                      ),
                      const SizedBox(width: 8),
                      ChoiceChip(
                        label: const Text("Kredit"),
                        selected: paymentType == "credit",
                        onSelected: (_) =>
                            setDialogState(() => paymentType = "credit"),
                      ),
                    ],
                  ),
                  if (paymentType == "credit" || paymentType == "unpaid") ...[
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Text(
                          "Jatuh Tempo: ",
                          style: TextStyle(fontSize: 13),
                        ),
                        Text(
                          "${dueDate.day}-${dueDate.month}-${dueDate.year}",
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        TextButton(
                          onPressed: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: dueDate,
                              firstDate: DateTime.now(),
                              lastDate: DateTime.now().add(
                                const Duration(days: 90),
                              ),
                            );
                            if (picked != null) {
                              setDialogState(() => dueDate = picked);
                            }
                          },
                          child: const Text("Ubah"),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 16),
                  const Text(
                    "Daftar Item Faktur:",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  ...lines.asMap().entries.map((entry) {
                    final idx = entry.key;
                    final line = entry.value;
                    return Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: DropdownButton<int>(
                            isExpanded: true,
                            value: line.productId,
                            items: products
                                .map(
                                  (p) => DropdownMenuItem(
                                    value: p.id,
                                    child: Text("${p.name} (Stok: ${p.stock})"),
                                  ),
                                )
                                .toList(),
                            onChanged: (val) {
                              if (val != null) {
                                final p = products
                                    .firstWhere((item) => item.id == val);
                                setDialogState(() {
                                  lines[idx] = InvoiceLine(
                                    productId: p.id,
                                    productName: p.name,
                                    quantity: 1,
                                    unitPrice: p.price,
                                  );
                                });
                              }
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          flex: 1,
                          child: TextField(
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(labelText: "Qty"),
                            controller: TextEditingController(
                              text: line.quantity.toString(),
                            ),
                            onSubmitted: (val) {
                              final qty = int.tryParse(val) ?? 1;
                              setDialogState(() {
                                lines[idx] = InvoiceLine(
                                  productId: line.productId,
                                  productName: line.productName,
                                  quantity: qty,
                                  unitPrice: line.unitPrice,
                                );
                              });
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          StokkuFormatters.formatRupiah(line.subtotal),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.delete_outline,
                            size: 18,
                            color: Colors.red,
                          ),
                          onPressed: () {
                            if (lines.length > 1) {
                              setDialogState(() => lines.removeAt(idx));
                            }
                          },
                        ),
                      ],
                    );
                  }),
                  const SizedBox(height: 8),
                  TextButton.icon(
                    onPressed: () {
                      if (products.isNotEmpty) {
                        setDialogState(() {
                          lines.add(
                            InvoiceLine(
                              productId: products.first.id,
                              productName: products.first.name,
                              quantity: 1,
                              unitPrice: products.first.price,
                            ),
                          );
                        });
                      }
                    },
                    icon: const Icon(Icons.add, size: 16),
                    label: const Text("Tambah Item Produk"),
                  ),
                  const Divider(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Total Faktur:",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        StokkuFormatters.formatRupiah(total),
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF2563EB),
                        ),
                      ),
                    ],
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
              ),
              onPressed: () {
                final cust = customerCtrl.text.trim();
                if (cust.isNotEmpty && lines.isNotEmpty) {
                  final now = DateTime.now();
                  final statusVal = paymentType == "cash"
                      ? "paid"
                      : paymentType == "credit"
                          ? "credit"
                          : "unpaid";
                  final invoice = Invoice(
                    id: now.millisecondsSinceEpoch,
                    number:
                        "INV-${now.year}-${(existingInvoiceCount + 1).toString().padLeft(3, '0')}",
                    customer: cust,
                    contact: contactCtrl.text.trim(),
                    paymentType: paymentType == "credit" ? "credit" : "cash",
                    status: statusVal,
                    dueDate: (paymentType == "credit" || paymentType == "unpaid")
                        ? "${dueDate.day}-${dueDate.month}-${dueDate.year}"
                        : null,
                    date:
                        "${now.day} ${StokkuFormatters.getShortMonthName(now.month)} ${now.year}",
                    lines: lines,
                    total: total,
                  );
                  onInvoiceCreated(invoice);
                  Navigator.pop(ctx);
                }
              },
              child: const Text("Simpan & Cetak Faktur"),
            ),
          ],
        );
      },
    ),
  );
}

/// Dialog Detail Faktur, Update Status (Admin), & Komentar Koreksi (Manager).
Future<void> showInvoiceDetailDialog({
  required BuildContext context,
  required AppRole role,
  required Invoice invoice,
  required void Function(int invoiceId, String comment) onAddComment,
  required void Function(Invoice invoice, String newStatus)?
      onUpdateInvoiceStatus,
}) {
  final commentCtrl = TextEditingController();

  return showDialog(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (context, setDialogState) {
        final style = StokkuFormatters.invoiceStatusStyle(invoice.status);

        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Row(
            children: [
              const Icon(Icons.receipt_long_rounded, color: Color(0xFF2563EB)),
              const SizedBox(width: 8),
              Expanded(child: Text("Detail ${invoice.number}")),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: style.color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: style.color),
                ),
                child: Text(
                  style.label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: style.color,
                  ),
                ),
              ),
            ],
          ),
          content: SizedBox(
            width: 500,
            height: 480,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Pelanggan: ${invoice.customer} (${invoice.contact})",
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    "Tanggal: ${invoice.date} · Pembayaran: ${invoice.paymentType.toUpperCase()}",
                  ),
                  if (invoice.dueDate != null)
                    Text(
                      "Jatuh tempo: ${invoice.dueDate}",
                      style: const TextStyle(color: Colors.red),
                    ),
                  const SizedBox(height: 12),
                  if (role.canManageInvoices) ...[
                    Row(
                      children: [
                        const Text(
                          "Status Faktur: ",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(width: 8),
                        DropdownButton<String>(
                          value: style.normalizedKey,
                          items: const [
                            DropdownMenuItem(
                              value: "paid",
                              child: Text("Lunas"),
                            ),
                            DropdownMenuItem(
                              value: "unpaid",
                              child: Text("Belum Lunas"),
                            ),
                            DropdownMenuItem(
                              value: "credit",
                              child: Text("Kredit"),
                            ),
                          ],
                          onChanged: (val) {
                            if (val != null) {
                              setDialogState(() {
                                invoice.status = val;
                              });
                              onUpdateInvoiceStatus?.call(invoice, val);
                            }
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                  ],
                  const Divider(),
                  const Text(
                    "Rincian Item:",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  ...invoice.lines.map(
                    (l) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text("${l.productName} × ${l.quantity}"),
                          Text(
                            StokkuFormatters.formatRupiah(l.subtotal),
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Divider(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Total:",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        StokkuFormatters.formatRupiah(invoice.total),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Color(0xFF2563EB),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    "Komentar Koreksi Manager:",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (invoice.comments.isEmpty)
                    const Text(
                      "Belum ada komentar koreksi dari Manager.",
                      style: TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
                    )
                  else
                    ...invoice.comments.map(
                      (c) => Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  c.actor,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                    color: Color(0xFF2563EB),
                                  ),
                                ),
                                Text(
                                  c.date,
                                  style: const TextStyle(
                                    fontSize: 10,
                                    color: Color(0xFF94A3B8),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(c.message, style: const TextStyle(fontSize: 13)),
                          ],
                        ),
                      ),
                    ),
                  if (role == AppRole.manager) ...[
                    const SizedBox(height: 12),
                    TextField(
                      controller: commentCtrl,
                      maxLength: 500,
                      decoration: InputDecoration(
                        hintText:
                            "Tulis catatan koreksi (maks 500 karakter)...",
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          final text = commentCtrl.text.trim();
                          if (text.isNotEmpty) {
                            onAddComment(invoice.id, text);
                            setDialogState(() {
                              invoice.comments.add(
                                InvoiceComment(
                                  id: DateTime.now().millisecondsSinceEpoch,
                                  actor: AppRole.manager.defaultUserName,
                                  message: text,
                                  date: "Baru saja",
                                ),
                              );
                              commentCtrl.clear();
                            });
                          }
                        },
                        icon: const Icon(Icons.send_rounded, size: 14),
                        label: const Text("Kirim Catatan Koreksi"),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          actions: [
            OutlinedButton.icon(
              icon: const Icon(Icons.print_outlined, size: 16),
              label: const Text("Cetak Nota"),
              onPressed: () {
                Navigator.pop(ctx);
                showPrintInvoiceDialog(context: context, invoice: invoice);
              },
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text("Tutup"),
            ),
          ],
        );
      },
    ),
  );
}

/// Dialog Pratinjau & Cetak Nota Faktur Pemesanan.
Future<void> showPrintInvoiceDialog({
  required BuildContext context,
  required Invoice invoice,
}) {
  final style = StokkuFormatters.invoiceStatusStyle(invoice.status);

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
            child: const Icon(Icons.print_rounded, color: Color(0xFF2563EB)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Cetak Nota Faktur Pemesanan",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                Text(
                  invoice.number,
                  style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                ),
              ],
            ),
          ),
        ],
      ),
      content: SizedBox(
        width: 500,
        child: SingleChildScrollView(
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: const Color(0xFFFAFAFA),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Center(
                  child: Column(
                    children: [
                      Text(
                        "TOKO KELONTONG BERKAH",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        "Pusat Grosir & Eceran Kebutuhan Usaha Retail",
                        style: TextStyle(
                          fontSize: 11,
                          color: Color(0xFF64748B),
                        ),
                      ),
                      Text(
                        "Jl. Raya Pasar No. 12 · WhatsApp: 0812-3456-7890",
                        style: TextStyle(
                          fontSize: 11,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                const Divider(thickness: 1.5),
                const SizedBox(height: 8),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "No. Faktur: ${invoice.number}",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                        Text(
                          "Tanggal: ${invoice.date}",
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF64748B),
                          ),
                        ),
                        const Text(
                          "Kasir / Admin: Rina Amelia",
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          "Pelanggan: ${invoice.customer}",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                        if (invoice.contact.isNotEmpty)
                          Text(
                            "Kontak: ${invoice.contact}",
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        Container(
                          margin: const EdgeInsets.only(top: 4),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: style.color.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: style.color),
                          ),
                          child: Text(
                            style.uppercaseLabel,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: style.color,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Divider(),

                const Row(
                  children: [
                    Expanded(
                      flex: 5,
                      child: Text(
                        "Item Produk",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        "Qty",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: Text(
                        "Harga Satuan",
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: Text(
                        "Subtotal",
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                ...invoice.lines.map(
                  (l) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 5,
                          child: Text(
                            l.productName,
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: Text(
                            "${l.quantity}",
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                        Expanded(
                          flex: 3,
                          child: Text(
                            StokkuFormatters.formatRupiah(l.unitPrice),
                            textAlign: TextAlign.right,
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                        Expanded(
                          flex: 3,
                          child: Text(
                            StokkuFormatters.formatRupiah(l.subtotal),
                            textAlign: TextAlign.right,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const Divider(thickness: 1.5),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "TOTAL AKHIR:",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    Text(
                      StokkuFormatters.formatRupiah(invoice.total),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2563EB),
                      ),
                    ),
                  ],
                ),
                if (invoice.dueDate != null && !style.isPaid) ...[
                  const SizedBox(height: 4),
                  Text(
                    "Jatuh Tempo Pembayaran: ${invoice.dueDate}",
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFFDC2626),
                    ),
                  ),
                ],
                const SizedBox(height: 24),

                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      children: [
                        Text(
                          "Penerima / Pelanggan,",
                          style: TextStyle(fontSize: 11),
                        ),
                        SizedBox(height: 45),
                        Text(
                          "( .............................. )",
                          style: TextStyle(fontSize: 11),
                        ),
                      ],
                    ),
                    Column(
                      children: [
                        Text(
                          "Hormat Kami / Kasir,",
                          style: TextStyle(fontSize: 11),
                        ),
                        SizedBox(height: 45),
                        Text(
                          "Rina Amelia (Admin)",
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Center(
                  child: Text(
                    "Terima kasih atas pesanan dan kerja sama Anda!",
                    style: TextStyle(
                      fontSize: 11,
                      fontStyle: FontStyle.italic,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text("Tutup"),
        ),
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF2563EB),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          icon: const Icon(Icons.print_rounded, size: 18),
          label: const Text("Cetak Nota Sekarang"),
          onPressed: () {
            Navigator.pop(ctx);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  "Nota ${invoice.number} berhasil dikirim ke antrian pencetakan!",
                ),
                behavior: SnackBarBehavior.floating,
              ),
            );
          },
        ),
      ],
    ),
  );
}

/// Dialog Konfirmasi Hapus Faktur (Khusus Role Admin).
Future<void> showConfirmDeleteInvoiceDialog({
  required BuildContext context,
  required AppRole role,
  required Invoice invoice,
  required VoidCallback? onConfirmDelete,
}) {
  if (!role.canManageInvoices) return Future.value();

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
              "Hapus Faktur",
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
              "Apakah Anda yakin ingin menghapus faktur \"${invoice.number}\" untuk pelanggan \"${invoice.customer}\"?",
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
                      "Total: ${StokkuFormatters.formatRupiah(invoice.total)} · Tanggal: ${invoice.date}",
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
            onConfirmDelete?.call();
          },
          child: const Text("Hapus Faktur"),
        ),
      ],
    ),
  );
}
