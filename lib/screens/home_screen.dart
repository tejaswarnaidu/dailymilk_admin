import 'package:flutter/material.dart';
import '../widgets/sidebar.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Dashboard')),
      drawer: const Sidebar(),  // <-- Sidebar here
      body: Center(child: Text('Welcome to Admin Panel')),
    );
  }
}
