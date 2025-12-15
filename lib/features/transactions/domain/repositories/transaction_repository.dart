import '../entities/transaction_entity.dart';

abstract class TransactionRepository {
  // 1. Get all transactions (Returns a list of our clean Entities)
  Future<List<TransactionEntity>> getTransactions();

  // 2. Save a transaction (Add new OR Update existing)
  Future<void> saveTransaction(TransactionEntity transaction);

  // 3. Delete a transaction
  Future<void> deleteTransaction(int id);
}
