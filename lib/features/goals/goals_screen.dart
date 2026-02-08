import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../core/models/app_models.dart';

class GoalsScreen extends StatelessWidget {
  final List<FinancialGoal> goals;
  final bool isLoading;
  final VoidCallback onAddGoal;
  final Function(FinancialGoal) onEditGoal;
  final Function(FinancialGoal) onAddMoney;
  final Future<void> Function() onRefresh;

  const GoalsScreen({
    super.key,
    required this.goals,
    required this.isLoading,
    required this.onAddGoal,
    required this.onEditGoal,
    required this.onAddMoney,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Financial Goals',
          style: GoogleFonts.inter(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(icon: const Icon(Icons.add), onPressed: onAddGoal),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : goals.isEmpty
              ? _buildEmptyState()
              : RefreshIndicator(
                  onRefresh: onRefresh,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: goals.length,
                    itemBuilder: (context, index) {
                      final goal = goals[index];
                      return _buildGoalCard(context, goal);
                    },
                  ),
                ),
    );
  }

  Widget _buildGoalCard(BuildContext context, FinancialGoal goal) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                goal.title,
                style: GoogleFonts.inter(
                    fontSize: 18, fontWeight: FontWeight.bold),
              ),
              Text(
                '${goal.daysRemaining} days left',
                style: GoogleFonts.inter(fontSize: 12, color: Colors.blue),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(goal.description, style: GoogleFonts.inter(color: Colors.grey)),
          const SizedBox(height: 16),
          LinearProgressIndicator(
            value: goal.progressPercentage / 100,
            backgroundColor: Colors.grey.shade200,
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                  '\$${goal.currentAmount.toStringAsFixed(0)} / \$${goal.targetAmount.toStringAsFixed(0)}'),
              Text('${goal.progressPercentage.toStringAsFixed(1)}%'),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => onEditGoal(goal),
                  child: const Text('Edit'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: () => onAddMoney(goal),
                  child: const Text('Add Money'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.flag_outlined, size: 80, color: Colors.grey),
          const SizedBox(height: 16),
          const Text('No goals set'),
          const SizedBox(height: 16),
          ElevatedButton(
              onPressed: onAddGoal, child: const Text('Create Goal')),
        ],
      ),
    );
  }
}
