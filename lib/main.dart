import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:intl/intl.dart';
import 'splash_screen.dart';
import 'ad_helper.dart';
import 'premium_service.dart';
import 'premium_page.dart';
import 'models/ingredient.dart';
import 'services/ingredient_service.dart';
import 'services/activity_service.dart';
import 'models/activity_log.dart';
import 'pages/activity_report_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Google Mobile Ads
  await MobileAds.instance.initialize();
  
  // Initialize In-App Purchase
  await PremiumService.initialize();
  
  // Load interstitial ad
  AdHelper.loadInterstitialAd();
  
  // Run app immediately to show splash screen
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Stock Bahan',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        cardTheme: CardThemeData(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      home: const SplashScreen(child: StockBahanPage()),
      debugShowCheckedModeBanner: false,
    );
  }
}


class StockBahanPage extends StatefulWidget {
  const StockBahanPage({super.key});

  @override
  State<StockBahanPage> createState() => _StockBahanPageState();
}

class _StockBahanPageState extends State<StockBahanPage> {
  List<Ingredient> _ingredients = [];
  List<Ingredient> _filteredIngredients = [];
  
  bool _isPremium = false;
  String _searchQuery = '';
  String? _selectedCategory;
  String? _selectedUnit;
  String _sortBy = 'name'; // 'name', 'quantity_asc', 'quantity_desc'
  bool _showLowStockOnly = false;

  @override
  void initState() {
    super.initState();
    _checkPremiumStatus();
    _loadIngredients();
    _filteredIngredients = _ingredients;
  }

  Future<void> _loadIngredients() async {
    final ingredients = await IngredientService.loadIngredients();
    setState(() {
      _ingredients = ingredients;
      _applyFilters();
    });
  }

  Future<void> _saveIngredients() async {
    await IngredientService.saveIngredients(_ingredients);
  }

  void _applyFilters() {
    setState(() {
      _filteredIngredients = _ingredients.where((ingredient) {
        // Search filter
        if (_searchQuery.isNotEmpty) {
          if (!ingredient.name.toLowerCase().contains(_searchQuery.toLowerCase())) {
            return false;
          }
        }
        
        // Category filter
        if (_selectedCategory != null && ingredient.category != _selectedCategory) {
          return false;
        }
        
        // Unit filter
        if (_selectedUnit != null && ingredient.unit != _selectedUnit) {
          return false;
        }
        
        // Low stock filter
        if (_showLowStockOnly && !ingredient.isLowStock) {
          return false;
        }
        
        return true;
      }).toList();
      
      // Sort
      _filteredIngredients.sort((a, b) {
        switch (_sortBy) {
          case 'quantity_asc':
            return a.quantity.compareTo(b.quantity);
          case 'quantity_desc':
            return b.quantity.compareTo(a.quantity);
          case 'name':
          default:
            return a.name.compareTo(b.name);
        }
      });
    });
  }

  List<String> get _categories {
    final cats = _ingredients.map((e) => e.category).toSet().toList();
    (cats as List<String>).sort();
    if (!cats.contains('Lainnya')) {
      cats.add('Lainnya');
      (cats as List<String>).sort();
    }
    return cats as List<String>;
  }
  
  List<String> get _units {
    final units = _ingredients.map((e) => e.unit).toSet().toList();
    (units as List<String>).sort();
    return units as List<String>;
  }
  
  Map<String, dynamic> get _statistics {
    final totalBahan = _ingredients.length;
    final totalStock = _ingredients.fold<int>(0, (sum, item) => sum + item.quantity);
    final lowStockCount = _ingredients.where((e) => e.isLowStock).length;
    final lowStockItems = _ingredients.where((e) => e.isLowStock).toList()
      ..sort((a, b) => a.quantity.compareTo(b.quantity));
    
    return {
      'totalBahan': totalBahan,
      'totalStock': totalStock,
      'lowStockCount': lowStockCount,
      'lowStockItems': lowStockItems.take(5).toList(),
    };
  }

  Future<void> _checkPremiumStatus() async {
    final isPremium = await PremiumService.isPremium();
    setState(() {
      _isPremium = isPremium;
    });
  }

  void _addIngredient() {
    showDialog(
      context: context,
      builder: (context) => _AddEditIngredientDialog(
        categories: _categories,
        onSave: (name, quantity, unit, category, minimumStock) async {
          setState(() {
            _ingredients.add(Ingredient(
              name: name,
              quantity: quantity,
              unit: unit,
              category: category,
              minimumStock: minimumStock,
            ));
            _applyFilters();
          });
          await _saveIngredients();
          
          // Record activity log
          await ActivityService.saveLog(ActivityLog(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            ingredientName: name,
            action: 'added',
            timestamp: DateTime.now(),
            details: {
              'quantity': quantity,
              'unit': unit,
              'category': category,
            },
          ));
          
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('$name berhasil ditambahkan'),
                backgroundColor: Colors.green,
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
          // Tampilkan iklan interstitial setelah menambah bahan (jika bukan premium)
          // Pastikan iklan selalu muncul setelah menambah bahan
          Future.delayed(const Duration(milliseconds: 800), () async {
            final isPremium = await PremiumService.isPremium();
            if (!isPremium && mounted) {
              // Pastikan iklan muncul
              await AdHelper.showInterstitialAd();
              // Load iklan berikutnya untuk siap digunakan lagi
              AdHelper.loadInterstitialAd();
            }
          });
        },
      ),
    );
  }

  void _editIngredient(int index) {
    final ingredient = _ingredients[index];
    showDialog(
      context: context,
      builder: (context) => _AddEditIngredientDialog(
        initialName: ingredient.name,
        initialQuantity: ingredient.quantity,
        initialUnit: ingredient.unit,
        initialCategory: ingredient.category,
        initialMinimumStock: ingredient.minimumStock,
        categories: _categories,
        onSave: (name, quantity, unit, category, minimumStock) async {
          final oldIngredient = _ingredients[index];
          setState(() {
            _ingredients[index] = Ingredient(
              name: name,
              quantity: quantity,
              unit: unit,
              category: category,
              minimumStock: minimumStock,
              lastUpdated: DateTime.now(),
            );
            _applyFilters();
          });
          await _saveIngredients();
          
          // Record activity log
          await ActivityService.saveLog(ActivityLog(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            ingredientName: name,
            action: 'updated',
            timestamp: DateTime.now(),
            details: {
              'oldQuantity': oldIngredient.quantity,
              'newQuantity': quantity,
              'oldUnit': oldIngredient.unit,
              'newUnit': unit,
              'oldCategory': oldIngredient.category,
              'newCategory': category,
            },
          ));
          
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('$name berhasil diupdate'),
                backgroundColor: Colors.blue,
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
        },
      ),
    );
  }

  void _deleteIngredient(int index) {
    final name = _ingredients[index].name;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.red),
            SizedBox(width: 8),
            Text('Hapus Bahan'),
          ],
        ),
        content: Text('Yakin ingin menghapus "$name"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              setState(() {
                _ingredients.removeAt(index);
                _applyFilters();
              });
              await _saveIngredients();
              if (mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('$name berhasil dihapus'),
                    backgroundColor: Colors.orange,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Theme.of(context).colorScheme.primaryContainer.withOpacity(0.3),
              Theme.of(context).colorScheme.surface,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header dengan gradient
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Theme.of(context).colorScheme.primary,
                      Theme.of(context).colorScheme.primaryContainer,
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.inventory_2,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 16),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Stock Bahan',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            'Kelola stok bahan Anda',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${_ingredients.length}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Laporan Button
                    IconButton(
                      icon: const Icon(Icons.assessment_outlined),
                      color: Colors.white,
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const ActivityReportPage(),
                          ),
                        );
                      },
                      tooltip: 'Laporan Aktivitas',
                    ),
                    const SizedBox(width: 8),
                    // Premium Button
                    IconButton(
                      icon: Icon(
                        _isPremium ? Icons.verified : Icons.star,
                        color: _isPremium ? Colors.amber : Colors.white,
                      ),
                      onPressed: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const PremiumPage(),
                          ),
                        );
                        _checkPremiumStatus();
                      },
                      tooltip: _isPremium ? 'Premium' : 'Upgrade Premium',
                    ),
                  ],
                ),
              ),
              // Dashboard Statistik
              if (_ingredients.isNotEmpty) _StatisticsDashboard(statistics: _statistics),
              // Search Bar
              Padding(
                padding: const EdgeInsets.all(16),
                child: TextField(
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                      _applyFilters();
                    });
                  },
                  decoration: InputDecoration(
                    hintText: 'Cari bahan...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              setState(() {
                                _searchQuery = '';
                                _applyFilters();
                              });
                            },
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                ),
              ),
              // Filter & Sort
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: FilterChip(
                        label: Text(_selectedCategory ?? 'Semua Kategori'),
                        selected: _selectedCategory != null,
                        onSelected: (selected) {
                          if (!selected) {
                            setState(() {
                              _selectedCategory = null;
                              _applyFilters();
                            });
                          } else {
                            _showCategoryFilter();
                          }
                        },
                        avatar: const Icon(Icons.category, size: 18),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: FilterChip(
                        label: Text(_selectedUnit ?? 'Semua Satuan'),
                        selected: _selectedUnit != null,
                        onSelected: (selected) {
                          if (!selected) {
                            setState(() {
                              _selectedUnit = null;
                              _applyFilters();
                            });
                          } else {
                            _showUnitFilter();
                          }
                        },
                        avatar: const Icon(Icons.straighten, size: 18),
                      ),
                    ),
                    const SizedBox(width: 8),
                    PopupMenuButton<String>(
                      icon: const Icon(Icons.sort),
                      onSelected: (value) {
                        setState(() {
                          _sortBy = value;
                          _applyFilters();
                        });
                      },
                      itemBuilder: (context) => [
                        const PopupMenuItem(value: 'name', child: Text('Nama A-Z')),
                        const PopupMenuItem(value: 'quantity_asc', child: Text('Jumlah Terkecil')),
                        const PopupMenuItem(value: 'quantity_desc', child: Text('Jumlah Terbesar')),
                      ],
                    ),
                    const SizedBox(width: 8),
                    FilterChip(
                      label: const Text('Stock Rendah'),
                      selected: _showLowStockOnly,
                      onSelected: (selected) {
                        setState(() {
                          _showLowStockOnly = selected;
                          _applyFilters();
                        });
                      },
                      avatar: const Icon(Icons.warning, size: 18),
                      selectedColor: Colors.red.shade100,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              // List atau empty state
              Expanded(
                child: _filteredIngredients.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              _ingredients.isEmpty
                                  ? Icons.inventory_2_outlined
                                  : Icons.search_off,
                              size: 64,
                              color: Colors.grey[400],
                            ),
                            const SizedBox(height: 24),
                            Text(
                              _ingredients.isEmpty
                                  ? 'Belum ada bahan'
                                  : 'Tidak ada hasil pencarian',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey[700],
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _ingredients.isEmpty
                                  ? 'Tekan tombol + untuk menambah bahan'
                                  : 'Coba ubah filter atau kata kunci pencarian',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[500],
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _filteredIngredients.length,
                        itemBuilder: (context, index) {
                          final ingredient = _filteredIngredients[index];
                          final originalIndex = _ingredients.indexOf(ingredient);
                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            child: Card(
                              elevation: ingredient.isLowStock ? 4 : 3,
                              color: ingredient.isLowStock ? Colors.red.shade50 : null,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                                side: ingredient.isLowStock
                                    ? BorderSide(color: Colors.red.shade300, width: 2)
                                    : BorderSide.none,
                              ),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(16),
                                onTap: () => _editIngredient(originalIndex),
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 56,
                                        height: 56,
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            colors: ingredient.isLowStock
                                                ? [Colors.red.shade300, Colors.red.shade500]
                                                : [
                                                    Theme.of(context)
                                                        .colorScheme
                                                        .primaryContainer,
                                                    Theme.of(context)
                                                        .colorScheme
                                                        .primary
                                                        .withOpacity(0.7),
                                                  ],
                                          ),
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: Icon(
                                          ingredient.isLowStock
                                              ? Icons.warning
                                              : Icons.inventory,
                                          color: Colors.white,
                                          size: 28,
                                        ),
                                      ),
                                      const SizedBox(width: 16),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: Text(
                                                    ingredient.name,
                                                    style: TextStyle(
                                                      fontSize: 18,
                                                      fontWeight: FontWeight.bold,
                                                      color: ingredient.isLowStock
                                                          ? Colors.red.shade900
                                                          : null,
                                                    ),
                                                  ),
                                                ),
                                                if (ingredient.isLowStock)
                                                  Container(
                                                    padding: const EdgeInsets.symmetric(
                                                      horizontal: 8,
                                                      vertical: 4,
                                                    ),
                                                    decoration: BoxDecoration(
                                                      color: Colors.red,
                                                      borderRadius: BorderRadius.circular(8),
                                                    ),
                                                    child: const Text(
                                                      'RENDAH',
                                                      style: TextStyle(
                                                        fontSize: 10,
                                                        fontWeight: FontWeight.bold,
                                                        color: Colors.white,
                                                      ),
                                                    ),
                                                  ),
                                              ],
                                            ),
                                            const SizedBox(height: 4),
                                            Row(
                                              children: [
                                                Container(
                                                  padding: const EdgeInsets.symmetric(
                                                    horizontal: 8,
                                                    vertical: 4,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: Theme.of(context)
                                                        .colorScheme
                                                        .primaryContainer
                                                        .withOpacity(0.5),
                                                    borderRadius: BorderRadius.circular(8),
                                                  ),
                                                  child: Text(
                                                    '${ingredient.quantity} ${ingredient.unit}',
                                                    style: TextStyle(
                                                      fontSize: 14,
                                                      fontWeight: FontWeight.w600,
                                                      color: Theme.of(context)
                                                          .colorScheme
                                                          .onPrimaryContainer,
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(width: 8),
                                                Container(
                                                  padding: const EdgeInsets.symmetric(
                                                    horizontal: 8,
                                                    vertical: 4,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: Colors.blue.shade100,
                                                    borderRadius: BorderRadius.circular(8),
                                                  ),
                                                  child: Text(
                                                    ingredient.category,
                                                    style: TextStyle(
                                                      fontSize: 12,
                                                      color: Colors.blue.shade900,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            if (ingredient.minimumStock > 0)
                                              Padding(
                                                padding: const EdgeInsets.only(top: 4),
                                                child: Text(
                                                  'Minimum: ${ingredient.minimumStock} ${ingredient.unit}',
                                                  style: TextStyle(
                                                    fontSize: 11,
                                                    color: Colors.grey[600],
                                                    fontStyle: FontStyle.italic,
                                                  ),
                                                ),
                                              ),
                                            Padding(
                                              padding: const EdgeInsets.only(top: 4),
                                              child: Text(
                                                'Terakhir diupdate: ${_formatDate(ingredient.lastUpdated)}',
                                                style: TextStyle(
                                                  fontSize: 10,
                                                  color: Colors.grey[500],
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.edit),
                                        onPressed: () => _editIngredient(originalIndex),
                                        color: Colors.blue,
                                        tooltip: 'Edit',
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.delete_outline),
                                        onPressed: () => _deleteIngredient(originalIndex),
                                        color: Colors.red,
                                        tooltip: 'Hapus',
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addIngredient,
        icon: const Icon(Icons.add),
        label: const Text('Tambah Bahan'),
        elevation: 4,
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);
    
    String relativeTime;
    if (difference.inDays == 0) {
      if (difference.inHours == 0) {
        if (difference.inMinutes == 0) {
          relativeTime = 'Baru saja';
        } else {
          relativeTime = '${difference.inMinutes} menit lalu';
        }
      } else {
        relativeTime = '${difference.inHours} jam lalu';
      }
    } else if (difference.inDays == 1) {
      relativeTime = 'Kemarin';
    } else if (difference.inDays < 7) {
      relativeTime = '${difference.inDays} hari lalu';
    } else {
      relativeTime = '${difference.inDays} hari lalu';
    }
    
    // Tambahkan tanggal sebenarnya
    final dateStr = '${date.day}/${date.month}/${date.year}';
    final timeStr = '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    
    return '$relativeTime ($dateStr $timeStr)';
  }

  void _showCategoryFilter() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Pilih Kategori'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: const Text('Semua Kategori'),
                onTap: () {
                  setState(() {
                    _selectedCategory = null;
                    _applyFilters();
                  });
                  Navigator.pop(context);
                },
              ),
              ..._categories.map((category) => ListTile(
                    title: Text(category),
                    onTap: () {
                      setState(() {
                        _selectedCategory = category;
                        _applyFilters();
                      });
                      Navigator.pop(context);
                    },
                  )),
            ],
          ),
        ),
      ),
    );
  }

  void _showUnitFilter() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Pilih Satuan'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: const Text('Semua Satuan'),
                onTap: () {
                  setState(() {
                    _selectedUnit = null;
                    _applyFilters();
                  });
                  Navigator.pop(context);
                },
              ),
              ..._units.map((unit) => ListTile(
                    title: Text(unit),
                    onTap: () {
                      setState(() {
                        _selectedUnit = unit;
                        _applyFilters();
                      });
                      Navigator.pop(context);
                    },
                  )),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatisticsDashboard extends StatelessWidget {
  final Map<String, dynamic> statistics;

  const _StatisticsDashboard({required this.statistics});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.analytics, color: Colors.blue),
              SizedBox(width: 8),
              Text(
                'Statistik',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  title: 'Total Bahan',
                  value: '${statistics['totalBahan']}',
                  icon: Icons.inventory_2,
                  color: Colors.blue,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  title: 'Total Stock',
                  value: '${statistics['totalStock']}',
                  icon: Icons.shopping_cart,
                  color: Colors.green,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  title: 'Stock Rendah',
                  value: '${statistics['lowStockCount']}',
                  icon: Icons.warning,
                  color: Colors.red,
                ),
              ),
            ],
          ),
          if ((statistics['lowStockItems'] as List).isNotEmpty) ...[
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 8),
            const Text(
              'Bahan dengan Stock Terendah:',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            ...(statistics['lowStockItems'] as List<Ingredient>).map((item) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Icon(Icons.circle, size: 8, color: Colors.red),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          item.name,
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                      Text(
                        '${item.quantity} ${item.unit}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.red.shade700,
                        ),
                      ),
                    ],
                  ),
                )),
          ],
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              fontSize: 10,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}


class _AddEditIngredientDialog extends StatefulWidget {
  final String? initialName;
  final int? initialQuantity;
  final String? initialUnit;
  final String? initialCategory;
  final int? initialMinimumStock;
  final List<String> categories;
  final Function(String, int, String, String, int) onSave;

  const _AddEditIngredientDialog({
    this.initialName,
    this.initialQuantity,
    this.initialUnit,
    this.initialCategory,
    this.initialMinimumStock,
    required this.categories,
    required this.onSave,
  });

  @override
  State<_AddEditIngredientDialog> createState() =>
      _AddEditIngredientDialogState();
}

class _AddEditIngredientDialogState extends State<_AddEditIngredientDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _quantityController = TextEditingController();
  final _categoryController = TextEditingController();
  final _minimumStockController = TextEditingController();
  String _selectedUnit = 'kg';

  @override
  void initState() {
    super.initState();
    if (widget.initialName != null) {
      _nameController.text = widget.initialName!;
    }
    if (widget.initialQuantity != null) {
      _quantityController.text = widget.initialQuantity.toString();
    }
    if (widget.initialUnit != null) {
      _selectedUnit = widget.initialUnit!;
    }
    if (widget.initialCategory != null) {
      _categoryController.text = widget.initialCategory!;
    }
    if (widget.initialMinimumStock != null && widget.initialMinimumStock! > 0) {
      _minimumStockController.text = widget.initialMinimumStock.toString();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _quantityController.dispose();
    _categoryController.dispose();
    _minimumStockController.dispose();
    super.dispose();
  }

  void _save() {
    if (_formKey.currentState!.validate()) {
      final name = _nameController.text.trim();
      final quantity = int.parse(_quantityController.text.trim());
      final category = _categoryController.text.trim().isEmpty 
          ? 'Lainnya' 
          : _categoryController.text.trim();
      final minimumStock = _minimumStockController.text.trim().isEmpty
          ? 0
          : int.parse(_minimumStockController.text.trim());
      widget.onSave(name, quantity, _selectedUnit, category, minimumStock);
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Container(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
        child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
          children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Theme.of(context)
                            .colorScheme
                            .primaryContainer
                            .withOpacity(0.3),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        widget.initialName == null
                            ? Icons.add_circle_outline
                            : Icons.edit_outlined,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
            Text(
                      widget.initialName == null
                          ? 'Tambah Bahan Baru'
                          : 'Edit Bahan',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                TextFormField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: 'Nama Bahan',
                    hintText: 'Contoh: Tepung Terigu',
                    prefixIcon: const Icon(Icons.label_outline),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: Colors.grey[50],
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Nama bahan tidak boleh kosong';
                    }
                    return null;
                  },
                  textCapitalization: TextCapitalization.words,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: TextFormField(
                        controller: _quantityController,
                        decoration: InputDecoration(
                          labelText: 'Jumlah',
                          hintText: '0',
                          prefixIcon: const Icon(Icons.numbers),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          filled: true,
                          fillColor: Colors.grey[50],
                        ),
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Jumlah tidak boleh kosong';
                          }
                          final quantity = int.tryParse(value.trim());
                          if (quantity == null) {
                            return 'Jumlah harus berupa angka';
                          }
                          if (quantity < 0) {
                            return 'Jumlah tidak boleh negatif';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _selectedUnit,
                        decoration: InputDecoration(
                          labelText: 'Satuan',
                          prefixIcon: const Icon(Icons.straighten),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          filled: true,
                          fillColor: Colors.grey[50],
                        ),
                        items: const [
                          DropdownMenuItem(value: 'kg', child: Text('kg')),
                          DropdownMenuItem(value: 'gram', child: Text('gram')),
                          DropdownMenuItem(value: 'liter', child: Text('liter')),
                          DropdownMenuItem(value: 'ml', child: Text('ml')),
                          DropdownMenuItem(value: 'pcs', child: Text('pcs')),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setState(() {
                              _selectedUnit = value;
                            });
                          }
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _categoryController,
                  decoration: InputDecoration(
                    labelText: 'Kategori',
                    hintText: 'Contoh: Bahan Kering, Bumbu, dll',
                    prefixIcon: const Icon(Icons.category_outlined),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: Colors.grey[50],
                  ),
                  textCapitalization: TextCapitalization.words,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _minimumStockController,
                  decoration: InputDecoration(
                    labelText: 'Minimum Stock (Opsional)',
                    hintText: '0',
                    prefixIcon: const Icon(Icons.warning_outlined),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: Colors.grey[50],
                    helperText: 'Akan muncul alert jika stock di bawah minimum',
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value != null && value.trim().isNotEmpty) {
                      final minimumStock = int.tryParse(value.trim());
                      if (minimumStock == null) {
                        return 'Minimum stock harus berupa angka';
                      }
                      if (minimumStock < 0) {
                        return 'Minimum stock tidak boleh negatif';
                      }
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Batal'),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: _save,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('Simpan'),
                    ),
                  ],
            ),
          ],
        ),
      ),
        ),
      ),
    );
  }
}
