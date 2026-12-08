import 'dart:io';

import 'package:material_ui/material_ui.dart';

/// Opens a photo full-screen on black. Pinch to zoom; ✕ to close.
/// Used to check a slip/receipt is readable before uploading.
void showPhotoViewer(BuildContext context, String filePath) {
  showDialog<void>(
    context: context,
    builder: (ctx) => Dialog.fullscreen(
      backgroundColor: Colors.black,
      child: Stack(
        children: [
          Center(
            // InteractiveViewer = pinch-zoom and pan for free.
            child: InteractiveViewer(
              maxScale: 5,
              child: Image.file(File(filePath)),
            ),
          ),
          SafeArea(
            child: IconButton(
              tooltip: 'Close',
              onPressed: () => Navigator.of(ctx).pop(),
              icon: const Icon(
                Icons.close_rounded,
                color: Colors.white,
                size: 28,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
