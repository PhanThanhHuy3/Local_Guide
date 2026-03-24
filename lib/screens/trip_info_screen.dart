import 'package:flutter/material.dart';
// 1. NHỚ IMPORT FILE MỚI VÀO ĐÂY
import 'new_attractions_screen.dart'; 

class TripInfoScreen extends StatefulWidget {
  const TripInfoScreen({super.key});

  @override
  State<TripInfoScreen> createState() => _TripInfoScreenState();
}

class _TripInfoScreenState extends State<TripInfoScreen> {
  int _travelersCount = 1;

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
          'Trip Information',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle('Date'),
            const TextField(
              decoration: InputDecoration(
                hintText: 'mm/dd/yy',
                prefixIcon: Icon(Icons.calendar_month_outlined),
                border: UnderlineInputBorder(),
              ),
            ),
            const SizedBox(height: 25),

            _buildSectionTitle('Time'),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'From',
                      prefixIcon: const Icon(Icons.access_time),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'To',
                      prefixIcon: const Icon(Icons.access_time),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 25),

            _buildSectionTitle('City'),
            const TextField(
              decoration: InputDecoration(
                hintText: 'Danang',
                prefixIcon: Icon(Icons.location_on_outlined),
                border: UnderlineInputBorder(),
              ),
            ),
            const SizedBox(height: 25),

            _buildSectionTitle('Number of travelers'),
            Row(
              children: [
                _buildCounterButton(Icons.arrow_drop_down, () {
                  if (_travelersCount > 1) setState(() => _travelersCount--);
                }),
                Container(
                  width: 100,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Colors.grey))),
                  child: Text('$_travelersCount', style: const TextStyle(fontSize: 18)),
                ),
                _buildCounterButton(Icons.arrow_drop_up, () {
                  setState(() => _travelersCount++);
                }),
              ],
            ),
            const SizedBox(height: 25),

            _buildSectionTitle('Attractions'),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              mainAxisSpacing: 15,
              crossAxisSpacing: 15,
              childAspectRatio: 1.5,
              children: [
                // TRUYỀN CONTEXT VÀO ĐÂY
                _buildAddPlaceholder(context), 
                _buildAttractionCard('Dragon Bridge', 'assets/images/caurong.png', isSelected: true),
                _buildAttractionCard('Cham Museum', 'assets/images/museum.webp', isSelected: false),
                _buildAttractionCard('My Khe Beach', 'assets/images/beach.jpg', isSelected: true),
              ],
            ),

            const SizedBox(height: 40),

            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: () {
                  // Xử lý khi hoàn tất
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00DDAA),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text('DONE', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildCounterButton(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(5)),
        child: Icon(icon, color: const Color(0xFF00DDAA)),
      ),
    );
  }

  // 2. CHỈNH SỬA HÀM NÀY ĐỂ NHẬN SỰ KIỆN NHẤN
  Widget _buildAddPlaceholder(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // Lệnh chuyển trang
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const NewAttractionsScreen()),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade200),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.add, color: Color(0xFF00DDAA), size: 30),
            Text('Add New', style: TextStyle(color: Color(0xFF00DDAA))),
          ],
        ),
      ),
    );
  }

  Widget _buildAttractionCard(String name, String imgPath, {required bool isSelected}) {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Image.asset(imgPath, fit: BoxFit.cover, width: double.infinity, height: double.infinity),
        ),
        Container(
          decoration: BoxDecoration(
            color: Colors.black26,
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        Center(
          child: Text(name, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        ),
        if (isSelected)
          const Positioned(
            top: 5,
            right: 5,
            child: Icon(Icons.check_circle, color: Color(0xFF00DDAA)),
          ),
      ],
    );
  }
}