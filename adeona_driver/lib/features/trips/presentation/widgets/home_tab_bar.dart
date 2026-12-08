import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';

/// Modern "segmented" tab bar: grey track with a white sliding pill.
/// Must be inside a DefaultTabController.
class HomeTabBar extends StatelessWidget {
  const HomeTabBar({
    super.key,
    required this.activeCount,
    required this.historyCount,
  });

  final int activeCount;
  final int historyCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.inputFill,
        borderRadius: BorderRadius.circular(14),
      ),
      child: TabBar(
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: Colors.transparent,
        labelColor: AppColors.textPrimary,
        unselectedLabelColor: AppColors.textSecondary,
        splashBorderRadius: BorderRadius.circular(11),
        indicator: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(11),
          boxShadow: AppColors.softShadow,
        ),
        tabs: [
          _tab('Assigned & Active ($activeCount)'),
          _tab('Trip History ($historyCount)'),
        ],
      ),
    );
  }

  // FittedBox shrinks the text slightly on very narrow phones instead of
  // cutting it off.
  Widget _tab(String label) => Tab(
    child: FittedBox(fit: BoxFit.scaleDown, child: Text(label)),
  );
}
