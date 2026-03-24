import 'package:flutter/material.dart';

class NewAttractionsScreen extends StatelessWidget {
  const NewAttractionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'New Attractions',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'DONE',
              style: TextStyle(color: Color(0xFF00DDAA), fontWeight: FontWeight.bold),
            ),
          ),
        ],
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            // 1. Thanh tìm kiếm với nút Add
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 10, spreadRadius: 2),
                ],
              ),
              child: Row(
                children: [
                  const Expanded(
                    child: TextField(
                      autofocus: true, // Tự động mở bàn phím khi vào trang
                      decoration: InputDecoration(
                        hintText: 'Search attractions...',
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add_circle, color: Color(0xFF00DDAA), size: 30),
                    onPressed: () {},
                  ),
                ],
              ),
            ),

            const SizedBox(height: 10),

            // 2. Danh sách gợi ý (Suggestions)
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(color: Colors.grey.withOpacity(0.05), blurRadius: 10, spreadRadius: 2),
                ],
              ),
              child: Column(
                children: [
                  _buildSuggestionItem('Cong Coffee'),
                  _buildSuggestionItem('Cong Hoa Market'),
                  _buildSuggestionItem('Cong Cho'),
                  _buildSuggestionItem('Cong Church'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSuggestionItem(String title) {
    return ListTile(
      title: Text(title, style: const TextStyle(color: Colors.black87)),
      onTap: () {
        // Xử lý khi chọn một địa điểm gợi ý
      },
      contentPadding: const EdgeInsets.symmetric(horizontal: 20),
      visualDensity: const VisualDensity(vertical: -2), // Làm cho danh sách gọn hơn
    );
  }
}