import "package:provider/single_child_widget.dart";
import "package:shwebo2d_v2/core_exp.dart";
import "auth_repository.dart";

// App ရဲ့ main.dart မှာ ဒီ Providers တွေကို ထည့်သွင်းရပါမယ်
List<SingleChildWidget> authProviders = [
  // 1.
  RepositoryProvider<AuthRepository>(
    create: (_) => AuthRepository(dioClient: DioClient()),
  ),

  // 2. Cubit/BLoC
  BlocProvider(
    create: (context) =>
        LoginCubit(authRepository: context.read<AuthRepository>()),
  ),
];
