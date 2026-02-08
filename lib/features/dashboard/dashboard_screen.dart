import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/models/app_models.dart';

class DashboardScreen extends StatelessWidget {
  final List<Transaction> transactions;
  final List<BudgetCategory> budgetCategories;
  final List<FinancialGoal> financialGoals;
  final bool isLoading;
  final VoidCallback onAddTransaction;
  final VoidCallback onRetry;
  final Function(int) onNavigate;

  const DashboardScreen({
    super.key,
    required this.transactions,
    required this.budgetCategories,
    required this.financialGoals,
    required this.isLoading,
    required this.onAddTransaction,
    required this.onRetry,
    required this.onNavigate,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading && transactions.isEmpty) {
      return _buildDashboardSkeleton(context);
    }

    if (transactions.isEmpty) {
      return _buildEmptyDashboard(context);
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildBalanceCard(context),
          const SizedBox(height: 24),
          _buildQuickStats(context),
          const SizedBox(height: 24),
          _buildBudgetOverview(context),
          const SizedBox(height: 24),
          _buildRecentTransactions(context),
          const SizedBox(height: 24),
          _buildGoalsPreview(context),
        ],
      ),
    );
  }

  Widget _buildBalanceCard(BuildContext context) {
    double totalIncome = 0.0;
    double totalExpense = 0.0;

    for (final transaction in transactions) {
      if (transaction.type == TransactionType.income) {
        totalIncome += transaction.amount;
      } else {
        totalExpense += transaction.amount;
      }
    }

    final balance = totalIncome - totalExpense;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Theme.of(context).colorScheme.primary,
            Theme.of(context).colorScheme.primary.withOpacity(0.9),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Total Balance',
            style: GoogleFonts.inter(
              color: Colors.white70,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '\$${balance.toStringAsFixed(2)}',
            style: GoogleFonts.inter(
              color: Colors.white,
              fontSize: 40,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              _buildBalanceStat(
                label: 'Income',
                value: totalIncome,
                icon: Icons.arrow_upward_rounded,
                color: Colors.green.shade300,
              ),
              const SizedBox(width: 24),
              _buildBalanceStat(
                label: 'Expense',
                value: totalExpense,
                icon: Icons.arrow_downward_rounded,
                color: Colors.red.shade300,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBalanceStat({
    required String label,
    required double value,
    required IconData icon,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 8),
            Text(
              '\$${value.toStringAsFixed(2)}',
              style: GoogleFonts.inter(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: GoogleFonts.inter(
                color: Colors.white70,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickStats(BuildContext context) {
    final now = DateTime.now();
    double monthlyIncome = 0.0;
    double monthlyExpense = 0.0;

    for (final transaction in transactions) {
      if (transaction.date.month == now.month &&
          transaction.date.year == now.year) {
        if (transaction.type == TransactionType.income) {
          monthlyIncome += transaction.amount;
        } else {
          monthlyExpense += transaction.amount;
        }
      }
    }

    final savingsRate = monthlyIncome > 0
        ? ((monthlyIncome - monthlyExpense) / monthlyIncome) * 100
        : 0.0;

    return Row(
      children: [
        _buildStatCard(
          title: 'Monthly Income',
          value: '\$${monthlyIncome.toStringAsFixed(2)}',
          icon: Icons.arrow_upward_rounded,
          color: Colors.green,
        ),
        const SizedBox(width: 12),
        _buildStatCard(
          title: 'Monthly Expense',
          value: '\$${monthlyExpense.toStringAsFixed(2)}',
          icon: Icons.arrow_downward_rounded,
          color: Colors.red,
        ),
        const SizedBox(width: 12),
        _buildStatCard(
          title: 'Savings Rate',
          value: '${savingsRate.toStringAsFixed(1)}%',
          icon: Icons.savings_rounded,
          color: savingsRate >= 0 ? Colors.blue : Colors.orange,
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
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
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(height: 16),
            Text(
              value,
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: GoogleFonts.inter(
                color: const Color(0xFF64748B),
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBudgetOverview(BuildContext context) {
    if (budgetCategories.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Budget Overview',
          style: GoogleFonts.inter(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF1E293B),
          ),
        ),
        const SizedBox(height: 16),
        ...budgetCategories.map((category) {
          final progress = category.allocatedAmount > 0
              ? category.spentAmount / category.allocatedAmount
              : 0.0;
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 5,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(category.name,
                        style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
                    Text(
                        '\$${category.spentAmount.toStringAsFixed(0)} / \$${category.allocatedAmount.toStringAsFixed(0)}'),
                  ],
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: progress.clamp(0.0, 1.0),
                  backgroundColor: Colors.grey.shade200,
                  color: category.color,
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildRecentTransactions(BuildContext context) {
    final recent = transactions.take(3).toList();
    if (recent.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Recent Transactions',
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF1E293B),
              ),
            ),
            TextButton(
              onPressed: () => onNavigate(1),
              child: const Text('View All'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ...recent.map((tx) => _buildTransactionItem(context, tx)),
      ],
    );
  }

  Widget _buildTransactionItem(BuildContext context, Transaction tx) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(
            tx.type == TransactionType.income
                ? Icons.arrow_upward
                : Icons.arrow_downward,
            color:
                tx.type == TransactionType.income ? Colors.green : Colors.red,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tx.title,
                    style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
                Text(tx.category,
                    style: GoogleFonts.inter(fontSize: 12, color: Colors.grey)),
              ],
            ),
          ),
          Text(
            '\$${tx.amount.toStringAsFixed(2)}',
            style: GoogleFonts.inter(
              fontWeight: FontWeight.bold,
              color:
                  tx.type == TransactionType.income ? Colors.green : Colors.red,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGoalsPreview(BuildContext context) {
    final active = financialGoals.where((g) => !g.isCompleted).take(2).toList();
    if (active.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Active Goals',
          style: GoogleFonts.inter(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF1E293B),
          ),
        ),
        const SizedBox(height: 16),
        ...active.map((goal) => Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(goal.title,
                      style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(value: goal.progressPercentage / 100),
                ],
              ),
            )),
      ],
    );
  }

  Widget _buildEmptyDashboard(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.account_balance_wallet_outlined,
              size: 80, color: Colors.grey),
          const SizedBox(height: 24),
          Text('Welcome!',
              style:
                  GoogleFonts.inter(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text('Add your first transaction to get started'),
          const SizedBox(height: 24),
          FilledButton(
              onPressed: onAddTransaction,
              child: const Text('Add Transaction')),
        ],
      ),
    );
  }

  Widget _buildDashboardSkeleton(BuildContext context) {
    return const Center(child: CircularProgressIndicator());
  }
}
