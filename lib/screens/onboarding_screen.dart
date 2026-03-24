import 'package:flutter/material.dart';
import 'onboarding_two.dart'; // Import file màn hình thứ 2 vào đây

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // 1. Phần hình ảnh minh họa (Phía trên)
            Expanded(
              flex: 3,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    margin: const EdgeInsets.all(20),
                    decoration: const BoxDecoration(
                      color: Color(0xFF00DDAA),
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(100),
                        topRight: Radius.circular(50),
                        topLeft: Radius.circular(150),
                        bottomRight: Radius.circular(150),
                      ),
                    ),
                  ),
                  const Icon(Icons.travel_explore, size: 150, color: Colors.white),
                ],
              ),
            ),

            // 2. Phần nội dung văn bản (Giữa)
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: Column(
                  children: [
                    const Text(
                      'Find a local guide easily',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'With Fellow4U, you can find a local guide for your trip easily and explore as the way you want.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 30),
                    
                    // 3. Phần Page Indicator
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _buildIndicator(isActive: true),
                        _buildIndicator(isActive: false),
                        _buildIndicator(isActive: false),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // 4. Nút Skip (Dưới cùng)
            Padding(
              padding: const EdgeInsets.only(bottom: 20, right: 30),
              child: Align(
                alignment: Alignment.bottomRight,
                child: TextButton(
                  onPressed: () {
                    // Điều hướng sang màn hình OnboardingTwo
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const OnboardingTwo()),
                    );
                  },
                  child: const Text(
                    'SKIP',
                    style: TextStyle(
                      color: Colors.grey, 
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIndicator({required bool isActive}) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.symmetric(horizontal: 4),
      height: 4,
      width: isActive ? 24 : 12,
      decoration: BoxDecoration(
        color: isActive ? const Color(0xFF00DDAA) : Colors.grey.withOpacity(0.3),
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}