import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/image_picker_service.dart';
import '../../../../core/utils/snackbars.dart';
import '../../../../core/widgets/field_label.dart';
import '../../../../core/widgets/photo_source_sheet.dart';
import '../../../../core/widgets/photo_viewer.dart';

/// Grid of receipt thumbnails (tap = zoom, ✕ = remove) + an "Add" tile.
/// Holds up to [max] photos. The SCREEN keeps the list; this widget reports
/// every change through [onChanged].
class ReceiptPhotosField extends StatelessWidget {
  const ReceiptPhotosField({
    super.key,
    required this.photos,
    required this.onChanged,
    required this.max,
    this.enabled = true,
  });

  final List<XFile> photos;
  final ValueChanged<List<XFile>> onChanged;
  final int max;
  final bool enabled;

  Future<void> _add(BuildContext context) async {
    final remaining = max - photos.length;
    final source = await showPhotoSourceSheet(
      context,
      gallerySubtitle: remaining > 1
          ? 'Select up to $remaining photos'
          : 'Select 1 photo',
    );
    if (source == null) return; // sheet closed

    final List<XFile> picked;
    if (source == ImageSource.camera || remaining == 1) {
      final one = await ImagePickerService.pickOne(source);
      picked = one == null ? const [] : [one];
    } else {
      picked = await ImagePickerService.pickManyFromGallery(limit: remaining);
    }
    if (picked.isEmpty) return;

    final all = [...photos, ...picked];
    if (all.length > max) {
      AppSnackbar.info(
        'Only $max receipt photos allowed. Extra photos were skipped.',
      );
    }
    onChanged(all.take(max).toList());
  }

  void _remove(int index) {
    final copy = [...photos]..removeAt(index);
    onChanged(copy);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Expanded(child: FieldLabel('Receipt photos')),
            Text(
              '${photos.length} / $max',
              style: text.labelLarge?.copyWith(color: AppColors.textSecondary),
            ),
          ],
        ),
        const SizedBox(height: 10),
        GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true, // grid inside a ListView
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          children: [
            for (final (i, photo) in photos.indexed)
              _Thumbnail(
                file: photo,
                onTap: () => showPhotoViewer(context, photo.path),
                onRemove: enabled ? () => _remove(i) : null,
              ),
            if (photos.length < max)
              _AddTile(onTap: enabled ? () => _add(context) : null),
          ],
        ),
      ],
    );
  }
}

class _Thumbnail extends StatelessWidget {
  const _Thumbnail({
    required this.file,
    required this.onTap,
    required this.onRemove,
  });

  final XFile file;
  final VoidCallback onTap;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        GestureDetector(
          onTap: onTap,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            // cacheWidth: decode a small version → saves memory with 5 photos
            child: Image.file(
              File(file.path),
              fit: BoxFit.cover,
              cacheWidth: 300,
            ),
          ),
        ),
        if (onRemove != null)
          Positioned(
            top: 4,
            right: 4,
            child: Material(
              color: Colors.black.withValues(alpha: 0.6),
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onRemove,
                child: const Padding(
                  padding: EdgeInsets.all(6),
                  child: Icon(
                    Icons.close_rounded,
                    size: 18,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _AddTile extends StatelessWidget {
  const _AddTile({required this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.primarySoft.withValues(alpha: 0.6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: AppColors.primary.withValues(alpha: 0.35),
          width: 1.5,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.add_a_photo_rounded,
              color: AppColors.primary,
              size: 28,
            ),
            const SizedBox(height: 6),
            Text(
              'Add receipt',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: AppColors.primaryDark,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
