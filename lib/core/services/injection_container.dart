import 'package:get_it/get_it.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';

// Imports from our features
import '../../features/transactions/data/models/transaction_model.dart';
import '../../features/transactions/data/repositories/transaction_repository_impl.dart';
import '../../features/transactions/domain/repositories/transaction_repository.dart';

// The "Service Locator" (The variable we use to grab tools)
final sl = GetIt.instance;

Future<void> init() async {
  // --- 1. External Services (The Database) ---
  final dir = await getApplicationDocumentsDirectory();

  // Open Isar with our schema
  final isar = await Isar.open(
    [
      TransactionModelSchema,
    ], // If this is red, ensure the .g.dart file is generated!
    directory: dir.path,
  );

  // Register Isar so we can find it later
  sl.registerLazySingleton<Isar>(() => isar);

  // --- 2. Repositories (The Logic) ---
  // When the app asks for "TransactionRepository", give it the "Impl" version.
  sl.registerLazySingleton<TransactionRepository>(
    () => TransactionRepositoryImpl(
      sl(),
    ), // sl() automatically finds the 'Isar' we registered above
  );
}
