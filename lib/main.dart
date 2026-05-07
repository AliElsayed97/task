import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'injection_container.dart' as di;
import 'features/scan/presentation/cubit/nfc_cubit.dart';
import 'features/scan/presentation/screens/logs_screen.dart';
import 'features/scan/presentation/screens/scan_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await di.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          di.sl<NfcCubit>()..checkNfcSupport(),
      child: MaterialApp(
        title: 'NFC Scanner',
        theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
        home: const MainNavigationScreen(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _selectedIndex = 0;

  static const List<Widget> _screens = [ScanScreen(), LogsScreen()];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: _screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });

          if (index == 0) {
            context.read<NfcCubit>().checkNfcSupport();
          }

          if (index == 1) {
            context.read<NfcCubit>().loadHistory();
          }
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.nfc), label: 'Scan'),
          NavigationDestination(icon: Icon(Icons.history), label: 'Logs'),
        ],
      ),
    );
  }
}
