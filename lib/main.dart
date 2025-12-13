import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:flutter/services.dart';
import 'core_exp.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
Future<void> main() async {
  WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  // TODO: update firebase
  // firebase: start
  // await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // await FCMUtils.configure();
  // firebase: end

  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(MultiBlocProvider(providers: globalProviders, child: const MainApp()));
}
