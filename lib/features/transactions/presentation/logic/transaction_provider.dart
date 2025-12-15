import 'package:flutter/material.dart';
import '../../domain/entities/transaction_entity.dart';
import '../../domain/repositories/transaction_repository.dart';

class TransactionProvider extends ChangeNotifier {
  final TransactionRepository repository;

  TransactionProvider({required this.repository});

  // --- STATE ---
  List<TransactionEntity> _transactions = [];
  bool _isLoading = false;

  // New: Filter State (Null means "Show All")
  String? _selectedCategoryFilter;

  // --- GETTERS ---
  bool get isLoading => _isLoading;
  List<TransactionEntity> get transactions => _transactions;
  String? get selectedCategoryFilter => _selectedCategoryFilter;

  // New: Smart Getter for Filtered List
  List<TransactionEntity> get filteredTransactions {
    if (_selectedCategoryFilter == null || _selectedCategoryFilter == 'All') {
      return _transactions;
    }
    return _transactions
        .where((txn) => txn.category == _selectedCategoryFilter)
        .toList();
  }

  // --- EVENTS ---

  Future<void> loadTransactions() async {
    _isLoading = true;
    notifyListeners();

    _transactions = await repository.getTransactions();

    _isLoading = false;
    notifyListeners();
  }

  Future<void> addTransaction(TransactionEntity transaction) async {
    await repository.saveTransaction(transaction);
    await loadTransactions();
  }

  Future<void> deleteTransaction(int id) async {
    await repository.deleteTransaction(id);
    await loadTransactions();
  }

  // New: Set Filter
  void setCategoryFilter(String? category) {
    _selectedCategoryFilter = category;
    notifyListeners(); // Refresh the UI to show new list
  }
}
