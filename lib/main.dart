import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/paket_provider.dart';
import 'screens/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const KurirPaketLokalApp());
}

class KurirPaketLokalApp extends StatelessWidget {
  const KurirPaketLokalApp({super.key});

  @override
  Widget build(BuildContext context) {
    const primaryNavy = Color(0xFF1A237E);
    const accentAmber = Color(0xFFFF8F00);

    final colorScheme = ColorScheme.fromSeed(
      seedColor: primaryNavy,
      secondary: accentAmber,
      brightness: Brightness.light,
    );

    return ChangeNotifierProvider(
      create: (_) => PaketProvider(),
      child: MaterialApp(
        title: 'Kurir Paket Lokal',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: colorScheme,
          appBarTheme: AppBarTheme(
            backgroundColor: colorScheme.primary,
            foregroundColor: colorScheme.onPrimary,
            centerTitle: false,
            elevation: 0,
          ),
          inputDecorationTheme: InputDecorationTheme(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            filled: true,
            fillColor: colorScheme.surfaceContainerLowest,
          ),
        ),
        home: const HomeScreen(),
      ),
    );
  }
}
