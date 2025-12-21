import "package:shwebo2d_v2/core_exp.dart";
import 'package:provider/single_child_widget.dart';
import 'package:shwebo2d_v2/features/gaming/data/repository/bet_repository.dart';
import 'package:shwebo2d_v2/features/gaming/data/repository/live_repository.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/bet_cubit.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/bet_ui_cubit.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/keyboard_cubit_2d.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/live_cubit.dart';

List<SingleChildWidget> globalProviders = [
  // =========================================================
  // Core Services (App တစ်လျှောက်လုံး အသုံးပြုရန်)
  // =========================================================

  // DioClient ကို Singleton အဖြစ် အသုံးပြုရန်
  RepositoryProvider<DioClient>(create: (context) => DioClient()),

  // Repositories
  // 1. AuthRepository
  RepositoryProvider<AuthRepository>(
    create: (_) => AuthRepository(dioClient: DioClient()),
  ),
  // 2. BetRepository
  RepositoryProvider<BetRepository>(
    create: (_) => BetRepository(dioClient: DioClient()),
  ),
  // 3. BetRepository
  RepositoryProvider<LiveRepository>(
    create: (_) => LiveRepository(dioClient: DioClient()),
  ),

  // Cubits
  // 1. AuthCubit
  BlocProvider<AuthCubit>(
    create: (context) =>
        AuthCubit(authRepository: context.read<AuthRepository>()),
  ),
  // 2. KeyboardCubit2D
  BlocProvider<KeyboardCubit2D>(create: (_) => KeyboardCubit2D()),
  // 3. BetUICubit
  BlocProvider<BetUICubit>(create: (_) => BetUICubit()),
  // 4. BetCubit
  BlocProvider<BetCubit>(
    create: (context) => BetCubit(betRepository: context.read<BetRepository>()),
  ),
  // 5. LiveCubit
  BlocProvider<LiveCubit>(
    create: (context) =>
        LiveCubit(liveRepository: context.read<LiveRepository>()),
  ),
];
