import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import '../models/app_models.dart';

class AIService {
  static const String proxyUrl = 'https://corsproxy.io/?';
  static const String baseUrl = 'https://finance-tracker-woqc.onrender.com';

  static String _buildProxyUrl(String url) {
    return '$proxyUrl${Uri.encodeComponent(url)}';
  }

  static Future<List<Map<String, dynamic>>> hybridSearch(
    String query,
    List<Transaction> transactions,
    String userId, {
    Map<String, dynamic>? filters,
  }) async {
    return [];
  }

  static List<Transaction> performKeywordSearch(
    String query,
    List<Transaction> transactions,
  ) {
    if (query.isEmpty) return transactions;

    final searchTerms = query
        .toLowerCase()
        .split(' ')
        .where((term) => term.isNotEmpty)
        .toList();

    return transactions.where((transaction) {
      final title = transaction.title.toLowerCase();
      final titleMatch = searchTerms.any((term) => title.contains(term));

      final category = transaction.category.toLowerCase();
      final categoryMatch = searchTerms.any((term) => category.contains(term));

      final description = (transaction.description ?? '').toLowerCase();
      final descriptionMatch =
          searchTerms.any((term) => description.contains(term));

      final amount = transaction.amount.toString();
      final amountMatch = searchTerms.any((term) => amount.contains(term));

      return titleMatch || categoryMatch || descriptionMatch || amountMatch;
    }).toList();
  }

  static Future<String> chatAboutTransactions(
    String question,
    List<Transaction> transactions,
    String userId,
  ) async {
    try {
      if (question.isEmpty) {
        return 'Please provide a question about your transactions.';
      }

      final formattedTransactions = transactions.map((tx) {
        return {
          'id': tx.id ?? '',
          'title': tx.title,
          'description': tx.description ?? '',
          'amount': tx.amount,
          'category': tx.category,
          'type': tx.type.name,
          'date': tx.date.toIso8601String(),
          'isRecurring': tx.isRecurring,
          'recurrencePattern': tx.recurrencePattern ?? '',
        };
      }).toList();

      final requestBody = {
        'question': question,
        'transactions': formattedTransactions,
        'userId': userId,
        'timestamp': DateTime.now().toIso8601String(),
      };

      final response = await http
          .post(
            Uri.parse(_buildProxyUrl('$baseUrl/chat')),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: json.encode(requestBody),
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data.containsKey('response')) {
          final responseText = data['response'] as String?;
          if (responseText != null && responseText.isNotEmpty) {
            return _cleanResponse(responseText);
          }
        } else if (data.containsKey('answer')) {
          final answerText = data['answer'] as String?;
          if (answerText != null && answerText.isNotEmpty) {
            return _cleanResponse(answerText);
          }
        } else if (data.containsKey('text')) {
          final text = data['text'] as String?;
          if (text != null && text.isNotEmpty) {
            return _cleanResponse(text);
          }
        } else if (data is String) {
          return _cleanResponse(data);
        }

        return _generateFallbackResponse(question, transactions);
      } else {
        return _generateFallbackResponse(question, transactions);
      }
    } catch (e) {
      return _generateFallbackResponse(question, transactions);
    }
  }

  static String _generateFallbackResponse(
      String question, List<Transaction> transactions) {
    if (transactions.isEmpty) {
      return "I don't see any transactions in your history yet. Add some transactions first, then I can help you analyze them!";
    }

    final questionLower = question.toLowerCase();

    if (questionLower.contains('spend') || questionLower.contains('expense')) {
      return _analyzeSpending(transactions);
    } else if (questionLower.contains('income') ||
        questionLower.contains('earn')) {
      return _analyzeIncome(transactions);
    } else if (questionLower.contains('category') ||
        questionLower.contains('where')) {
      return _analyzeCategories(transactions);
    } else if (questionLower.contains('month') ||
        questionLower.contains('this month')) {
      return _analyzeThisMonth(transactions);
    } else if (questionLower.contains('save') ||
        questionLower.contains('budget')) {
      return _provideSavingsTips(transactions);
    }

    return "I can see you have ${transactions.length} transactions. "
        "You can ask me about your spending patterns, income sources, "
        "or specific categories.";
  }

  static String _analyzeSpending(List<Transaction> transactions) {
    final expenses =
        transactions.where((t) => t.type == TransactionType.expense);
    if (expenses.isEmpty) {
      return "I don't see any expense transactions in your history.";
    }

    final totalSpent = expenses.fold(0.0, (sum, t) => sum + t.amount);
    final categorySpending = <String, double>{};

    for (final tx in expenses) {
      categorySpending[tx.category] =
          (categorySpending[tx.category] ?? 0) + tx.amount;
    }

    final sortedCategories = categorySpending.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    String response =
        "You've spent a total of \$${totalSpent.toStringAsFixed(2)}.\n\n";

    if (sortedCategories.isNotEmpty) {
      response += "Top spending categories:\n";
      for (int i = 0; i < min(3, sortedCategories.length); i++) {
        final category = sortedCategories[i];
        final percentage =
            (category.value / totalSpent * 100).toStringAsFixed(1);
        response +=
            "• ${category.key}: \$${category.value.toStringAsFixed(2)} ($percentage%)\n";
      }
    }

    return response;
  }

  static String _analyzeIncome(List<Transaction> transactions) {
    final incomes = transactions.where((t) => t.type == TransactionType.income);
    if (incomes.isEmpty) {
      return "I don't see any income transactions in your history.";
    }

    final totalIncome = incomes.fold(0.0, (sum, t) => sum + t.amount);
    final categoryIncome = <String, double>{};

    for (final tx in incomes) {
      categoryIncome[tx.category] =
          (categoryIncome[tx.category] ?? 0) + tx.amount;
    }

    String response =
        "You've earned a total of \$${totalIncome.toStringAsFixed(2)}.\n\n";

    if (categoryIncome.isNotEmpty) {
      response += "Income by category:\n";
      categoryIncome.forEach((category, amount) {
        final percentage = (amount / totalIncome * 100).toStringAsFixed(1);
        response +=
            "• ${category}: \$${amount.toStringAsFixed(2)} ($percentage%)\n";
      });
    }

    return response;
  }

  static String _analyzeCategories(List<Transaction> transactions) {
    final expenses =
        transactions.where((t) => t.type == TransactionType.expense);
    if (expenses.isEmpty) {
      return "No expense transactions found to analyze categories.";
    }

    final categorySpending = <String, double>{};
    for (final tx in expenses) {
      categorySpending[tx.category] =
          (categorySpending[tx.category] ?? 0) + tx.amount;
    }

    final sortedCategories = categorySpending.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    String response = "Your spending by category:\n\n";
    for (final category in sortedCategories) {
      response += "• ${category.key}: \$${category.value.toStringAsFixed(2)}\n";
    }

    return response;
  }

  static String _analyzeThisMonth(List<Transaction> transactions) {
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    final endOfMonth = DateTime(now.year, now.month + 1, 0);

    final monthlyTransactions = transactions.where(
        (t) => t.date.isAfter(startOfMonth) && t.date.isBefore(endOfMonth));

    if (monthlyTransactions.isEmpty) {
      return "No transactions found for this month.";
    }

    final monthlyIncome = monthlyTransactions
        .where((t) => t.type == TransactionType.income)
        .fold(0.0, (sum, t) => sum + t.amount);

    final monthlyExpense = monthlyTransactions
        .where((t) => t.type == TransactionType.expense)
        .fold(0.0, (sum, t) => sum + t.amount);

    final balance = monthlyIncome - monthlyExpense;

    return "This month's summary:\n\n"
        "• Income: \$${monthlyIncome.toStringAsFixed(2)}\n"
        "• Expenses: \$${monthlyExpense.toStringAsFixed(2)}\n"
        "• Balance: \$${balance.toStringAsFixed(2)} ${balance >= 0 ? '✅' : '⚠️'}";
  }

  static String _provideSavingsTips(List<Transaction> transactions) {
    final expenses =
        transactions.where((t) => t.type == TransactionType.expense);
    if (expenses.isEmpty) {
      return "No expense data to provide savings tips.";
    }

    final categorySpending = <String, double>{};
    for (final tx in expenses) {
      categorySpending[tx.category] =
          (categorySpending[tx.category] ?? 0) + tx.amount;
    }

    final sortedCategories = categorySpending.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    String response = "Based on your spending patterns:\n\n";

    if (sortedCategories.isNotEmpty) {
      final topCategory = sortedCategories.first;
      response +=
          "1. Your highest spending is on **${topCategory.key}** (\$${topCategory.value.toStringAsFixed(2)}).\n\n";
    }

    response += "2. Try setting a monthly budget for each category.\n\n"
        "3. Review recurring subscriptions.";

    return response;
  }

  static String _cleanResponse(String text) {
    text = text
        .replaceAll('```', '')
        .replaceAll('json', '')
        .replaceAll('dart', '')
        .trim();
    if (!text.endsWith('.') && !text.endsWith('!') && !text.endsWith('?')) {
      text = '$text.';
    }
    return text;
  }
}
