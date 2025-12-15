import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/services/injection_container.dart' as di; // Import our "Lunchbox"
import 'features/transactions/presentation/logic/transaction_provider.dart';
import 'features/transactions/presentation/pages/dashboard_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Initialize the Database & Dependencies
  await di.init();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // 2. Wrap the app in MultiProvider
    return MultiProvider(
      providers: [
        // Inject the Repository into the Provider
        ChangeNotifierProvider(
          create: (_) => TransactionProvider(repository: di.sl()),
        ),
      ],
      child: MaterialApp(
        title: 'Offline Budget Tracker',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.green,
            brightness: Brightness.dark, // Dark mode looks professional
          ),
        ),
        // 3. Set the Home Screen
        home: const DashboardPage(),
      ),
    );
  }
}
