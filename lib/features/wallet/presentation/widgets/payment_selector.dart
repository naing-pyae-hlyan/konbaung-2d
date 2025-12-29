import 'package:shwebo2d_v2/core_exp.dart';

class PaymentSelector extends StatefulWidget {
  final List<Payment>? initial;
  final Function(Payment) onSelectedPayment;
  const PaymentSelector({
    super.key,
    this.initial,
    required this.onSelectedPayment,
  });

  @override
  State<PaymentSelector> createState() => _PaymentSelectorState();
}

class _PaymentSelectorState extends State<PaymentSelector> {
  List<Payment> payments = [];
  List<Payment> parserPayment(List<Payment> payments) {
    if (payments.length == 1) {
      return [payments[0].copyWith(isSelected: true)];
    }
    return payments.map((p) => p.copyWith(isSelected: false)).toList();
  }

  @override
  void initState() {
    super.initState();

    payments = (widget.initial != null && widget.initial?.isNotEmpty == true)
        ? parserPayment(widget.initial ?? [])
        : parserPayment(context.read<AuthCubit>().loginData?.payments ?? []);
  }

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      children: List.generate(
        payments.length,
        (index) => _buildPayment(
          payments[index],
          onTap: () {
            setState(() {
              for (final p in payments) {
                p.isSelected = false;
              }
              payments[index].isSelected = !payments[index].isSelected;
            });
            if (payments[index].isSelected) {
              widget.onSelectedPayment(payments[index]);
            }
          },
        ),
      ),
    );
  }

  Widget _buildPayment(Payment payment, {required Function() onTap}) =>
      Clickable(
        onTap: onTap,
        borderRadius: BorderRadius.circular(defaultRadius + 4),
        child: Stack(
          children: [
            Container(
              width: context.width * 0.25,
              decoration: BoxDecoration(
                border: Border.all(
                  color: payment.isSelected ? darkBlue : hintColor,
                  width: 2,
                ),
                color: payment.isSelected ? blueBackgroundColor : Colors.white,
                borderRadius: BorderRadius.circular(defaultRadius),
              ),
              margin: const EdgeInsets.all(4),
              padding: const EdgeInsets.all(8),
              child: Column(
                children: [
                  networkImage(
                    context,
                    imageUrl: payment.logoUrl,
                    errWidget: const Icon(
                      Bootstrap.cash_coin,
                      size: 48,
                      color: darkBlue,
                    ),
                  ),
                  verticalHeight8,
                  headerText(payment.type, fontSize: 13),
                ],
              ),
            ),
            payment.isSelected
                ? Positioned(
                    top: 8,
                    right: 8,
                    child: const Icon(
                      Bootstrap.check_circle_fill,
                      color: successColor,
                      size: 16,
                    ),
                  )
                : emptyUI,
          ],
        ),
      );
}
