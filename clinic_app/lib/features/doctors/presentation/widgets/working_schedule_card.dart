import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../data/models/doctor_model.dart';

class WorkingScheduleCard extends StatelessWidget {
  final List<WorkingScheduleModel> schedules;

  const WorkingScheduleCard({super.key, required this.schedules});

  static const _dayNames = [
    'Chủ nhật',
    'Thứ 2',
    'Thứ 3',
    'Thứ 4',
    'Thứ 5',
    'Thứ 6',
    'Thứ 7',
  ];

  @override
  Widget build(BuildContext context) {
    // Build a map for quick lookup: dayOfWeek → schedule
    final scheduleMap = {for (final s in schedules) s.dayOfWeek: s};

    if (schedules.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.divider),
          ),
          child: Center(
            child: Text(
              'Chưa có lịch làm việc',
              style: AppTextStyles.bodySecondary,
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              const Icon(Icons.calendar_month_rounded,
                  size: 16, color: AppColors.primary),
              const SizedBox(width: 6),
              Text('Lịch làm việc hàng tuần',
                  style: AppTextStyles.label),
            ],
          ),
        ),
        const SizedBox(height: 12),
        // Show Monday→Sunday (index 1–6 then 0)
        ...[1, 2, 3, 4, 5, 6, 0].map((dayIndex) {
          final schedule = scheduleMap[dayIndex];
          final dayName = _dayNames[dayIndex];
          return _ScheduleRow(
            dayName: dayName,
            schedule: schedule,
          );
        }),
      ],
    );
  }
}

class _ScheduleRow extends StatelessWidget {
  final String dayName;
  final WorkingScheduleModel? schedule;

  const _ScheduleRow({required this.dayName, this.schedule});

  @override
  Widget build(BuildContext context) {
    final isWorking = schedule != null;

    return Container(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isWorking ? AppColors.surface : AppColors.background,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isWorking
              ? AppColors.divider
              : AppColors.divider.withValues(alpha: 0.5),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isWorking
                  ? AppColors.statusConfirmed
                  : AppColors.textSecondary.withValues(alpha: 0.4),
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 80,
            child: Text(
              dayName,
              style: AppTextStyles.body.copyWith(
                color: isWorking
                    ? AppColors.textPrimary
                    : AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const Spacer(),
          if (isWorking) ...[
            Icon(Icons.access_time_rounded,
                size: 14, color: AppColors.primary),
            const SizedBox(width: 6),
            Text(
              '${schedule!.startTime} - ${schedule!.endTime}',
              style: AppTextStyles.body.copyWith(
                  color: AppColors.textPrimary),
            ),
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 7, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                '${schedule!.slotDuration}p',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ] else ...[
            Icon(Icons.cancel_outlined,
                size: 14, color: AppColors.textSecondary),
            const SizedBox(width: 6),
            Text(
              'Nghỉ',
              style: AppTextStyles.body
                  .copyWith(color: AppColors.textSecondary),
            ),
          ],
        ],
      ),
    );
  }
}
