import 'package:flutter/material.dart';

import '../utils/values/app_colors.dart';
import '../utils/values/strings.dart';
import 'show_modal_bottom_sheet.dart';

/// Asks for a reason for a destructive decision (reject, cancel...) and an
/// optional note. Resolves to `null` when dismissed. Used by orders and
/// pharmacy requests.
///
/// A reason for which [requiresNote] is true (e.g. "other") can only be
/// confirmed with a note, prompted by [requiredNoteHint].
Future<({R reason, String note})?> showReasonSheet<R>(
  BuildContext context, {
  required String title,
  required String reasonLabel,
  required String confirmLabel,
  required List<R> reasons,
  required String Function(R reason) label,
  bool Function(R reason)? requiresNote,
  String? requiredNoteHint,
}) async {
  ({R reason, String note})? decision;
  await showAppModalBottomSheet(
    context: context,
    child: _ReasonSheet<R>(
      title: title,
      reasonLabel: reasonLabel,
      confirmLabel: confirmLabel,
      reasons: reasons,
      label: label,
      requiresNote: requiresNote ?? (_) => false,
      requiredNoteHint: requiredNoteHint,
      onConfirm: (R reason, String note) =>
          decision = (reason: reason, note: note),
    ),
  );
  return decision;
}

/// A destructive decision that needs a reason: pick one, add a note
/// (optional unless the reason requires one), confirm.
class _ReasonSheet<R> extends StatefulWidget {
  const _ReasonSheet({
    required this.title,
    required this.reasonLabel,
    required this.confirmLabel,
    required this.reasons,
    required this.label,
    required this.requiresNote,
    required this.requiredNoteHint,
    required this.onConfirm,
  });

  final String title;
  final String reasonLabel;
  final String confirmLabel;
  final List<R> reasons;
  final String Function(R reason) label;
  final bool Function(R reason) requiresNote;
  final String? requiredNoteHint;
  final void Function(R reason, String note) onConfirm;

  @override
  State<_ReasonSheet<R>> createState() => _ReasonSheetState<R>();
}

class _ReasonSheetState<R> extends State<_ReasonSheet<R>> {
  final TextEditingController _noteController = TextEditingController();
  R? _reason;

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  bool get _noteRequired {
    final R? reason = _reason;
    return reason != null && widget.requiresNote(reason);
  }

  bool _canConfirm(String note) =>
      _reason != null && (!_noteRequired || note.trim().isNotEmpty);

  void _confirm() {
    final R? reason = _reason;
    final String note = _noteController.text.trim();
    if (reason == null || !_canConfirm(note)) return;
    widget.onConfirm(reason, note);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.colors;
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: colors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              widget.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.start,
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              widget.reasonLabel,
              textAlign: TextAlign.start,
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 13,
                color: colors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            for (final R reason in widget.reasons)
              _ReasonTile(
                label: widget.label(reason),
                isSelected: reason == _reason,
                onTap: () => setState(() => _reason = reason),
              ),
            const SizedBox(height: 8),
            TextField(
              controller: _noteController,
              maxLines: 3,
              minLines: 2,
              maxLength: 255,
              textAlign: TextAlign.start,
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 13.5,
                color: colors.textPrimary,
              ),
              decoration: InputDecoration(
                hintText: _noteRequired
                    ? widget.requiredNoteHint ?? Strings.rejectNoteHint
                    : Strings.rejectNoteHint,
                hintStyle: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 13.5,
                  color: colors.textSecondary,
                ),
                filled: true,
                fillColor: colors.background,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: colors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: colors.border),
                ),
              ),
            ),
            const SizedBox(height: 8),
            // Only the button follows the typed note, not the whole sheet.
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: _noteController,
              builder: (_, TextEditingValue note, Widget? label) => SizedBox(
                height: 48,
                child: FilledButton(
                  onPressed: _canConfirm(note.text) ? _confirm : null,
                  style: FilledButton.styleFrom(
                    backgroundColor: colors.error,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: label,
                ),
              ),
              child: Text(
                widget.confirmLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReasonTile extends StatelessWidget {
  const _ReasonTile({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.colors;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
        child: Row(
          children: <Widget>[
            Icon(
              isSelected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_off_rounded,
              size: 20,
              color: isSelected ? colors.error : colors.textSecondary,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.start,
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 14,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: colors.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
