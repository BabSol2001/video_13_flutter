// statefulwidgets.dart

import 'package:flutter/material.dart';

class StatefulPage extends StatefulWidget {
  const StatefulPage({super.key});

  @override
  State<StatefulPage> createState() => _StatefulPageState();
}

class _StatefulPageState extends State<StatefulPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ویجت های دارای حالت - Stateful'),
        backgroundColor: Colors.purple,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: const Directionality(
        textDirection: TextDirection.rtl,
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: SingleChildScrollView(
            physics: BouncingScrollPhysics(),
            child: Column(
              children: [
                CounterWidget(),
                SizedBox(height: 30),
                SettingsToggle(),
                SizedBox(height: 30),
                DynamicList(),
                SizedBox(height: 30),
                StatusDisplay(),
                SizedBox(height: 30),
                BackToHomeButtons(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ✨ ویجت شمارنده بروز شده
class CounterWidget extends StatefulWidget {
  const CounterWidget({super.key});

  @override
  State<CounterWidget> createState() => _CounterWidgetState();
}

class _CounterWidgetState extends State<CounterWidget> {
  int _count = 0;

  void _increment() {
    setState(() {
      _count++;
    });
  }

  void _decrement() {
    setState(() {
      if (_count > 0) _count--;
    });
  }

  void _reset() {
    setState(() {
      _count = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            const Text(
              'شمارنده پویا',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.purple,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              '$_count',
              style: const TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.bold,
                color: Colors.purple,
              ),
            ),
            const SizedBox(height: 16),
            // ✨ استفاده از Wrap برای دکمه‌ها
            Wrap(
              alignment: WrapAlignment.spaceEvenly,
              spacing: 12.0,
              runSpacing: 12.0,
              children: [
                ElevatedButton(
                  onPressed: _decrement,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    shape: const CircleBorder(),
                    padding: const EdgeInsets.all(16),
                  ),
                  child: const Icon(Icons.remove, color: Colors.white),
                ),
                ElevatedButton(
                  onPressed: _reset,
                  child: const Text('بازنشانی'),
                ),
                ElevatedButton(
                  onPressed: _increment,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    shape: const CircleBorder(),
                    padding: const EdgeInsets.all(16),
                  ),
                  child: const Icon(Icons.add, color: Colors.white),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ... بقیه ویجت‌ها تا BackToHomeButtons بدون تغییر ...
class SettingsToggle extends StatefulWidget {
  const SettingsToggle({super.key});

  @override
  State<SettingsToggle> createState() => _SettingsToggleState();
}

class _SettingsToggleState extends State<SettingsToggle> {
  bool _isDarkMode = false;
  bool _notificationsEnabled = true;
  bool _autoSave = false;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'تنظیمات برنامه',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.orange,
              ),
            ),
            const SizedBox(height: 16),
            _buildToggleItem(
              'حالت تاریک',
              _isDarkMode,
              (value) {
                setState(() {
                  _isDarkMode = value;
                });
              },
            ),
            _buildToggleItem(
              'اعلان ها',
              _notificationsEnabled,
              (value) {
                setState(() {
                  _notificationsEnabled = value;
                });
              },
            ),
            _buildToggleItem(
              'ذخیره خودکار',
              _autoSave,
              (value) {
                setState(() {
                  _autoSave = value;
                });
              },
            ),
            const SizedBox(height: 8),
            Text(
              'وضعیت: ${_getStatusText()}',
              style: const TextStyle(
                fontStyle: FontStyle.italic,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildToggleItem(String title, bool value, Function(bool) onChanged) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title),
        Switch(
          value: value,
          onChanged: onChanged,
          activeThumbColor: Colors.orange,
        ),
      ],
    );
  }

  String _getStatusText() {
    final List<String> activeSettings = [];
    if (_isDarkMode) activeSettings.add('تاریک');
    if (_notificationsEnabled) activeSettings.add('اعلان');
    if (_autoSave) activeSettings.add('ذخیره خودکار');
    
    return activeSettings.isNotEmpty ? activeSettings.join('، ') : 'هیچکدام';
  }
}

class DynamicList extends StatefulWidget {
  const DynamicList({super.key});

  @override
  State<DynamicList> createState() => _DynamicListState();
}

class _DynamicListState extends State<DynamicList> {
  final List<String> _items = ['آیتم اول'];
  int _counter = 1;

  void _addItem() {
    setState(() {
      _counter++;
      _items.add('آیتم $_counter');
    });
  }

  void _removeItem(int index) {
    setState(() {
      _items.removeAt(index);
    });
  }

  void _clearAll() {
    setState(() {
      _items.clear();
      _counter = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Text(
              'لیست پویا',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              alignment: WrapAlignment.spaceAround,
              children: [
                ElevatedButton(
                  onPressed: _addItem,
                  child: const Text('افزودن آیتم'),
                ),
                ElevatedButton(
                  onPressed: _clearAll,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                  ),
                  child: const Text('پاک کردن همه'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              height: 120,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(8),
              ),
              child: _items.isEmpty
                  ? const Center(
                      child: Text('لیست خالی است'),
                    )
                  : ListView.builder(
                      itemCount: _items.length,
                      itemBuilder: (context, index) {
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.blue,
                            child: Text('${index + 1}'),
                          ),
                          title: Text(_items[index]),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => _removeItem(index),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class StatusDisplay extends StatefulWidget {
  const StatusDisplay({super.key});

  @override
  State<StatusDisplay> createState() => _StatusDisplayState();
}

class _StatusDisplayState extends State<StatusDisplay> {
  int _selectedIndex = 0;
  final List<String> _statusOptions = [
    'در حال انتظار',
    'در حال انجام',
    'تکمیل شده',
    'لغو شده'
  ];

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Text(
              'تغییر وضعیت',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: List.generate(_statusOptions.length, (index) {
                return ChoiceChip(
                  label: Text(_statusOptions[index]),
                  selected: _selectedIndex == index,
                  onSelected: (selected) {
                    setState(() {
                      _selectedIndex = index;
                    });
                  },
                  selectedColor: Colors.green[100],
                  labelStyle: TextStyle(
                    color: _selectedIndex == index ? Colors.green : Colors.black,
                  ),
                );
              }),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _getStatusColor(),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'وضعیت فعلی: ${_statusOptions[_selectedIndex]}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor() {
    switch (_selectedIndex) {
      case 0:
        return Colors.orange;
      case 1:
        return Colors.blue;
      case 2:
        return Colors.green;
      case 3:
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}

// ✨ ویجت دکمه‌های بازگشت بروز شده
class BackToHomeButtons extends StatelessWidget {
  const BackToHomeButtons({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Divider(),
        const SizedBox(height: 16),
        const Text(
          'برگشت به صفحه اصلی',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.purple,
          ),
        ),
        const SizedBox(height: 12),
        // ✨ استفاده از Wrap
        Wrap(
          alignment: WrapAlignment.spaceAround,
          spacing: 16,
          runSpacing: 12,
          children: [
            ElevatedButton.icon(
              onPressed: () {
                Navigator.of(context).popUntil((route) => route.isFirst);
              },
              icon: const Icon(Icons.home),
              label: const Text('برگشت به خانه'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.purple,
                foregroundColor: Colors.white,
              ),
            ),
            OutlinedButton.icon(
              onPressed: () {
                Navigator.pop(context);
              },
              icon: const Icon(Icons.arrow_back),
              label: const Text('بازگشت'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.purple,
                side: const BorderSide(color: Colors.purple),
              ),
            ),
          ],
        ),
      ],
    );
  }
}