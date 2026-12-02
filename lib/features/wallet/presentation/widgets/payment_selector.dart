import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/wallet/presentation/widgets/wallet_payment_account.dart';

class PaymentSelector extends StatefulWidget {
  const PaymentSelector({
    super.key,
    this.initial,
    this.selectedBank,
    required this.onSelectedPayment,
  });

  final List<Payment>? initial;
  final String? selectedBank;
  final ValueChanged<Payment> onSelectedPayment;

  @override
  State<PaymentSelector> createState() => _PaymentSelectorState();
}

class _PaymentSelectorState extends State<PaymentSelector> {
  late final List<Payment> _payments;
  int? _selectedIndex;

  @override
  void initState() {
    super.initState();
    _payments = widget.initial?.isNotEmpty == true
        ? widget.initial!
        : (context.read<AuthCubit>().loginData?.payments ?? []);
    final selectedBank = widget.selectedBank;
    if (selectedBank != null) {
      final index = _payments.indexWhere(
        (bank) => bank.bankName == selectedBank,
      );
      if (index >= 0) _selectedIndex = index;
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.small,
      children: [
        for (final (index, bank) in _payments.indexed)
          Semantics(
            selected: index == _selectedIndex,
            child: Card.outlined(
              color: index == _selectedIndex ? primaryTonalColor : null,
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () {
                  setState(() => _selectedIndex = index);
                  widget.onSelectedPayment(bank.copyWith(isSelected: true));
                },
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.medium),
                  child: WalletPaymentAccount(
                    payment: Payment(
                      bankName: bank.bankName,
                      logoUrl: bank.logoUrl,
                    ),
                    trailing: Icon(
                      index == _selectedIndex
                          ? Icons.radio_button_checked
                          : Icons.radio_button_unchecked,
                      color: scheme.primary,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
