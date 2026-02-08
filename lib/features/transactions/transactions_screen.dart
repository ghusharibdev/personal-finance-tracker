import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../core/models/app_models.dart';
import '../../core/services/analytics_service.dart';

class TransactionsScreen extends StatelessWidget {
  final List<Transaction> transactions;
  final bool isLoading;
  final Function(Transaction) onDelete;
  final VoidCallback onAdd;
  final VoidCallback onSearch;
  final VoidCallback onFilter;
  final VoidCallback onSort;

  const TransactionsScreen({
    super.key,
    required this.transactions,
    required this.isLoading,
    required this.onDelete,
    required this.onAdd,
    required this.onSearch,
    required this.onFilter,
    required this.onSort,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Transactions',
          style: GoogleFonts.inter(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(icon: const Icon(Icons.search), onPressed: onSearch),
          IconButton(icon: const Icon(Icons.filter_list), onPressed: onFilter),
          IconButton(icon: const Icon(Icons.sort), onPressed: onSort),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : transactions.isEmpty
              ? _buildEmptyState()
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: transactions.length,
                  itemBuilder: (context, index) {
                    final tx = transactions[index];
                    return Dismissible(
                      key: Key(tx.id ?? index.toString()),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        color: Colors.red,
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 20),
                        child: const Icon(Icons.delete, color: Colors.white),
                      ),
                      onDismissed: (_) => onDelete(tx),
                      child: _buildTransactionCard(context, tx),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: onAdd,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildTransactionCard(BuildContext context, Transaction tx) {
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
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: tx.type == TransactionType.income
                  ? Colors.green.withOpacity(0.1)
                  : Colors.red.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              tx.type == TransactionType.income ? Icons.add : Icons.remove,
              color:
                  tx.type == TransactionType.income ? Colors.green : Colors.red,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tx.title,
                    style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
                Text(
                  '${tx.category} • ${DateFormat('MMM dd, yyyy').format(tx.date)}',
                  style: GoogleFonts.inter(fontSize: 12, color: Colors.grey),
                ),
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

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.receipt_long_outlined, size: 80, color: Colors.grey),
          const SizedBox(height: 16),
          const Text('No transactions found'),
          const SizedBox(height: 16),
          ElevatedButton(
              onPressed: onAdd, child: const Text('Add Transaction')),
        ],
      ),
    );
  }
}
