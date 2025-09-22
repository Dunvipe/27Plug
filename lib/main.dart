// ignore_for_file: equal_keys_in_map, use_build_context_synchronously
import 'dart:async';

import 'package:challenge/utilities/helper_classes/main_helper.dart';
import 'package:devicelocale/devicelocale.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:challenge/models/UserModel.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart';
import 'package:url_strategy/url_strategy.dart';
import 'app.dart';
import 'configurations/global_config.dart';
import 'configurations/global_setup.dart';
import 'configurations/models_config.dart';
import 'controller/state_menager_controller.dart';
import 'firebase_options.dart';
import 'package:hive_flutter/hive_flutter.dart';

final scaffoldKey = GlobalKey<ScaffoldMessengerState>();

Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Adicionar lógica para tratar mensagens em background
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // Processar a mensagem conforme necessário
}

Future<void> main() async {
  try {
    WidgetsFlutterBinding.ensureInitialized();

    // Get, define and initialize global controller
    final controller = Get.put(Controller(), permanent: true);
    await controller.initialize();

    await Future.wait([
      Hive.initFlutter(),
      EasyLocalization.ensureInitialized(),
      Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform),
    ]);

    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

    // Configurações de UI
    await _configureSystemUI();

    if (MainHelper.isWebPlatform()) {
      setPathUrlStrategy();
    }

    // Inicialização do Parse
    await _initializeParse();

    runApp(
      EasyLocalization(
        supportedLocales: Config.languages,
        path: 'assets/translations',
        fallbackLocale: Locale(Config.defaultLanguage),
        child: const PlugApp(),
      ),
    );
  } catch (e, stackTrace) {
    debugPrint('Erro durante a inicialização: $e');
    debugPrint(stackTrace.toString());
    rethrow; // Ou trate o erro de forma apropriada
  }
}

Future<void> _configureSystemUI() async {
  await SystemChrome.setEnabledSystemUIMode(
    SystemUiMode.manual,
    overlays: [SystemUiOverlay.bottom, SystemUiOverlay.top],
  );

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
}

Future<void> _initializeParse() async {
  final currentLocale = await Devicelocale.currentLocale;
  
  await Parse().initialize(
    Config.appId,
    Config.serverUrl,
    clientKey: Config.clientKey,
    liveQueryUrl: Config.liveQueryUrl,
    masterKey: Config.masterKey,
    autoSendSessionId: true,
    coreStore: MainHelper.isWebPlatform()
        ? await CoreStoreSharedPrefsImp.getInstance()
        : await CoreStoreSembastImp.getInstance(password: Config.appId),
    debug: Setup.isDebug,
    appName: Setup.appName,
    appPackageName: Setup.appPackageName,
    appVersion: Setup.appVersion,
    locale: currentLocale,
    parseUserConstructor: (username, password, email,
            {client, debug, sessionToken}) =>
        UserModel(username, password, email),
    registeredSubClassMap: AppModels.subClassMap,
  );
}
