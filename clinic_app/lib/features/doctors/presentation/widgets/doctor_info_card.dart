import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../doctors/data/models/doctor_model.dart';

class DoctorInfoCard extends StatelessWidget {
  final DoctorModel doctor;

  const DoctorInfoCard({super.key, required this.doctor});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _statItem(
            Icons.star_rounded,
            AppColors.star,
            doctor.rating.toStringAsFixed(1),
            'Đánh giá',
          ),
          _divider(),
          _statItem(
            Icons.work_outline_rounded,
            AppColors.primary,
            '${doctor.experienceYears}',
            'Năm KN',
          ),
          _divider(),
          _statItem(
            Icons.rate_review_outlined,
            AppColors.secondary,
            '${doctor.reviewCount}',
            'Nhận xét',
          ),
          _divider(),
          _statItem(
            Icons.payments_outlined,
            AppColors.statusPending,
            _formatFee(doctor.consultationFee),
            'Phí khám',
          ),
        ],
      ),
    );
  }

  Widget _statItem(
      IconData icon, Color color, String value, String label) {
    return Column(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(height: 6),
        Text(value,
            style: AppTextStyles.label
                .copyWith(fontWeight: FontWeight.w700)),
        Text(label, style: AppTextStyles.caption),
      ],
    );
  }

  Widget _divider() {
    return Container(
        height: 40, width: 1, color: AppColors.divider);
  }

  String _formatFee(double fee) {
    if (fee >= 1000000) {
      return '${(fee / 1000000).toStringAsFixed(1)}M';
    }
    if (fee >= 1000) return '${(fee / 1000).toStringAsFixed(0)}K';
    return fee.toStringAsFixed(0);
  }
}
