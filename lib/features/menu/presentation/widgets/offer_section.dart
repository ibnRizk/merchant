import 'package:flutter/material.dart';

import '../../../../core/utils/price_format.dart';
import '../../../../core/utils/request_time.dart';
import '../../../../core/utils/values/app_colors.dart';
import '../../../../core/utils/values/strings.dart';
import '../../../../core/widgets/app_dropdown_field.dart';
import '../../../../core/widgets/app_form_field.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../../../core/widgets/status_pill.dart';
import '../../../../core/widgets/surface_card.dart';
import '../../domain/entities/product_offer.dart';
import '../../domain/params/offer_draft.dart';
import '../utils/offer_display.dart';

/// The offer section's values. Owned (and disposed) by the form's State.
class OfferFields {
  final TextEditingController discount = TextEditingController();
  OfferDiscountType type = OfferDiscountType.percent;
  DateTime? startsAt;
  DateTime? endsAt;

  /// The product has an offer, or the merchant is adding one.
  bool isShown = false;

  /// The offer on the server; `null` when there is none.
  ProductOffer? saved;

  void fillFrom(ProductOffer? offer) {
    saved = offer;
    isShown = offer != null;
    discount.text = offer == null ? '' : formatPrice(offer.discount);
    type = offer?.type ?? OfferDiscountType.percent;
    startsAt = offer?.startsAt;
    endsAt = offer?.endsAt;
  }

  /// `null` when no offer is being edited.
  OfferDraft? get draft => isShown
      ? OfferDraft(
          discount: parsePrice(discount.text) ?? 0,
          type: type,
          startsAt: startsAt,
          endsAt: endsAt,
        )
      : null;

  void dispose() => discount.dispose();
}

/// The product's offer: discount, its type and its period. Saved with the
/// rest of the form.
class OfferSection extends StatefulWidget {
  const OfferSection({
    super.key,
    required this.fields,
    required this.currency,
    required this.onDelete,
  });

  final OfferFields fields;
  final String currency;

  /// Deletes the saved offer.
  final VoidCallback onDelete;

  @override
  State<OfferSection> createState() => _OfferSectionState();
}

class _OfferSectionState extends State<OfferSection> {
  OfferFields get _fields => widget.fields;

  /// An offer that was never saved is just dropped from the form.
  void _delete() => _fields.saved == null
      ? setState(() => _fields.fillFrom(null))
      : widget.onDelete();

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.colors;
    final OfferStatus? status = _fields.saved?.status;
    final (Color, Color)? pill = status?.pillColors(colors);
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(child: SectionTitle(Strings.offer)),
              if (status != null && pill != null)
                StatusPill(
                  label: status.label,
                  background: pill.$1,
                  textColor: pill.$2,
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            Strings.offerHint,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 12.5,
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          if (_fields.isShown)
            ..._buildFields(colors)
          else
            _SectionButton(
              icon: Icons.add_rounded,
              label: Strings.addOffer,
              color: colors.primary,
              onPressed: () => setState(() => _fields.isShown = true),
            ),
        ],
      ),
    );
  }

  List<Widget> _buildFields(AppColors colors) => <Widget>[
    LabeledField(
      label: Strings.offerDiscountType,
      child: AppDropdownField<OfferDiscountType>(
        options: <DropdownOption<OfferDiscountType>>[
          (value: OfferDiscountType.percent, label: Strings.offerTypePercent),
          (value: OfferDiscountType.amount, label: Strings.offerTypeAmount),
        ],
        value: _fields.type,
        hintText: Strings.offerDiscountType,
        onChanged: (OfferDiscountType type) =>
            setState(() => _fields.type = type),
      ),
    ),
    const SizedBox(height: 12),
    AppFormField(
      label: Strings.offerDiscount,
      controller: _fields.discount,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      suffixText: _fields.type == OfferDiscountType.percent
          ? '%'
          : (widget.currency.isEmpty ? null : widget.currency),
      validator: (String? text) =>
          parsePrice(text ?? '') == null ? Strings.offerInvalidDiscount : null,
    ),
    const SizedBox(height: 12),
    _DateTimeField(
      label: Strings.offerStartsAt,
      value: _fields.startsAt,
      emptyText: Strings.offerStartsNow,
      onChanged: (DateTime? time) => setState(() => _fields.startsAt = time),
    ),
    const SizedBox(height: 12),
    _DateTimeField(
      label: Strings.offerEndsAt,
      value: _fields.endsAt,
      emptyText: Strings.offerNoEnd,
      onChanged: (DateTime? time) => setState(() => _fields.endsAt = time),
    ),
    const SizedBox(height: 8),
    _SectionButton(
      icon: Icons.delete_outline_rounded,
      label: Strings.deleteOffer,
      color: colors.error,
      onPressed: _delete,
    ),
  ];
}

/// Picks a date, then a time. Optional: the value can be cleared.
class _DateTimeField extends StatelessWidget {
  const _DateTimeField({
    required this.label,
    required this.value,
    required this.emptyText,
    required this.onChanged,
  });

  final String label;
  final DateTime? value;
  final String emptyText;
  final ValueChanged<DateTime?> onChanged;

  Future<void> _pick(BuildContext context) async {
    final DateTime now = DateTime.now();
    final DateTime initial = value ?? now;
    final DateTime? date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: initial.isBefore(now) ? initial : now,
      lastDate: DateTime(
        (initial.isAfter(now) ? initial : now).year + 5,
        12,
        31,
      ),
    );
    if (date == null || !context.mounted) return;
    final TimeOfDay? time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    // The form may be gone by now.
    if (time == null || !context.mounted) return;
    onChanged(
      DateTime(date.year, date.month, date.day, time.hour, time.minute),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.colors;
    final DateTime? current = value;
    return LabeledField(
      label: label,
      child: Material(
        color: colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: colors.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _pick(context),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52),
            child: Row(
              children: <Widget>[
                const SizedBox(width: 14),
                Icon(Icons.event_rounded, size: 20, color: colors.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    current == null
                        ? emptyText
                        : formatRequestTime(
                            current,
                            Localizations.localeOf(context).languageCode,
                          ),
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: current == null
                          ? colors.textSecondary
                          : colors.textPrimary,
                    ),
                  ),
                ),
                if (current != null)
                  IconButton(
                    onPressed: () => onChanged(null),
                    tooltip: Strings.offerClearDate,
                    icon: Icon(
                      Icons.close_rounded,
                      size: 20,
                      color: colors.textSecondary,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionButton extends StatelessWidget {
  const _SectionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: TextButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 18),
      label: Text(
        label,
        style: const TextStyle(
          fontFamily: 'Cairo',
          fontWeight: FontWeight.w700,
        ),
      ),
      style: TextButton.styleFrom(foregroundColor: color),
    ),
  );
}
