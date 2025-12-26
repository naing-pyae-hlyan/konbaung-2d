import "package:shwebo2d_v2/core_exp.dart";
import 'package:provider/single_child_widget.dart';
import 'package:shwebo2d_v2/features/gaming/data/repository/game_repository.dart';
import 'package:shwebo2d_v2/features/gaming/data/repository/live_repository.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/game_cubit.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/bet_ui_cubit.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/keyboard_cubit.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/live_cubit.dart';
import 'package:shwebo2d_v2/features/information/data/repository/info_repository.dart';
import 'package:shwebo2d_v2/features/information/presentation/bloc/info_cubit.dart';
import 'package:shwebo2d_v2/features/wallet/data/repository/wallet_repository.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/bloc/wallet_cubit.dart';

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
  RepositoryProvider<GameRepository>(
    create: (_) => GameRepository(dioClient: DioClient()),
  ),
  // 3. LiveRepository
  RepositoryProvider<LiveRepository>(
    create: (_) => LiveRepository(dioClient: DioClient()),
  ),
  // 4. InformationRepository
  RepositoryProvider<InfoRepository>(
    create: (_) => InfoRepository(dioClient: DioClient()),
  ),
  // 5. WalletRepository
  RepositoryProvider<WalletRepository>(
    create: (_) => WalletRepository(dioClient: DioClient()),
  ),

  // Cubits
  // 1. AuthCubit
  BlocProvider<AuthCubit>(
    create: (context) =>
        AuthCubit(authRepository: context.read<AuthRepository>()),
  ),
  // 2. KeyboardCubit2D
  BlocProvider<KeyboardCubit>(create: (_) => KeyboardCubit()),
  // 3. BetUICubit
  BlocProvider<BetUICubit>(create: (_) => BetUICubit()),
  // 4. BetCubit
  BlocProvider<GameCubit>(
    create: (context) =>
        GameCubit(betRepository: context.read<GameRepository>()),
  ),
  // 5. LiveCubit
  BlocProvider<LiveCubit>(
    create: (context) =>
        LiveCubit(liveRepository: context.read<LiveRepository>()),
  ),
  // 6. InfoCubit
  BlocProvider<InfoCubit>(
    create: (context) =>
        InfoCubit(infoRepository: context.read<InfoRepository>()),
  ),
  // 7. InfoCubit
  BlocProvider<WalletCubit>(
    create: (context) =>
        WalletCubit(walletRepository: context.read<WalletRepository>()),
  ),
];
