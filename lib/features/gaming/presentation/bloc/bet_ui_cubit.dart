import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/bet_model.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/bet_ui_state.dart';

class BetUICubit extends Cubit<BetUIState> {
  BetUICubit() : super(BetUIInit());

  final List<BetModelGroup> _betList = [];
  List<BetModelGroup> get betList => _betList;

  int totalBets() {
    int count = 0;
    for (final group in _betList) {
      final length = (group.betList ?? []).length;
      count += length;
    }
    return count;
  }

  int totalAmount() {
    int amount = 0;
    for (final group in _betList) {
      final games = group.betList ?? [];
      for (final game in games) {
        amount += game.amount ?? 0;
      }
    }
    return amount;
  }

  void insert(BetModelGroup group, {bool notify = true}) {
    _betList.add(
      BetModelGroup(
        name: group.name,
        gAmount: group.gAmount,
        isSelected: group.isSelected,
        betList: List<BetModel>.from(
          (group.betList ?? []).map((bet) => BetModel.clone(bet)),
        ),
      ),
    );
    if (notify) {
      emit(BetUiItemAdded());
    }
  }

  void removeByGroupAt(int index) {
    if (index < 0 || index >= _betList.length) return;
    _betList.removeAt(index);
    emit(BetUiItemRemoved());
  }

  void removeByBetAt(String? bet, String? groupName) {
    if (_betList.isEmpty) return;
    _betList.removeWhere((group) {
      if (group.name == groupName) {
        group.betList?.removeWhere((b) => b.bet == bet);
        // return if true will remove group.
        return group.betList?.isEmpty == true;
      }
      return false;
    });
    emit(BetUiItemRemoved());
  }

  void updateDataAt(int index, String amount) {
    if (index < 0 || index >= _betList.length) return;
    final currentGroup = _betList[index];
    final betItems = currentGroup.betList;
    if (betItems == null || betItems.isEmpty) return;
    currentGroup.gAmount = amount;
    if (amount.contains('/')) {
      final splitAmounts = amount.split('/');
      for (int i = 0, l = splitAmounts.length; i < l; i++) {
        if (i < betItems.length) {
          betItems[i].amount = parseInt(splitAmounts[i]);
        }
      }
    } else {
      final parsedAmount = parseInt(amount);
      for (var b in betItems) {
        b.amount = parsedAmount;
      }
    }
    emit(BetUiItemUpdated());
  }

  void reset({bool notify = true}) {
    if (_betList.isEmpty) return;
    _betList.clear();
    if (notify) emit(BetUiReset());
  }
}
