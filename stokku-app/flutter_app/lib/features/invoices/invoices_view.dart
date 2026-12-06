import "package:flutter/material.dart";
import "../../core/roles/app_role.dart";
import "../../core/utils/stokku_formatters.dart";
import "../../models.dart";
import "invoice_dialogs.dart";

/// Halaman Daftar Faktur & Pemesanan (Admin untuk kelola, Manager untuk pantau & koreksi).
class InvoicesView extends StatelessWidget {
  const InvoicesView({
    super.key,
    required this.role,
    required this.invoices,
    required this.products,
    required this.onInvoiceCreated,
    required this.onAddComment,
    this.onUpdateInvoiceStatus,
    this.onDeleteInvoice,
  });

  final AppRole role;
  final List<Invoice> invoices;
  final List<Product> products;
  final ValueChanged<Invoice> onInvoiceCreated;
  final void Function(int invoiceId, String comment) onAddComment;
  final void Function(Invoice invoice, String newStatus)? onUpdateInvoiceStatus;
  final ValueChanged<Invoice>? onDeleteInvoice;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Daftar Faktur Penjualan",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Text(
                  "Kelola transaksi, status pembayaran, dan komentar koreksi",
                  style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
                ),
              ],
            ),
            if (role.canManageInvoices)
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2563EB),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 14,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () => showCreateInvoiceDialog(
                  context: context,
                  role: role,
                  products: products,
                  existingInvoiceCount: invoices.length,
                  onInvoiceCreated: onInvoiceCreated,
                ),
                icon: const Icon(Icons.add_rounded),
                label: const Text(
                  "Buat Faktur Baru",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
          ],
        ),
        const SizedBox(height: 20),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: invoices.isEmpty
              ? const Padding(
                  padding: EdgeInsets.all(48),
                  child: Center(child: Text("Belum ada faktur yang tercatat.")),
                )
              : ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: invoices.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) => _InvoiceRow(
                    invoice: invoices[index],
                    role: role,
                    onUpdateStatus: (newStatus) =>
                        onUpdateInvoiceStatus?.call(invoices[index], newStatus),
                    onPrint: () => showPrintInvoiceDialog(
                      context: context,
                      invoice: invoices[index],
                    ),
                    onOpenDetail: () => showInvoiceDetailDialog(
                      context: context,
                      role: role,
                      invoice: invoices[index],
                      onAddComment: onAddComment,
                      onUpdateInvoiceStatus: onUpdateInvoiceStatus,
                    ),
                    onDelete: () => showConfirmDeleteInvoiceDialog(
                      context: context,
                      role: role,
                      invoice: invoices[index],
                      onConfirmDelete: () =>
                          onDeleteInvoice?.call(invoices[index]),
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}

class _InvoiceRow extends StatelessWidget {
  const _InvoiceRow({
    required this.invoice,
    required this.role,
    required this.onUpdateStatus,
    required this.onPrint,
    required this.onOpenDetail,
    required this.onDelete,
  });

  final Invoice invoice;
  final AppRole role;
  final ValueChanged<String> onUpdateStatus;
  final VoidCallback onPrint;
  final VoidCallback onOpenDetail;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final style = StokkuFormatters.invoiceStatusStyle(invoice.status);

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      leading: const CircleAvatar(
        backgroundColor: Color(0xFFEFF6FF),
        child: Icon(Icons.receipt_outlined, color: Color(0xFF2563EB)),
      ),
      title: Row(
        children: [
          Text(
            invoice.number,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          ),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: style.bgColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: style.color.withValues(alpha: 0.3)),
            ),
            child: Text(
              style.label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: style.color,
              ),
            ),
          ),
        ],
      ),
      subtitle: Text("Pelanggan: ${invoice.customer} · ${invoice.date}"),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            StokkuFormatters.formatRupiah(invoice.total),
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(width: 8),
          if (role.canManageInvoices) ...[
            PopupMenuButton<String>(
              tooltip: "Update Status (Lunas, Belum Lunas, Kredit)",
              icon: const Icon(
                Icons.published_with_changes_rounded,
                color: Color(0xFF2563EB),
                size: 20,
              ),
              onSelected: onUpdateStatus,
              itemBuilder: (context) => const [
                PopupMenuItem(
                  value: "paid",
                  child: Row(
                    children: [
                      Icon(
                        Icons.check_circle_outline_rounded,
                        color: Color(0xFF16A34A),
                        size: 18,
                      ),
                      SizedBox(width: 8),
                      Text("Tandai Lunas"),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: "unpaid",
                  child: Row(
                    children: [
                      Icon(
                        Icons.pending_actions_outlined,
                        color: Color(0xFFD97706),
                        size: 18,
                      ),
                      SizedBox(width: 8),
                      Text("Tandai Belum Lunas"),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: "credit",
                  child: Row(
                    children: [
                      Icon(
                        Icons.credit_score_outlined,
                        color: Color(0xFF2563EB),
                        size: 18,
                      ),
                      SizedBox(width: 8),
                      Text("Tandai Kredit"),
                    ],
                  ),
                ),
              ],
            ),
            IconButton(
              icon: const Icon(
                Icons.print_outlined,
                color: Color(0xFF2563EB),
                size: 20,
              ),
              tooltip: "Cetak Nota / Faktur",
              onPressed: onPrint,
            ),
          ],
          IconButton(
            icon: const Icon(
              Icons.visibility_outlined,
              color: Color(0xFF64748B),
              size: 20,
            ),
            tooltip: "Detail & Koreksi",
            onPressed: onOpenDetail,
          ),
          if (role == AppRole.manager)
            IconButton(
              icon: const Icon(
                Icons.print_outlined,
                color: Color(0xFF64748B),
                size: 20,
              ),
              tooltip: "Cetak Nota",
              onPressed: onPrint,
            ),
          if (role.canManageInvoices)
            IconButton(
              icon: const Icon(
                Icons.delete_outline_rounded,
                color: Color(0xFFDC2626),
                size: 20,
              ),
              tooltip: "Hapus Faktur",
              onPressed: onDelete,
            ),
        ],
      ),
    );
  }
}
