import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../controllers/container_dimension_controller.dart';

class Page1 extends StatefulWidget {
  const Page1({super.key});

  @override
  State<Page1> createState() => _Page1State();
}

class _Page1State extends State<Page1> {
  final TextEditingController _radiusController = TextEditingController(
    text: '50',
  );

  @override
  void dispose() {
    _radiusController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Page 1 - Provider & Routes',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.blueAccent,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text(
              'Thay đổi kích thước hình tròn (Provider)',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),

            // Chỉ rebuild đúng khu vực hình tròn khi _radius thay đổi
            SizedBox(
              height: 220,
              child: Center(
                child: Consumer<ContainerDimensionController>(
                  builder: (context, controller, _) {
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      width: controller.radius,
                      height: controller.radius,
                      decoration: const BoxDecoration(
                        color: Colors.blueAccent,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Padding(
                          padding: const EdgeInsets.all(4),
                          child: Text(
                            '${controller.radius.round()}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Ô nhập bán kính chỉ nhận số 0-9 và hiện chữ đỏ cảnh báo lỗi
            Consumer<ContainerDimensionController>(
              builder: (context, controller, _) {
                return TextField(
                  controller: _radiusController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  onChanged: (_) => controller.clearError(),
                  decoration: InputDecoration(
                    labelText: 'Nhập bán kính mới (10 - 200)',
                    border: const OutlineInputBorder(),
                    errorText: controller.errorMessage,
                  ),
                );
              },
            ),
            const SizedBox(height: 12),

            SizedBox(
              width: double.infinity,
              height: 45,
              child: ElevatedButton(
                onPressed: () {
                  context.read<ContainerDimensionController>().updateRadius(
                    _radiusController.text,
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Cập nhật'),
              ),
            ),
            const SizedBox(height: 30),
            const Divider(),
            const SizedBox(height: 16),

            // Page 1 -> Page 2 bằng pushNamed
            SizedBox(
              width: double.infinity,
              height: 45,
              child: OutlinedButton.icon(
                onPressed: () => Navigator.pushNamed(context, '/second'),
                icon: const Icon(Icons.arrow_forward),
                label: const Text('Đi tới Page 2 (pushNamed)'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
