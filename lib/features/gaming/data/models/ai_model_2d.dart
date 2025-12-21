import 'package:shwebo2d_v2/features/gaming/data/models/bet_model.dart';

enum AiEnum { success, empty, invalid }

class AiModel2D {
  List<BetModelGroup> betList;
  AiEnum aiEnum;
  String? errorMsg;
  int? errorCode;
  AiModel2D({
    required this.betList,
    required this.aiEnum,
    this.errorCode,
    this.errorMsg,
  });
}
