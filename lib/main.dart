import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'data/services/notificacao_service.dart';
import 'firebase_options.dart';
import 'ui/app_shell.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (DefaultFirebaseOptions.isConfigured) {
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    } catch (error, stackTrace) {
      debugPrint(
        'Falha ao inicializar o Firebase; favoritos ficarão no dispositivo: $error',
      );
      debugPrintStack(stackTrace: stackTrace);
    }
  } else {
    debugPrint(
      'Firebase não configurado; favoritos serão mantidos apenas no dispositivo.',
    );
  }

  try {
    await NotificacaoService.init();
  } catch (error, stackTrace) {
    debugPrint('Não foi possível inicializar as notificações locais: $error');
    debugPrintStack(stackTrace: stackTrace);
  }
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    const primaryDark = Color(0xFF0e192b);
    const surfaceDark = Color(0xFF191e27);
    const secondaryColor = Color(0xFF344c4f);
    const accentGreen = Color(0xFF2ca87a);
    const textGray = Color(0xFF858f9c);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Estações RS',
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.dark(
          primary: accentGreen,
          onPrimary: Colors.white,
          secondary: secondaryColor,
          surface: surfaceDark,
          onSurface: Colors.white,
          onSurfaceVariant: textGray,
          outline: textGray,
        ),
        scaffoldBackgroundColor: primaryDark,
        appBarTheme: const AppBarTheme(
          backgroundColor: surfaceDark,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        cardTheme: const CardThemeData(color: surfaceDark, elevation: 2),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: secondaryColor.withValues(alpha: 0.3),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          hintStyle: const TextStyle(color: textGray),
        ),
      ),
      home: const AppShell(),
    );
  }
}
