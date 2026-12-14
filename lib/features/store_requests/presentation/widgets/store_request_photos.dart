import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../../core/utils/values/app_colors.dart';
import '../../../../core/utils/values/strings.dart';
import '../../domain/entities/store_request.dart';
import '../cubit/request/store_request_cubit.dart';

/// The customer's photos, each with its own loading and retry state.
/// Tapping a photo opens it full screen with pinch-zoom.
class StoreRequestPhotos extends StatelessWidget {
  const StoreRequestPhotos({
    super.key,
    required this.images,
    required this.loads,
    required this.onRetry,
  });

  final List<StoreRequestImage> images;

  /// By [StoreRequestImage.key].
  final Map<String, RequestImageLoad> loads;
  final ValueChanged<StoreRequestImage> onRetry;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 180,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: images.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (BuildContext context, int index) {
          final StoreRequestImage image = images[index];
          return _Photo(
            key: ValueKey<String>(image.key),
            load: loads[image.key],
            onRetry: () => onRetry(image),
            // A single photo takes the whole width.
            width: images.length == 1
                ? MediaQuery.sizeOf(context).width - 72
                : 180,
          );
        },
      ),
    );
  }
}

class _Photo extends StatelessWidget {
  const _Photo({
    super.key,
    required this.load,
    required this.onRetry,
    required this.width,
  });

  final RequestImageLoad? load;
  final VoidCallback onRetry;
  final double width;

  void _openFull(BuildContext context, Uint8List image) =>
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => Scaffold(
            backgroundColor: Colors.black,
            appBar: AppBar(
              backgroundColor: Colors.black,
              foregroundColor: Colors.white,
            ),
            body: InteractiveViewer(
              maxScale: 5,
              child: Center(child: Image.memory(image)),
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.colors;
    final Uint8List? bytes = load?.bytes;
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: width,
        color: colors.background,
        alignment: Alignment.center,
        child: switch (load?.status) {
          RequestImageStatus.loaded when bytes != null => GestureDetector(
            onTap: () => _openFull(context, bytes),
            child: Image.memory(
              bytes,
              fit: BoxFit.cover,
              width: width,
              height: double.infinity,
              errorBuilder: (_, __, ___) => _Retry(onRetry: onRetry),
            ),
          ),
          RequestImageStatus.failed ||
          RequestImageStatus.loaded => _Retry(onRetry: onRetry),
          RequestImageStatus.loading ||
          null => CircularProgressIndicator(color: colors.primary),
        },
      ),
    );
  }
}

class _Retry extends StatelessWidget {
  const _Retry({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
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
