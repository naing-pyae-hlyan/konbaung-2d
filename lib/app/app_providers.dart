import "package:shwebo2d_v2/core_exp.dart";
import 'package:provider/single_child_widget.dart';

List<SingleChildWidget> globalProviders = [
  // =========================================================
  // Core Services (App တစ်လျှောက်လုံး အသုံးပြုရန်)
  // =========================================================

  // DioClient ကို Singleton အဖြစ် အသုံးပြုရန်
  RepositoryProvider<DioClient>(create: (context) => DioClient()),

  // 1.
  RepositoryProvider<AuthRepository>(
    create: (_) => AuthRepository(dioClient: DioClient()),
  ),

  // 2. AuthCubit
  BlocProvider<AuthCubit>(
    create: (context) =>
        AuthCubit(authRepository: context.read<AuthRepository>()),
  ),

 
];
