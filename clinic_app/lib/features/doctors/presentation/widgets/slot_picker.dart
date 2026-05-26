import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../doctors/data/models/doctor_model.dart';

class SlotPicker extends StatelessWidget {
  final List<SlotModel> slots;
  final SlotModel? selectedSlot;
  final ValueChanged<SlotModel> onSlotSelected;

  const SlotPicker({
    super.key,
    required this.slots,
    this.selectedSlot,
    required this.onSlotSelected,
  });

  @override
  Widget build(BuildContext context) {
    if (slots.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: Column(
            children: [
              const Icon(Icons.event_busy_rounded,
                  color: AppColors.textSecondary, size: 40),
              const SizedBox(height: 8),
              Text('Không có khung giờ trống',
                  style: AppTextStyles.bodySecondary),
            ],
          ),
        ),
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 2.4,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
      ),
      itemCount: slots.length,
      itemBuilder: (context, i) {
        final slot = slots[i];
        final isSelected = selectedSlot?.startTime == slot.startTime;
        final isAvailable = slot.isAvailable;

        Color bgColor;
        Color borderColor;
        Color textColor;

        if (!isAvailable) {
          bgColor = AppColors.background;
          borderColor = AppColors.divider;
          textColor = AppColors.textSecondary;
        } else if (isSelected) {
          bgColor = AppColors.primary;
          borderColor = AppColors.primary;
          textColor = Colors.white;
        } else {
          bgColor = AppColors.primaryLight;
          borderColor = AppColors.primary.withValues(alpha: 0.3);
          textColor = AppColors.primary;
        }

        return GestureDetector(
          onTap: isAvailable ? () => onSlotSelected(slot) : null,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: borderColor),
            ),
            alignment: Alignment.center,
            child: Text(
              slot.displayTime,
              style: AppTextStyles.caption.copyWith(
                color: textColor,
                fontWeight:
                    isSelected ? FontWeight.w600 : FontWeight.normal,
                decoration: isAvailable
                    ? null
                    : TextDecoration.lineThrough,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        );
      },
    );
  }
}
