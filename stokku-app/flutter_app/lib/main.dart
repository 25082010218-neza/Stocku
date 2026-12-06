import "package:flutter/material.dart";

import "api_service.dart";
import "core/roles/app_role.dart";
import "core/utils/stokku_formatters.dart";
import "data/initial_data.dart";
import "features/auth/login_screen.dart";
import "features/dashboard/dashboard_view.dart";
import "features/invoices/invoices_view.dart";
import "features/notifications/notifications_dialog.dart";
import "features/products/add_product_form.dart";
import "features/products/product_dialogs.dart";
import "features/products/products_view.dart";
import "features/profile/profile_view.dart";
import "features/statistics/statistics_view.dart";
import "models.dart";
import "widgets/account_switch_dialog.dart";
import "widgets/app_header.dart";
import "widgets/app_sidebar.dart";

void main() {
  runApp(const StokkuApp());
}

class StokkuApp extends StatelessWidget {
  const StokkuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "Stokku Desktop Suite",
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2563EB),
          primary: const Color(0xFF2563EB),
          surface: Colors.white,
        ),
        scaffoldBackgroundColor: const Color(0xFFF8FAFC),
        useMaterial3: true,
        fontFamily: "Segoe UI",
      ),
      home: const MainScreen(),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  final StokkuApi _api = StokkuApi();
  final String _storeName = "Toko Kelontong Berkah";

  AppRole _role = AppRole.admin;
  bool _isLoggedIn = false;
  String _userName = "Rina Amelia";
  String _currentView = "dashboard";

  String _searchQuery = "";
  String _selectedCategory = "Semua";

  late List<Product> _products;
  late List<Invoice> _invoices;
  late List<ProfitRecord> _profitRecords;
  late List<NotificationItem> _notifications;

  @override
  void initState() {
    super.initState();
    _products = InitialData.products();
    _invoices = InitialData.invoices();
    _profitRecords = InitialData.profitRecords();
    _notifications = InitialData.notifications();
    _fetchApiProducts();
  }

  @override
  void dispose() {
    _api.close();
    super.dispose();
  }

  Future<void> _fetchApiProducts() async {
    final list = await _api.getProducts();
    if (list.isNotEmpty && mounted) {
      setState(() => _products = list);
    }
  }

  void _showToast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        backgroundColor: const Color(0xFF1E293B),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _handleLoginSuccess(String user, AppRole selectedRole) {
    setState(() {
      _userName = user;
      _role = selectedRole;
      _isLoggedIn = true;
      _currentView = selectedRole.defaultView;
    });
    _showToast("Selamat datang, $_userName (${selectedRole.displayName})!");
  }

  void _switchRole(AppRole nextRole) {
    setState(() {
      _role = nextRole;
      _userName = nextRole.defaultUserName;
      _currentView = nextRole.resolveAllowedView(_currentView);
    });
    _showToast("Masuk sebagai ${nextRole.displayName}");
  }

  void _navigateTo(String viewKey) {
    setState(() {
      _currentView = viewKey;
      if (viewKey != "products") _searchQuery = "";
    });
  }

  void _handleEditProduct(Product product) {
    showEditProductDialog(
      context: context,
      role: _role,
      product: product,
      onSaved: () {
        setState(() {});
        _showToast("Data produk \"${product.name}\" berhasil diperbarui");
      },
    );
  }

  void _handleRecordReject(Product product) {
    showRecordRejectDialog(
      context: context,
      role: _role,
      product: product,
      onError: _showToast,
      onRecorded: (qty) {
        setState(() {});
        _showToast(
          "Berhasil menambahkan $qty pcs barang reject untuk ${product.name}",
        );
      },
    );
  }

  void _handleEditPrice(Product product) {
    showEditPriceDialog(
      context: context,
      role: _role,
      product: product,
      onPriceUpdated: (oldCost, newCost, oldPrice, newPrice) {
        setState(() {
          _notifications.insert(
            0,
            NotificationItem(
              id: DateTime.now().millisecondsSinceEpoch,
              product: product.name,
              actor: AppRole.manager.defaultUserName,
              oldCost: oldCost,
              newCost: newCost,
              oldPrice: oldPrice,
              newPrice: newPrice,
              date: "Baru saja",
            ),
          );
        });
        _showToast("Harga ${product.name} berhasil diperbarui");
      },
    );
  }

  void _handleDeleteProduct(Product product) {
    showConfirmDeleteProductDialog(
      context: context,
      role: _role,
      product: product,
      onConfirmDelete: () {
        setState(() => _products.removeWhere((p) => p.id == product.id));
        _api.deleteProduct(product.id);
        _showToast("Produk \"${product.name}\" berhasil dihapus");
      },
    );
  }

  void _handleProductAdded(Product newProduct) {
    setState(() {
      _products.insert(0, newProduct);
      _currentView = "products";
    });
    _showToast(
      "Produk \"${newProduct.name}\" berhasil ditambahkan oleh Staf Gudang!",
    );
  }

  void _handleInvoiceCreated(Invoice newInv) {
    setState(() {
      _invoices.insert(0, newInv);
      int profit = 0;
      for (final line in newInv.lines) {
        final p = _products.firstWhere(
          (item) => item.id == line.productId,
          orElse: () => _products.first,
        );
        profit += (line.unitPrice - p.cost) * line.quantity;
        p.stock -= line.quantity;
      }
      _profitRecords.add(
        ProfitRecord(
          date: DateTime.now().toIso8601String().substring(0, 10),
          profit: profit,
        ),
      );
    });
    _showToast("${newInv.number} berhasil dibuat!");
  }

  void _handleUpdateInvoiceStatus(Invoice inv, String newStatus) {
    setState(() => inv.status = newStatus);
    final label = StokkuFormatters.invoiceStatusStyle(newStatus).label;
    _showToast("Status ${inv.number} berhasil diperbarui: $label");
  }

  void _handleAddComment(int invId, String commentText) {
    setState(() {
      final inv = _invoices.firstWhere((i) => i.id == invId);
      inv.comments.add(
        InvoiceComment(
          id: DateTime.now().millisecondsSinceEpoch,
          actor: _userName,
          message: commentText,
          date: "Baru saja",
        ),
      );
    });
    _showToast("Komentar koreksi berhasil dikirim!");
  }

  void _handleDeleteInvoice(Invoice inv) {
    setState(() => _invoices.removeWhere((i) => i.id == inv.id));
    _api.deleteInvoice(inv.id);
    _showToast("Faktur ${inv.number} berhasil dihapus");
  }

  Widget _buildCurrentView() {
    switch (_currentView) {
      case "products":
        return ProductsView(
          role: _role,
          products: _products,
          searchQuery: _searchQuery,
          selectedCategory: _selectedCategory,
          onSearchChanged: (val) => setState(() => _searchQuery = val),
          onCategoryChanged: (cat) => setState(() => _selectedCategory = cat),
          onNavigateAddProduct: () => _navigateTo("add"),
          onRecordReject: _handleRecordReject,
          onEditProduct: _handleEditProduct,
          onDeleteProduct: _handleDeleteProduct,
          onEditPrice: _handleEditPrice,
        );
      case "add":
        return AddProductForm(onProductAdded: _handleProductAdded);
      case "invoices":
        return InvoicesView(
          role: _role,
          invoices: _invoices,
          products: _products,
          onInvoiceCreated: _handleInvoiceCreated,
          onUpdateInvoiceStatus: _handleUpdateInvoiceStatus,
          onAddComment: _handleAddComment,
          onDeleteInvoice: _handleDeleteInvoice,
        );
      case "statistics":
        return StatisticsView(
          profitRecords: _profitRecords,
          products: _products,
          invoices: _invoices,
        );
      case "profile":
        return ProfileView(
          role: _role,
          userName: _userName,
          storeName: _storeName,
          onSwitchAccount: () => showAccountSwitchDialog(
            context: context,
            currentRole: _role,
            onSwitchRole: _switchRole,
          ),
          onLogout: () => setState(() => _isLoggedIn = false),
        );
      case "dashboard":
      default:
        return DashboardView(
          role: _role,
          products: _products,
          onViewAllProducts: () => _navigateTo("products"),
          onEditPrice: _handleEditPrice,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isLoggedIn) {
      return LoginScreen(
        initialUsername: "Rina Amelia",
        initialPassword: "admin123",
        initialRole: AppRole.admin,
        onLoginSuccess: _handleLoginSuccess,
        onValidationError: _showToast,
      );
    }

    return Scaffold(
      body: Row(
        children: [
          AppSidebar(
            role: _role,
            userName: _userName,
            currentView: _currentView,
            onSelectView: _navigateTo,
            onOpenAccountSwitcher: () => showAccountSwitchDialog(
              context: context,
              currentRole: _role,
              onSwitchRole: _switchRole,
            ),
          ),
          Expanded(
            child: Column(
              children: [
                AppHeader(
                  role: _role,
                  currentView: _currentView,
                  storeName: _storeName,
                  hasNotifications: _notifications.isNotEmpty,
                  onOpenNotifications: () => showNotificationsDialog(
                    context: context,
                    notifications: _notifications,
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(28.0),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1200),
                        child: _buildCurrentView(),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
