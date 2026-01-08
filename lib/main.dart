import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:flutter/services.dart';
import 'package:shwebo2d_v2/firebase_options.dart';
import 'core_exp.dart';
import 'core/services/local_notification_service.dart'; 

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  // firebase: start
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // initialize OS-level local notifications so they appear in the system notification center
  await LocalNotificationService.initialize(
    onSelectNotification: onSelectNotification,
  );

  await FCMUtils.configure();
  // firebase: end

  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(MultiBlocProvider(providers: globalProviders, child: const MainApp()));
}
