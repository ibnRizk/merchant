import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../../../core/utils/values/app_colors.dart';
import '../../../../core/utils/values/strings.dart';
import '../../domain/entities/order_message.dart';

typedef ChatImageLoader = Future<Uint8List?> Function(OrderMessage message);

/// A private chat photo, fetched through the app's own session. Going
/// through Flutter's image cache keeps scrolling from downloading it again.
@immutable
class ChatImageProvider extends ImageProvider<ChatImageProvider> {
  final OrderMessage message;
  final ChatImageLoader load;

  const ChatImageProvider(this.message, this.load);

  @override
  Future<ChatImageProvider> obtainKey(ImageConfiguration configuration) =>
      Future<ChatImageProvider>.value(this);

  @override
  ImageStreamCompleter loadImage(
    ChatImageProvider key,
    ImageDecoderCallback decode,
  ) => MultiFrameImageStreamCompleter(codec: _decode(key, decode), scale: 1);

  Future<ui.Codec> _decode(
    ChatImageProvider key,
    ImageDecoderCallback decode,
  ) async {
    try {
      final Uint8List? bytes = await load(message);
      if (bytes == null) throw StateError('Chat photo unavailable');
      return await decode(await ui.ImmutableBuffer.fromUint8List(bytes));
    } catch (_) {
      // Otherwise the cache would keep the failure and a retry do nothing.
      scheduleMicrotask(() => PaintingBinding.instance.imageCache.evict(key));
      rethrow;
    }
  }

  /// [load] is left out: the photo of a message never changes.
  @override
  bool operator ==(Object other) =>
      other is ChatImageProvider &&
      other.message.id == message.id &&
      other.message.orderId == message.orderId;

  @override
  int get hashCode => Object.hash(message.orderId, message.id);
}

/// The photo inside a bubble, with loading and retry states. Tapping opens
/// it full screen with pinch-zoom.
class ChatPhoto extends StatefulWidget {
  const ChatPhoto({super.key, required this.message, required this.load});

  final OrderMessage message;
  final ChatImageLoader load;

  static const double size = 220;

  @override
  State<ChatPhoto> createState() => _ChatPhotoState();
}

class _ChatPhotoState extends State<ChatPhoto> {
  /// A new key makes [Image] ask the provider again.
  int _attempt = 0;

  void _openFull(ImageProvider image) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
        ),
        body: InteractiveViewer(
          maxScale: 5,
          child: Center(child: Image(image: image)),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.colors;
    final ChatImageProvider image = ChatImageProvider(
      widget.message,
      widget.load,
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox.square(
        dimension: ChatPhoto.size,
        child: ColoredBox(
          color: colors.background,
          child: Image(
            key: ValueKey<int>(_attempt),
            image: image,
            fit: BoxFit.cover,
            semanticLabel: Strings.chatPhoto,
            frameBuilder: (_, Widget child, int? frame, __) => frame == null
                ? Center(
                    child: CircularProgressIndicator(color: colors.primary),
                  )
                : GestureDetector(onTap: () => _openFull(image), child: child),
            errorBuilder: (_, __, ___) =>
                _PhotoRetry(onRetry: () => setState(() => _attempt++)),
          ),
        ),
      ),
    );
  }
}

class _PhotoRetry extends StatelessWidget {
  const _PhotoRetry({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.colors;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        Icon(Icons.broken_image_outlined, color: colors.textSecondary),
        const SizedBox(height: 6),
        Text(
          Strings.storeRequestPhotoFailed,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: 12.5,
            color: colors.textSecondary,
          ),
        ),
        TextButton(onPressed: onRetry, child: Text(Strings.retry)),
      ],
    );
  }
}
