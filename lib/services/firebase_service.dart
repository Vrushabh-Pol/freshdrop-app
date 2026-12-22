import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import '../firebase_options.dart';

/// Unified 100% FREE Firebase backend service (Firebase Auth + Cloud Firestore).
/// Zero PHP, zero MySQL required!
/// Gracefully falls back to built-in Demo Mode if firebase_options.dart has not
/// yet been populated via `flutterfire configure`.
class FirebaseService {
  bool ready = false;
  String? initError;

  FirebaseAuth get auth => FirebaseAuth.instance;
  FirebaseFirestore get db => FirebaseFirestore.instance;
  User? get currentUser => ready ? auth.currentUser : null;
  String? get uid => currentUser?.uid;

  Future<bool> initialize() async {
    if (!DefaultFirebaseOptions.isConfigured) {
      ready = false;
      return false;
    }
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        );
      }
      ready = true;
      return true;
    } catch (e) {
      initError = e.toString();
      ready = false;
      debugPrint('Firebase init skipped (Demo Mode active): $e');
      return false;
    }
  }

  /// Sign in with Email & Password via Firebase Auth.
  Future<UserCredential> signInEmail(String email, String password) =>
      auth.signInWithEmailAndPassword(email: email.trim(), password: password);

  /// Register a Customer account. Phone number is isolated in `users_private/{uid}`
  /// so Delivery Boys & other customers can NEVER read it!
  Future<UserCredential> registerCustomer({
    required String name,
    required String email,
    required String password,
    String phone = '',
  }) async {
    final cred = await auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final id = cred.user!.uid;
    await db.collection('users').doc(id).set({
      'name': name.trim(),
      'email': email.trim(),
      'role': 'customer',
      'walletBalance': 0.0,
      'jarsHeld': 0,
      'loyaltyPoints': 0,
      'createdAt': FieldValue.serverTimestamp(),
    });
    if (phone.trim().isNotEmpty) {
      // Strictly isolated: readable ONLY by owner & Admin (enforced by firestore.rules)
      await db.collection('users_private').doc(id).set({
        'phone': phone.trim(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }
    return cred;
  }

  Future<void> sendPasswordReset(String email) =>
      auth.sendPasswordResetEmail(email: email.trim());

  Future<String> fetchUserRole(String userId) async {
    final doc = await db.collection('users').doc(userId).get();
    return (doc.data()?['role'] ?? 'customer').toString();
  }

  Future<void> signOut() async {
    if (ready) await auth.signOut();
  }

  /// Create a Jar/Bottle Order in Cloud Firestore (NO phone numbers stored on order doc!).
  Future<String> createOrder(Map<String, dynamic> data) async {
    final ref = await db.collection('orders').add({
      ...data,
      'customerId': uid ?? 'demo-customer',
      'createdAt': FieldValue.serverTimestamp(),
    });
    return ref.id;
  }

  Future<void> updateOrderStatus(String orderId, String status, {int? empties}) async {
    await db.collection('orders').doc(orderId).update({
      'status': status,
      'emptiesCollected': ?empties,
      if (status == 'delivered') 'deliveredAt': FieldValue.serverTimestamp(),
    });
  }

  /// Create a Water Tanker Booking in Cloud Firestore.
  Future<String> createTankerBooking(Map<String, dynamic> data) async {
    final ref = await db.collection('tanker_bookings').add({
      ...data,
      'customerId': uid ?? 'demo-customer',
      'createdAt': FieldValue.serverTimestamp(),
    });
    return ref.id;
  }

  /// Broadcast live driver/tanker GPS coordinates to Firestore (updates Customer & Admin maps live!).
  Future<void> updateRiderLocation({
    required String riderId,
    required double lat,
    required double lng,
    String? activeOrderId,
    String? activeTankerId,
  }) async {
    if (!ready) return;
    await db.collection('riders').doc(riderId).set({
      'lat': lat,
      'lng': lng,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
    if (activeOrderId != null) {
      await db.collection('orders').doc(activeOrderId).update({
        'riderLat': lat,
        'riderLng': lng,
      });
    }
    if (activeTankerId != null) {
      await db.collection('tanker_bookings').doc(activeTankerId).update({
        'driverLat': lat,
        'driverLng': lng,
      });
    }
  }

  /// Privacy-masked real-time chat message in Firestore (auto-redacts 10-digit phone numbers).
  Future<void> sendMaskedChat({
    required String chatKey,
    required String senderRole,
    required String text,
  }) async {
    if (!ready) return;
    final clean = text.replaceAll(
      RegExp(r'(?<!\d)(?:\+91[\s-]?)?[6-9]\d{9}(?!\d)'),
      '[number hidden]',
    );
    await db.collection('chats').doc(chatKey).collection('messages').add({
      'senderRole': senderRole,
      'senderId': uid ?? senderRole,
      'text': clean,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> streamChat(String chatKey) => db
      .collection('chats')
      .doc(chatKey)
      .collection('messages')
      .orderBy('createdAt', descending: false)
      .limit(100)
      .snapshots();

  /// Publish daily RO plant TDS reading & log history.
  Future<void> publishTds(int tdsValue, {double ph = 7.2}) async {
    if (!ready) return;
    final today = DateTime.now().toIso8601String().substring(0, 10);
    await db.collection('settings').doc('water_quality').set({
      'tdsValue': tdsValue,
      'phValue': ph,
      'testDate': today,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
    await db.collection('tds_history').doc(today).set({
      'testDate': today,
      'tdsValue': tdsValue,
      'phValue': ph,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> logHydration(int ml) async {
    if (!ready || uid == null) return;
    final today = DateTime.now().toIso8601String().substring(0, 10);
    await db.collection('hydration_logs').doc(uid).collection('entries').add({
      'date': today,
      'amountMl': ml,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> recordCallAudit({
    required String refLabel,
    required String summary,
  }) async {
    if (!ready) return;
    await db.collection('call_audit_logs').add({
      'ref': refLabel,
      'summary': summary,
      'numbersMasked': true,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// One-click seed of products, tanker sizes & initial TDS into an empty Firestore DB.
  Future<void> seedInitialCatalog() async {
    if (!ready) return;
    final batch = db.batch();
    final prodCol = db.collection('products');
    batch.set(prodCol.doc('1'), {
      'name': '20L Water Jar', 'category': '20L Jar', 'waterType': 'RO',
      'price': 40, 'deposit': 150, 'isReturnable': true, 'stock': 200,
      'minerals': 'TDS 80-120 ppm · pH 7.2', 'isActive': true,
    });
    batch.set(prodCol.doc('2'), {
      'name': '50L Water Can', 'category': '50L Can', 'waterType': 'RO',
      'price': 90, 'deposit': 300, 'isReturnable': true, 'stock': 60,
      'minerals': 'TDS 80-120 ppm · Event Ready', 'isActive': true,
    });
    batch.set(prodCol.doc('3'), {
      'name': '1L Mineral Bottle', 'category': '1L Bottle', 'waterType': 'Mineral',
      'price': 20, 'deposit': 0, 'isReturnable': false, 'stock': 500,
      'offerBuy': 2, 'offerFree': 1, 'minerals': 'TDS 100-150 ppm · pH 7.4', 'isActive': true,
    });
    batch.set(prodCol.doc('4'), {
      'name': '2L Mineral Bottle', 'category': '2L Bottle', 'waterType': 'Mineral',
      'price': 30, 'deposit': 0, 'isReturnable': false, 'stock': 300,
      'minerals': 'TDS 100-150 ppm · pH 7.4', 'isActive': true,
    });
    batch.set(prodCol.doc('5'), {
      'name': '20L Alkaline Jar', 'category': '20L Jar', 'waterType': 'Alkaline',
      'price': 70, 'deposit': 150, 'isReturnable': true, 'stock': 40,
      'minerals': 'TDS 120-160 ppm · pH 8.5', 'isActive': true,
    });
    batch.set(prodCol.doc('6'), {
      'name': '20L Chilled Jar', 'category': '20L Jar', 'waterType': 'Chilled',
      'price': 60, 'deposit': 200, 'isReturnable': true, 'stock': 25,
      'isChilled': true, 'minerals': 'Insulated chilled RO · pH 7.2', 'isActive': true,
    });

    final tkCol = db.collection('tanker_types');
    batch.set(tkCol.doc('1'), {
      'name': '2000L Drinking Tanker', 'capacityLiters': 2000, 'category': 'drinking',
      'basePrice': 900, 'pricePerKm': 25, 'hoseFreeMeters': 20, 'extraHosePer10m': 120, 'urgentFee': 250,
    });
    batch.set(tkCol.doc('2'), {
      'name': '5000L Drinking Tanker', 'capacityLiters': 5000, 'category': 'drinking',
      'basePrice': 1600, 'pricePerKm': 30, 'hoseFreeMeters': 25, 'extraHosePer10m': 150, 'urgentFee': 350,
    });
    batch.set(tkCol.doc('3'), {
      'name': '10000L Society Tanker', 'capacityLiters': 10000, 'category': 'domestic',
      'basePrice': 2400, 'pricePerKm': 35, 'hoseFreeMeters': 30, 'extraHosePer10m': 180, 'urgentFee': 500,
    });
    batch.set(tkCol.doc('4'), {
      'name': '12000L Jumbo Bulk Tanker', 'capacityLiters': 12000, 'category': 'construction',
      'basePrice': 2600, 'pricePerKm': 40, 'hoseFreeMeters': 35, 'extraHosePer10m': 200, 'urgentFee': 600,
    });

    batch.set(db.collection('settings').doc('water_quality'), {
      'tdsValue': 92,
      'phValue': 7.2,
      'testDate': DateTime.now().toIso8601String().substring(0, 10),
    });
    await batch.commit();
  }
}
