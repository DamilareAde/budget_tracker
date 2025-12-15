import 'package:isar/isar.dart';
import '../../domain/entities/transaction_entity.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../models/transaction_model.dart';

class TransactionRepositoryImpl implements TransactionRepository {
  final Isar isar;

  // Dependency Injection: We ask for the database box to be passed in.
  TransactionRepositoryImpl(this.isar);

  @override
  Future<void> saveTransaction(TransactionEntity transaction) async {
    // 1. Convert the clean Entity to a Database Model
    final model = TransactionModel.fromEntity(transaction);

    // 2. Open a "Transaction" (safe write mode)
    // Isar requires all writes to happen inside .writeTxn()
    await isar.writeTxn(() async {
      await isar.transactionModels.put(
        model,
      ); // .put() handles both Insert and Update
    });
  }

  @override
  Future<List<TransactionEntity>> getTransactions() async {
    // 1. Fetch data from DB
    final models = await isar.transactionModels
        .where()
        .sortByDateDesc() // Sort: Newest first
        .findAll();

    // 2. Convert Database Models back to Clean Entities for the UI
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<void> deleteTransaction(int id) async {
    await isar.writeTxn(() async {
      await isar.transactionModels.delete(id);
    });
  }
}
