import 'package:cloud_firestore/cloud_firestore.dart' as firestore;
import '../models/app_models.dart';

class TransactionService {
  final firestore.FirebaseFirestore _firestore =
      firestore.FirebaseFirestore.instance;

  Stream<List<Transaction>> getTransactions(String userId) {
    try {
      return _firestore
          .collection('transactions')
          .where('userId', isEqualTo: userId)
          .orderBy('date', descending: true)
          .snapshots()
          .asyncMap((snapshot) {
        final transactions = snapshot.docs
            .map((doc) {
              try {
                return Transaction.fromFirestore(doc);
              } catch (e) {
                return null;
              }
            })
            .where((transaction) => transaction != null)
            .cast<Transaction>()
            .toList();
        return transactions;
      }).handleError((error) {
        return <Transaction>[];
      });
    } catch (e) {
      return Stream.value([]);
    }
  }

  Future<String> addTransaction(Transaction transaction) async {
    try {
      final docRef = await _firestore.collection('transactions').add({
        ...transaction.toMap(),
        'createdAt': firestore.FieldValue.serverTimestamp(),
      });
      return docRef.id;
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateTransaction(String id, Transaction transaction) async {
    await _firestore
        .collection('transactions')
        .doc(id)
        .update(transaction.toMap());
  }

  Future<void> deleteTransaction(String id) async {
    await _firestore.collection('transactions').doc(id).delete();
  }

  Future<List<Transaction>> getTransactionsByDateRange(
      String userId, DateTime start, DateTime end) async {
    try {
      final query = _firestore
          .collection('transactions')
          .where('userId', isEqualTo: userId)
          .where('date',
              isGreaterThanOrEqualTo: firestore.Timestamp.fromDate(start))
          .where('date',
              isLessThanOrEqualTo: firestore.Timestamp.fromDate(end));

      final snapshot = await query.get();

      return snapshot.docs
          .map((doc) => Transaction.fromFirestore(doc))
          .toList();
    } catch (e) {
      try {
        final allSnapshot = await _firestore
            .collection('transactions')
            .where('userId', isEqualTo: userId)
            .get();

        final allTransactions = allSnapshot.docs
            .map((doc) => Transaction.fromFirestore(doc))
            .toList();

        return allTransactions
            .where((t) => t.date.isAfter(start) && t.date.isBefore(end))
            .toList();
      } catch (fallbackError) {
        return [];
      }
    }
  }

  Future<Map<String, double>> getCategorySpending(
      String userId, DateTime start, DateTime end) async {
    final transactions = await getTransactionsByDateRange(userId, start, end);
    final Map<String, double> categorySpending = {};

    for (final transaction in transactions) {
      if (transaction.type == TransactionType.expense) {
        categorySpending[transaction.category] =
            (categorySpending[transaction.category] ?? 0) + transaction.amount;
      }
    }

    return categorySpending;
  }
}
