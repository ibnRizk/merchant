import 'package:flutter/material.dart';

import '../../../../core/utils/price_format.dart';
import '../../../../core/utils/values/app_colors.dart';
import '../../../../core/utils/values/strings.dart';

/// Medicines, delivery and the total the customer is asked to pay. A row
/// whose amount is unknown is left out; nothing renders without a total.
class QuoteTotals extends StatelessWidget {
  const QuoteTotals({
    super.key,
    required this.medicines,
    required this.deliveryFee,
    required this.total,
    required this.currency,
  });

  final double? medicines;
  final double? deliveryFee;
  final double? total;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final double? customerTotal = total;
    if (customerTotal == null && deliveryFee == null) {
      return const SizedBox.shrink();
    }
    final AppColors colors = context.colors;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (medicines case final double amount)
            _Row(
              label: Strings.medicinesAmount,
              value: formatMoney(amount, currency),
            ),
          if (deliveryFee case final double fee)
            _Row(label: Strings.deliveryFee, value: formatMoney(fee, currency)),
          if (customerTotal != null) ...<Widget>[
            Divider(color: colors.border, height: 16),
            _Row(
              label: Strings.customerTotal,
              value: formatMoney(customerTotal, currency),
              isEmphasized: true,
            ),
          ],
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.label,
    required this.value,
    this.isEmphasized = false,
  });

  final String label;
  final String value;
  final bool isEmphasized;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.colors;
    final TextStyle style = TextStyle(
      fontFamily: 'Cairo',
      fontSize: isEmphasized ? 14.5 : 13,
      fontWeight: isEmphasized ? FontWeight.w800 : FontWeight.w500,
      color: isEmphasized ? colors.textPrimary : colors.textSecondary,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: <Widget>[
          Expanded(child: Text(label, style: style)),
          Text(value, style: style),
        ],
      ),
    );
  }
}
