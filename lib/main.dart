import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:get_storage/get_storage.dart';

import 'app/routes/app_pages.dart';
import 'app/routes/app_routes.dart';
import 'app/themes/app_theme.dart';
import 'core/constants/payment_constants.dart';
import 'core/values/strings.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize GetStorage
  await GetStorage.init();
  
  // Initialize Stripe
  Stripe.publishableKey = PaymentConstants.stripePublishableKey;
  
  // Set system UI overlay style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.white,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );
  
  // Set preferred orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  
  runApp(const TapToPayApp());
}

class TapToPayApp extends StatelessWidget {
  const TapToPayApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      
      // Theme Configuration
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      
      // Routing Configuration
      initialRoute: Routes.HOME,
      getPages: AppPages.routes,
      
      // GetX Configuration
      defaultTransition: Transition.cupertino,
      transitionDuration: const Duration(milliseconds: 300),
      
      // Locale Configuration
      locale: const Locale('en', 'US'),
      fallbackLocale: const Locale('en', 'US'),
      
      // Global Configuration
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(
              MediaQuery.of(context).textScaler.scale(1.0).clamp(0.8, 1.2),
            ),
          ),
          child: child!,
        );
      },
      
      // Error Handling
      onReady: () {
        _initializeApp();
      },
      
      // Global Widgets
      // scaffoldMessengerKey handled by GetX automatically
    );
  }

  /// Initialize app after startup
  void _initializeApp() {
    // Initialize services
    _initializeServices();
    
    // Setup error handling
    _setupErrorHandling();
    
    // Check for updates or perform initial setup
    _performInitialSetup();
  }

  /// Initialize required services
  void _initializeServices() {
    try {
      // Initialize Stripe
      Stripe.instance.applySettings();
      
      // Initialize GetStorage
      GetStorage.init();
      
      // Other service initializations can be added here
      
    } catch (e) {
      debugPrint('Service initialization error: $e');
    }
  }

  /// Setup global error handling
  void _setupErrorHandling() {
    // Handle Flutter errors
    FlutterError.onError = (FlutterErrorDetails details) {
      FlutterError.presentError(details);
      debugPrint('Flutter Error: ${details.exception}');
    };

    // Handle platform errors
    PlatformDispatcher.instance.onError = (error, stack) {
      debugPrint('Platform Error: $error');
      return true;
    };
  }

  /// Perform initial app setup
  void _performInitialSetup() {
    // Check NFC availability
    _checkNfcAvailability();
    
    // Load user preferences
    _loadUserPreferences();
    
    // Initialize payment settings
    _initializePaymentSettings();
  }

  /// Check NFC availability on device
  void _checkNfcAvailability() {
    // This would typically be done through the NFC service
    // For now, we'll just log it
    debugPrint('Checking NFC availability...');
  }

  /// Load user preferences from storage
  void _loadUserPreferences() {
    try {
      final storage = GetStorage();
      // Load user preferences here
      debugPrint('Loading user preferences...');
    } catch (e) {
      debugPrint('Error loading user preferences: $e');
    }
  }

  /// Initialize payment settings
  void _initializePaymentSettings() {
    try {
      // Initialize payment-related settings
      debugPrint('Initializing payment settings...');
    } catch (e) {
      debugPrint('Error initializing payment settings: $e');
    }
  }
}

// Global error widget for better error handling
class GlobalErrorWidget extends StatelessWidget {
  final FlutterErrorDetails details;

  const GlobalErrorWidget(this.details, {super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline,
                size: 64,
                color: Colors.red,
              ),
              const SizedBox(height: 16),
              Text(
                'Something went wrong',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                'Please restart the app',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () {
                  // Restart app logic
                },
                child: const Text('Restart App'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// App lifecycle manager
class AppLifecycleManager extends GetxService with WidgetsBindingObserver {
  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    super.onClose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    
    switch (state) {
      case AppLifecycleState.resumed:
        _onAppResumed();
        break;
      case AppLifecycleState.paused:
        _onAppPaused();
        break;
      case AppLifecycleState.detached:
        _onAppDetached();
        break;
      case AppLifecycleState.inactive:
        _onAppInactive();
        break;
      case AppLifecycleState.hidden:
        _onAppHidden();
        break;
    }
  }

  void _onAppResumed() {
    debugPrint('App resumed');
    // Handle app resume logic
  }

  void _onAppPaused() {
    debugPrint('App paused');
    // Handle app pause logic
  }

  void _onAppDetached() {
    debugPrint('App detached');
    // Handle app detach logic
  }

  void _onAppInactive() {
    debugPrint('App inactive');
    // Handle app inactive logic
  }

  void _onAppHidden() {
    debugPrint('App hidden');
    // Handle app hidden logic
  }
}