import 'package:flutter/material.dart';

import '../../../../core/utils/bidi_text.dart';
import '../../../../core/utils/price_format.dart';
import '../../../../core/utils/request_time.dart';
import '../../../../core/utils/values/app_colors.dart';
import '../../../../core/utils/values/strings.dart';
import '../../../../core/widgets/status_pill.dart';
import '../../../app_config/presentation/cubit/app_config_cubit.dart';
import '../../domain/entities/store_request.dart';
import '../utils/store_request_display.dart';

/// One request in the inbox: number, time, customer, the request text,
/// photos, status, and what the customer pays once priced.
class StoreRequestCard extends StatelessWidget {
  const StoreRequestCard({
    super.key,
    required this.request,
    required this.onTap,
  });

  final StoreRequest request;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.colors;
    final (Color background, Color text) = request.status.pillColors(colors);
    final DateTime? submittedAt = request.submittedAt;
    final String currency = request.currency.isNotEmpty
        ? request.currency
        : context.currency;
    final String meta = <String>[
      if (submittedAt != null)
        formatRequestTime(
          submittedAt,
          Localizations.localeOf(context).languageCode,
        ),
      if (request.customerName.isNotEmpty) request.customerName.bidiIsolated,
    ].join(' · ');
    final TextStyle small = TextStyle(
      fontFamily: 'Cairo',
      fontSize: 12,
      color: colors.textSecondary,
    );

    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: colors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      '${Strings.pharmacyRequestPrefix}${'#${request.id}'.ltrIsolated}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                  StatusPill(
                    label: request.status.label,
                    background: background,
                    textColor: text,
                  ),
                ],
              ),
              if (meta.isNotEmpty) ...<Widget>[
                const SizedBox(height: 4),
                Text(
                  meta,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: small,
                ),
              ],
              if (request.requestText.isNotEmpty) ...<Widget>[
                const SizedBox(height: 8),
                Text(
                  request.requestText.bidiIsolated,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 13,
                    color: colors.textPrimary,
                  ),
                ),
              ],
              if (request.customerTotal case final double total) ...<Widget>[
                const SizedBox(height: 8),
                Text(
                  '${Strings.customerTotal}: ${formatMoney(total, currency)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: colors.textPrimary,
                  ),
                ),
              ],
              if (request.imagesCount > 0) ...<Widget>[
                const SizedBox(height: 8),
                Row(
                  children: <Widget>[
                    Icon(
                      Icons.photo_library_outlined,
                      size: 16,
                      color: colors.textSecondary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${request.imagesCount} ${Strings.storeRequestPhotosAttached}',
                      style: small,
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
