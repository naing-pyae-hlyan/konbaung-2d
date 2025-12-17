class BetModelGroup {
  String? gName;
  String? gAmount;
  bool? isSelected;
  List<BetModel>? betList;
  BetModelGroup({
    required this.gName,
    required this.gAmount,
    required this.betList,
    this.isSelected = false,
  });

  static BetModelGroup clone(BetModelGroup g) => BetModelGroup(
    gName: g.gName,
    gAmount: g.gAmount,
    betList: g.betList,
    isSelected: g.isSelected,
  );

  BetModelGroup copyWith({
    String? gName,
    String? gAmount,
    bool? isSelected,
    List<BetModel>? betList,
  }) => BetModelGroup(
    gName: gName ?? this.gName,
    gAmount: gAmount ?? this.gAmount,
    betList: betList ?? this.betList,
    isSelected: isSelected ?? this.isSelected,
  );
}

class BetModel {
  String? bet;
  bool? isSelected;
  int? amount;
  BetModel({required this.bet, required this.isSelected, required this.amount});

  static BetModel clone(BetModel b) =>
      BetModel(bet: b.bet, isSelected: b.isSelected, amount: b.amount);

  BetModel copyWith({String? bet, bool? isSelected, int? amount}) => BetModel(
    bet: bet ?? this.bet,
    isSelected: isSelected ?? this.isSelected,
    amount: amount ?? this.amount,
  );
}
