// models.dart - مدل‌های داده ما 📊

// مدل محصول
class Product {
  final String name;
  final int price;
  final String image;

  const Product({
    required this.name,
    required this.price,
    required this.image,
  });

  // تبدیل به Map برای navigation
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'price': price,
      'image': image,
    };
  }

  // ایجاد از Map
  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      name: map['name'] as String,
      price: map['price'] as int,
      image: map['image'] as String,
    );
  }
}

// مدل کاربر
class User {
  final String name;
  final String email;
  final String? imageUrl;

  const User({
    required this.name,
    required this.email,
    this.imageUrl,
  });
}

// مدل تنظیمات
class AppSettings {
  final bool isDarkMode;
  final bool notificationsEnabled;
  final String language;

  const AppSettings({
    required this.isDarkMode,
    required this.notificationsEnabled,
    required this.language,
  });
}