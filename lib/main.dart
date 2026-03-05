import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'viewmodels/expense_viewmodel.dart';
import 'views/expense_list_screen.dart';
import 'package:firebase_core/firebase_core.dart';

Future<void> main() async {
  // These ensures the bindings are initialized. Then it'll initialize the Firebase.
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
        create: (context) => ExpenseViewModel(),
      child: MaterialApp(
        title: 'Smart Expense Tracker',
        theme: ThemeData(
          primarySwatch: Colors.grey,
          useMaterial3: true,
        ),
        home: ExpenseListScreen(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}