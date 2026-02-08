import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart' as firestore;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../core/models/app_models.dart';
import '../../core/services/ai_service.dart';
import '../../core/services/analytics_service.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/transaction_service.dart';
import '../dashboard/dashboard_screen.dart';
import '../transactions/transactions_screen.dart';
import '../analytics/analytics_screen.dart';
import '../goals/goals_screen.dart';
import '../chat/chat_interface.dart';

class MainApp extends StatefulWidget {
  const MainApp({super.key});

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  final AuthService _authService = AuthService();
  final TransactionService _transactionService = TransactionService();
  final firestore.FirebaseFirestore _firestore =
      firestore.FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  int _currentIndex = 0;
  Stream<List<Transaction>>? _transactionsStream;
  StreamSubscription<List<Transaction>>? _transactionsSubscription;

  UserProfile? _userProfile;
  bool _isProfileLoading = true;
  bool _isTransactionsLoading = true;
  List<FinancialGoal> _financialGoals = [];
  List<BudgetCategory> _budgetCategories = [];

  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    final user = _auth.currentUser;
    if (user == null) {
      if (mounted) {
        setState(() {
          _isProfileLoading = false;
          _isTransactionsLoading = false;
        });
      }
      return;
    }

    await _loadUserProfile(user.uid);
    _setupTransactionsStream(user.uid);
    await _loadFinancialGoals(user.uid);
    await _loadBudgetCategories(user.uid);
  }

  void _setupTransactionsStream(String userId) {
    _transactionsSubscription?.cancel();
    _transactionsStream = _transactionService.getTransactions(userId);

    if (mounted) {
      setState(() {
        _isTransactionsLoading = true;
      });
    }

    _transactionsSubscription = _transactionsStream?.listen(
      (transactions) {
        if (mounted) {
          setState(() {
            _isTransactionsLoading = false;
          });
        }
      },
      onError: (error) {
        if (mounted) {
          setState(() {
            _isTransactionsLoading = false;
          });
        }
      },
    );
  }

  Future<void> _loadUserProfile(String uid) async {
    try {
      final profile = await _authService.getUserProfile(uid);
      if (profile != null) {
        if (mounted) {
          setState(() {
            _userProfile = profile;
            _isProfileLoading = false;
          });
        }
      } else {
        final user = _auth.currentUser;
        if (user != null) {
          final defaultProfile = UserProfile(
            uid: uid,
            email: user.email ?? '',
            displayName: user.displayName ?? 'User',
            photoURL: user.photoURL,
            createdAt: DateTime.now(),
            lastLogin: DateTime.now(),
            monthlyBudget: 0.0,
            financialGoals: [],
          );
          if (mounted) {
            setState(() {
              _userProfile = defaultProfile;
              _isProfileLoading = false;
            });
          }
          await _firestore
              .collection('users')
              .doc(uid)
              .set(defaultProfile.toMap(), firestore.SetOptions(merge: true));
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isProfileLoading = false;
        });
      }
    }
  }

  Future<void> _loadFinancialGoals(String uid) async {
    try {
      final snapshot = await _firestore
          .collection('financial_goals')
          .where('userId', isEqualTo: uid)
          .get();

      if (mounted) {
        setState(() {
          _financialGoals = snapshot.docs.map((doc) {
            final data = doc.data();
            return FinancialGoal(
              id: doc.id,
              title: data['title'] ?? 'Untitled',
              description: data['description'] ?? '',
              targetAmount: (data['targetAmount'] as num?)?.toDouble() ?? 0.0,
              currentAmount: (data['currentAmount'] as num?)?.toDouble() ?? 0.0,
              targetDate:
                  (data['targetDate'] as firestore.Timestamp?)?.toDate() ??
                      DateTime.now(),
              category: data['category'] ?? 'General',
              isCompleted: data['isCompleted'] ?? false,
            );
          }).toList()
            ..sort((a, b) => a.targetDate.compareTo(b.targetDate));
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _financialGoals = [];
        });
      }
    }
  }

  Future<void> _loadBudgetCategories(String uid) async {
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    final endOfMonth = DateTime(now.year, now.month + 1, 0);

    final categorySpending = await _transactionService.getCategorySpending(
        uid, startOfMonth, endOfMonth);

    final categories = [
      BudgetCategory(
        id: '1',
        name: 'Food & Dining',
        allocatedAmount: 500,
        spentAmount: categorySpending['Food & Dining'] ?? 0,
        color: AnalyticsService.getCategoryColor('Food & Dining'),
      ),
      BudgetCategory(
        id: '2',
        name: 'Transportation',
        allocatedAmount: 300,
        spentAmount: categorySpending['Transportation'] ?? 0,
        color: AnalyticsService.getCategoryColor('Transportation'),
      ),
      BudgetCategory(
        id: '3',
        name: 'Shopping',
        allocatedAmount: 400,
        spentAmount: categorySpending['Shopping'] ?? 0,
        color: AnalyticsService.getCategoryColor('Shopping'),
      ),
    ];

    if (mounted) {
      setState(() {
        _budgetCategories = categories;
      });
    }
  }

  Future<void> _refreshData() async {
    final user = _auth.currentUser;
    if (user != null) {
      await _initializeApp();
    }
  }

  Future<void> _signOut() async {
    await _authService.signOut();
  }

  @override
  void dispose() {
    _transactionsSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildAppBar(),
            Expanded(
              child: IndexedStack(
                index: _currentIndex,
                children: [
                  DashboardScreen(
                    transactions: const [], // Placeholder
                    budgetCategories: _budgetCategories,
                    financialGoals: _financialGoals,
                    isLoading: _isTransactionsLoading,
                    onAddTransaction: _showAddTransactionDialog,
                    onRetry: _refreshData,
                    onNavigate: (index) =>
                        setState(() => _currentIndex = index),
                  ),
                  StreamBuilder<List<Transaction>>(
                    stream: _transactionsStream,
                    builder: (context, snapshot) {
                      return TransactionsScreen(
                        transactions: snapshot.data ?? [],
                        isLoading: snapshot.connectionState ==
                                ConnectionState.waiting &&
                            _isTransactionsLoading,
                        onDelete: (tx) =>
                            _transactionService.deleteTransaction(tx.id!),
                        onAdd: _showAddTransactionDialog,
                        onSearch: _showHybridSearchDialog,
                        onFilter: _showFilterDialog,
                        onSort: _showSortOptions,
                      );
                    },
                  ),
                  StreamBuilder<List<Transaction>>(
                    stream: _transactionsStream,
                    builder: (context, snapshot) {
                      return AnalyticsScreen(
                        transactions: snapshot.data ?? [],
                        isLoading: snapshot.connectionState ==
                                ConnectionState.waiting &&
                            _isTransactionsLoading,
                        onSelectDateRange: _showDateRangePicker,
                        onRefresh: _refreshData,
                      );
                    },
                  ),
                  GoalsScreen(
                    goals: _financialGoals,
                    isLoading: false,
                    onAddGoal: _showAddGoalDialog,
                    onEditGoal: _showEditGoalDialog,
                    onAddMoney: _showAddToGoalDialog,
                    onRefresh: () =>
                        _loadFinancialGoals(_auth.currentUser!.uid),
                  ),
                  _buildChatPage(),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }

  Widget _buildAppBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Good ${_getGreeting()}',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: const Color(0xFF64748B),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              _isProfileLoading
                  ? Container(
                      width: 120,
                      height: 20,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    )
                  : Text(
                      _userProfile?.displayName ??
                          _auth.currentUser?.email ??
                          'User',
                      style: GoogleFonts.inter(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF1E293B),
                      ),
                    ),
            ],
          ),
          const Spacer(),
          IconButton(
            onPressed: _refreshData,
            icon: Icon(
              Icons.refresh_rounded,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          IconButton(
            onPressed: _showProfileMenu,
            icon: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.person_rounded,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Morning';
    if (hour < 17) return 'Afternoon';
    return 'Evening';
  }

  void _showProfileMenu() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 12),
              ListTile(
                leading: Icon(Icons.person_outline,
                    color: Theme.of(context).colorScheme.primary),
                title: Text(_userProfile?.displayName ?? 'User'),
                subtitle: Text(_auth.currentUser?.email ?? ''),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.logout, color: Colors.red),
                title:
                    const Text('Sign Out', style: TextStyle(color: Colors.red)),
                onTap: () {
                  Navigator.pop(context);
                  _signOut();
                },
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  Widget _buildChatPage() {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Finance AI Assistant',
          style: GoogleFonts.inter(
            fontSize: 24,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: StreamBuilder<List<Transaction>>(
        stream: _transactionsStream,
        builder: (context, snapshot) {
          final transactions = snapshot.data ?? [];
          return ChatInterface(
            transactions: transactions,
            auth: _auth,
            transactionService: _transactionService,
            refreshData: _refreshData,
          );
        },
      ),
    );
  }

  Widget _buildBottomNavigationBar() {
    return NavigationBar(
      selectedIndex: _currentIndex,
      onDestinationSelected: (index) {
        setState(() => _currentIndex = index);
      },
      destinations: const [
        NavigationDestination(
            icon: Icon(Icons.dashboard_rounded), label: 'Dashboard'),
        NavigationDestination(
            icon: Icon(Icons.receipt_long_rounded), label: 'Transactions'),
        NavigationDestination(
            icon: Icon(Icons.analytics_rounded), label: 'Analytics'),
        NavigationDestination(icon: Icon(Icons.flag_rounded), label: 'Goals'),
        NavigationDestination(icon: Icon(Icons.chat_rounded), label: 'AI Chat'),
      ],
    );
  }

  // DIALOGS & MODAL SHEETS (Placeholders)
  void _showAddTransactionDialog() {
    print('Show Add Transaction Dialog');
  }

  void _showHybridSearchDialog() {
    print('Show Search Dialog');
  }

  void _showFilterDialog() {
    print('Show Filter Dialog');
  }

  void _showSortOptions() {
    print('Show Sort Options');
  }

  void _showDateRangePicker() {
    print('Show Date Range Picker');
  }

  void _showAddGoalDialog() {
    print('Show Add Goal Dialog');
  }

  void _showEditGoalDialog(FinancialGoal goal) {
    print('Show Edit Goal Dialog');
  }

  void _showAddToGoalDialog(FinancialGoal goal) {
    print('Show Add To Goal Dialog');
  }
}
