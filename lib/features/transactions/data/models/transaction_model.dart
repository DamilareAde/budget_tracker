import 'package:isar/isar.dart';
import '../../domain/entities/transaction_entity.dart';

// ⚠️ This line will show a RED error until we run the generator. That is normal!
part 'transaction_model.g.dart';

@collection
class TransactionModel {
  Id id = Isar.autoIncrement; // Isar will automatically handle IDs (1, 2, 3...)

  late String title;
  late double amount;
  late DateTime date;

  @Enumerated(
    EnumType.ordinal,
  ) // Stores "0" for income, "1" for expense (saves space)
  late TransactionType type;

  late String category;

  // --- CONVERTERS ---
  // We need to swap between the "DB Version" and the "Clean Version"

  // 1. Convert DB Model -> Clean Entity (For the UI)
  TransactionEntity toEntity() {
    return TransactionEntity(
      id: id,
      title: title,
      amount: amount,
      date: date,
      type: type,
      category: category,
    );
  }

  // 2. Convert Clean Entity -> DB Model (For Saving to DB)
  static TransactionModel fromEntity(TransactionEntity entity) {
    return TransactionModel()
      ..id = entity.id ?? Isar.autoIncrement
      ..title = entity.title
      ..amount = entity.amount
      ..date = entity.date
      ..type = entity.type
      ..category = entity.category;
  }
}
