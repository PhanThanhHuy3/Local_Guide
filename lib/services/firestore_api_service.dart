import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreApiService {
  FirestoreApiService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  static const String usersCollection = 'users';
  static const String guidesCollection = 'guides';
  static const String tripsCollection = 'trips';
  static const String registrationsCollection = 'registrations';

  // REGISTRATION API 1: Create registration request
  Future<String> createRegistrationRequest({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    required String country,
    required String role,
    String phone = '',
  }) async {
    final duplicatedUser = await _firestore
        .collection(usersCollection)
        .where('email', isEqualTo: email)
        .limit(1)
        .get();

    if (duplicatedUser.docs.isNotEmpty) {
      throw Exception('Email này đã có tài khoản.');
    }

    final duplicatedRequest = await _firestore
        .collection(registrationsCollection)
        .where('email', isEqualTo: email)
        .where('status', whereIn: ['pending', 'approved'])
        .limit(1)
        .get();

    if (duplicatedRequest.docs.isNotEmpty) {
      throw Exception('Email này đã có yêu cầu đăng ký.');
    }

    final otp = _generateOtpCode();
    final docRef = await _firestore.collection(registrationsCollection).add({
      'firstName': firstName,
      'lastName': lastName,
      'fullName': '$firstName $lastName',
      'email': email,
      'password': password,
      'country': country,
      'role': role,
      'phone': phone,
      'status': 'pending',
      'emailVerified': false,
      'otpCode': otp,
      'otpExpiredAt': Timestamp.fromDate(
        DateTime.now().add(const Duration(minutes: 5)),
      ),
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    return docRef.id;
  }

  // REGISTRATION API 2: Get registration by id
  Future<Map<String, dynamic>?> getRegistrationById(
    String registrationId,
  ) async {
    final doc = await _firestore
        .collection(registrationsCollection)
        .doc(registrationId)
        .get();
    if (!doc.exists) return null;
    final data = doc.data()!;
    data['id'] = doc.id;
    return data;
  }

  // REGISTRATION API 3: Get registration by email
  Future<Map<String, dynamic>?> getRegistrationByEmail(String email) async {
    final snapshot = await _firestore
        .collection(registrationsCollection)
        .where('email', isEqualTo: email)
        .limit(1)
        .get();

    if (snapshot.docs.isEmpty) return null;
    final doc = snapshot.docs.first;
    final data = doc.data();
    data['id'] = doc.id;
    return data;
  }

  // REGISTRATION API 4: List pending registrations
  Future<List<Map<String, dynamic>>> getPendingRegistrations() async {
    final snapshot = await _firestore
        .collection(registrationsCollection)
        .where('status', isEqualTo: 'pending')
        .get();

    final registrations = snapshot.docs.map((doc) {
      final data = doc.data();
      data['id'] = doc.id;
      return data;
    }).toList();

    registrations.sort((a, b) {
      final aTime = a['createdAt'];
      final bTime = b['createdAt'];
      if (aTime is Timestamp && bTime is Timestamp) {
        return bTime.compareTo(aTime);
      }
      return 0;
    });

    return registrations;
  }

  // REGISTRATION API 5: Update registration draft
  Future<void> updateRegistrationRequest(
    String registrationId,
    Map<String, dynamic> updates,
  ) async {
    await _firestore.collection(registrationsCollection).doc(registrationId).update({
      ...updates,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // REGISTRATION API 6: Verify OTP code
  Future<bool> verifyRegistrationOtp({
    required String registrationId,
    required String otpCode,
  }) async {
    final data = await getRegistrationById(registrationId);
    if (data == null) {
      throw Exception('Không tìm thấy yêu cầu đăng ký.');
    }

    final expiredAt = data['otpExpiredAt'];
    if (expiredAt is Timestamp && expiredAt.toDate().isBefore(DateTime.now())) {
      throw Exception('Mã OTP đã hết hạn.');
    }

    if (data['otpCode']?.toString() != otpCode) {
      return false;
    }

    await _firestore.collection(registrationsCollection).doc(registrationId).update({
      'emailVerified': true,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    return true;
  }

  // REGISTRATION API 7: Resend OTP code
  Future<String> resendRegistrationOtp(String registrationId) async {
    final newOtp = _generateOtpCode();
    await _firestore.collection(registrationsCollection).doc(registrationId).update({
      'otpCode': newOtp,
      'otpExpiredAt': Timestamp.fromDate(
        DateTime.now().add(const Duration(minutes: 5)),
      ),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    return newOtp;
  }

  // REGISTRATION API 8: Approve registration and create user account
  Future<String> approveRegistration(String registrationId) async {
    final registrationRef =
        _firestore.collection(registrationsCollection).doc(registrationId);
    final userRef = _firestore.collection(usersCollection).doc();

    await _firestore.runTransaction((transaction) async {
      final registrationSnapshot = await transaction.get(registrationRef);
      if (!registrationSnapshot.exists) {
        throw Exception('Yêu cầu đăng ký không tồn tại.');
      }
      final registration = registrationSnapshot.data()!;
      if (registration['status'] == 'approved') {
        throw Exception('Yêu cầu này đã được duyệt trước đó.');
      }
      if (registration['emailVerified'] != true) {
        throw Exception('Tài khoản chưa xác minh OTP.');
      }

      transaction.set(userRef, {
        'firstName': registration['firstName'],
        'lastName': registration['lastName'],
        'fullName': registration['fullName'],
        'email': registration['email'],
        'password': registration['password'],
        'country': registration['country'],
        'role': registration['role'],
        'phone': registration['phone'],
        'createdAt': FieldValue.serverTimestamp(),
      });

      transaction.update(registrationRef, {
        'status': 'approved',
        'approvedUserId': userRef.id,
        'approvedAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });

    return userRef.id;
  }

  // REGISTRATION API 9: Reject registration request
  Future<void> rejectRegistration(
    String registrationId, {
    String reason = '',
  }) async {
    await _firestore.collection(registrationsCollection).doc(registrationId).update({
      'status': 'rejected',
      'rejectReason': reason,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // REGISTRATION API 10: Delete registration request
  Future<void> deleteRegistrationRequest(String registrationId) async {
    await _firestore.collection(registrationsCollection).doc(registrationId).delete();
  }

  // AUTH API 1: Register user by email/password
  Future<String> registerUser({
    required String firstName,
    required String lastName,
    required String country,
    required String email,
    required String password,
    required String role,
  }) async {
    final duplicated = await _firestore
        .collection(usersCollection)
        .where('email', isEqualTo: email)
        .limit(1)
        .get();

    if (duplicated.docs.isNotEmpty) {
      throw Exception('Email này đã được đăng ký.');
    }

    final docRef = await _firestore.collection(usersCollection).add({
      'firstName': firstName,
      'lastName': lastName,
      'fullName': '$firstName $lastName',
      'country': country,
      'email': email,
      'password': password,
      'role': role,
      'createdAt': FieldValue.serverTimestamp(),
    });

    return docRef.id;
  }

  // AUTH API 2: Login by email/password
  Future<Map<String, dynamic>?> loginUser({
    required String email,
    required String password,
  }) async {
    final snapshot = await _firestore
        .collection(usersCollection)
        .where('email', isEqualTo: email)
        .where('password', isEqualTo: password)
        .limit(1)
        .get();

    if (snapshot.docs.isEmpty) {
      return null;
    }

    final doc = snapshot.docs.first;
    final data = doc.data();
    data['id'] = doc.id;
    return data;
  }

  // API 1: Create user document
  Future<String> createUser(Map<String, dynamic> userData) async {
    final docRef = await _firestore.collection(usersCollection).add({
      ...userData,
      'createdAt': FieldValue.serverTimestamp(),
    });
    return docRef.id;
  }

  // API 2: Get user by id
  Future<Map<String, dynamic>?> getUserById(String userId) async {
    final doc =
        await _firestore.collection(usersCollection).doc(userId).get();
    return doc.data();
  }

  // API 3: Update user profile
  Future<void> updateUser(String userId, Map<String, dynamic> updates) async {
    await _firestore.collection(usersCollection).doc(userId).update({
      ...updates,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // API 4: Delete user
  Future<void> deleteUser(String userId) async {
    await _firestore.collection(usersCollection).doc(userId).delete();
  }

  // API 5: Create guide document
  Future<String> createGuide(Map<String, dynamic> guideData) async {
    final docRef = await _firestore.collection(guidesCollection).add({
      ...guideData,
      'createdAt': FieldValue.serverTimestamp(),
    });
    return docRef.id;
  }

  // API 6: Get all guides
  Future<List<Map<String, dynamic>>> getAllGuides() async {
    final snapshot = await _firestore.collection(guidesCollection).get();
    return snapshot.docs.map((doc) {
      final data = doc.data();
      data['id'] = doc.id;
      return data;
    }).toList();
  }

  // API 7: Get top guides (order by rating)
  Future<List<Map<String, dynamic>>> getTopGuides({int limit = 5}) async {
    final snapshot = await _firestore
        .collection(guidesCollection)
        .orderBy('rating', descending: true)
        .limit(limit)
        .get();

    return snapshot.docs.map((doc) {
      final data = doc.data();
      data['id'] = doc.id;
      return data;
    }).toList();
  }

  // API 8: Create trip document
  Future<String> createTrip(Map<String, dynamic> tripData) async {
    final docRef = await _firestore.collection(tripsCollection).add({
      ...tripData,
      'createdAt': FieldValue.serverTimestamp(),
    });
    return docRef.id;
  }

  // API 9: Get trips by userId
  Future<List<Map<String, dynamic>>> getTripsByUserId(String userId) async {
    final snapshot = await _firestore
        .collection(tripsCollection)
        .where('userId', isEqualTo: userId)
        .get();

    final trips = snapshot.docs.map((doc) {
      final data = doc.data();
      data['id'] = doc.id;
      return data;
    }).toList();

    // Sort locally to avoid Firestore composite index requirement.
    trips.sort((a, b) {
      final aTime = a['createdAt'];
      final bTime = b['createdAt'];
      if (aTime is Timestamp && bTime is Timestamp) {
        return bTime.compareTo(aTime);
      }
      return 0;
    });

    return trips;
  }

  // API 10: Delete trip
  Future<void> deleteTrip(String tripId) async {
    await _firestore.collection(tripsCollection).doc(tripId).delete();
  }

  String _generateOtpCode() {
    final random = Random();
    return (100000 + random.nextInt(900000)).toString();
  }
}
