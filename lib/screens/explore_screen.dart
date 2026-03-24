import 'package:flutter/material.dart';
import 'guide_detail_screen.dart'; // ĐẢM BẢO BẠN ĐÃ IMPORT FILE NÀY

class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Header: Ảnh nền, Địa điểm và Thanh tìm kiếm
            Stack(
              children: [
                Container(
                  height: 250,
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    image: DecorationImage(
                      image: AssetImage('assets/images/caurong.png'),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: const [
                            Icon(Icons.location_on, color: Colors.white, size: 16),
                            Text(' Da Nang', style: TextStyle(color: Colors.white)),
                          ],
                        ),
                        const SizedBox(height: 10),
                        const Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Explore',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 15),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const TextField(
                            decoration: InputDecoration(
                              icon: Icon(Icons.search, color: Colors.grey),
                              hintText: 'Hi, where do you want to explore?',
                              border: InputBorder.none,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            // 2. Phần Top Journeys
            const Padding(
              padding: EdgeInsets.all(20.0),
              child: Text(
                'Top Journeys',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
            SizedBox(
              height: 280,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  _buildJourneyCard('Da Nang - Ba Na - Hoi An', '\$400.00', 'assets/images/bana.jpg'),
                  _buildJourneyCard('Thailand', '\$600.00', 'assets/images/thailan.jpg'),
                ],
              ),
            ),

            // 3. Phần Best Guides
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Best Guides',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  TextButton(
                    onPressed: () {},
                    child: const Text('SEE MORE', style: TextStyle(color: Color(0xFF00DDAA))),
                  ),
                ],
              ),
            ),
            
            // Danh sách Guides dạng Grid - ĐÃ CHỈNH SỬA ĐỂ TRUYỀN CONTEXT
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                mainAxisSpacing: 20,
                crossAxisSpacing: 20,
                childAspectRatio: 0.8,
                children: [
                  _buildGuideCard(context, 'Tuan Tran', 'Danang, Vietnam', 'assets/images/tuan_tran.jpg'),
                  _buildGuideCard(context, 'Emmy', 'Hanoi, Vietnam', 'assets/images/emmy.jpg'),
                  _buildGuideCard(context, 'Linh Hana', 'Danang, Vietnam', 'assets/images/linh_hana.webp'),
                  _buildGuideCard(context, 'Khai Ho', 'Ho Chi Minh, Vietnam', 'assets/images/khai_ho.jpg'),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildJourneyCard(String title, String price, String imgPath) {
    return Container(
      width: 200,
      margin: const EdgeInsets.only(right: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(color: Colors.grey.withOpacity(0.2), blurRadius: 5, spreadRadius: 2)
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
            child: Image.asset(
              imgPath,
              height: 150,
              width: 200,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                height: 150, color: Colors.grey[300], child: const Icon(Icons.broken_image),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(10.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
                const Text('Jan 30, 2020 • 3 days', style: TextStyle(color: Colors.grey, fontSize: 12)),
                Text(price, style: const TextStyle(color: Color(0xFF00DDAA), fontWeight: FontWeight.bold, fontSize: 16)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // CHỈNH SỬA HÀM NÀY ĐỂ LIÊN KẾT ĐẾN DETAIL
  Widget _buildGuideCard(BuildContext context, String name, String location, String imgPath) {
    return GestureDetector(
      onTap: () {
        // Lệnh chuyển trang
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const GuideDetailScreen()),
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: Image.asset(
                imgPath,
                fit: BoxFit.cover,
                width: double.infinity,
                errorBuilder: (context, error, stackTrace) => Container(
                  color: Colors.grey[300], child: const Icon(Icons.person),
                ),
              ),
            ),
          ),
          const SizedBox(height: 5),
          Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
          Row(
            children: [
              const Icon(Icons.location_on, size: 12, color: Color(0xFF00DDAA)),
              Text(location, style: const TextStyle(color: Colors.grey, fontSize: 10)),
            ],
          ),
        ],
      ),
    );
  }
}