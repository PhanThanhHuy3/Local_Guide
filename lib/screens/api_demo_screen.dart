import 'package:flutter/material.dart';

import '../services/firestore_api_service.dart';

class ApiDemoScreen extends StatefulWidget {
  const ApiDemoScreen({super.key});

  @override
  State<ApiDemoScreen> createState() => _ApiDemoScreenState();
}

class _ApiDemoScreenState extends State<ApiDemoScreen> {
  final _api = FirestoreApiService();

  final _userIdCtrl = TextEditingController();
  final _tripIdCtrl = TextEditingController();
  final _userNameCtrl = TextEditingController(text: 'Nguyen Van A');
  final _userEmailCtrl = TextEditingController(text: 'a@gmail.com');
  final _guideNameCtrl = TextEditingController(text: 'Tuan Tran');
  final _guideCityCtrl = TextEditingController(text: 'Da Nang');
  final _guideRatingCtrl = TextEditingController(text: '4.8');
  final _tripCityCtrl = TextEditingController(text: 'Da Nang');
  final _tripTravelersCtrl = TextEditingController(text: '2');
  final _topLimitCtrl = TextEditingController(text: '5');

  bool _busy = false;
  final List<String> _logs = [];

  @override
  void dispose() {
    _userIdCtrl.dispose();
    _tripIdCtrl.dispose();
    _userNameCtrl.dispose();
    _userEmailCtrl.dispose();
    _guideNameCtrl.dispose();
    _guideCityCtrl.dispose();
    _guideRatingCtrl.dispose();
    _tripCityCtrl.dispose();
    _tripTravelersCtrl.dispose();
    _topLimitCtrl.dispose();
    super.dispose();
  }

  void _log(String message) {
    setState(() {
      _logs.insert(0, '${DateTime.now().toIso8601String()}  $message');
    });
  }

  Future<void> _run(Future<void> Function() fn) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await fn();
    } catch (e) {
      _log('ERROR: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  int? _toInt(String text) => int.tryParse(text.trim());
  double? _toDouble(String text) => double.tryParse(text.trim());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Firestore API Demo (10 API)'),
        actions: [
          IconButton(
            tooltip: 'Xóa log',
            onPressed: _busy
                ? null
                : () => setState(() {
                      _logs.clear();
                    }),
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
      body: AbsorbPointer(
        absorbing: _busy,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (_busy)
              const Padding(
                padding: EdgeInsets.only(bottom: 12),
                child: LinearProgressIndicator(),
              ),

            _section(
              title: 'Users (API 1-4)',
              child: Column(
                children: [
                  _field(_userNameCtrl, label: 'name'),
                  const SizedBox(height: 8),
                  _field(_userEmailCtrl, label: 'email'),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(child: _field(_userIdCtrl, label: 'userId (dùng cho Get/Update/Delete)')),
                      const SizedBox(width: 8),
                      _btn(
                        'Create User',
                        () => _run(() async {
                          final id = await _api.createUser({
                            'name': _userNameCtrl.text.trim(),
                            'email': _userEmailCtrl.text.trim(),
                          });
                          _userIdCtrl.text = id;
                          _log('CreateUser -> userId=$id');
                        }),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _btn(
                        'Get User',
                        () => _run(() async {
                          final id = _userIdCtrl.text.trim();
                          if (id.isEmpty) throw Exception('Nhập userId');
                          final data = await _api.getUserById(id);
                          _log('GetUser($id) -> ${data ?? 'null'}');
                        }),
                      ),
                      _btn(
                        'Update User',
                        () => _run(() async {
                          final id = _userIdCtrl.text.trim();
                          if (id.isEmpty) throw Exception('Nhập userId');
                          await _api.updateUser(id, {
                            'name': _userNameCtrl.text.trim(),
                            'email': _userEmailCtrl.text.trim(),
                          });
                          _log('UpdateUser($id) -> OK');
                        }),
                      ),
                      _btn(
                        'Delete User',
                        () => _run(() async {
                          final id = _userIdCtrl.text.trim();
                          if (id.isEmpty) throw Exception('Nhập userId');
                          await _api.deleteUser(id);
                          _log('DeleteUser($id) -> OK');
                        }),
                        tone: _Tone.danger,
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            _section(
              title: 'Guides (API 5-7)',
              child: Column(
                children: [
                  _field(_guideNameCtrl, label: 'name'),
                  const SizedBox(height: 8),
                  _field(_guideCityCtrl, label: 'city'),
                  const SizedBox(height: 8),
                  _field(_guideRatingCtrl, label: 'rating (number)'),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _btn(
                        'Create Guide',
                        () => _run(() async {
                          final rating = _toDouble(_guideRatingCtrl.text);
                          if (rating == null) throw Exception('rating phải là số');
                          final id = await _api.createGuide({
                            'name': _guideNameCtrl.text.trim(),
                            'city': _guideCityCtrl.text.trim(),
                            'rating': rating,
                          });
                          _log('CreateGuide -> guideId=$id');
                        }),
                      ),
                      _btn(
                        'Get All Guides',
                        () => _run(() async {
                          final guides = await _api.getAllGuides();
                          _log('GetAllGuides -> count=${guides.length}');
                          if (guides.isNotEmpty) _log('FirstGuide -> ${guides.first}');
                        }),
                      ),
                      Row(
                        children: [
                          Expanded(child: _field(_topLimitCtrl, label: 'Top limit')),
                          const SizedBox(width: 8),
                          _btn(
                            'Get Top Guides',
                            () => _run(() async {
                              final limit = _toInt(_topLimitCtrl.text) ?? 5;
                              final guides = await _api.getTopGuides(limit: limit);
                              _log('GetTopGuides(limit=$limit) -> count=${guides.length}');
                              for (final g in guides.take(3)) {
                                _log('TopGuide -> $g');
                              }
                            }),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            _section(
              title: 'Trips (API 8-10)',
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(child: _field(_tripCityCtrl, label: 'city')),
                      const SizedBox(width: 8),
                      Expanded(child: _field(_tripTravelersCtrl, label: 'travelers (number)')),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(child: _field(_tripIdCtrl, label: 'tripId (dùng cho Delete)')),
                      const SizedBox(width: 8),
                      _btn(
                        'Create Trip',
                        () => _run(() async {
                          final userId = _userIdCtrl.text.trim();
                          if (userId.isEmpty) {
                            throw Exception('Nhập userId (tạo user trước hoặc seed)');
                          }
                          final travelers = _toInt(_tripTravelersCtrl.text);
                          if (travelers == null) throw Exception('travelers phải là số nguyên');
                          final tripId = await _api.createTrip({
                            'userId': userId,
                            'city': _tripCityCtrl.text.trim(),
                            'travelers': travelers,
                          });
                          _tripIdCtrl.text = tripId;
                          _log('CreateTrip -> tripId=$tripId');
                        }),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _btn(
                        'Get Trips By User',
                        () => _run(() async {
                          final userId = _userIdCtrl.text.trim();
                          if (userId.isEmpty) throw Exception('Nhập userId');
                          final trips = await _api.getTripsByUserId(userId);
                          _log('GetTripsByUserId($userId) -> count=${trips.length}');
                          if (trips.isNotEmpty) {
                            _log('LatestTrip -> ${trips.first}');
                          }
                        }),
                      ),
                      _btn(
                        'Delete Trip',
                        () => _run(() async {
                          final tripId = _tripIdCtrl.text.trim();
                          if (tripId.isEmpty) throw Exception('Nhập tripId');
                          await _api.deleteTrip(tripId);
                          _log('DeleteTrip($tripId) -> OK');
                        }),
                        tone: _Tone.danger,
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            _section(
              title: 'Logs',
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF6F7F9),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: _logs.isEmpty
                    ? const Text('Chưa có thao tác nào.')
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: _logs
                            .take(30)
                            .map((e) => Padding(
                                  padding: const EdgeInsets.only(bottom: 6),
                                  child: Text(
                                    e,
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                ))
                            .toList(),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _section({required String title, required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _field(TextEditingController controller, {required String label}) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        isDense: true,
      ),
    );
  }

  Widget _btn(String text, VoidCallback onPressed, { _Tone tone = _Tone.normal }) {
    final bg = switch (tone) {
      _Tone.normal => const Color(0xFF00DDAA),
      _Tone.danger => Colors.red,
    };
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: bg,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      child: Text(text),
    );
  }
}

enum _Tone { normal, danger }
