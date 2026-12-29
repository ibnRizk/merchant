import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/utils/bidi_text.dart';
import '../../../../core/utils/request_time.dart';
import '../../../../core/utils/values/app_colors.dart';
import '../../domain/entities/order_message.dart';
import 'chat_photo.dart';

/// One message: the store's at the end edge, the customer's at the start.
class ChatBubble extends StatelessWidget {
  const ChatBubble({super.key, required this.message, required this.loadImage});

  final OrderMessage message;
  final ChatImageLoader loadImage;

  /// `14:20` today, otherwise with the date.
  static String _timeLabel(DateTime time, String locale) =>
      DateUtils.isSameDay(time, DateTime.now())
      ? DateFormat.Hm(locale).format(time)
      : formatRequestTime(time, locale);

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.colors;
    final bool isMine = message.isMine;
    final Color textColor = isMine
        ? Theme.of(context).colorScheme.onSecondary
        : colors.textPrimary;
    final DateTime? createdAt = message.createdAt;
    const Radius round = Radius.circular(16);
    const Radius tail = Radius.circular(4);

    return Align(
      alignment: isMine
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(10),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.78,
        ),
        decoration: BoxDecoration(
          color: isMine ? colors.secondary : colors.surface,
          border: isMine ? null : Border.all(color: colors.border),
          borderRadius: BorderRadiusDirectional.only(
            topStart: round,
            topEnd: round,
            bottomStart: isMine ? round : tail,
            bottomEnd: isMine ? tail : round,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            if (message.hasImage) ChatPhoto(message: message, load: loadImage),
            if (message.hasImage && message.body.isNotEmpty)
              const SizedBox(height: 8),
            if (message.body.isNotEmpty)
              Text(
                message.body.bidiIsolated,
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 14,
                  height: 1.45,
                  color: textColor,
                ),
              ),
            if (createdAt != null) ...<Widget>[
              const SizedBox(height: 4),
              Text(
                _timeLabel(
                  createdAt,
                  Localizations.localeOf(context).languageCode,
                ),
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 10.5,
                  color: textColor.withValues(alpha: 0.7),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
