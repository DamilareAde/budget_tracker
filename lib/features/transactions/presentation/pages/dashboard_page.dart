import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

// Import Entities & Logic
import '../../domain/entities/transaction_entity.dart';
import '../logic/transaction_provider.dart';

// Import Chart & Sheet
// ⚠️ Ensure path matches your project structure
import 'package:budget_tracker/features/dashboard/presentation/widgets/spending_chart.dart';
import 'add_transaction_sheet.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  // Define the categories we want to filter by
  final List<String> _filterCategories = [
    'All',
    'Food',
    'Transport',
    'Rent',
    'Fun',
    'Health',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TransactionProvider>().loadTransactions();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Offline Budget'), centerTitle: true),
      body: Consumer<TransactionProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          // Calculate Balance (Always based on ALL transactions, not just filtered ones)
          final totalBalance = provider.transactions.fold(0.0, (sum, item) {
            return item.type == TransactionType.income
                ? sum + item.amount
                : sum - item.amount;
          });

          // Use the FILTERED list for the view
          final displayList = provider.filteredTransactions;

          return Column(
            children: [
              // 1. THE CHART (Always shows full history)
              if (provider.transactions.isNotEmpty)
                SpendingChart(transactions: provider.transactions),

              // 2. BALANCE HEADER
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16.0,
                  vertical: 10,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Recent Transactions",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    Text(
                      "Total: \$${totalBalance.toStringAsFixed(2)}",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: totalBalance >= 0 ? Colors.green : Colors.red,
                      ),
                    ),
                  ],
                ),
              ),

              // 3. CATEGORY FILTERS (New Feature)
              SizedBox(
                height: 50,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _filterCategories.length,
                  itemBuilder: (context, index) {
                    final cat = _filterCategories[index];
                    // Check if this category is selected
                    final isSelected =
                        (provider.selectedCategoryFilter == null &&
                            cat == 'All') ||
                        (provider.selectedCategoryFilter == cat);

                    return Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: FilterChip(
                        label: Text(cat),
                        selected: isSelected,
                        onSelected: (selected) {
                          if (cat == 'All') {
                            provider.setCategoryFilter(null);
                          } else {
                            provider.setCategoryFilter(selected ? cat : null);
                          }
                        },
                        checkmarkColor: Colors.white,
                        selectedColor: Colors.green.withOpacity(0.8),
                        labelStyle: TextStyle(
                          color: isSelected ? Colors.white : null,
                          fontWeight: isSelected
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 10),

              // 4. THE LIST (Filtered)
              Expanded(
                child: displayList.isEmpty
                    ? const Center(
                        child: Text(
                          "No transactions found.",
                          style: TextStyle(color: Colors.grey),
                        ),
                      )
                    : ListView.builder(
                        itemCount: displayList.length,
                        itemBuilder: (context, index) {
                          final transaction = displayList[index];
                          final isExpense =
                              transaction.type == TransactionType.expense;

                          return Dismissible(
                            key: Key(transaction.id.toString()),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 20),
                              color: Colors.red,
                              child: const Icon(
                                Icons.delete,
                                color: Colors.white,
                              ),
                            ),

                            // CONFIRM DELETE DIALOG
                            confirmDismiss: (direction) async {
                              return await showDialog(
                                context: context,
                                builder: (BuildContext context) {
                                  return AlertDialog(
                                    title: const Text("Delete Transaction?"),
                                    content: Text(
                                      "Remove '${transaction.title}'?",
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.of(context).pop(false),
                                        child: const Text("Cancel"),
                                      ),
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.of(context).pop(true),
                                        child: const Text(
                                          "Delete",
                                          style: TextStyle(color: Colors.red),
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              );
                            },

                            onDismissed: (_) {
                              provider.deleteTransaction(transaction.id!);

                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('${transaction.title} deleted'),
                                  action: SnackBarAction(
                                    label: 'Undo',
                                    onPressed: () =>
                                        provider.addTransaction(transaction),
                                  ),
                                ),
                              );
                            },

                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: isExpense
                                    ? Colors.red.withOpacity(0.2)
                                    : Colors.green.withOpacity(0.2),
                                child: Icon(
                                  isExpense
                                      ? Icons.arrow_downward
                                      : Icons.arrow_upward,
                                  color: isExpense ? Colors.red : Colors.green,
                                ),
                              ),
                              title: Text(
                                transaction.title,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              subtitle: Text(
                                "${DateFormat.yMMMd().format(transaction.date)} • ${transaction.category}",
                              ),
                              trailing: Text(
                                '${isExpense ? "-" : "+"}\$${transaction.amount.toStringAsFixed(2)}',
                                style: TextStyle(
                                  color: isExpense ? Colors.red : Colors.green,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddTransactionSheet(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showAddTransactionSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => const AddTransactionSheet(),
    );
  }
}
