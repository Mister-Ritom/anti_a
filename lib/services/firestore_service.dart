import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';


class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Collection reference
  CollectionReference get _users => _db.collection('users');

  String? get _uid => _auth.currentUser?.uid;

  // Add Transaction
  Future<void> addTransaction({
    required double amount,
    required String category,
    String? subCategory,
    bool isImpulseSave = false,
    bool isIncome = false,
    String? description,
  }) async {
    if (_uid == null) return;
    try {
      await _users.doc(_uid).collection('transactions').add({
        'amount': amount,
        'category': category,
        'subCategory': subCategory,
        'isImpulseSave': isImpulseSave,
        'isIncome': isIncome,
        'description': description ?? '',
        'timestamp': FieldValue.serverTimestamp(),
      });
    } catch (e, stack) {
      FirebaseCrashlytics.instance.recordError(e, stack);
      rethrow;
    }
  }

  // Stream Transactions
  Stream<QuerySnapshot> streamTransactions() {
    if (_uid == null) return const Stream.empty();
    return _users
        .doc(_uid)
        .collection('transactions')
        .orderBy('timestamp', descending: true)
        .snapshots();
  }

  // Delete Transaction
  Future<void> deleteTransaction(String id) async {
     if (_uid == null) return;
     try {
       await _users.doc(_uid).collection('transactions').doc(id).delete();
     } catch (e, stack) {
       FirebaseCrashlytics.instance.recordError(e, stack);
     }
  }
}
