import 'package:cloud_firestore/cloud_firestore.dart';

class SeedDataService {
  SeedDataService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  Future<void> seedDemoData() async {
    final existingUsers = await _firestore.collection('users').limit(1).get();
    if (existingUsers.docs.isNotEmpty) {
      return;
    }

    final userRef = await _firestore.collection('users').add({
      'name': 'Nguyen Van A',
      'email': 'a@gmail.com',
      'phone': '0901234567',
      'createdAt': FieldValue.serverTimestamp(),
    });

    final guideRef = await _firestore.collection('guides').add({
      'name': 'Tuan Tran',
      'city': 'Da Nang',
      'rating': 4.8,
      'pricePerDay': 400,
      'createdAt': FieldValue.serverTimestamp(),
    });

    await _firestore.collection('guides').add({
      'name': 'Linh Hana',
      'city': 'Da Nang',
      'rating': 4.6,
      'pricePerDay': 350,
      'createdAt': FieldValue.serverTimestamp(),
    });

    await _firestore.collection('trips').add({
      'userId': userRef.id,
      'guideId': guideRef.id,
      'city': 'Da Nang',
      'travelers': 2,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}
