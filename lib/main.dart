import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'viewmodels/expense_viewmodel.dart';
import 'views/expense_list_screen.dart';

void main() {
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

class MyHomePage extends StatelessWidget {
  const MyHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => ExpenseViewModel(),
      child: MaterialApp(
        title: 'Smart Expense Tracker',
        theme: ThemeData(
          primarySwatch: Colors.blue,
          useMaterial3: true,
        ),
        home: ExpenseListScreen(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
