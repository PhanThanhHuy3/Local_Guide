import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'guide_detail_screen.dart'; // ĐẢM BẢO BẠN ĐÃ IMPORT FILE NÀY
import 'login_screen.dart';
import '../services/firestore_api_service.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final _api = FirestoreApiService();
  String? _currentUserId;
  bool _loadingGuides = true;
  List<Map<String, dynamic>> _topGuides = [];

  final _fallbackGuides = const [
    {
      'id': 'local_1',
      'name': 'Tuan Tran',
      'city': 'Danang, Vietnam',
      'rating': 4.8,
      'image': 'assets/images/tuan_tran.jpg',
    },
    {
      'id': 'local_2',
      'name': 'Emmy',
      'city': 'Hanoi, Vietnam',
      'rating': 4.7,
      'image': 'assets/images/emmy.jpg',
    },
    {
      'id': 'local_3',
      'name': 'Linh Hana',
      'city': 'Danang, Vietnam',
      'rating': 4.6,
      'image': 'assets/images/linh_hana.webp',
    },
    {
      'id': 'local_4',
      'name': 'Khai Ho',
      'city': 'Ho Chi Minh, Vietnam',
      'rating': 4.5,
      'image': 'assets/images/khai_ho.jpg',
    },
  ];

  @override
  void initState() {
    super.initState();
    _loadCurrentUserAndGuides();
  }

  Future<void> _loadCurrentUserAndGuides() async {
    final prefs = await SharedPreferences.getInstance();
    _currentUserId = prefs.getString('current_user_id');
    await _loadTopGuides();
  }

  Future<void> _loadTopGuides() async {
    try {
      final guides = await _api.getTopGuides(limit: 4);
      if (!mounted) return;
      setState(() {
        _topGuides = guides;
      });
    } catch (_) {
      // Keep fallback UI data if Firestore query fails.
    } finally {
      if (mounted) {
        setState(() {
          _loadingGuides = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final guidesToShow = _topGuides.isNotEmpty ? _topGuides : _fallbackGuides;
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
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Row(
                              children: [
                                Icon(Icons.location_on, color: Colors.white, size: 16),
                                Text(' Da Nang', style: TextStyle(color: Colors.white)),
                              ],
                            ),
                            Row(
                              children: [
                                IconButton(
                                  onPressed: () => _showMyTripsDialog(context),
                                  icon: const Icon(Icons.history, color: Colors.white),
                                  tooltip: 'Chuyến đi của tôi',
                                ),
                                IconButton(
                                  onPressed: () => _showLogoutDialog(context),
                                  icon: const Icon(Icons.logout, color: Colors.white),
                                  tooltip: 'Đăng xuất',
                                ),
                              ],
                            ),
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
              child: _loadingGuides
                  ? const Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  : GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: guidesToShow.length,
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 20,
                        crossAxisSpacing: 20,
                        childAspectRatio: 0.8,
                      ),
                      itemBuilder: (context, index) {
                        final guide = guidesToShow[index];
                        return _buildGuideCard(
                          context: context,
                          guide: guide,
                          fallbackImage: _fallbackGuides[index % _fallbackGuides.length]['image']! as String,
                        );
                      },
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

  void _showLogoutDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Đăng xuất'),
        content: const Text('Bạn có chắc muốn đăng xuất không?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              _logout(context);
            },
            child: const Text('Đăng xuất'),
          ),
        ],
      ),
    );
  }

  Future<void> _logout(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('current_user_id');
    await prefs.remove('current_user_email');
    if (!context.mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  Future<void> _showMyTripsDialog(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    _currentUserId = prefs.getString('current_user_id');

    if (_currentUserId == null || _currentUserId!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Bạn cần đăng nhập lại để xem chuyến đi.')),
      );
      return;
    }

    try {
      final trips = await _api.getTripsByUserId(_currentUserId!);
      if (!context.mounted) return;
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        builder: (sheetContext) {
          if (trips.isEmpty) {
            return const SizedBox(
              height: 220,
              child: Center(child: Text('Bạn chưa có chuyến đi nào.')),
            );
          }
          return SizedBox(
            height: 420,
            child: ListView.builder(
              itemCount: trips.length,
              itemBuilder: (context, index) {
                final trip = trips[index];
                final tripId = trip['id']?.toString() ?? '';
                final city = trip['city']?.toString() ?? 'Unknown city';
                final guide = trip['guideName']?.toString() ?? 'Guide';
                return Dismissible(
                  key: ValueKey(tripId),
                  background: Container(
                    color: Colors.red,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 16),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  direction: DismissDirection.endToStart,
                  onDismissed: (_) async {
                    if (tripId.isNotEmpty) {
                      await _api.deleteTrip(tripId);
                    }
                  },
                  child: ListTile(
                    title: Text(city),
                    subtitle: Text('Guide: $guide'),
                  ),
                );
              },
            ),
          );
        },
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Không tải được chuyến đi: $e')),
      );
    }
  }

  // CHỈNH SỬA HÀM NÀY ĐỂ LIÊN KẾT ĐẾN DETAIL
  Widget _buildGuideCard({
    required BuildContext context,
    required Map<String, dynamic> guide,
    required String fallbackImage,
  }) {
    final name = guide['name']?.toString() ?? 'Unknown';
    final location = guide['city']?.toString() ?? 'Vietnam';
    final image = guide['image']?.toString() ?? fallbackImage;
    final rating = (guide['rating'] as num?)?.toDouble() ?? 4.5;
    final id = guide['id']?.toString() ?? '';
    return GestureDetector(
      onTap: () {
        // Lệnh chuyển trang
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => GuideDetailScreen(
              guideId: id,
              guideName: name,
              guideCity: location,
              guideImage: image,
              guideRating: rating,
            ),
          ),
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: Image.asset(
                image,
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