import "package:shwebo2d_v2/core_exp.dart";
import 'package:provider/single_child_widget.dart';
import 'package:shwebo2d_v2/data/repositories/auth_injector.dart';

List<SingleChildWidget> globalProviders = [
  // =========================================================
  // Core Services (App တစ်လျှောက်လုံး အသုံးပြုရန်)
  // =========================================================

  // DioClient ကို Singleton အဖြစ် အသုံးပြုရန်
  RepositoryProvider<DioClient>(create: (context) => DioClient()),

  // =========================================================
  // Feature/Module Providers (Auth)
  // =========================================================
  // Auth Feature ထဲက Repository/Cubit Providers တွေကို ဒီမှာ ထည့်သွင်း
  ...authProviders,

  // အခြားသော Features (ဥပမာ: ProductRepository, OrderCubit) များလည်း ဒီနေရာမှာ ဆက်တိုက် ထည့်သွင်းရပါမယ်။
];
