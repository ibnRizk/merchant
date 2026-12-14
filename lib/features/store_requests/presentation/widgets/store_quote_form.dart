import 'package:flutter/material.dart';

import '../../../../core/utils/price_format.dart';
import '../../../../core/utils/values/strings.dart';
import '../../../../core/widgets/app_form_field.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/quote_totals.dart';
import '../../domain/entities/store_request.dart';
import '../utils/store_request_display.dart';

/// Items price, what is included, a note and how long the price holds.
/// Calls [onSubmit] with a valid quote. The amount is the items only: the
/// server adds [deliveryFee], previewed below the amount.
class StoreQuoteForm extends StatefulWidget {
  const StoreQuoteForm({
    super.key,
    required this.onSubmit,
    required this.isSending,
    this.currency = '',
    this.deliveryFee,
  });

  final ValueChanged<StoreRequestQuote> onSubmit;
  final bool isSending;
  final String currency;

  /// No preview when the server sent no fee.
  final double? deliveryFee;

  @override
  State<StoreQuoteForm> createState() => _StoreQuoteFormState();
}

class _StoreQuoteFormState extends State<StoreQuoteForm> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _amount = TextEditingController();
  final TextEditingController _summary = TextEditingController();
  final TextEditingController _note = TextEditingController();
  final TextEditingController _validMinutes = TextEditingController(
    text: '${StoreRequestQuote.defaultValidMinutes}',
  );

  @override
  void dispose() {
    _amount.dispose();
    _summary.dispose();
    _note.dispose();
    _validMinutes.dispose();
    super.dispose();
  }

  StoreRequestQuote _quote() => StoreRequestQuote(
    itemsAmount: parsePrice(_amount.text) ?? 0,
    summary: _summary.text.trim(),
    merchantNote: _note.text.trim(),
    // Empty means the server default; anything unreadable fails validation.
    validMinutes: _validMinutes.text.trim().isEmpty
        ? StoreRequestQuote.defaultValidMinutes
        : int.tryParse(_validMinutes.text.trim()) ?? 0,
  );

  String? _errorFor(StoreQuoteError error) =>
      _quote().validationError == error ? error.message : null;

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    widget.onSubmit(_quote());
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          AppFormField(
            label: Strings.storeQuoteAmount,
            controller: _amount,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            suffixText: widget.currency.isEmpty ? null : widget.currency,
            validator: (_) => _errorFor(StoreQuoteError.invalidAmount),
          ),
          if (widget.deliveryFee case final double fee) ...<Widget>[
            const SizedBox(height: 8),
            // Rebuilds only the preview as the amount is typed.
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: _amount,
              builder: (_, TextEditingValue value, __) {
                final double? amount = parsePrice(value.text);
                final bool valid = amount != null && amount > 0;
                return QuoteTotals(
                  itemsLabel: Strings.itemsAmount,
                  items: valid ? amount : null,
                  deliveryFee: fee,
                  total: valid ? amount + fee : null,
                  currency: widget.currency,
                );
              },
            ),
          ],
          const SizedBox(height: 12),
          AppFormField(
            label: Strings.storeQuoteSummary,
            hintText: Strings.storeQuoteSummaryHint,
            controller: _summary,
            maxLines: 3,
            validator: (String? text) => (text ?? '').trim().isEmpty
                ? StoreQuoteError.missingSummary.message
                : null,
          ),
          const SizedBox(height: 12),
          AppFormField(
            label: Strings.quoteNote,
            hintText: Strings.quoteNoteHint,
            controller: _note,
            maxLines: 2,
          ),
          const SizedBox(height: 12),
          AppFormField(
            label: Strings.quoteValidMinutes,
            controller: _validMinutes,
            keyboardType: TextInputType.number,
            validator: (_) => _errorFor(StoreQuoteError.invalidValidity),
          ),
          const SizedBox(height: 16),
          PrimaryButton(
            label: Strings.sendQuote,
            isLoading: widget.isSending,
            onPressed: _submit,
          ),
        ],
      ),
    );
  }
}
