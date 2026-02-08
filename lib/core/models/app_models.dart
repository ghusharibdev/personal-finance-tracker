import 'package:cloud_firestore/cloud_firestore.dart' as firestore;
import 'package:flutter/material.dart';

enum TransactionType { income, expense }

enum AuthStatus { authenticated, unauthenticated, loading }

enum MessageType { text, suggestion, insight }

class UserProfile {
  final String uid;
  final String email;
  final String? displayName;
  final String? photoURL;
  final DateTime createdAt;
  final DateTime? lastLogin;
  final double monthlyBudget;
  final List<String> financialGoals;

  UserProfile({
    required this.uid,
    required this.email,
    this.displayName,
    this.photoURL,
    required this.createdAt,
    this.lastLogin,
    this.monthlyBudget = 0.0,
    this.financialGoals = const [],
  });

  factory UserProfile.fromFirestore(firestore.DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserProfile(
      uid: doc.id,
      email: data['email'],
      displayName: data['displayName'],
      photoURL: data['photoURL'],
      createdAt: (data['createdAt'] as firestore.Timestamp).toDate(),
      lastLogin: data['lastLogin'] != null
          ? (data['lastLogin'] as firestore.Timestamp).toDate()
          : null,
      monthlyBudget: (data['monthlyBudget'] as num?)?.toDouble() ?? 0.0,
      financialGoals: List<String>.from(data['financialGoals'] ?? []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'displayName': displayName,
      'photoURL': photoURL,
      'createdAt': firestore.Timestamp.fromDate(createdAt),
      'lastLogin':
          lastLogin != null ? firestore.Timestamp.fromDate(lastLogin!) : null,
      'monthlyBudget': monthlyBudget,
      'financialGoals': financialGoals,
    };
  }
}

class Transaction {
  final String? id;
  final String title;
  final double amount;
  final TransactionType type;
  final String category;
  final DateTime date;
  final String userId;
  final String? description;
  final String? receiptURL;
  final bool isRecurring;
  final String? recurrencePattern;

  Transaction({
    this.id,
    required this.title,
    required this.amount,
    required this.type,
    required this.category,
    required this.date,
    required this.userId,
    this.description,
    this.receiptURL,
    this.isRecurring = false,
    this.recurrencePattern,
  });

  factory Transaction.fromFirestore(firestore.DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Transaction(
      id: doc.id,
      title: data['title'],
      amount: (data['amount'] as num).toDouble(),
      type: data['type'] == 'income'
          ? TransactionType.income
          : TransactionType.expense,
      category: data['category'],
      date: (data['date'] as firestore.Timestamp).toDate(),
      userId: data['userId'],
      description: data['description'],
      receiptURL: data['receiptURL'],
      isRecurring: data['isRecurring'] ?? false,
      recurrencePattern: data['recurrencePattern'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'amount': amount,
      'type': type.name,
      'category': category,
      'date': firestore.Timestamp.fromDate(date),
      'userId': userId,
      'description': description,
      'receiptURL': receiptURL,
      'isRecurring': isRecurring,
      'recurrencePattern': recurrencePattern,
    };
  }
}

class BudgetCategory {
  final String id;
  final String name;
  final double allocatedAmount;
  final double spentAmount;
  final Color color;

  BudgetCategory({
    required this.id,
    required this.name,
    required this.allocatedAmount,
    required this.spentAmount,
    required this.color,
  });
}

class FinancialGoal {
  final String id;
  final String title;
  final String description;
  final double targetAmount;
  final double currentAmount;
  final DateTime targetDate;
  final String category;
  final bool isCompleted;

  FinancialGoal({
    required this.id,
    required this.title,
    required this.description,
    required this.targetAmount,
    required this.currentAmount,
    required this.targetDate,
    required this.category,
    this.isCompleted = false,
  });

  double get progressPercentage =>
      targetAmount > 0 ? (currentAmount / targetAmount) * 100 : 0;
  int get daysRemaining => targetDate.difference(DateTime.now()).inDays;
}

class ChatMessage {
  final String id;
  final String text;
  final bool isUser;
  final DateTime timestamp;
  final MessageType type;

  ChatMessage({
    required this.id,
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.type = MessageType.text,
  });
}
