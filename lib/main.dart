import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'model/favorite_model.dart';
import 'model/user_model.dart';
import 'service/local_storage.dart';
import 'views/splash_page.dart';
import 'views/login_page.dart';
import 'views/list_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();


  Hive.registerAdapter(UserModelAdapter()); 
  Hive.registerAdapter(FavoriteItemAdapter());

  // CRITICAL: Open all Hive boxes BEFORE running app
  try {
    // Uncomment line below if you want to clear old data
    // await Hive.deleteBoxFromDisk('favorites');
    
    await Future.wait([
      Hive.openBox<FavoriteItem>('favorites'),
      LocalStorageService.init(),
      SharedPreferences.getInstance(),
    ]);
    print('✅ [MAIN] All boxes opened successfully');
  } catch (e, stackTrace) {
    print('❌ [MAIN] Error opening boxes: $e');
    print('❌ [MAIN] Stack trace: $stackTrace');
  }

  print('🚀 [MAIN] Running app...');
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      initialRoute: '/',
      routes: {
        '/': (context) => const SplashPage(),
        '/login': (context) => const LoginPage(),
      },
      onGenerateRoute: (settings) {
        print('🗺️ [ROUTE] Navigating to: ${settings.name}');
        print('🗺️ [ROUTE] Arguments: ${settings.arguments}');
        
        if (settings.name == '/list') {
          final args = settings.arguments as Map<String, dynamic>?;
          final username = args?['username'] ?? 'User';
          
          print('✅ [ROUTE] Creating ListPage with username: $username');
          
          return MaterialPageRoute(
            builder: (_) => ListPage(
              username: username,
            ),
          );
        }
        
        // fallback
        print('⚠️ [ROUTE] Unknown route, redirecting to Splash');
        return MaterialPageRoute(builder: (_) => const SplashPage());
      },
    );
  }
}