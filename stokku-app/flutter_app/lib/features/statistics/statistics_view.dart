import "package:flutter/material.dart";
import "../../core/utils/stokku_formatters.dart";
import "../../models.dart";
import "statistics_charts.dart";

/// Halaman Statistik Bisnis (Khusus Role Manager):
/// 1. Ringkasan KPI Modal, Omzet, Laba, Margin, & Kerugian Reject
/// 2. Line Chart Total Penjualan Bulanan (Januari s.d. November)
/// 3. Diagram Batang Kategori Produk
/// 4. Donut Chart Status Pembayaran Faktur
class StatisticsView extends StatefulWidget {
  const StatisticsView({
    super.key,
    required this.profitRecords,
    required this.products,
    required this.invoices,
  });

  final List<ProfitRecord> profitRecords;
  final List<Product> products;
  final List<Invoice> invoices;

  @override
  State<StatisticsView> createState() => _StatisticsViewState();
}

class _StatisticsViewState extends State<StatisticsView> {
  int? _selectedMonthIndex;

  static const List<MonthlySalesData> _salesSeries = [
    MonthlySalesData(
      monthIndex: 1,
      shortMonth: "Jan",
      monthName: "Januari",
      totalSales: 8450000,
      totalInvoices: 42,
    ),
    MonthlySalesData(
      monthIndex: 2,
      shortMonth: "Feb",
      monthName: "Februari",
      totalSales: 9800000,
      totalInvoices: 48,
    ),
    MonthlySalesData(
      monthIndex: 3,
      shortMonth: "Mar",
      monthName: "Maret",
      totalSales: 11250000,
      totalInvoices: 56,
    ),
    MonthlySalesData(
      monthIndex: 4,
      shortMonth: "Apr",
      monthName: "April",
      totalSales: 10600000,
      totalInvoices: 52,
    ),
    MonthlySalesData(
      monthIndex: 5,
      shortMonth: "Mei",
      monthName: "Mei",
      totalSales: 13400000,
      totalInvoices: 65,
    ),
    MonthlySalesData(
      monthIndex: 6,
      shortMonth: "Jun",
      monthName: "Juni",
      totalSales: 12850000,
      totalInvoices: 63,
    ),
    MonthlySalesData(
      monthIndex: 7,
      shortMonth: "Jul",
      monthName: "Juli",
      totalSales: 14700000,
      totalInvoices: 71,
    ),
    MonthlySalesData(
      monthIndex: 8,
      shortMonth: "Agu",
      monthName: "Agustus",
      totalSales: 16350000,
      totalInvoices: 78,
    ),
    MonthlySalesData(
      monthIndex: 9,
      shortMonth: "Sep",
      monthName: "September",
      totalSales: 18200000,
      totalInvoices: 88,
    ),
    MonthlySalesData(
      monthIndex: 10,
      shortMonth: "Okt",
      monthName: "Oktober",
      totalSales: 19850000,
      totalInvoices: 94,
    ),
    MonthlySalesData(
      monthIndex: 11,
      shortMonth: "Nov",
      monthName: "November",
      totalSales: 21500000,
      totalInvoices: 102,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final totalModal =
        widget.products.fold<int>(0, (sum, p) => sum + (p.cost * p.stock));
    final potentialRevenue =
        widget.products.fold<int>(0, (sum, p) => sum + (p.price * p.stock));
    final estimatedProfit = potentialRevenue - totalModal;
    final potentialMargin = potentialRevenue > 0
        ? ((estimatedProfit / potentialRevenue) * 100).toStringAsFixed(1)
        : "0";
    final rejectLoss = widget.products
        .fold<int>(0, (sum, p) => sum + (p.cost * p.rejectStock));

    // Grouping by Category for Bar Chart
    final categoryMap = <String, _CategoryStat>{};
    for (final p in widget.products) {
      final cat = p.category.isEmpty ? "Lainnya" : p.category;
      final stat = categoryMap.putIfAbsent(cat, () => _CategoryStat(name: cat));
      stat.skuCount += 1;
      stat.totalStock += p.stock;
      stat.totalCost += p.cost * p.stock;
    }
    final categoryList = categoryMap.values.toList()
      ..sort((a, b) => b.totalStock.compareTo(a.totalStock));
    final maxCategoryStock = categoryList.fold<int>(
      0,
      (maxVal, c) => c.totalStock > maxVal ? c.totalStock : maxVal,
    );

    // Invoices statistics for Donut Chart
    final paidInvoices =
        widget.invoices.where((i) => i.status == "paid").toList();
    final unpaidInvoices =
        widget.invoices.where((i) => i.status == "unpaid").toList();
    final creditInvoices =
        widget.invoices.where((i) => i.status == "credit").toList();

    final paidTotalNominal =
        paidInvoices.fold<int>(0, (sum, i) => sum + i.total);
    final unpaidTotalNominal =
        unpaidInvoices.fold<int>(0, (sum, i) => sum + i.total);
    final creditTotalNominal =
        creditInvoices.fold<int>(0, (sum, i) => sum + i.total);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Summary KPIs
        LayoutBuilder(
          builder: (context, constraints) {
            final cardWidth = (constraints.maxWidth - 48) / 4;
            return Wrap(
              spacing: 16,
              runSpacing: 16,
              children: [
                _StatBox(
                  width: cardWidth.clamp(220, 300),
                  title: "Total Modal Stok",
                  value: StokkuFormatters.formatCompactRupiah(totalModal),
                  color: const Color(0xFF2563EB),
                ),
                _StatBox(
                  width: cardWidth.clamp(220, 300),
                  title: "Potensi Omzet",
                  value: StokkuFormatters.formatCompactRupiah(potentialRevenue),
                  color: const Color(0xFF0284C7),
                ),
                _StatBox(
                  width: cardWidth.clamp(220, 300),
                  title: "Perkiraan Keuntungan",
                  value: StokkuFormatters.formatCompactRupiah(estimatedProfit),
                  color: const Color(0xFF16A34A),
                ),
                _StatBox(
                  width: cardWidth.clamp(220, 300),
                  title: "Margin Potensi",
                  value: "$potentialMargin %",
                  color: const Color(0xFF7C3AED),
                ),
              ],
            );
          },
        ),

        const SizedBox(height: 16),

        if (rejectLoss > 0)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFFEF2F2),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFFCA5A5)),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.warning_amber_rounded,
                  color: Color(0xFFDC2626),
                ),
                const SizedBox(width: 12),
                Text(
                  "Kerugian Barang Reject: ${StokkuFormatters.formatRupiah(rejectLoss)}",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFDC2626),
                  ),
                ),
              ],
            ),
          ),

        const SizedBox(height: 28),

        // SECTION 1: LINE CHART PENJUALAN BULANAN
        _buildMonthlySalesLineChartCard(),

        const SizedBox(height: 28),

        // SECTION 2 & 3: DIAGRAM BATANG KATEGORI & DONUT STATUS FAKTUR
        LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth > 900;
            final categoryCard =
                _buildCategoryBarChart(categoryList, maxCategoryStock);
            final donutCard = _buildInvoiceDonutCard(
              paidCount: paidInvoices.length,
              unpaidCount: unpaidInvoices.length,
              creditCount: creditInvoices.length,
              totalCount: widget.invoices.length,
              paidNominal: paidTotalNominal,
              unpaidNominal: unpaidTotalNominal,
              creditNominal: creditTotalNominal,
            );

            return isWide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: categoryCard),
                      const SizedBox(width: 24),
                      Expanded(child: donutCard),
                    ],
                  )
                : Column(
                    children: [
                      categoryCard,
                      const SizedBox(height: 24),
                      donutCard,
                    ],
                  );
          },
        ),
      ],
    );
  }

  Widget _buildMonthlySalesLineChartCard() {
    final totalSalesSum =
        _salesSeries.fold<int>(0, (sum, item) => sum + item.totalSales);
    final highestSalesMonth =
        _salesSeries.reduce((a, b) => a.totalSales > b.totalSales ? a : b);
    final avgMonthlySales = (totalSalesSum / _salesSeries.length).round();

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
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
                    "Diagram Total Penjualan Bulanan (Line Chart)",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 4),
                  Text(
                    "Grafik garis penjualan dari Januari hingga bulan terakhir dengan nilai sumbu Y dalam Rupiah",
                    style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.show_chart_rounded,
                      size: 16,
                      color: Color(0xFF2563EB),
                    ),
                    SizedBox(width: 6),
                    Text(
                      "Januari — November 2026",
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2563EB),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          LayoutBuilder(
            builder: (context, constraints) => Column(
              children: [
                SizedBox(
                  height: 270,
                  width: constraints.maxWidth,
                  child: CustomPaint(
                    size: Size(constraints.maxWidth, 270),
                    painter: MonthlySalesLineChartPainter(
                      salesData: _salesSeries,
                      selectedIndex: _selectedMonthIndex,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Divider(),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _SummaryMetric(
                      label: "Total Penjualan",
                      value: StokkuFormatters.formatRupiah(totalSalesSum),
                    ),
                    _SummaryMetric(
                      label: "Rata-rata / Bulan",
                      value: StokkuFormatters.formatRupiah(avgMonthlySales),
                    ),
                    _SummaryMetric(
                      label: "Penjualan Tertinggi",
                      value:
                          "${highestSalesMonth.monthName} (${StokkuFormatters.formatCompactRupiah(highestSalesMonth.totalSales)})",
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryBarChart(List<_CategoryStat> categories, int maxStock) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Diagram Batang Kategori Produk",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 4),
                  Text(
                    "Jumlah SKU & total stok fisik per kategori produk",
                    style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                  ),
                ],
              ),
              Icon(
                Icons.bar_chart_rounded,
                color: Color(0xFF2563EB),
                size: 28,
              ),
            ],
          ),
          const SizedBox(height: 24),
          if (categories.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Text("Belum ada data produk"),
              ),
            )
          else
            ...categories.map((cat) {
              final percent = maxStock > 0
                  ? (cat.totalStock / maxStock).clamp(0.0, 1.0)
                  : 0.0;
              return Padding(
                padding: const EdgeInsets.only(bottom: 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          cat.name,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1E293B),
                          ),
                        ),
                        Text(
                          "${cat.skuCount} SKU · ${cat.totalStock} Unit",
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF475569),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Stack(
                      children: [
                        Container(
                          height: 14,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(7),
                          ),
                        ),
                        FractionallySizedBox(
                          widthFactor: percent > 0.02 ? percent : 0.02,
                          child: Container(
                            height: 14,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF38BDF8), Color(0xFF0284C7)],
                              ),
                              borderRadius: BorderRadius.circular(7),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "Nilai Stok: ${StokkuFormatters.formatRupiah(cat.totalCost)}",
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF94A3B8),
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _buildInvoiceDonutCard({
    required int paidCount,
    required int unpaidCount,
    required int creditCount,
    required int totalCount,
    required int paidNominal,
    required int unpaidNominal,
    required int creditNominal,
  }) {
    int percentOf(int count) =>
        totalCount > 0 ? ((count / totalCount) * 100).round() : 0;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Status Pembayaran Faktur",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 4),
                  Text(
                    "Distribusi faktur Lunas, Belum Lunas, & Kredit",
                    style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                  ),
                ],
              ),
              Icon(
                Icons.pie_chart_rounded,
                color: Color(0xFF16A34A),
                size: 28,
              ),
            ],
          ),
          const SizedBox(height: 24),
          Center(
            child: SizedBox(
              width: 170,
              height: 170,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CustomPaint(
                    size: const Size(170, 170),
                    painter: InvoiceDonutPainter(
                      paidCount: paidCount,
                      unpaidCount: unpaidCount,
                      creditCount: creditCount,
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        "$totalCount",
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                      const Text(
                        "Total Faktur",
                        style: TextStyle(
                          fontSize: 11,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Divider(),
          const SizedBox(height: 12),
          _DonutLegendRow(
            color: const Color(0xFF16A34A),
            label: "Lunas",
            count: paidCount,
            percent: percentOf(paidCount),
            nominal: StokkuFormatters.formatRupiah(paidNominal),
          ),
          const SizedBox(height: 8),
          _DonutLegendRow(
            color: const Color(0xFFD97706),
            label: "Belum Lunas",
            count: unpaidCount,
            percent: percentOf(unpaidCount),
            nominal: StokkuFormatters.formatRupiah(unpaidNominal),
          ),
          const SizedBox(height: 8),
          _DonutLegendRow(
            color: const Color(0xFF2563EB),
            label: "Kredit",
            count: creditCount,
            percent: percentOf(creditCount),
            nominal: StokkuFormatters.formatRupiah(creditNominal),
          ),
        ],
      ),
    );
  }
}

class _CategoryStat {
  _CategoryStat({required this.name});

  final String name;
  int skuCount = 0;
  int totalStock = 0;
  int totalCost = 0;
}

class _StatBox extends StatelessWidget {
  const _StatBox({
    required this.width,
    required this.title,
    required this.value,
    required this.color,
  });

  final double width;
  final String title;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF64748B),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _DonutLegendRow extends StatelessWidget {
  const _DonutLegendRow({
    required this.color,
    required this.label,
    required this.count,
    required this.percent,
    required this.nominal,
  });

  final Color color;
  final String label;
  final int count;
  final int percent;
  final String nominal;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            "$label ($count faktur · $percent%)",
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1E293B),
            ),
          ),
        ),
        Text(
          nominal,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }
}

class _SummaryMetric extends StatelessWidget {
  const _SummaryMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Color(0xFF0F172A),
          ),
        ),
      ],
    );
  }
}
