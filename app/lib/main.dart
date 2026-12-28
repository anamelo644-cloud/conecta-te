// lib/main.dart
// App Flutter com integração à API PHP
// Paleta de verdes: #DCE8BD, #A7C842, #CAE2A6, #BDCD66, #A6C443, #A9CA44, #6CB245, #6DB049

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'firebase_options.dart';
import 'providers/app_provider.dart';
import 'providers/favoritos_provider.dart';
import 'providers/institution_provider.dart';
import 'providers/theme_provider.dart';
import 'services/notification_service.dart';
import 'pages/login_page.dart';
import 'pages/onboarding_page.dart';
import 'pages/participacoes_page.dart';
import 'pages/submeter_participacao_page.dart';
import 'pages/institution/institution_login_page.dart';
import 'pages/institution/institution_register_page.dart';
import 'pages/institution/institution_shell.dart';

/// Global navigator key for notification navigation
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

/// Route observer for detecting page focus changes
final RouteObserver<ModalRoute<void>> routeObserver = RouteObserver<ModalRoute<void>>();

void main() {
  // Os logs mostram pedidos e respostas da API: na versão release ficam desligados
  runZoned(
    _iniciarApp,
    zoneSpecification: ZoneSpecification(
      print: (self, parent, zone, line) {
        if (!kReleaseMode) parent.print(zone, line);
      },
    ),
  );
}

Future<void> _iniciarApp() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Verificar se onboarding já foi completado
  final prefs = await SharedPreferences.getInstance();
  final onboardingCompleted = prefs.getBool('onboarding_completed') ?? false;

  // Inicializar serviço de notificações
  // Se onboarding não foi feito, adiar pedido de permissão para a página de notificações
  await NotificationService().initialize(requestPermission: onboardingCompleted);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppProvider()),
        ChangeNotifierProvider(create: (_) => InstitutionProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => FavoritosProvider()..load()),
      ],
      child: ConectateApp(showOnboarding: !onboardingCompleted),
    ),
  );
}

class ConectateApp extends StatelessWidget {
  final bool showOnboarding;

  const ConectateApp({super.key, this.showOnboarding = false});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      navigatorObservers: [routeObserver],
      title: 'Conecta-te',
      debugShowCheckedModeBanner: false,

      // ========================================
      // CONFIGURAÇÃO DE LOCALIZAÇÃO (PORTUGUÊS)
      // ========================================
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('pt', 'PT'), // Português de Portugal
        Locale('en', 'US'), // Inglês (fallback)
      ],
      locale: const Locale('pt', 'PT'),
      // ========================================

      theme: ThemeData(
        primaryColor: Palette.green7,
        scaffoldBackgroundColor: Colors.white,
        cardColor: Palette.green1,
        appBarTheme: const AppBarTheme(
          backgroundColor: Palette.green7,
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
        ),
        colorScheme: ColorScheme.fromSeed(
          seedColor: Palette.green7,
          primary: Palette.green7,
          secondary: Palette.green5,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Palette.green7,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Palette.green7.withOpacity(0.5)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Palette.green7, width: 2),
          ),
        ),
        useMaterial3: true,
      ),

      darkTheme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: Palette.darkBackground,
        primaryColor: Palette.greenPrimary,
        cardColor: Palette.darkSurface,
        appBarTheme: const AppBarTheme(
          backgroundColor: Palette.darkAppBar,
          foregroundColor: Palette.darkTextPrimary,
          elevation: 0,
          centerTitle: true,
        ),
        colorScheme: const ColorScheme.dark(
          primary: Palette.greenPrimary,
          secondary: Palette.greenSecondary,
          surface: Palette.darkSurface,
          error: Palette.error,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Palette.greenPrimary,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Palette.darkSurfaceSoft,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Palette.darkSurfaceVariant),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Palette.darkSurfaceVariant),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Palette.greenPrimary, width: 2),
          ),
          labelStyle: const TextStyle(color: Palette.darkTextSecondary),
          hintStyle: const TextStyle(color: Palette.darkTextMuted),
        ),
        dividerColor: Palette.darkDivider,
        textTheme: const TextTheme(
          bodyLarge: TextStyle(color: Palette.darkTextPrimary),
          bodyMedium: TextStyle(color: Palette.darkTextPrimary),
          bodySmall: TextStyle(color: Palette.darkTextSecondary),
          titleLarge: TextStyle(color: Palette.darkTextPrimary),
          titleMedium: TextStyle(color: Palette.darkTextPrimary),
          titleSmall: TextStyle(color: Palette.darkTextSecondary),
        ),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: Palette.darkBackground,
          selectedItemColor: Palette.greenPrimary,
          unselectedItemColor: Palette.darkTextMuted,
        ),
        useMaterial3: true,
      ),

      themeMode: context.watch<ThemeProvider>().themeMode,
      themeAnimationDuration: const Duration(milliseconds: 180),
      themeAnimationCurve: Curves.easeOutCubic,

      // ========================================
      // ROTAS DA APLICAÇÃO
      // ========================================
      routes: {
        '/participacoes': (context) => const ParticipacoesPage(),
        '/submeter_participacao': (context) => const SubmeterParticipacaoPage(),
        // Rotas de Instituição
        '/institution-login': (context) => const InstitutionLoginPage(),
        '/institution-register': (context) => const InstitutionRegisterPage(),
        '/institution': (context) => InstitutionShell(),
      },

      home: showOnboarding ? const OnboardingPage() : const LoginPage(),
    );
  }
}

// ========================================
// PALETA DE CORES
// ========================================
class Palette {
  // Modo claro
  static const Color green1 = Color(0xFFDCE8DD); // Verde muito claro
  static const Color green2 = Color(0xFFA7C842); // Verde lima
  static const Color green3 = Color(0xFFCAE2A6); // Verde pastel
  static const Color green4 = Color(0xFFBDCD66); // Verde amarelado
  static const Color green5 = Color(0xFFA6C443); // Verde vibrante
  static const Color green6 = Color(0xFFA9CA44); // Verde médio
  static const Color green7 = Color(0xFF6CB245); // Verde principal ⭐
  static const Color green8 = Color(0xFF6DB049); // Verde escuro

  // Modo escuro
  static const Color darkBackground     = Color(0xFF0F1F0F);
  static const Color darkSurface        = Color(0xFF1A2E1A);
  static const Color darkSurfaceSoft    = Color(0xFF203520);
  static const Color darkSurfaceVariant = Color(0xFF2A3F2A);
  static const Color darkAppBar         = Color(0xFF0F1F0F);
  static const Color greenPrimary       = Color(0xFF4CAF50);
  static const Color greenSecondary     = Color(0xFF43A047);
  static const Color greenDark          = Color(0xFF2E7D32);
  static const Color greenSelected      = Color(0xFF66BB6A);
  static const Color greenGlow          = Color(0xFF81C784);
  static const Color darkTextPrimary    = Color(0xFFF1F1F1);
  static const Color darkTextSecondary  = Color(0xFFB0B0B0);
  static const Color darkTextMuted      = Color(0xFF808080);
  static const Color darkCardBorder     = Color(0xFF2F2F2F);
  static const Color darkDivider        = Color(0xFF383838);
  static const Color success            = Color(0xFF4CAF50);
  static const Color error              = Color(0xFFE53935);
}