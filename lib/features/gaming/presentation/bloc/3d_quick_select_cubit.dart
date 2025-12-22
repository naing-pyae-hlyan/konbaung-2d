import 'package:shwebo2d_v2/features/gaming/data/models/bet_model.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/2d_3d_quick_select_state.dart';

import '../../../../core_exp.dart';

enum QuickSelectEnum3D { APUU, HUNDRED }

class QuickSelectCubit3D extends Cubit<QuickSelectState> {
  QuickSelectCubit3D() : super(QuickSelectInitial());

  // နောက်ဆုံးရွေးပြီးချိန် ထိုးရန်
  final List<BetModel> _selectedQuickBets = [];
  List<BetModel> get selectedQuickBets => _selectedQuickBets;

  // အပူး
  final List<BetModel> aPuuQuickBets = [];
  // ရာဂဏန်း
  final List<BetModel> hundredQuickBets = [];

  void startInit() {
    _selectedQuickBets.clear();
    aPuuQuickBets.clear();
    hundredQuickBets.clear();
    for (String apu in aPuuNumberList3D) {
      aPuuQuickBets.add(BetModel(bet: apu, isSelected: false, amount: 0));
    }
    for (String hundred in hundredList3D) {
      hundredQuickBets.add(
        BetModel(bet: hundred, isSelected: false, amount: 0),
      );
    }
  }

  bool get selectedLotayaBetsHasData {
    final allLists = [aPuuQuickBets, hundredQuickBets];

    return allLists.any(
      (list) => list.any((BetModel bet) => bet.isSelected == true),
    );
  }

  void quickBets(
    String amount, {
    required Function(List<BetModel>) onCompleted,
  }) {
    _selectedQuickBets.clear();
    if (_lotayaIsEmpty()) return;
    final parseAmount = parseInt(amount);
    final allLists = [aPuuQuickBets, hundredQuickBets];
    for (var quick in allLists) {
      for (var bet in quick) {
        if (bet.isSelected == true) {
          final betModel = BetModel(
            bet: bet.bet,
            isSelected: true,
            amount: parseAmount,
          );
          _selectedQuickBets.add(betModel);
        }
      }
    }

    onCompleted(_selectedQuickBets);
  }

  bool _lotayaIsEmpty() {
    return aPuuQuickBets.isEmpty && hundredQuickBets.isEmpty;
  }

  void setSelectedBet(int index, QuickSelectEnum3D lotaya) {
    bool notify = true;

    switch (lotaya) {
      case QuickSelectEnum3D.APUU:
        if (index >= aPuuQuickBets.length) {
          notify = false;
          return;
        }
        aPuuQuickBets[index].isSelected = !aPuuQuickBets[index].isSelected!;
        break;
      case QuickSelectEnum3D.HUNDRED:
        if (index >= hundredQuickBets.length) {
          notify = false;
          return;
        }
        hundredQuickBets[index].isSelected =
            !hundredQuickBets[index].isSelected!;
        break;
    }

    if (notify) emit(QuickSelectDoBet());
  }
}
