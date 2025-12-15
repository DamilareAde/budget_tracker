import 'package:equatable/equatable.dart';

// We use an Enum so we don't accidentally type "expense" as "expence" later.
enum TransactionType { income, expense }

class TransactionEntity extends Equatable {
  final int? id; // It's null initially because the DB hasn't assigned an ID yet
  final String title;
  final double amount;
  final DateTime date;
  final TransactionType type;
  final String category;

  const TransactionEntity({
    this.id,
    required this.title,
    required this.amount,
    required this.date,
    required this.type,
    required this.category,
  });

  // This helps Flutter compare objects.
  // If two transactions have the same ID, they are the same transaction.
  @override
  List<Object?> get props => [id, title, amount, date, type, category];
}
