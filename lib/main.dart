import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const LamsetFanApp());
}

// ================= COLORS =================

const cream = Color(0xFFF7F3EB);
const beige = Color(0xFFE8DDCC);
const gold = Color(0xFFB69A65);
const charcoal = Color(0xFF252525);
const olive = Color(0xFF72745B);
const whatsappGreen = Color(0xFF258D55);

const adminPassword = '5288762977a';
const whatsappNumber = '967730772670';
const instagramUrl = 'https://www.instagram.com/Lamst_fn77/';
const facebookUrl = 'https://www.facebook.com/share/19nUheRGzq/';
const shopAddress = 'تعز - الحوبان - شارع البريد';

const defaultCategories = <String>[
  'غرف النوم',
  'الدواليب',
  'الطاولات',
  'التسريحات',
  'الديكورات',
  'كوش المناسبات',
  'الحديد والخشب',
];

// ================= CATEGORY ICONS =================

IconData categoryIcon(String category) {
  switch (category) {
    case 'غرف النوم':
      return Icons.bed_outlined;
    case 'الدواليب':
      return Icons.door_sliding_outlined;
    case 'الطاولات':
      return Icons.table_restaurant_outlined;
    case 'التسريحات':
      return Icons.desk_outlined;
    case 'الديكورات':
      return Icons.chair_outlined;
    case 'كوش المناسبات':
      return Icons.local_florist_outlined;
    case 'الحديد والخشب':
      return Icons.handyman_outlined;
    default:
      return Icons.category_outlined;
  }
}

// ================= PRODUCT MODEL =================

class Product {
  String name;
  String description;
  String category;
  String? imagePath;
  String? price;

  Product({
    required this.name,
    required this.description,
    required this.category,
    this.imagePath,
    this.price,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
      'category': category,
      'imagePath': imagePath,
      'price': price,
    };
  }

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      name: (json['name'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      category: (json['category'] ?? 'غير مصنف').toString(),
      imagePath: json['imagePath']?.toString(),
      price: json['price']?.toString(),
    );
  }
}

// ================= APP =================

class LamsetFanApp extends StatelessWidget {
  const LamsetFanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'لمسة فن',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: cream,
        colorScheme: ColorScheme.fromSeed(
          seedColor: gold,
          surface: cream,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: cream,
          foregroundColor: charcoal,
        ),
        cardTheme: const CardThemeData(
          color: Colors.white,
          elevation: 1,
          margin: EdgeInsets.zero,
        ),
      ),
      home: const HomePage(),
    );
  }
}

// ================= HOME =================

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ImagePicker picker = ImagePicker();

  List<Product> products = [];
  List<String> categories = [];

  bool loading = true;
  bool isAdmin = false;

  int tab = 0;
  String category = 'الكل';

  @override
  void initState() {
    super.initState();
    loadData();
  }

  // ================= LOAD DATA =================

  Future<void> loadData() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final savedCategories =
          prefs.getString('lamset_fan_categories');

      if (savedCategories != null) {
        categories = List<String>.from(
          jsonDecode(savedCategories),
        );
      } else {
        categories = List<String>.from(defaultCategories);
        await saveCategories();
      }

      final savedProducts =
          prefs.getString('lamset_fan_products');

      if (savedProducts != null) {
        final decoded = jsonDecode(savedProducts) as List;

        products = decoded.map((e) {
          return Product.fromJson(
            Map<String, dynamic>.from(e),
          );
        }).toList();
      } else {
        products = [
          Product(
            name: 'غرف نوم عصرية',
            description: 'تصاميم أنيقة تناسب منزلك',
            category: 'غرف النوم',
          ),
          Product(
            name: 'دواليب مودرن',
            description: 'دواليب عملية بتفاصيل جميلة',
            category: 'الدواليب',
          ),
          Product(
            name: 'طاولات استقبال',
            description: 'أناقة في كل التفاصيل',
            category: 'الطاولات',
          ),
          Product(
            name: 'تسريحات أنيقة',
            description: 'تصاميم مميزة لمنزلك',
            category: 'التسريحات',
          ),
        ];

        await saveProducts();
      }
    } catch (_) {
      categories = List<String>.from(defaultCategories);
      products = [];
    }

    if (mounted) {
      setState(() => loading = false);
    }
  }

  // ================= SAVE =================

  Future<void> saveProducts() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      'lamset_fan_products',
      jsonEncode(products.map((p) => p.toJson()).toList()),
    );
  }

  Future<void> saveCategories() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      'lamset_fan_categories',
      jsonEncode(categories),
    );
  }

  // ================= IMAGE STORAGE =================

  Future<String> storeImage(String source) async {
    final directory = await getApplicationDocumentsDirectory();

    final extension = source.contains('.')
        ? source.split('.').last.toLowerCase()
        : 'jpg';

    final newPath =
        '${directory.path}/product_${DateTime.now().microsecondsSinceEpoch}.$extension";

    final copiedFile = await File(source).copy(newPath);

    return copiedFile.path;
  }

  // ================= MESSAGE =================

  void message(String text) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          text,
          textAlign: TextAlign.center,
        ),
        backgroundColor: charcoal,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // ================= ADMIN LOGIN =================

  Future<void> adminLogin() async {
    final controller = TextEditingController();

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            backgroundColor: cream,
            title: const Text('دخول المدير'),
            content: TextField(
              controller: controller,
              obscureText: true,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'كلمة المرور',
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('إلغاء'),
              ),
              FilledButton(
                onPressed: () {
                  Navigator.pop(
                    ctx,
                    controller.text == adminPassword,
                  );
                },
                style: FilledButton.styleFrom(
                  backgroundColor: gold,
                ),
                child: const Text('دخول'),
              ),
            ],
          ),
        );
      },
    );

    controller.dispose();

    if (!mounted) return;

    if (ok == true) {
      setState(() {
        isAdmin = true;
        tab = 1;
      });

      message('تم تسجيل دخول المدير');
    } else if (ok == false) {
      message('كلمة المرور غير صحيحة');
    }
  }

  // ================= PRODUCT EDIT =================

  Future<void> editProduct({Product? old}) async {
    if (!isAdmin) return;

    final product = await showDialog<Product>(
      context: context,
      builder: (_) => ProductEditor(
        product: old,
        categories: categories,
      ),
    );

    if (product == null) return;

    try {
      if (product.imagePath != null &&
          product.imagePath != old?.imagePath) {
        product.imagePath =
            await storeImage(product.imagePath!);
      }

      setState(() {
        if (old == null) {
          products.insert(0, product);
        } else {
          final index = products.indexOf(old);

          if (index >= 0) {
            products[index] = product;
          }
        }
      });

      await saveProducts();

      message('تم حفظ المنتج');
    } catch (_) {
      message('حدث خطأ أثناء حفظ المنتج');
    }
  }

  // ================= DELETE PRODUCT =================

  Future<void> removeProduct(Product p) async {
    if (!isAdmin) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: cream,
          title: const Text('حذف المنتج'),
          content: Text('هل تريد حذف «${p.name}»؟'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('إلغاء'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text(
                'حذف',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );

    if (confirm == true) {
      setState(() => products.remove(p));

      await saveProducts();

      message('تم حذف المنتج');
    }
  }

  // ================= CATEGORY MANAGEMENT =================

  Future<void> manageCategories() async {
    if (!isAdmin) return;

    final result = await showDialog<List<String>>(
      context: context,
      builder: (_) => CategoryManager(
        initialCategories: categories,
      ),
    );

    if (result == null) return;

    setState(() {
      categories = result;

      for (final p in products) {
        if (!categories.contains(p.category)) {
          p.category = categories.isNotEmpty
              ? categories.first
              : 'غير مصنف';
        }
      }

      if (category != 'الكل' &&
          !categories.contains(category)) {
        category = 'الكل';
      }
    });

    await saveCategories();
    await saveProducts();

    message('تم تحديث الأقسام');
  }

  // ================= WHATSAPP =================

  Future<void> openWhatsApp({String? productName}) async {
    final text = productName == null
        ? 'مرحباً، أريد الاستفسار عن منتجات لمسة فن'
        : 'مرحباً، أريد الاستفسار عن المنتج: $productName';

    final uri = Uri.parse(
      'https://wa.me/$whatsappNumber?text=${Uri.encodeComponent(text)}',
    );

    if (!await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    )) {
      message('تعذر فتح واتساب');
    }
  }

  // ================= FILTER =================

  List<Product> get filtered {
    if (category == 'الكل') return products;

    return products.where((p) {
      return p.category == category;
    }).toList();
  }

  // ================= BUILD =================

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: Row(
            children: [
              Container(
                width: 43,
                height: 43,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: gold,
                    width: 1.5,
                  ),
                ),
                child: const Center(
                  child: Text(
                    'LE',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: gold,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'لمسة فن',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                    ),
                  ),
                  Text(
                    'للحديد والخشب والديكورات',
                    style: TextStyle(
                      fontSize: 10,
                      color: olive,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        body: loading
            ? const Center(
                child: CircularProgressIndicator(
                  color: gold,
                ),
              )
            : IndexedStack(
                index: tab,
                children: [
                  homeView(),
                  productsView(),
                  contactView(),
                ],
              ),
        floatingActionButton: FloatingActionButton(
          backgroundColor: whatsappGreen,
          foregroundColor: Colors.white,
          onPressed: () => openWhatsApp(),
          child: const Icon(Icons.chat_outlined),
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: tab,
          backgroundColor: Colors.white,
          indicatorColor: beige,
          onDestinationSelected: (i) {
            setState(() => tab = i);
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home, color: gold),
              label: 'الرئيسية',
            ),
            NavigationDestination(
              icon: Icon(Icons.grid_view_outlined),
              selectedIcon: Icon(Icons.grid_view, color: gold),
              label: 'المنتجات',
            ),
            NavigationDestination(
              icon: Icon(Icons.contact_page_outlined),
              selectedIcon: Icon(Icons.contact_page, color: gold),
              label: 'تواصل',
            ),
          ],
        ),
      ),
    );
  }

  // ================= HOME PAGE =================

  Widget homeView() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(23),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: const LinearGradient(
              colors: [
                Color(0xFF34332E),
                Color(0xFF20201D),
              ],
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'لمسة فن',
                style: TextStyle(
                  color: Color(0xFFD5BD8B),
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'نصنع الجمال.. ونصمم التفاصيل',
                style: TextStyle(color: Colors.white),
              ),
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: () => setState(() => tab = 1),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: gold),
                ),
                child: const Text('اكتشف منتجاتنا'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        sectionTitle('أقسام المنتجات'),
        const SizedBox(height: 12),
        SizedBox(
          height: 108,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              categoryChip('الكل', Icons.grid_view_rounded),
              ...categories.map(
                (c) => categoryChip(c, categoryIcon(c)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        sectionTitle('منتجات مختارة'),
        const SizedBox(height: 12),
        productGrid(products.take(4).toList()),
        const SizedBox(height: 22),
        contactBanner(),
      ],
    );
  }

  // ================= CATEGORY CHIP =================

  Widget categoryChip(String name, IconData icon) {
    return GestureDetector(
      onTap: () {
        setState(() {
          category = name;
          tab = 1;
        });
      },
      child: Container(
        width: 92,
        margin: const EdgeInsets.only(left: 8),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: category == name ? beige : Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: category == name ? gold : beige,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: olive, size: 28),
            const SizedBox(height: 5),
            Text(
              name,
              textAlign: TextAlign.center,
              maxLines: 2,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= PRODUCTS PAGE =================

  Widget productsView() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(
              child: sectionTitle(
                isAdmin
                    ? 'إدارة المنتجات'
                    : 'معرض منتجات لمسة فن',
              ),
            ),
            if (isAdmin)
              IconButton(
                onPressed: () => editProduct(),
                icon: const Icon(
                  Icons.add_circle,
                  color: gold,
                  size: 34,
                ),
                tooltip: 'إضافة منتج',
              ),
            if (isAdmin)
              IconButton(
                onPressed: manageCategories,
                icon: const Icon(
                  Icons.category_outlined,
                  color: olive,
                  size: 30,
                ),
                tooltip: 'إدارة الأقسام',
              ),
          ],
        ),
        if (isAdmin)
          const Padding(
            padding: EdgeInsets.only(bottom: 8),
            child: Text(
              'يمكنك إدارة المنتجات والأقسام بشكل مستقل',
              style: TextStyle(color: olive, fontSize: 12),
            ),
          ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 7,
          runSpacing: 7,
          children: [
            ChoiceChip(
              label: const Text('الكل'),
              selected: category == 'الكل',
              selectedColor: beige,
              onSelected: (_) {
                setState(() => category = 'الكل');
              },
            ),
            ...categories.map(
              (c) => ChoiceChip(
                label: Text(c),
                selected: category == c,
                selectedColor: beige,
                onSelected: (_) {
                  setState(() => category = c);
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (filtered.isEmpty)
          const Padding(
            padding: EdgeInsets.all(35),
            child: Center(
              child: Text(
                'لا توجد منتجات في هذا القسم حالياً',
                style: TextStyle(color: olive),
              ),
            ),
          )
        else
          productGrid(filtered),
      ],
    );
  }

  // ================= PRODUCT GRID =================

  Widget productGrid(List<Product> items) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: .66,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemBuilder: (context, i) {
        final p = items[i];

        final hasImage = p.imagePath != null &&
            File(p.imagePath!).existsSync();

        return InkWell(
          onTap: () => showProduct(p),
          borderRadius: BorderRadius.circular(16),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: beige),
            ),
            child: Column(
              children: [
                Expanded(
                  child: Container(
                    width: double.infinity,
                    margin: const EdgeInsets.all(6),
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      color: cream,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        if (hasImage)
                          Image.file(
                            File(p.imagePath!),
                            fit: BoxFit.cover,
                          )
                        else
                          Icon(
                            categoryIcon(p.category),
                            size: 60,
                            color: gold,
                          ),
                        Center(
                          child: Container(
                            decoration: BoxDecoration(
                              color: whatsappGreen.withOpacity(0.90),
                              shape: BoxShape.circle,
                            ),
                            padding: const EdgeInsets.all(10),
                            child: const Icon(
                              Icons.chat,
                              color: Colors.white,
                              size: 21,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Text(
                    p.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(5),
                  child: Text(
                    p.description.isEmpty ? p.category : p.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: olive,
                      fontSize: 10,
                    ),
                  ),
                ),
                if (p.price != null && p.price!.trim().isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      p.price!,
                      style: const TextStyle(
                        color: gold,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                if (isAdmin)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        onPressed: () => editProduct(old: p),
                        icon: const Icon(
                          Icons.edit_outlined,
                          color: olive,
                          size: 20,
                        ),
                      ),
                      IconButton(
                        onPressed: () => removeProduct(p),
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Colors.redAccent,
                          size: 20,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ================= PRODUCT DETAILS =================

  Future<void> showProduct(Product p) async {
    await showDialog<void>(
      context: context,
      builder: (ctx) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: Dialog(
            backgroundColor: cream,
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (p.imagePath != null &&
                        File(p.imagePath!).existsSync())
                      ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: SizedBox(
                          height: 300,
                          width: double.infinity,
                          child: Stack(
                            children: [
                              Positioned.fill(
                                child: GestureDetector(
                                  onTap: () => showZoomImage(p),
                                  child: Image.file(
                                    File(p.imagePath!),
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                              Center(
                                child: GestureDetector(
                                  onTap: () {
                                    Navigator.pop(ctx);
                                    openWhatsApp(
                                      productName: p.name,
                                    );
                                  },
                                  child: Container(
                                    decoration: const BoxDecoration(
                                      color: whatsappGreen,
                                      shape: BoxShape.circle,
                                    ),
                                    padding: const EdgeInsets.all(13),
                                    child: const Icon(
                                      Icons.chat,
                                      color: Colors.white,
                                      size: 25,
                                    ),
                                  ),
                                ),
                              ),
                              Positioned(
                                bottom: 8,
                                left: 8,
                                child: Container(
                                  padding: const EdgeInsets.all(7),
                                  decoration: BoxDecoration(
                                    color: Colors.black54,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Icon(
                                    Icons.zoom_in,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      Container(
                        height: 180,
                        decoration: BoxDecoration(
                          color: beige,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Center(
                          child: Icon(
                            categoryIcon(p.category),
                            color: gold,
                            size: 70,
                          ),
                        ),
                      ),
                    const SizedBox(height: 14),
                    Text(
                      p.name,
                      style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      p.category,
                      style: const TextStyle(color: olive),
                    ),
                    if (p.price != null && p.price!.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          p.price!,
                          style: const TextStyle(
                            color: gold,
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                      ),
                    const SizedBox(height: 10),
                    Text(
                      p.description,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () {
                          Navigator.pop(ctx);
                          openWhatsApp(productName: p.name);
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: whatsappGreen,
                        ),
                        icon: const Icon(Icons.chat),
                        label: const Text('استفسر عبر واتساب'),
                      ),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('إغلاق'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // ================= IMAGE ZOOM =================

  Future<void> showZoomImage(Product p) async {
    if (p.imagePath == null) return;

    final file = File(p.imagePath!);

    if (!file.existsSync()) return;

    await showDialog<void>(
      context: context,
      barrierColor: Colors.black,
      builder: (ctx) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            backgroundColor: Colors.black,
            appBar: AppBar(
              backgroundColor: Colors.black,
              foregroundColor: Colors.white,
              title: Text(p.name),
            ),
            body: Stack(
              children: [
                Center(
                  child: InteractiveViewer(
                    minScale: 0.5,
                    maxScale: 5.0,
                    child: Image.file(
                      file,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                Center(
                  child: GestureDetector(
                    onTap: () {
                      Navigator.pop(ctx);
                      openWhatsApp(productName: p.name);
                    },
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: const BoxDecoration(
                        color: whatsappGreen,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.chat,
                        color: Colors.white,
                        size: 25,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
  // ================= PRODUCTS PAGE =================

  Widget productsView() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(
              child: sectionTitle(
                isAdmin
                    ? 'إدارة المنتجات'
                    : 'معرض منتجات لمسة فن',
              ),
            ),
            if (isAdmin)
              IconButton(
                onPressed: () => editProduct(),
                icon: const Icon(
                  Icons.add_circle,
                  color: gold,
                  size: 34,
                ),
                tooltip: 'إضافة منتج',
              ),
            if (isAdmin)
              IconButton(
                onPressed: manageCategories,
                icon: const Icon(
                  Icons.category_outlined,
                  color: olive,
                  size: 30,
                ),
                tooltip: 'إدارة الأقسام',
              ),
          ],
        ),
        if (isAdmin)
          const Padding(
            padding: EdgeInsets.only(bottom: 8),
            child: Text(
              'يمكنك إدارة المنتجات والأقسام بشكل مستقل',
              style: TextStyle(color: olive, fontSize: 12),
            ),
          ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 7,
          runSpacing: 7,
          children: [
            ChoiceChip(
              label: const Text('الكل'),
              selected: category == 'الكل',
              selectedColor: beige,
              onSelected: (_) {
                setState(() => category = 'الكل');
              },
            ),
            ...categories.map(
              (c) => ChoiceChip(
                label: Text(c),
                selected: category == c,
                selectedColor: beige,
                onSelected: (_) {
                  setState(() => category = c);
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (filtered.isEmpty)
          const Padding(
            padding: EdgeInsets.all(35),
            child: Center(
              child: Text(
                'لا توجد منتجات في هذا القسم حالياً',
                style: TextStyle(color: olive),
              ),
            ),
          )
        else
          productGrid(filtered),
      ],
    );
  }

  // ================= PRODUCT GRID =================

  Widget productGrid(List<Product> items) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: .66,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemBuilder: (context, i) {
        final p = items[i];

        final hasImage = p.imagePath != null &&
            File(p.imagePath!).existsSync();

        return InkWell(
          onTap: () => showProduct(p),
          borderRadius: BorderRadius.circular(16),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: beige),
            ),
            child: Column(
              children: [
                Expanded(
                  child: Container(
                    width: double.infinity,
                    margin: const EdgeInsets.all(6),
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      color: cream,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        if (hasImage)
                          Image.file(
                            File(p.imagePath!),
                            fit: BoxFit.cover,
                          )
                        else
                          Icon(
                            categoryIcon(p.category),
                            size: 60,
                            color: gold,
                          ),
                        Center(
                          child: Container(
                            decoration: BoxDecoration(
                              color: whatsappGreen.withOpacity(0.90),
                              shape: BoxShape.circle,
                            ),
                            padding: const EdgeInsets.all(10),
                            child: const Icon(
                              Icons.chat,
                              color: Colors.white,
                              size: 21,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Text(
                    p.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(5),
                  child: Text(
                    p.description.isEmpty ? p.category : p.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: olive,
                      fontSize: 10,
                    ),
                  ),
                ),
                if (p.price != null && p.price!.trim().isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      p.price!,
                      style: const TextStyle(
                        color: gold,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                if (isAdmin)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        onPressed: () => editProduct(old: p),
                        icon: const Icon(
                          Icons.edit_outlined,
                          color: olive,
                          size: 20,
                        ),
                      ),
                      IconButton(
                        onPressed: () => removeProduct(p),
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Colors.redAccent,
                          size: 20,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ================= PRODUCT DETAILS =================

  Future<void> showProduct(Product p) async {
    await showDialog<void>(
      context: context,
      builder: (ctx) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: Dialog(
            backgroundColor: cream,
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (p.imagePath != null &&
                        File(p.imagePath!).existsSync())
                      ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: SizedBox(
                          height: 300,
                          width: double.infinity,
                          child: Stack(
                            children: [
                              Positioned.fill(
                                child: GestureDetector(
                                  onTap: () => showZoomImage(p),
                                  child: Image.file(
                                    File(p.imagePath!),
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                              Center(
                                child: GestureDetector(
                                  onTap: () {
                                    Navigator.pop(ctx);
                                    openWhatsApp(
                                      productName: p.name,
                                    );
                                  },
                                  child: Container(
                                    decoration: const BoxDecoration(
                                      color: whatsappGreen,
                                      shape: BoxShape.circle,
                                    ),
                                    padding: const EdgeInsets.all(13),
                                    child: const Icon(
                                      Icons.chat,
                                      color: Colors.white,
                                      size: 25,
                                    ),
                                  ),
                                ),
                              ),
                              Positioned(
                                bottom: 8,
                                left: 8,
                                child: Container(
                                  padding: const EdgeInsets.all(7),
                                  decoration: BoxDecoration(
                                    color: Colors.black54,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Icon(
                                    Icons.zoom_in,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      Container(
                        height: 180,
                        decoration: BoxDecoration(
                          color: beige,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Center(
                          child: Icon(
                            categoryIcon(p.category),
                            color: gold,
                            size: 70,
                          ),
                        ),
                      ),
                    const SizedBox(height: 14),
                    Text(
                      p.name,
                      style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      p.category,
                      style: const TextStyle(color: olive),
                    ),
                    if (p.price != null && p.price!.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          p.price!,
                          style: const TextStyle(
                            color: gold,
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                      ),
                    const SizedBox(height: 10),
                    Text(
                      p.description,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () {
                          Navigator.pop(ctx);
                          openWhatsApp(productName: p.name);
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: whatsappGreen,
                        ),
                        icon: const Icon(Icons.chat),
                        label: const Text('استفسر عبر واتساب'),
                      ),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('إغلاق'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // ================= IMAGE ZOOM =================

  Future<void> showZoomImage(Product p) async {
    if (p.imagePath == null) return;

    final file = File(p.imagePath!);

    if (!file.existsSync()) return;

    await showDialog<void>(
      context: context,
      barrierColor: Colors.black,
      builder: (ctx) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            backgroundColor: Colors.black,
            appBar: AppBar(
              backgroundColor: Colors.black,
              foregroundColor: Colors.white,
              title: Text(p.name),
            ),
            body: Stack(
              children: [
                Center(
                  child: InteractiveViewer(
                    minScale: 0.5,
                    maxScale: 5.0,
                    child: Image.file(
                      file,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                Center(
                  child: GestureDetector(
                    onTap: () {
                      Navigator.pop(ctx);
                      openWhatsApp(productName: p.name);
                    },
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: const BoxDecoration(
                        color: whatsappGreen,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.chat,
                        color: Colors.white,
                        size: 25,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
  // ================= CONTACT =================

  Widget contactView() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const SizedBox(height: 18),
        const Icon(
          Icons.diamond_outlined,
          color: gold,
          size: 65,
        ),
        const SizedBox(height: 10),
        const Text(
          'تواصل مع لمسة فن',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: charcoal,
          ),
        ),
        const SizedBox(height: 22),
        contactTile(
          Icons.phone,
          'واتساب',
          whatsappNumber,
          () => openWhatsApp(),
        ),
        contactTile(
          Icons.camera_alt_outlined,
          'Instagram',
          'Lamst_fn77',
          () => openLink(instagramUrl),
        ),
        contactTile(
          Icons.facebook,
          'Facebook',
          'لمسة فن',
          () => openLink(facebookUrl),
        ),
        contactTile(
          Icons.location_on_outlined,
          'العنوان',
          shopAddress,
          null,
        ),
        const SizedBox(height: 20),
        Card(
          color: beige,
          child: ListTile(
            leading: const Icon(
              Icons.admin_panel_settings,
              color: gold,
            ),
            title: const Text('مدير التطبيق'),
            subtitle: Text(
              isAdmin
                  ? 'أنت مسجل الدخول كمدير'
                  : 'الدخول لإدارة المنتجات والأقسام',
            ),
            trailing: Icon(
              isAdmin ? Icons.logout : Icons.lock_outline,
              color: gold,
            ),
            onTap: () {
              if (isAdmin) {
                setState(() {
                  isAdmin = false;
                  tab = 2;
                });
                message('تم تسجيل الخروج');
              } else {
                adminLogin();
              }
            },
          ),
        ),
        const SizedBox(height: 20),
        contactBanner(),
      ],
    );
  }

  // ================= OPEN LINKS =================

  Future<void> openLink(String link) async {
    if (!await launchUrl(
      Uri.parse(link),
      mode: LaunchMode.externalApplication,
    )) {
      message('تعذر فتح الرابط');
    }
  }

  // ================= CONTACT TILE =================

  Widget contactTile(
    IconData icon,
    String title,
    String value,
    VoidCallback? action,
  ) {
    return Card(
      color: Colors.white,
      child: ListTile(
        onTap: action,
        leading: Icon(icon, color: gold),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(value),
        trailing: const Icon(
          Icons.arrow_back_ios_new,
          size: 14,
        ),
      ),
    );
  }

  // ================= TITLES =================

  Widget sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 19,
        color: charcoal,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  // ================= CONTACT BANNER =================

    Widget contactBanner() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: beige,
        borderRadius: BorderRadius.circular(18),
      ),
      child: const Column(
        children: [
          Text(
            'لمسة فن',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: charcoal,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'للحديد والخشب والديكورات',
            style: TextStyle(color: olive),
          ),
          SizedBox(height: 8),
          Text(
            shopAddress,
            style: TextStyle(
              fontSize: 12,
              color: charcoal,
            ),
          ),
        ],
      ),
    );
  }
}

// هذا القوس يغلق HomePage
}

// ================= CATEGORY MANAGER =================

class CategoryManager extends StatefulWidget {
  final List<String> initialCategories;

  const CategoryManager({
    super.key,
    required this.initialCategories,
  });

  @override
  State<CategoryManager> createState() => _CategoryManagerState();
}

class _CategoryManagerState extends State<CategoryManager> {
  late List<String> items;
  final controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    items = List<String>.from(widget.initialCategories);
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void addCategory() {
    final name = controller.text.trim();

    if (name.isEmpty) return;

    if (items.contains(name)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('هذا القسم موجود بالفعل')),
      );
      return;
    }

    setState(() {
      items.add(name);
      controller.clear();
    });
  }

  Future<void> renameCategory(int index) async {
    final editController = TextEditingController(
      text: items[index],
    );

    final newName = await showDialog<String>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: cream,
          title: const Text('تعديل القسم'),
          content: TextField(
            controller: editController,
            decoration: const InputDecoration(
              labelText: 'اسم القسم',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(ctx, editController.text.trim());
              },
              child: const Text('حفظ'),
            ),
          ],
        );
      },
    );

    editController.dispose();

    if (newName == null || newName.isEmpty) return;

    if (items.contains(newName) && newName != items[index]) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('اسم القسم موجود بالفعل')),
      );
      return;
    }

    setState(() {
      items[index] = newName;
    });
  }

  void deleteCategory(int index) {
    setState(() {
      items.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        backgroundColor: cream,
        title: const Text('إدارة الأقسام'),
        content: SizedBox(
          width: 360,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: controller,
                      decoration: const InputDecoration(
                        hintText: 'اسم القسم الجديد',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: addCategory,
                    icon: const Icon(
                      Icons.add_circle,
                      color: gold,
                      size: 32,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 300,
                child: items.isEmpty
                    ? const Center(
                        child: Text('لا توجد أقسام'),
                      )
                    : ListView.builder(
                        itemCount: items.length,
                        itemBuilder: (context, index) {
                          return Card(
                            color: Colors.white,
                            child: ListTile(
                              leading: Icon(
                                categoryIcon(items[index]),
                                color: gold,
                              ),
                              title: Text(items[index]),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    onPressed: () =>
                                        renameCategory(index),
                                    icon: const Icon(
                                      Icons.edit,
                                      color: olive,
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: () =>
                                        deleteCategory(index),
                                    icon: const Icon(
                                      Icons.delete_outline,
                                      color: Colors.red,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, items),
            style: FilledButton.styleFrom(
              backgroundColor: gold,
            ),
            child: const Text('حفظ الأقسام'),
          ),
        ],
      ),
    );
  }
}
// ================= PRODUCT EDITOR =================

class ProductEditor extends StatefulWidget {
  final Product? product;
  final List<String> categories;

  const ProductEditor({
    super.key,
    this.product,
    required this.categories,
  });

  @override
  State<ProductEditor> createState() => _ProductEditorState();
}

class _ProductEditorState extends State<ProductEditor> {
  final nameController = TextEditingController();
  final descriptionController = TextEditingController();
  final priceController = TextEditingController();

  final ImagePicker picker = ImagePicker();

  String category = '';
  String? imagePath;

  @override
  void initState() {
    super.initState();

    category = widget.categories.isNotEmpty
        ? widget.categories.first
        : 'غير مصنف';

    final p = widget.product;

    if (p != null) {
      nameController.text = p.name;
      descriptionController.text = p.description;
      priceController.text = p.price ?? '';

      if (widget.categories.contains(p.category)) {
        category = p.category;
      }

      imagePath = p.imagePath;
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    descriptionController.dispose();
    priceController.dispose();
    super.dispose();
  }

  // ================= PICK IMAGE =================

  Future<void> pickImage() async {
    try {
      final x = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1600,
      );

      if (x != null && mounted) {
        setState(() => imagePath = x.path);
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تعذر اختيار الصورة')),
        );
      }
    }
  }

  // ================= SAVE =================

  void save() {
    if (nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('اكتب اسم المنتج أولاً')),
      );
      return;
    }

    Navigator.pop(
      context,
      Product(
        name: nameController.text.trim(),
        description: descriptionController.text.trim(),
        category: category,
        imagePath: imagePath,
        price: priceController.text.trim().isEmpty
            ? null
            : priceController.text.trim(),
      ),
    );
  }

  // ================= BUILD =================

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        backgroundColor: cream,
        title: Text(
          widget.product == null
              ? 'إضافة منتج'
              : 'تعديل المنتج',
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              GestureDetector(
                onTap: pickImage,
                child: Container(
                  height: 155,
                  width: 190,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: beige,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: gold),
                  ),
                  child: imagePath != null &&
                          File(imagePath!).existsSync()
                      ? Image.file(
                          File(imagePath!),
                          fit: BoxFit.cover,
                        )
                      : const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.add_photo_alternate_outlined,
                              color: gold,
                              size: 42,
                            ),
                            SizedBox(height: 8),
                            Text('اختر صورة المنتج'),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: nameController,
                textDirection: TextDirection.rtl,
                decoration: const InputDecoration(
                  labelText: 'اسم المنتج',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: descriptionController,
                maxLines: 3,
                textDirection: TextDirection.rtl,
                decoration: const InputDecoration(
                  labelText: 'وصف المنتج',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: priceController,
                textDirection: TextDirection.rtl,
                decoration: const InputDecoration(
                  labelText: 'السعر (اختياري)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                value: widget.categories.contains(category)
                    ? category
                    : null,
                decoration: const InputDecoration(
                  labelText: 'القسم',
                  border: OutlineInputBorder(),
                ),
                items: widget.categories.map((c) {
                  return DropdownMenuItem<String>(
                    value: c,
                    child: Text(c),
                  );
                }).toList(),
                onChanged: (v) {
                  if (v != null) {
                    setState(() => category = v);
                  }
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: save,
            style: FilledButton.styleFrom(
              backgroundColor: gold,
            ),
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }
}