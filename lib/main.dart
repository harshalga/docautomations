
import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'package:docautomations/common/app_theme.dart';
import 'package:docautomations/services/support_api_service.dart';

//-----------------------------------------------------------------------------
// APPLICATION
//-----------------------------------------------------------------------------

import 'package:docautomations/widgets/app_entry_point.dart';

//-----------------------------------------------------------------------------
// CONTROLLER
//-----------------------------------------------------------------------------

import 'package:docautomations/controllers/application_controller.dart';

//-----------------------------------------------------------------------------
// PROVIDERS
//-----------------------------------------------------------------------------

import 'package:docautomations/providers/authentication_provider.dart';

//-----------------------------------------------------------------------------
// REPOSITORIES
//-----------------------------------------------------------------------------

import 'package:docautomations/repositories/doctor_repository.dart';
import 'package:docautomations/repositories/reference_data_repository.dart';
import 'package:docautomations/repositories/layout_repository.dart';
import 'package:docautomations/repositories/prescription_repository.dart';
import 'package:docautomations/repositories/patient_repository.dart';
import 'package:docautomations/repositories/theme_repository.dart';

//-----------------------------------------------------------------------------
// API SERVICES
//-----------------------------------------------------------------------------

import 'package:docautomations/services/doctor_api_service.dart';
import 'package:docautomations/services/reference_data_api_service.dart';
import 'package:docautomations/services/layout_api_service.dart';
import 'package:docautomations/services/prescription_api_service.dart';
import 'package:docautomations/services/patient_api_service.dart';
import 'package:docautomations/services/theme_api_service.dart';
import 'package:docautomations/services/theme_cache/theme_cache_manager.dart';

//-----------------------------------------------------------------------------
// APPLICATION SERVICES
//-----------------------------------------------------------------------------

import 'package:docautomations/application/application_bootstrapper.dart';
import 'package:docautomations/device_assets/asset_manager.dart';
import 'package:docautomations/storage/local_storage_service.dart';
import 'package:docautomations/services/logger_service.dart';
import 'package:docautomations/services/global_loader.dart';
import 'package:docautomations/commonwidget/global_loader_overlay.dart';

//-----------------------------------------------------------------------------
// MAIN
//-----------------------------------------------------------------------------

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  //-------------------------------------------------------------------------
  // LOGGING SERVICE
  //-------------------------------------------------------------------------

  await LoggerService.init();

  //-------------------------------------------------------------------------
  // GLOBAL ERROR HANDLERS
  //-------------------------------------------------------------------------

  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);

    unawaited(
      LoggerService.logFlutterError(details),
    );
  };

  PlatformDispatcher.instance.onError = (
    Object error,
    StackTrace stack,
  ) {
    unawaited(
      LoggerService.logZonedError(error, stack),
    );

    return true;
  };

  //-------------------------------------------------------------------------
  // LOCAL SERVICES
  //-------------------------------------------------------------------------

  final localStorage = const LocalStorageService();

  final assetManager = AssetManager();

  final themeCacheManager = ThemeCacheManager();

  //-------------------------------------------------------------------------
  // API SERVICES
  //-------------------------------------------------------------------------

  final doctorApiService = DoctorApiService();

  final referenceDataApiService = ReferenceDataApiService();

  final layoutApiService = LayoutApiService();

  final prescriptionApiService = PrescriptionApiService();

  final patientApiService = PatientApiService();

  final themeApiService = ThemeApiService();

  //-------------------------------------------------------------------------
  // REPOSITORIES
  //-------------------------------------------------------------------------

  final doctorRepository = DoctorRepository(
    apiService: doctorApiService,
  );

  final referenceDataRepository = ReferenceDataRepository(
    apiService: referenceDataApiService,
    localStorage: localStorage,
  );

  final layoutRepository = LayoutRepository(
    apiService: layoutApiService,
  );

  final prescriptionRepository = PrescriptionRepository(
    apiService: prescriptionApiService,
  );

  final patientRepository = PatientRepository(
    apiService: patientApiService,
  );

  final themeRepository = ThemeRepository(
    apiService: themeApiService,
  );

  //-------------------------------------------------------------------------
  // APPLICATION BOOTSTRAPPER
  //-------------------------------------------------------------------------

  final applicationBootstrapper = ApplicationBootstrapper(
    doctorRepository: doctorRepository,
    referenceDataRepository: referenceDataRepository,
    layoutRepository: layoutRepository,
    assetManager: assetManager,
    localStorage: localStorage,
  );

  //-------------------------------------------------------------------------
  // RUN APPLICATION
  //-------------------------------------------------------------------------

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => GlobalLoader(),
        ),

        //---------------------------------------------------------------------
        // AUTHENTICATION
        //---------------------------------------------------------------------

        ChangeNotifierProvider(
          create: (_) => AuthenticationProvider(),
        ),

        Provider<SupportApiService>(
          create: (_) => SupportApiService(),
        ),

        //---------------------------------------------------------------------
        // APPLICATION DEPENDENCIES
        //---------------------------------------------------------------------

        Provider<DoctorRepository>.value(
          value: doctorRepository,
        ),

        Provider<ReferenceDataRepository>.value(
          value: referenceDataRepository,
        ),

        Provider<LayoutRepository>.value(
          value: layoutRepository,
        ),

        Provider<PrescriptionRepository>.value(
          value: prescriptionRepository,
        ),

        Provider<PatientRepository>.value(
          value: patientRepository,
        ),

        Provider<ThemeRepository>.value(
          value: themeRepository,
        ),

        Provider<ThemeCacheManager>.value(
          value: themeCacheManager,
        ),

        Provider<AssetManager>.value(
          value: assetManager,
        ),

        Provider<LocalStorageService>.value(
          value: localStorage,
        ),

        Provider<ApplicationBootstrapper>.value(
          value: applicationBootstrapper,
        ),

        ChangeNotifierProvider(
          create: (_) => ApplicationController(
            initializer: applicationBootstrapper,
            assetManager: assetManager,
          ),
        ),
      ],

      child: const PrescriptorApp(),
    ),
  );
}

//-----------------------------------------------------------------------------
// PRESCRIPTOR APPLICATION
//-----------------------------------------------------------------------------

class PrescriptorApp extends StatelessWidget {
  const PrescriptorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,

      title: 'Prescriptor',

      //-------------------------------------------------------------------------
      // LOCALIZATION
      //-------------------------------------------------------------------------

      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],

      supportedLocales: const [
        Locale('en', 'IN'),
        Locale('en', 'GB'),
      ],

      //-------------------------------------------------------------------------
      // THEME
      //-------------------------------------------------------------------------

      theme: AppTheme.light,

      builder: (context, child) {
        return GlobalLoaderOverlay(
          child: child ?? const SizedBox.shrink(),
        );
      },

      //-------------------------------------------------------------------------
      // APPLICATION ENTRY POINT
      //-------------------------------------------------------------------------

      home: const AppEntryPoint(),
    );
  }
}
