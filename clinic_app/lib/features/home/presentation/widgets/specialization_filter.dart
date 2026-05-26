import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../providers/home_provider.dart';

class SpecializationFilter extends StatelessWidget {
  final String? selected;
  final ValueChanged<String> onSelected;

  const SpecializationFilter({
    super.key,
    this.selected,
    required this.onSelected,
  });

  static final _icons = <String, IconData>{
    'Tất cả': Icons.apps_rounded,
    'Nội khoa': Icons.favorite_rounded,
    'Nhi khoa': Icons.child_care_rounded,
    'Tim mạch': Icons.monitor_heart_rounded,
    'Thần kinh': Icons.psychology_rounded,
    'Da liễu': Icons.face_rounded,
    'Mắt': Icons.visibility_rounded,
    'Tai Mũi Họng': Icons.hearing_rounded,
    'Nha khoa': Icons.medical_services_rounded,
    'Sản phụ khoa': Icons.pregnant_woman_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final items = HomeProvider.specializations;
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: items.length,
        separatorBuilder: (ctx, i) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final item = items[i];
          final isActive =
              (selected == null && item == 'Tất cả') || selected == item;
          return GestureDetector(
            onTap: () => onSelected(item),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: isActive ? AppColors.primary : AppColors.surface,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color:
                      isActive ? AppColors.primary : AppColors.divider,
                ),
                boxShadow: isActive
                    ? [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.25),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        )
                      ]
                    : null,
              ),
              child: Row(
                children: [
                  Icon(
                    _icons[item] ?? Icons.local_hospital_rounded,
                    size: 14,
                    color: isActive
                        ? Colors.white
                        : AppColors.textSecondary,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    item,
                    style: AppTextStyles.caption.copyWith(
                      color: isActive
                          ? Colors.white
                          : AppColors.textSecondary,
                      fontWeight: isActive
                          ? FontWeight.w600
                          : FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
