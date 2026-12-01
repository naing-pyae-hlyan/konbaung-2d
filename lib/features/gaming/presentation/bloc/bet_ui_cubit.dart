import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/gaming/data/models/bet_model.dart';
import 'package:shwebo2d_v2/features/gaming/presentation/bloc/bet_ui_state.dart';

class BetUICubit extends Cubit<BetUIState> {
  BetUICubit() : super(BetUIInit());

  final List<BetModelGroup> _betList = [];
  List<BetModelGroup> get betList => _betList;

  // For bet
  List<BetModel> get allBets {
    final List<BetModel> bets = [];
    for (final group in _betList) {
      final games = group.betList ?? [];
      bets.addAll(games);
    }
    return bets;
  }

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

  void insertMultiple2D(List<BetModelGroup> groups) {
    for (final group in groups) {
      insert(group, notify: false);
    }
    emit(BetUiItemAdded());
  }

  void insertMultiple3D(List<BetModel> bets) {
    for (final bet in bets) {
      insert(
        BetModelGroup(name: bet.bet, gAmount: "${bet.amount}", betList: [bet]),
      );
    }
    emit(BetUiItemAdded());
  }

  void removeByGroupAt(int index) {
    if (index < 0 || index >= _betList.length) return;
    _betList.removeAt(index);
    emit(BetUiItemRemoved());
  }

  void removeByBetAt(String? bet, String? groupName) {
    // ၁။ ဖျက်ချင်တဲ့ Group ရဲ့ index ကို အရင်ရှာမယ်
    final int index = _betList.indexWhere((group) => group.name == groupName);
    if (index == -1) return; // ရှာမတွေ့ရင် ဘာမှမလုပ်ဘူး

    final group = _betList[index];

    // ၂။ သတ်မှတ်ထားတဲ့ bet ကို အရင်ဖျက်တယ်
    group.betList?.removeWhere((b) => b.bet == bet);

    // ၃။ '*' ပါခဲ့ရင် Group တစ်ခုလုံးကို ဖျက်ပြီး ကျန်တာကို အဲ့ဒီ index နေရာကနေ စထည့်မယ်
    if (groupName?.contains("*") == true) {
      // မူလ Group ကြီးကို အရင်ဖျက်ထုတ်လိုက်တယ်
      _betList.removeAt(index);

      // ကျန်တဲ့ item တွေကို ပြောင်းပြန်လှန် (reversed) ပြီး အဲ့ဒီ index မှာပဲ တန်းစီထည့်မယ်
      // reversed လုပ်ရတာက insert(index, ...) လုပ်တဲ့အခါ order မပြောင်းသွားအောင်လို့ပါ
      final remainingItems = group.betList ?? [];
      for (var i = remainingItems.length - 1; i >= 0; i--) {
        final remainingBet = remainingItems[i];
        _betList.insert(
          index,
          BetModelGroup(
            name: remainingBet.bet,
            gAmount: remainingBet.amount?.toString(),
            betList: [remainingBet],
          ),
        );
      }
    } else {
      // '*' မပါရင် list အားသွားမှ Group ကို ဖျက်မယ်
      if (group.betList?.isEmpty == true) {
        _betList.removeAt(index);
      }
    }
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
      if (splitAmounts.length == 2 &&
          currentGroup.name?.contains('R') == true) {
        // Keyboard entry puts the direct number first, then its permutations.
        final directAmount = parseInt(splitAmounts.first);
        final reverseAmount = parseInt(splitAmounts.last);
        for (final (index, bet) in betItems.indexed) {
          bet.amount = index == 0 ? directAmount : reverseAmount;
        }
      } else {
        for (
          var index = 0;
          index < splitAmounts.length && index < betItems.length;
          index++
        ) {
          betItems[index].amount = parseInt(splitAmounts[index]);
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
