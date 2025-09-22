import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'package:challenge/configurations/parse_config.dart';
import 'package:challenge/services/analytics_service.dart';
import 'package:challenge/services/navigation_service.dart';

import 'package:challenge/views/global/global_loading_page.dart';
import 'package:challenge/services/push_notification_service.dart';
import 'package:challenge/utilities/main_utilities/theme.dart';

import 'configurations/global_setup.dart';
import 'configurations/router_config.dart';
import 'main.dart';
import 'models/UserModel.dart';
import 'utilities/helper_classes/main_helper.dart';

class PlugApp extends StatefulWidget {
  const PlugApp({Key? key}) : super(key: key);

  @override
  // ignore: library_private_types_in_public_api
  _PlugAppState createState() => _PlugAppState();
}

class _PlugAppState extends State<PlugApp>
    with WidgetsBindingObserver {
  late FirebaseMessaging messaging;
  FlutterLocalNotificationsPlugin? flutterLocalNotificationsPlugin;
  UserModel? currentUser;

  _checkAndroidNotificationsPermission() async {
    if (MainHelper.isAndroidPlatform()) {
      PermissionStatus status = await Permission.notification.status;
      PermissionStatus status2 = await Permission.scheduleExactAlarm.status;

      if (status.isDenied || status2.isDenied) {
        Map<Permission, PermissionStatus> statuses =
        await [Permission.notification,
          Permission.scheduleExactAlarm].request();

        if (statuses[Permission.notification]!.isGranted
            && statuses[Permission.scheduleExactAlarm]!.isGranted) {
        } else {
          /*MainHelper.showDialogPermission(
              context: context,
              title: "permissions.notification_access_denied".tr(),
              confirmButtonText: "permissions.okay_settings".tr().toUpperCase(),
              message: "permissions.notification_access_denied_explain"
                  .tr(namedArgs: {"PlugApp_name": Setup.PlugAppName}),
              onPressed: () {
                MainHelper.hideLoadingDialog(context);
                openPlugAppSettings();
              }
          );*/
        }
      } else if (status.isPermanentlyDenied && status2.isPermanentlyDenied) {
        openAppSettings();
      }
    }
  }

  @override
  void initState() {
    messaging = FirebaseMessaging.instance;
    flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

    if (!MainHelper.isWebPlatform()) {
      // context.read<CallsProvider>().connectAgoraRtm();

      PushNotificationService(
        messaging,
        currentUser,
        flutterLocalNotificationsPlugin!,
      ).initialise();
    }
    WidgetsBinding.instance.addObserver(this);

    super.initState();

    // Call the single instance of the parse config params class
    ParseConfigParams parseConfigInstance = ParseConfigParams();
    configParams(parseConfigInstance);

    Analytics analytics = Analytics();
    analytics.setView();

    _checkAndroidNotificationsPermission();
  }

  configParams(ParseConfigParams parseConfigInstance){}

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      scaffoldMessengerKey: scaffoldKey,
      routes: AppRouter.routes,
      title: Setup.appName,
      debugShowCheckedModeBanner: false,
      theme: lightThemeData(context),
      darkTheme: darkThemeData(context),
      themeMode: ThemeMode.system,
      localizationsDelegates: context.localizationDelegates,
      supportedLocales: context.supportedLocales,
      navigatorKey: NavigationService.navigatorKey,
      locale: context.locale,
      navigatorObservers: [AppRouter.routeObserver],
      // initialRoute: '/',
      home: FutureBuilder<UserModel?>(
        future: MainHelper.getUser(currentUser),
        builder: (context, snapshot) {
          switch (snapshot.connectionState) {
            case ConnectionState.none:
            case ConnectionState.waiting:
              return Scaffold(body: MainHelper.appLoadingLogo(),);
            default:
              if (snapshot.hasData) {
                return GlobalLoadingPage(currentUser: snapshot.data,);
              } else {
                return const GlobalLoadingPage();
              }
          }
        },
      ),
    );
  }

}