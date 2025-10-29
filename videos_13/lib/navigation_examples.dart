// navigation_examples.dart

import 'package:flutter/material.dart';

// ... ProfilePage و SettingsPage بدون تغییر ...
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('پروفایل کاربر'),
        backgroundColor: Colors.green,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              const CircleAvatar(
                radius: 50,
                backgroundImage: NetworkImage('https://via.placeholder.com/100'),
              ),
              const SizedBox(height: 20),
              const Text(
                'علی محمدی',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              const Text('alimohammadi@email.com'),
              const SizedBox(height: 30),
              
              // دکمه‌های مختلف navigation
              _buildActionButton(
                context,
                'مشاهده تنظیمات',
                Icons.settings,
                Colors.orange,
                () {
                  Navigator.pushNamed(context, '/settings');
                },
              ),
              
              _buildActionButton(
                context,
                'لیست محصولات',
                Icons.shopping_cart,
                Colors.blue,
                () {
                  Navigator.pushNamed(context, '/products');
                },
              ),
              
              _buildActionButton(
                context,
                'بازگشت به خانه',
                Icons.home,
                Colors.green,
                () {
                  Navigator.popUntil(context, (route) => route.isFirst);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton(BuildContext context, String title, IconData icon, Color color, VoidCallback onPressed) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon),
        label: Text(title),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 12),
        ),
      ),
    );
  }
}

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('تنظیمات'),
        backgroundColor: Colors.orange,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            const Text(
              'تنظیمات برنامه',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            
            _buildSettingItem('حساب کاربری', Icons.person, () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ProfilePage()),
              );
            }),
            
            _buildSettingItem('اعلان‌ها', Icons.notifications, () {
              _showSnackBar(context, 'تنظیمات اعلان‌ها');
            }),
            
            _buildSettingItem('حریم خصوصی', Icons.security, () {
              _showSnackBar(context, 'تنظیمات حریم خصوصی');
            }),
            
            _buildSettingItem('زبان', Icons.language, () {
              _showSnackBar(context, 'تنظیمات زبان');
            }),
            
            const Divider(height: 30),
            
            ElevatedButton(
              onPressed: () {
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/',
                  (route) => false,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('خروج و بازگشت به خانه'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingItem(String title, IconData icon, VoidCallback onTap) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Icon(icon, color: Colors.orange),
        title: Text(title),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }

  void _showSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 1),
      ),
    );
  }
}


// ✨ صفحه محصولات بروز شده برای واکنش‌گرایی
class ProductsPage extends StatefulWidget {
  const ProductsPage({super.key});

  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  final List<Map<String, dynamic>> products = const [
    {'name': 'لپ‌تاپ ایسوس', 'price': 25000000, 'image': '💻'},
    {'name': 'گوشی سامسونگ', 'price': 15000000, 'image': '📱'},
    {'name': 'هدفون سونی', 'price': 3000000, 'image': '🎧'},
    {'name': 'ماوس لاجیتک', 'price': 800000, 'image': '🖱️'},
  ];

  Map<String, dynamic>? _selectedProduct;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('محصولات'),
        backgroundColor: Colors.red,
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: LayoutBuilder(
          builder: (context, constraints) {
            // 🖥️ حالت Master-Detail برای صفحات بزرگ
            if (constraints.maxWidth > 720) {
              return Row(
                children: [
                  // Master View
                  Expanded(
                    flex: 1,
                    child: _buildProductList((product) {
                      setState(() {
                        _selectedProduct = product;
                      });
                    }),
                  ),
                  const VerticalDivider(width: 1),
                  // Detail View
                  Expanded(
                    flex: 2,
                    child: _selectedProduct != null
                        ? ProductDetailView(
                            productName: _selectedProduct!['name'],
                            productPrice: _selectedProduct!['price'],
                          )
                        : const Center(
                            child: Text('لطفاً یک محصول را انتخاب کنید'),
                          ),
                  ),
                ],
              );
            } else {
              // 📱 حالت لیست ساده برای صفحات کوچک
              return _buildProductList((product) {
                Navigator.pushNamed(
                  context,
                  '/productDetail',
                  arguments: {
                    'productName': product['name'],
                    'productPrice': product['price'],
                  },
                );
              });
            }
          },
        ),
      ),
    );
  }

  Widget _buildProductList(void Function(Map<String, dynamic>) onProductTap) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'لیست محصولات',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: ListView.builder(
              itemCount: products.length,
              itemBuilder: (context, index) {
                final product = products[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    leading: Text(
                      product['image'],
                      style: const TextStyle(fontSize: 24),
                    ),
                    title: Text(product['name']),
                    subtitle: Text('${product['price']} تومان'),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () => onProductTap(product),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ✨ ویجت نمایش جزئیات محصول (مشترک بین حالت دسکتاپ و موبایل)
class ProductDetailView extends StatelessWidget {
  final String productName;
  final int productPrice;
  final bool isFullScreen;

  const ProductDetailView({
    super.key,
    required this.productName,
    required this.productPrice,
    this.isFullScreen = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            height: 200,
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.image, size: 80, color: Colors.grey),
          ),
          const SizedBox(height: 20),
          Text(
            productName,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          Text(
            'قیمت: $productPrice تومان',
            style: const TextStyle(fontSize: 18, color: Colors.green),
          ),
          const SizedBox(height: 20),
          const Text(
            'توضیحات محصول:',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const Text('این یک محصول با کیفیت و اصل می‌باشد.'),
          const Spacer(),
          if (isFullScreen) // فقط در حالت تمام صفحه دکمه را نشان بده
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
                child: const Text('بازگشت به لیست محصولات'),
              ),
            ),
        ],
      ),
    );
  }
}


// ✨ صفحه جزئیات محصول (برای حالت موبایل)
class ProductDetailPage extends StatelessWidget {
  final String productName;
  final int productPrice;

  const ProductDetailPage({
    super.key,
    required this.productName,
    required this.productPrice,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('جزئیات محصول'),
        backgroundColor: Colors.deepPurple,
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: ProductDetailView(
          productName: productName,
          productPrice: productPrice,
          isFullScreen: true,
        ),
      ),
    );
  }
}

// ... SelectionPage بدون تغییر ...
class SelectionPage extends StatefulWidget {
  const SelectionPage({super.key});

  @override
  State<SelectionPage> createState() => _SelectionPageState();
}

class _SelectionPageState extends State<SelectionPage> {
  String? _selectedOption;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('انتخاب گزینه'),
        backgroundColor: Colors.teal,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context, _selectedOption),
        ),
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'لطفاً یک گزینه انتخاب کنید:',
                style: TextStyle(fontSize: 18),
              ),
              const SizedBox(height: 20),
              
              _buildOptionCard('گزینه اول', 'این اولین گزینه است', 'A'),
              _buildOptionCard('گزینه دوم', 'این دومین گزینه است', 'B'),
              _buildOptionCard('گزینه سوم', 'این سومین گزینه است', 'C'),
              
              const Spacer(),
              
              if (_selectedOption != null) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.teal[50],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'گزینه انتخاب شده: $_selectedOption',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 10),
              ],
              
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _selectedOption != null 
                      ? () => Navigator.pop(context, _selectedOption)
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                  ),
                  child: const Text('تایید و بازگشت'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOptionCard(String title, String description, String value) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      color: _selectedOption == value ? Colors.teal[100] : null,
      child: ListTile(
        leading: Radio<String>(
          value: value,
          groupValue: _selectedOption,
          onChanged: (newValue) {
            setState(() {
              _selectedOption = newValue;
            });
          },
        ),
        title: Text(title),
        subtitle: Text(description),
        onTap: () {
          setState(() {
            _selectedOption = value;
          });
        },
      ),
    );
  }
}