import 'package:material_ui/material_ui.dart';

/// Big full-width button that shows a spinner while [isLoading] is true.
/// While loading it is DISABLED, which prevents double-submits.
/// [loadingLabel] (optional) is shown next to the spinner, e.g. "Uploading 40%".
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.loadingLabel,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final String? loadingLabel;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    const spinner = SizedBox(
      width: 22,
      height: 22,
      child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
    );

    final Widget child;
    if (isLoading) {
      child = loadingLabel == null
          ? spinner
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                spinner,
                const SizedBox(width: 12),
                Text(loadingLabel!),
              ],
            );
    } else {
      child = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon), const SizedBox(width: 8)],
          Text(label),
        ],
      );
    }

    return FilledButton(
      // null onPressed = disabled button
      onPressed: isLoading ? null : onPressed,
      child: child,
    );
  }
}
