import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Bài thực hành 2',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blueAccent),
        useMaterial3: true,
      ),
      home: const MainHomePage(),
    );
  }
}

class MainHomePage extends StatefulWidget {
  const MainHomePage({super.key});

  @override
  State<MainHomePage> createState() => _MainHomePageState();
}

class _MainHomePageState extends State<MainHomePage> {
  int _selectedIndex = 0;

  // Danh sách 3 màn hình tương ứng với BottomNavigationBar
  final List<Widget> _pages = const [
    UserFormPage(),      // Tab 0: Trang chủ - Form nhập liệu
    TravelTabBarPage(),  // Tab 1: Tìm kiếm - TabBar du lịch
    Center(              // Tab 2: Chụp ảnh
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.camera_alt, size: 90, color: Colors.blueAccent),
          SizedBox(height: 12),
          Text('Màn hình Chụp ảnh', style: TextStyle(fontSize: 18)),
        ],
      ),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Huỳnh Thị Thanh Thảo - BTH 2',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.blueAccent,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      // Menu vuốt từ cạnh trái (Drawer)
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const UserAccountsDrawerHeader(
              accountName: Text('Huỳnh Thị Thanh Thảo'),
              accountEmail: Text('0024417701@student.dthu.edu.vn'),
              currentAccountPicture: CircleAvatar(
                backgroundColor: Colors.white,
                child: Icon(Icons.person, size: 42, color: Colors.blueAccent),
              ),
              decoration: BoxDecoration(color: Colors.blueAccent),
            ),
            ListTile(
              leading: const Icon(Icons.inbox),
              title: const Text('Hộp thư'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.star),
              title: const Text('Chính'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.people),
              title: const Text('Mạng xã hội'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.local_offer),
              title: const Text('Khuyến mãi'),
              onTap: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
      body: _pages[_selectedIndex],
      // BottomNavigationBar 3 mục
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.blueAccent,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Search'),
          BottomNavigationBarItem(icon: Icon(Icons.camera_alt), label: 'Camera'),
        ],
      ),
    );
  }
}

// --- BƯỚC 2: TABBAR & TABBARVIEW DU LỊCH ---
class TravelTabBarPage extends StatelessWidget {
  const TravelTabBarPage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Column(
        children: [
          Container(
            color: Colors.blue.shade50,
            child: const TabBar(
              labelColor: Colors.blueAccent,
              indicatorColor: Colors.blueAccent,
              tabs: [
                Tab(icon: Icon(Icons.directions_car), text: 'Xe hơi'),
                Tab(icon: Icon(Icons.directions_transit), text: 'Tàu hỏa'),
                Tab(icon: Icon(Icons.directions_bike), text: 'Xe đạp'),
              ],
            ),
          ),
          const Expanded(
            child: TabBarView(
              children: [
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.directions_car, size: 120, color: Colors.blueAccent),
                      SizedBox(height: 12),
                      Text('Di chuyển bằng Xe hơi', style: TextStyle(fontSize: 18)),
                    ],
                  ),
                ),
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.directions_transit, size: 120, color: Colors.orange),
                      SizedBox(height: 12),
                      Text('Di chuyển bằng Tàu hỏa', style: TextStyle(fontSize: 18)),
                    ],
                  ),
                ),
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.directions_bike, size: 120, color: Colors.green),
                      SizedBox(height: 12),
                      Text('Di chuyển bằng Xe đạp', style: TextStyle(fontSize: 18)),
                    ],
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

// --- BƯỚC 3: FORM THU THẬP THÔNG TIN NGƯỜI DÙNG ---
class UserFormPage extends StatefulWidget {
  const UserFormPage({super.key});

  @override
  State<UserFormPage> createState() => _UserFormPageState();
}

class _UserFormPageState extends State<UserFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _lastNameController = TextEditingController();
  final _firstNameController = TextEditingController();
  final _birthDateController = TextEditingController();

  String _gender = 'Nam';
  double _age = 20;

  @override
  void dispose() {
    _lastNameController.dispose();
    _firstNameController.dispose();
    _birthDateController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2005, 1, 1),
      firstDate: DateTime(1920),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _birthDateController.text =
        '${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}';
      });
    }
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      final fullName =
          '${_lastNameController.text.trim()} ${_firstNameController.text.trim()}';
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Chúc mừng!'),
          content: Text(
            'Đã lưu thông tin thành công:\n'
                '- Họ tên: $fullName\n'
                '- Giới tính: $_gender\n'
                '- Độ tuổi: ${_age.round()}\n'
                '- Ngày sinh: ${_birthDateController.text}',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                // Xóa dữ liệu form sau khi hợp lệ
                _formKey.currentState!.reset();
                _lastNameController.clear();
                _firstNameController.clear();
                _birthDateController.clear();
                setState(() {
                  _gender = 'Nam';
                  _age = 20;
                });
              },
              child: const Text('Đóng'),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Thông tin người dùng',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            // Hàng ngang Row chứa 2 ô Họ và Tên (chia đều bằng Expanded)
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _lastNameController,
                    decoration: const InputDecoration(
                      labelText: 'Họ',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().length <= 3) {
                        return 'Phải nhập > 3 ký tự';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _firstNameController,
                    decoration: const InputDecoration(
                      labelText: 'Tên',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().length <= 3) {
                        return 'Phải nhập > 3 ký tự';
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Nhóm RadioButton chọn Giới tính
            const Text('Giới tính:', style: TextStyle(fontWeight: FontWeight.w600)),
            Row(
              children: [
                Expanded(
                  child: RadioListTile<String>(
                    title: const Text('Nam'),
                    value: 'Nam',
                    groupValue: _gender,
                    contentPadding: EdgeInsets.zero,
                    onChanged: (value) => setState(() => _gender = value!),
                  ),
                ),
                Expanded(
                  child: RadioListTile<String>(
                    title: const Text('Nữ'),
                    value: 'Nữ',
                    groupValue: _gender,
                    contentPadding: EdgeInsets.zero,
                    onChanged: (value) => setState(() => _gender = value!),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Slider chọn độ tuổi từ 0 đến 100
            Text(
              'Độ tuổi: ${_age.round()}',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            Slider(
              value: _age,
              min: 0,
              max: 100,
              divisions: 100,
              label: _age.round().toString(),
              onChanged: (value) => setState(() => _age = value),
            ),
            const SizedBox(height: 8),

            // Ô Ngày sinh có icon lịch mở showDatePicker
            TextFormField(
              controller: _birthDateController,
              readOnly: true,
              decoration: InputDecoration(
                labelText: 'Ngày sinh',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.calendar_today),
                  onPressed: _selectDate,
                ),
              ),
              onTap: _selectDate,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Vui lòng chọn ngày sinh';
                }
                return null;
              },
            ),
            const SizedBox(height: 24),

            // Nút gửi Form
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _submitForm,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Xác nhận', style: TextStyle(fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}