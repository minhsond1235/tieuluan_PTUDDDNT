import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/avatar_widget.dart';
import '../../../doctors/data/models/doctor_model.dart';

class BookingSuccessScreen extends StatelessWidget {
  final DoctorModel doctor;
  final String appointmentId;
  final String appointmentDate;
  final String startTime;
  final String endTime;

  const BookingSuccessScreen({
    super.key,
    required this.doctor,
    required this.appointmentId,
    required this.appointmentDate,
    required this.startTime,
    required this.endTime,
  });

  String get _code => '#${appointmentId.substring(0, 8).toUpperCase()}';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const Spacer(),
              _buildSuccessIcon(),
              const SizedBox(height: 24),
              Text('Đặt lịch thành công!', style: AppTextStyles.heading),
              const SizedBox(height: 8),
              Text(
                'Lịch hẹn của bạn đã được ghi nhận.\nVui lòng chờ xác nhận từ phòng khám.',
                style: AppTextStyles.bodySecondary,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              _buildSummaryCard(context),
              const Spacer(),
              AppButton(
                text: 'Xem lịch hẹn',
                icon: Icons.calendar_today_rounded,
                onPressed: () => context.go('/appointments'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => context.go('/home'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                  side: const BorderSide(color: AppColors.divider),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
                child: Text(
                  'Về trang chủ',
                  style:
                      AppTextStyles.body.copyWith(color: AppColors.textSecondary),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSuccessIcon() {
    return Container(
      width: 100,
      height: 100,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF4CAF50), Color(0xFF2E7D32)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF4CAF50).withValues(alpha: 0.35),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: const Icon(Icons.check_rounded, color: Colors.white, size: 52),
    );
  }

  Widget _buildSummaryCard(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Appointment code header
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: const BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Mã lịch hẹn: ',
                  style:
                      AppTextStyles.caption.copyWith(color: AppColors.primary),
                ),
                Text(
                  _code,
                  style: AppTextStyles.label.copyWith(color: AppColors.primary),
                ),
                const SizedBox(width: 6),
                GestureDetector(
                  onTap: () {
                    Clipboard.setData(ClipboardData(text: _code));
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: const Text('Đã sao chép mã lịch hẹn'),
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8)),
                        duration: const Duration(seconds: 1),
                      ),
                    );
                  },
                  child: const Icon(Icons.copy_rounded,
                      size: 14, color: AppColors.primary),
                ),
              ],
            ),
          ),
          // Doctor info
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                AvatarWidget(
                  imageUrl: doctor.avatarUrl,
                  size: 52,
                  borderRadius: 10,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('BS. ${doctor.name}', style: AppTextStyles.label),
                      const SizedBox(height: 2),
                      Text(doctor.specialization,
                          style: AppTextStyles.caption),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, indent: 16, endIndent: 16),
          // Date/time info
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _infoRow(
                  Icons.calendar_today_rounded,
                  'Ngày khám',
                  AppDateUtils.formatDateDisplay(
                    DateTime.parse(appointmentDate),
                  ),
                ),
                const SizedBox(height: 12),
                _infoRow(
                  Icons.access_time_rounded,
                  'Giờ khám',
                  '${AppDateUtils.formatTime(startTime)} - ${AppDateUtils.formatTime(endTime)}',
                ),
                const SizedBox(height: 12),
                _infoRow(
                  Icons.location_on_outlined,
                  'Địa chỉ',
                  doctor.clinicAddress ?? 'Phòng khám ClinicBook',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: AppColors.primaryLight,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: AppColors.primary, size: 16),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: AppTextStyles.caption),
            Text(value,
                style: AppTextStyles.body
                    .copyWith(fontWeight: FontWeight.w500)),
          ],
        ),
      ],
    );
  }
}
