import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/utils/values/app_colors.dart';
import '../../../../core/utils/values/strings.dart';
import '../../../../core/widgets/brand_snack_bar.dart';
import '../../../../core/widgets/show_modal_bottom_sheet.dart';
import '../../domain/entities/order_message.dart';
import '../cubit/order_chat/order_chat_cubit.dart';

/// Text field, photo attachment and send button. What was written stays
/// until the server has it.
class ChatComposer extends StatefulWidget {
  const ChatComposer({super.key, required this.isSending});

  final bool isSending;

  @override
  State<ChatComposer> createState() => _ChatComposerState();
}

class _ChatComposerState extends State<ChatComposer> {
  static final ImagePicker _picker = ImagePicker();

  final TextEditingController _text = TextEditingController();
  String? _imagePath;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _attach() async {
    ImageSource? source;
    await showAppModalBottomSheet(
      context: context,
      child: _PhotoSourceSheet(onSelected: (ImageSource s) => source = s),
    );
    final ImageSource? selected = source;
    if (selected == null) return;
    try {
      // Downscaled, which also turns formats the API refuses into JPG.
      final XFile? file = await _picker.pickImage(
        source: selected,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 85,
      );
      if (file != null && mounted) setState(() => _imagePath = file.path);
    } on PlatformException {
      // Usually denied camera or photo-library access.
      if (mounted) {
        showBrandSnackBar(context, Strings.somethingWentWrong, isError: true);
      }
    }
  }

  void _send() => context.read<OrderChatCubit>().send(
    body: _text.text,
    imagePath: _imagePath,
  );

  void _clear() {
    _text.clear();
    setState(() => _imagePath = null);
  }

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.colors;
    final String? imagePath = _imagePath;
    final OutlineInputBorder border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(22),
      borderSide: BorderSide(color: colors.border),
    );
    return BlocListener<OrderChatCubit, OrderChatState>(
      listenWhen: (_, OrderChatState current) =>
          current is OrderChatLoaded && current.notice is ChatMessageSentNotice,
      listener: (_, __) => _clear(),
      child: Container(
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
        decoration: BoxDecoration(
          color: colors.surface,
          border: Border(top: BorderSide(color: colors.border)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            if (imagePath != null)
              _AttachedPhoto(
                path: imagePath,
                onRemove: widget.isSending
                    ? null
                    : () => setState(() => _imagePath = null),
              ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                IconButton(
                  onPressed: widget.isSending ? null : _attach,
                  tooltip: Strings.chatAttachPhoto,
                  icon: Icon(
                    Icons.add_a_photo_outlined,
                    color: colors.textSecondary,
                  ),
                ),
                Expanded(
                  child: TextField(
                    controller: _text,
                    readOnly: widget.isSending,
                    minLines: 1,
                    maxLines: 5,
                    textCapitalization: TextCapitalization.sentences,
                    inputFormatters: <TextInputFormatter>[
                      LengthLimitingTextInputFormatter(
                        OrderMessage.maxBodyLength,
                      ),
                    ],
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 14,
                      color: colors.textPrimary,
                    ),
                    decoration: InputDecoration(
                      hintText: Strings.chatMessageHint,
                      hintStyle: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 14,
                        color: colors.textSecondary,
                      ),
                      isDense: true,
                      filled: true,
                      fillColor: colors.background,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      border: border,
                      enabledBorder: border,
                      focusedBorder: border.copyWith(
                        borderSide: BorderSide(color: colors.primary),
                      ),
                    ),
                  ),
                ),
                // Only this button follows each keystroke.
                ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _text,
                  builder: (_, TextEditingValue value, __) => IconButton(
                    onPressed:
                        widget.isSending ||
                            (value.text.trim().isEmpty && imagePath == null)
                        ? null
                        : _send,
                    tooltip: Strings.chatSend,
                    color: colors.primary,
                    disabledColor: colors.textSecondary,
                    icon: widget.isSending
                        ? SizedBox.square(
                            dimension: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: colors.primary,
                            ),
                          )
                        // Mirrors itself in RTL.
                        : const Icon(Icons.send_rounded),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AttachedPhoto extends StatelessWidget {
  const _AttachedPhoto({required this.path, required this.onRemove});

  final String path;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.file(
              File(path),
              width: 72,
              height: 72,
              cacheHeight: 216,
              fit: BoxFit.cover,
            ),
          ),
          IconButton(
            onPressed: onRemove,
            tooltip: Strings.chatRemovePhoto,
            icon: Icon(
              Icons.close_rounded,
              color: context.colors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _PhotoSourceSheet extends StatelessWidget {
  const _PhotoSourceSheet({required this.onSelected});

  final ValueChanged<ImageSource> onSelected;

  @override
  Widget build(BuildContext context) {
    Widget option(IconData icon, String label, ImageSource source) => ListTile(
      leading: Icon(icon, color: context.colors.primary),
      title: Text(
        label,
        style: TextStyle(
          fontFamily: 'Cairo',
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: context.colors.textPrimary,
        ),
      ),
      onTap: () {
        onSelected(source);
        Navigator.of(context).pop();
      },
    );
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            option(
              Icons.photo_camera_outlined,
              Strings.takePhoto,
              ImageSource.camera,
            ),
            option(
              Icons.photo_library_outlined,
              Strings.chooseFromGallery,
              ImageSource.gallery,
            ),
          ],
        ),
      ),
    );
  }
}
