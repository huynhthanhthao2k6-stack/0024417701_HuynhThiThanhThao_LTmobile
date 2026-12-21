import 'package:flutter/material.dart';

import '../services/api_service.dart';
import 'login_screen.dart';

class FactScreen extends StatefulWidget {
  const FactScreen({super.key});

  @override
  State<FactScreen> createState() => _FactScreenState();
}

class _FactScreenState extends State<FactScreen> {
  late Future<String?> _factFuture;

  @override
  void initState() {
    super.initState();
    _factFuture = ApiService.getRandomFact();
  }

  void _refreshFact() {
    setState(() {
      _factFuture = ApiService.getRandomFact();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cat Facts (REST API)'),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Đăng xuất',
            icon: const Icon(Icons.logout),
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
              );
            },
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: FutureBuilder<String?>(
            future: _factFuture,
            builder: (context, snapshot) {
              // 1. Trạng thái đang tải
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 12),
                    Text('Đang tải dữ liệu...'),
                  ],
                );
              }

              // 2. Trạng thái lỗi
              if (snapshot.hasError) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: Colors.red,
                      size: 48,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '${snapshot.error}'.replaceFirst('Exception: ', ''),
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.red, fontSize: 16),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      onPressed: _refreshFact,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Thử lại'),
                    ),
                  ],
                );
              }

              // 3. Trạng thái có dữ liệu
              if (snapshot.hasData && snapshot.data != null) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Card(
                      elevation: 3,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Column(
                          children: [
                            const Icon(
                              Icons.pets,
                              size: 40,
                              color: Colors.teal,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              snapshot.data!,
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 18, height: 1.5),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: _refreshFact,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Làm mới (Refresh)'),
                    ),
                  ],
                );
              }

              return const Text('Không có dữ liệu.');
            },
          ),
        ),
      ),
    );
  }
}
