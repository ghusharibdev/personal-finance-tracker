import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../core/models/app_models.dart';
import '../../core/services/analytics_service.dart';

class AnalyticsScreen extends StatelessWidget {
  final List<Transaction> transactions;
  final bool isLoading;
  final VoidCallback onSelectDateRange;
  final VoidCallback onRefresh;

  const AnalyticsScreen({
    super.key,
    required this.transactions,
    required this.isLoading,
    required this.onSelectDateRange,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading && transactions.isEmpty) {
      return _buildAnalyticsSkeleton();
    }

    if (transactions.isEmpty) {
      return _buildEmptyAnalyticsState();
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildAnalyticsSummary(context),
          const SizedBox(height: 24),
          _buildCategoryBreakdown(context),
          const SizedBox(height: 24),
          _buildSpendingTrend(context),
          const SizedBox(height: 24),
          _buildMonthlyComparison(context),
        ],
      ),
    );
  }

  Widget _buildAnalyticsSummary(BuildContext context) {
    final now = DateTime.now();
    final monthlyTransactions = transactions
        .where((t) => t.date.month == now.month && t.date.year == now.year);

    final monthlyIncome = monthlyTransactions
        .where((t) => t.type == TransactionType.income)
        .fold(0.0, (sum, t) => sum + t.amount);

    final monthlyExpense = monthlyTransactions
        .where((t) => t.type == TransactionType.expense)
        .fold(0.0, (sum, t) => sum + t.amount);

    final netBalance = monthlyIncome - monthlyExpense;

    return Row(
      children: [
        _buildAnalyticsCard(
          title: 'Income',
          value: monthlyIncome,
          color: Colors.green,
          icon: Icons.arrow_upward_rounded,
        ),
        const SizedBox(width: 12),
        _buildAnalyticsCard(
          title: 'Expense',
          value: monthlyExpense,
          color: Colors.red,
          icon: Icons.arrow_downward_rounded,
        ),
        const SizedBox(width: 12),
        _buildAnalyticsCard(
          title: 'Balance',
          value: netBalance,
          color: netBalance >= 0 ? Colors.blue : Colors.orange,
          icon: netBalance >= 0 ? Icons.trending_up : Icons.trending_down,
        ),
      ],
    );
  }

  Widget _buildAnalyticsCard({
    required String title,
    required double value,
    required Color color,
    required IconData icon,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 12),
            Text(
              '\$${value.toStringAsFixed(0)}',
              style:
                  GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            Text(title,
                style: GoogleFonts.inter(fontSize: 12, color: Colors.grey)),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryBreakdown(BuildContext context) {
    final Map<String, double> categorySpending = {};
    for (final tx
        in transactions.where((t) => t.type == TransactionType.expense)) {
      categorySpending[tx.category] =
          (categorySpending[tx.category] ?? 0) + tx.amount;
    }

    final totalSpending =
        categorySpending.values.fold(0.0, (sum, v) => sum + v);
    final sorted = categorySpending.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Category Breakdown',
          style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 16),
        ...sorted.take(5).map((entry) {
          final percentage =
              totalSpending > 0 ? (entry.value / totalSpending) : 0.0;
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(entry.key,
                        style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
                    Text(
                        '\$${entry.value.toStringAsFixed(0)} (${(percentage * 100).toStringAsFixed(1)}%)'),
                  ],
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: percentage,
                  backgroundColor: Colors.grey.shade200,
                  color: AnalyticsService.getCategoryColor(entry.key),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildSpendingTrend(BuildContext context) {
    // Simplified trend view
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Spending Trend',
            style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 16),
          const SizedBox(
            height: 150,
            child: Center(child: Text('Chart Placeholder')),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthlyComparison(BuildContext context) {
    return const SizedBox.shrink();
  }

  Widget _buildEmptyAnalyticsState() {
    return const Center(child: Text('No data for analytics'));
  }

  Widget _buildAnalyticsSkeleton() {
    return const Center(child: CircularProgressIndicator());
  }
}
