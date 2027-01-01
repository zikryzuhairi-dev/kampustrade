import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/constants/app_constants.dart';
import 'core/services/notification_service.dart';
import 'core/theme/app_theme.dart';
import 'models/chat_model.dart';
import 'models/listing_model.dart';
import 'providers/auth_provider.dart';
import 'providers/chat_provider.dart';
import 'providers/listing_provider.dart';
import 'providers/offer_provider.dart';
import 'providers/safety_provider.dart';
import 'providers/theme_provider.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/auth/splash_screen.dart';
import 'screens/chat/active_chats_screen.dart';
import 'screens/chat/chat_screen.dart';
import 'screens/main_shell.dart';
import 'screens/marketplace/add_edit_listing_screen.dart';
import 'screens/marketplace/item_detail_screen.dart';
import 'screens/profile/saved_items_screen.dart';
import 'screens/settings/about_screen.dart';
import 'screens/settings/settings_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // AI-assisted: Gemini, see AI Log #3
  if (kIsWeb) {
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: "AIzaSyBt-ujjUQVDF2Zyc7p_C3KO-cna4HHL7qs",
        authDomain: "kampustrade-app.firebaseapp.com",
        projectId: "kampustrade-app",
        storageBucket: "kampustrade-app.firebasestorage.app",
        messagingSenderId: "108551927353",
        appId: "1:108551927353:web:d3d44a91ff25bd631e7fe8",
      ),
    );
  } else {
    // On Android, Firebase reads android/app/google-services.json automatically
    await Firebase.initializeApp();
  }

  final themeProvider = ThemeProvider();
  await themeProvider.loadPreferences();
  await NotificationService.instance.initialize();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ListingProvider()),
        ChangeNotifierProvider(create: (_) => OfferProvider()),
        ChangeNotifierProvider(create: (_) => ChatProvider()),
        ChangeNotifierProvider(create: (_) => SafetyProvider()),
        ChangeNotifierProvider<ThemeProvider>.value(value: themeProvider),
      ],
      child: const KampusTradeApp(),
    ),
  );
}

class KampusTradeApp extends StatelessWidget {
  const KampusTradeApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();

    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeProvider.themeMode,
      initialRoute: AppRoutes.splash,
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case AppRoutes.splash:
            return MaterialPageRoute(builder: (_) => const SplashScreen());
          case AppRoutes.login:
            return MaterialPageRoute(builder: (_) => const LoginScreen());
          case AppRoutes.register:
            return MaterialPageRoute(builder: (_) => const RegisterScreen());
          case AppRoutes.main:
            return MaterialPageRoute(builder: (_) => const MainShell());
          case AppRoutes.detail:
            if (settings.arguments is ListingModel) {
              return MaterialPageRoute(
                builder: (_) => ItemDetailScreen(
                  listing: settings.arguments! as ListingModel,
                ),
              );
            }
            return MaterialPageRoute(builder: (_) => const MainShell());
          case AppRoutes.form:
            final existing = settings.arguments is ListingModel
                ? settings.arguments! as ListingModel
                : null;
            return MaterialPageRoute(
              builder: (_) => AddEditListingScreen(existingListing: existing),
            );
          case AppRoutes.chat:
            if (settings.arguments is ChatRoomModel) {
              return MaterialPageRoute(
                builder: (_) => ChatScreen(
                  chatRoom: settings.arguments! as ChatRoomModel,
                ),
              );
            }
            return MaterialPageRoute(builder: (_) => const ActiveChatsScreen());
          case AppRoutes.activeChats:
            return MaterialPageRoute(
              builder: (_) => const ActiveChatsScreen(),
            );
          case AppRoutes.savedItems:
            return MaterialPageRoute(builder: (_) => const SavedItemsScreen());
          case AppRoutes.settings:
            return MaterialPageRoute(builder: (_) => const SettingsScreen());
          case AppRoutes.about:
            return MaterialPageRoute(builder: (_) => const AboutScreen());
          default:
            return MaterialPageRoute(builder: (_) => const SplashScreen());
        }
      },
    );
  }
}
