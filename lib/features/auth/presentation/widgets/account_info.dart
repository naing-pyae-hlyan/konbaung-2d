import 'package:shwebo2d_v2/core_exp.dart';
import 'package:shwebo2d_v2/features/auth/data/models/profile_resp.dart';

class AccountInfo extends StatefulWidget {
  const AccountInfo({super.key});

  @override
  State<AccountInfo> createState() => _AccountInfoState();
}

class _AccountInfoState extends State<AccountInfo> {
  late AuthCubit authCubit;
  bool _showBalance = true;

  @override
  void initState() {
    super.initState();
    authCubit = context.read<AuthCubit>();
  }

  void _openAccount() {
    if (authCubit.alreadyLogin) context.push(const AccountInfoScreen());
  }

  void _openLogin() {
    context.pushAndRemoveUntil(const LoginScreen(), rootNavigator: true);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: BlocBuilder<AuthCubit, AuthState>(
          buildWhen: (previous, current) => current is ProfileDataState,
          builder: (context, state) {
            final data = authCubit.profileData;
            return data == null
                ? _buildGuest(scheme)
                : _buildProfile(data, scheme);
          },
        ),
      ),
    );
  }

  Widget _buildProfile(ProfileData data, ColorScheme scheme) {
    final profile = Row(
      spacing: 12,
      children: [
        _buildAvatar(data, scheme),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              headerText(
                data.name ?? 'အကောင့်ဝင်မည်',
                fontSize: 19,
                textColor: scheme.onSurface,
                fontFamily: null,
                maxLine: null,
                textScaler: null,
              ),
              Row(
                spacing: 6,
                children: [
                  Icon(Icons.phone_outlined, color: scheme.primary, size: 16),
                  Expanded(
                    child: normalText(
                      data.phone ?? '***********',
                      fontSize: 15,
                      textColor: scheme.onSurfaceVariant,
                      fontFamily: null,
                      maxLine: null,
                      textScaler: null,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (authCubit.alreadyLogin)
          Icon(Icons.chevron_right, color: scheme.primary),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (authCubit.alreadyLogin)
          Semantics(
            button: true,
            child: InkWell(
              onTap: _openAccount,
              borderRadius: BorderRadius.circular(12),
              child: profile,
            ),
          )
        else
          profile,
        if (!authCubit.can0Bet) ...[
          verticalHeight12,
          Divider(height: 1, color: scheme.outlineVariant),
          verticalHeight12,
          _buildBalance(data, scheme),
        ],
      ],
    );
  }

  Widget _buildAvatar(ProfileData data, ColorScheme scheme) {
    final initials = (data.name ?? '')
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part.characters.first.toUpperCase())
        .join();
    final url = data.profileUrl;
    return ExcludeSemantics(
      child: CircularProfile(
        url: url != null && url.trim().isNotEmpty ? url : null,
        size: 48,
        bgColor: primaryTonalColor,
        borderColor: scheme.outlineVariant,
        borderWidth: 1,
        errorWidget: Center(
          child: initials.isEmpty
              ? Icon(Icons.person_outline, color: scheme.primary)
              : Padding(
                  padding: const EdgeInsets.all(6),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: headerText(
                      initials,
                      textColor: scheme.primary,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      fontFamily: null,
                      maxLine: null,
                      textScaler: null,
                    ),
                  ),
                ),
        ),
      ),
    );
  }

  Widget _buildBalance(ProfileData data, ColorScheme scheme) {
    final label = normalText(
      'လက်ကျန်ငွေ',
      textColor: scheme.onSurfaceVariant,
      fontFamily: null,
      maxLine: null,
      textScaler: null,
    );
    final amount = richText(
      TextSpan(
        text: _showBalance ? (data.gem ?? "0").toCurrencyFormat() : '••••••',
        children: [
          if (_showBalance)
            TextSpan(
              text: ' ကျပ်',
              style: TextStyle(fontSize: 16, color: scheme.onSurfaceVariant),
            ),
        ],
      ),
      semanticsLabel: _showBalance ? null : 'လက်ကျန်ငွေ ဖျောက်ထားသည်',
      style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
    );
    final toggle = FilledButton.tonalIcon(
      onPressed: () => setState(() => _showBalance = !_showBalance),
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        foregroundColor: scheme.primary,
        backgroundColor: primaryTonalColor,
        side: BorderSide(color: scheme.outlineVariant),
      ),
      icon: Icon(
        _showBalance
            ? Icons.visibility_off_outlined
            : Icons.visibility_outlined,
        size: 20,
      ),
      label: normalText(
        _showBalance ? 'ဖျောက်မည်' : 'ပြမည်',
        textColor: scheme.primary,
        fontFamily: null,
        maxLine: null,
        textScaler: null,
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >=
            16 * MediaQuery.textScalerOf(context).scale(14)) {
          return Row(
            spacing: 12,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [label, amount],
                ),
              ),
              toggle,
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 4,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 8,
              children: [label, toggle],
            ),
            amount,
          ],
        );
      },
    );
  }

  Widget _buildGuest(ColorScheme scheme) {
    const loginLabel = 'အကောင့်ဖွင့်ပါ (သို့) login ဝင်ပါ';
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        verticalHeight16,
        headerText(
          'ကြိုဆိုပါတယ်!',
          fontSize: 18,
          textColor: scheme.onSurface,
          textAlign: TextAlign.center,
          fontFamily: null,
          maxLine: null,
          textScaler: null,
        ),
        verticalHeight16,
        OutlinedButton.icon(
          onPressed: _openLogin,
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
            iconColor: primaryColor,
          ),
          iconAlignment: IconAlignment.end,
          icon: const Icon(Icons.chevron_right),
          label: normalText(
            loginLabel,
            textColor: scheme.primary,
            textAlign: TextAlign.center,
            fontFamily: null,
            maxLine: null,
            textScaler: null,
          ),
        ),
        verticalHeight16,
      ],
    );
  }
}
