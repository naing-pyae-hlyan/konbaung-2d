class BetAgent {
  const BetAgent({
    required this.id,
    required this.name,
    required this.balance,
    required this.commission2D,
    required this.commission3D,
    this.phone,
  });

  final int id;
  final String name;
  final String balance;
  final int commission2D;
  final int commission3D;
  final String? phone;

  bool canCover(int amount) =>
      (int.tryParse(balance.replaceAll(',', '')) ?? 0) >= amount;

  static BetAgent? fromJson(Map<dynamic, dynamic> json) {
    final id = int.tryParse('${json['id']}');
    if (id == null || id <= 0) return null;
    final name = json['name']?.toString().trim();
    return BetAgent(
      id: id,
      name: name != null && name.isNotEmpty ? name : 'Client #$id',
      phone: json['phone']?.toString(),
      balance: json['gem']?.toString() ?? '0',
      commission2D: int.tryParse('${json['two_d_commession']}') ?? 0,
      commission3D: int.tryParse('${json['three_d_commession']}') ?? 0,
    );
  }
}
