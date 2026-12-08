import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/image_picker_service.dart';
import '../../../../core/widgets/field_label.dart';
import '../../../../core/widgets/photo_viewer.dart';

/// "Take Photo of Fuel Slip" box → after taking: preview + Retake / Remove.
/// Tap the preview to zoom in and check the slip is readable.
class SlipPhotoField extends StatelessWidget {
  const SlipPhotoField({
    super.key,
    required this.photo,
    required this.onChanged,
    this.enabled = true,
  });

  final XFile? photo;
  final ValueChanged<XFile?> onChanged;
  final bool enabled;

  Future<void> _pick(ImageSource source) async {
    final file = await ImagePickerService.pickOne(source);
    if (file != null) onChanged(file); // null = cancelled: keep the old photo
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const FieldLabel('Fuel slip photo'),
        const SizedBox(height: 8),
        if (photo == null)
          ..._emptyState(context)
        else
          ..._preview(context, photo!),
      ],
    );
  }

  List<Widget> _emptyState(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return [
      Material(
        color: AppColors.primarySoft.withValues(alpha: 0.6),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimens.radiusCard),
          side: BorderSide(
            color: AppColors.primary.withValues(alpha: 0.35),
            width: 1.5,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: enabled ? () => _pick(ImageSource.camera) : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 26, horizontal: 16),
            child: Column(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: const BoxDecoration(
                    color: AppColors.surface,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.photo_camera_rounded,
                    color: AppColors.primary,
                    size: 28,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Take Photo of Fuel Slip',
                  style: text.titleSmall?.copyWith(
                    color: AppColors.primaryDark,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Make sure the litres and amount are readable',
                  textAlign: TextAlign.center,
                  style: text.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      const SizedBox(height: 4),
      Center(
        child: TextButton.icon(
          onPressed: enabled ? () => _pick(ImageSource.gallery) : null,
          icon: const Icon(Icons.photo_library_outlined, size: 20),
          label: const Text('or choose from gallery'),
        ),
      ),
    ];
  }

  List<Widget> _preview(BuildContext context, XFile file) {
    return [
      GestureDetector(
        onTap: () => showPhotoViewer(context, file.path),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppDimens.radiusCard),
          child: Image.file(File(file.path), height: 220, fit: BoxFit.cover),
        ),
      ),
      const SizedBox(height: 12),
      Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: enabled ? () => _pick(ImageSource.camera) : null,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Retake'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(foregroundColor: AppColors.error),
              onPressed: enabled ? () => onChanged(null) : null,
              icon: const Icon(Icons.delete_outline_rounded),
              label: const Text('Remove'),
            ),
          ),
        ],
      ),
    ];
  }
}
