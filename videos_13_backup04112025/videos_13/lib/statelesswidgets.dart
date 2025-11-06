// statelesswidgets.dart

import 'package:flutter/material.dart';

class StatelessPage extends StatelessWidget {
  const StatelessPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ویجت های بدون حالت - Stateless'),
        backgroundColor: Colors.blue,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: const Directionality(
        textDirection: TextDirection.rtl,
        child: Padding(
          padding: EdgeInsets.all(15.0),
          child: SingleChildScrollView(
            physics: BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                WelcomeMessage(userName: 'بابک'),
                SizedBox(height: 20),
                UserInfoCard(
                  name: 'نسرین رشیدی جیگر بابی',
                  email: 'NasrinZaneBabak@example.com',
                  age: 18,
                ),
                SizedBox(height: 20),
                ActionButtons(),
                SizedBox(height: 20),
                InfoText(),
                SizedBox(height: 30),
                BackToHomeButtons(),
              ],
            ),
          )
        ),
      ),
    );
  }
}

// ... WelcomeMessage و UserInfoCard بدون تغییر ...
class WelcomeMessage extends StatelessWidget {
  final String userName;
  
  const WelcomeMessage({
    super.key,
    required this.userName,
  });
  
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.blue[100],
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.blue),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'سلام $userName عزیز!',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.blue,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'به اپلیکیشن نمونه ما خوش آمدید. این یک ویجت Stateless است.',
            style: TextStyle(fontSize: 18),
          ),
        ],
      ),
    );
  }
}

class UserInfoCard extends StatelessWidget {
  final String name;
  final String email;
  final int age;
  
  const UserInfoCard({
    super.key,
    required this.name,
    required this.email,
    required this.age,
  });
  
  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 10,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'اطلاعات کاربر',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
            const SizedBox(height: 12),
            _buildInfoRow('نام:', name),
            _buildInfoRow('ایمیل:', email),
            _buildInfoRow('سن:', '$age سال'),
          ],
        ),
      ),
    );
  }
  
  Widget _buildInfoRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.grey,
            ),
          ),
          const SizedBox(width: 8),
          Text(value),
        ],
      ),
    );
  }
}

// ✨ ویجت دکمه‌های عملیاتی بروز شده
class ActionButtons extends StatelessWidget {
  const ActionButtons({super.key});

  void _showSnackBar(BuildContext context, String message) {
    // print(message); // ❌ معلم گفت print ممنوع!
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // ✨ جایگزینی Row با Wrap
    return Wrap(
      spacing: 16, // فاصله افقی
      runSpacing: 12, // فاصله عمودی
      alignment: WrapAlignment.center,
      children: [
        ElevatedButton.icon(
          onPressed: () => _showSnackBar(context, 'دکمه تایید فشرده شد'),
          icon: const Icon(Icons.check),
          label: const Text('تایید'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green,
            elevation: 10,
          ),
        ),
        OutlinedButton.icon(
          onPressed: () => _showSnackBar(context, 'دکمه انصراف فشرده شد'),
          icon: const Icon(Icons.close),
          label: const Text('انصراف'),
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.red,
            side: const BorderSide(color: Colors.red, width: 3.5),
          ),
        ),
      ],
    );
  }
}

// ... InfoText بدون تغییر ...
class InfoText extends StatelessWidget {
  const InfoText({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'ویژگی های ویجت های Stateless:',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 8),
        Text('• غیرقابل تغییر (Immutable)'),
        Text('• داده ها فقط از بیرون دریافت می‌شوند'),
        Text('• یک بار ساخته می‌شوند'),
        Text('• برای بخش های ثابت UI مناسب هستند'),
      ],
    );
  }
}

// ✨ ویجت دکمه‌های بازگشت بروز شده
class BackToHomeButtons extends StatelessWidget {
  const BackToHomeButtons({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Divider(thickness: 1),
        const SizedBox(height: 20),
        const Text(
          'برگشت به صفحه اصلی',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.blue,
          ),
        ),
        const SizedBox(height: 10),
        // ✨ جایگزینی Row با Wrap
        Wrap(
          spacing: 16,
          runSpacing: 12,
          alignment: WrapAlignment.center,
          children: [
            ElevatedButton.icon(
              onPressed: () {
                Navigator.of(context).popUntil((route) => route.isFirst);
              },
              icon: const Icon(Icons.home),
              label: const Text('برگشت به خانه'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                elevation: 10,
              ),
            ),
            OutlinedButton.icon(
              onPressed: () {
                Navigator.pop(context);
              },
              icon: const Icon(Icons.arrow_back),
              label: const Text('بازگشت'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.blue,
                side: const BorderSide(color: Colors.blue, width: 3.5),
                elevation: 10,
              ),
            ),
          ],
        ),
      ],
    );
  }
}