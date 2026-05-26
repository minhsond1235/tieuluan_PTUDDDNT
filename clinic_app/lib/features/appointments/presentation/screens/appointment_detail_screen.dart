import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/avatar_widget.dart';
import '../../../prescriptions/data/models/prescription_model.dart';
import '../../../prescriptions/providers/prescriptions_provider.dart';
import '../../../reviews/data/models/review_model.dart';
import '../../../reviews/presentation/widgets/review_bottom_sheet.dart';
import '../../../reviews/providers/reviews_provider.dart';
import '../../data/models/appointment_model.dart';
import '../../providers/appointments_provider.dart';
import '../widgets/status_badge.dart';

class AppointmentDetailScreen extends StatelessWidget {
  final String appointmentId;
  final AppointmentModel? appointment;

  const AppointmentDetailScreen({
    super.key,
    required this.appointmentId,
    this.appointment,
  });

  @override
  Widget build(BuildContext context) {
    final ap = context.watch<AppointmentsProvider>();
    final item = appointment ??
        ap.appointments.where((a) => a.id == appointmentId).firstOrNull;

    if (item == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Chi tiết lịch hẹn')),
        body: const Center(child: Text('Không tìm thấy lịch hẹn')),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Chi tiết lịch hẹn'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _StatusCard(item: item),
            const SizedBox(height: 16),
            _DoctorCard(item: item),
            const SizedBox(height: 16),
            _InfoCard(item: item),
            if (item.notes != null && item.notes!.isNotEmpty) ...[
              const SizedBox(height: 16),
              _NotesCard(notes: item.notes!),
            ],
            if (item.status == AppointmentStatus.completed ||
                item.status == AppointmentStatus.inProgress) ...[
              const SizedBox(height: 16),
              _PrescriptionSection(appointmentId: item.id),
            ],
            if (item.status == AppointmentStatus.completed &&
                item.doctor != null) ...[
              const SizedBox(height: 16),
              _ReviewSection(appointment: item),
            ],
            if (item.canCancel) ...[
              const SizedBox(height: 24),
              _CancelButton(appointment: item),
            ],
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  final AppointmentModel item;

  const _StatusCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 6,
          ),
        ],
      ),
      child: Column(
        children: [
          StatusBadge(status: item.status),
          const SizedBox(height: 12),
          Text(
            '#${item.id.substring(0, 8).toUpperCase()}',
            style: AppTextStyles.caption,
          ),
          if (item.createdAt != null) ...[
            const SizedBox(height: 4),
            Text(
              'Đặt lúc: ${AppDateUtils.formatDateFromString(item.createdAt!)}',
              style: AppTextStyles.caption,
            ),
          ],
        ],
      ),
    );
  }
}

class _DoctorCard extends StatelessWidget {
  final AppointmentModel item;

  const _DoctorCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final doctor = item.doctor;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 6,
          ),
        ],
      ),
      child: Row(
        children: [
          AvatarWidget(
            imageUrl: doctor?.avatarUrl ?? '',
            size: 60,
            borderRadius: 10,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'BS. ${doctor?.doctorName ?? 'Bác sĩ'}',
                  style: AppTextStyles.label,
                ),
                const SizedBox(height: 3),
                Text(
                  doctor?.specialization ?? '',
                  style: AppTextStyles.caption,
                ),
                if (doctor?.consultationFee != null) ...[
                  const SizedBox(height: 3),
                  Text(
                    'Phí: ${_formatFee(doctor!.consultationFee)}đ',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatFee(double fee) {
    if (fee >= 1000000) return '${(fee / 1000000).toStringAsFixed(1)}M';
    if (fee >= 1000) return '${(fee / 1000).toStringAsFixed(0)}K';
    return fee.toStringAsFixed(0);
  }
}

class _InfoCard extends StatelessWidget {
  final AppointmentModel item;

  const _InfoCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 6,
          ),
        ],
      ),
      child: Column(
        children: [
          _row(
            Icons.calendar_today_rounded,
            'Ngày khám',
            AppDateUtils.formatDateFromString(item.appointmentDate),
          ),
          const Divider(height: 20),
          _row(
            Icons.access_time_rounded,
            'Giờ khám',
            '${AppDateUtils.formatTime(item.startTime)} - ${AppDateUtils.formatTime(item.endTime)}',
          ),
        ],
      ),
    );
  }

  Widget _row(IconData icon, String label, String value) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppColors.primaryLight,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: AppColors.primary, size: 18),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: AppTextStyles.caption),
            Text(value, style: AppTextStyles.label),
          ],
        ),
      ],
    );
  }
}

class _NotesCard extends StatelessWidget {
  final String notes;

  const _NotesCard({required this.notes});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 6,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Ghi chú', style: AppTextStyles.label),
          const SizedBox(height: 8),
          Text(notes,
              style:
                  AppTextStyles.body.copyWith(height: 1.5)),
        ],
      ),
    );
  }
}

class _PrescriptionSection extends StatefulWidget {
  final String appointmentId;

  const _PrescriptionSection({required this.appointmentId});

  @override
  State<_PrescriptionSection> createState() => _PrescriptionSectionState();
}

class _PrescriptionSectionState extends State<_PrescriptionSection> {
  PrescriptionModel? _prescription;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _fetch());
  }

  Future<void> _fetch() async {
    final result = await context
        .read<PrescriptionsProvider>()
        .getByAppointment(widget.appointmentId);
    if (!mounted) return;
    setState(() {
      _prescription = result;
      _loaded = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded) {
      return const SizedBox(
        height: 48,
        child: Center(
          child: SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColors.primary,
            ),
          ),
        ),
      );
    }

    if (_prescription == null) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.divider),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.medication_outlined,
                  color: AppColors.textSecondary, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Đơn thuốc', style: AppTextStyles.label),
                  Text('Chưa có đơn thuốc',
                      style: AppTextStyles.caption),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return GestureDetector(
      onTap: () => context.push(
        '/prescriptions/${_prescription!.id}',
        extra: _prescription,
      ),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.primaryLight,
          borderRadius: BorderRadius.circular(12),
          border:
              Border.all(color: AppColors.primary.withValues(alpha: 0.25)),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.medication_rounded,
                  color: AppColors.primary, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Đơn thuốc', style: AppTextStyles.label),
                  Text(
                    '${_prescription!.items.length} loại thuốc · ${_prescription!.prescriptionCode}',
                    style: AppTextStyles.caption
                        .copyWith(color: AppColors.primary),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded,
                color: AppColors.primary, size: 20),
          ],
        ),
      ),
    );
  }
}

class _CancelButton extends StatelessWidget {
  final AppointmentModel appointment;

  const _CancelButton({required this.appointment});

  static const _reasons = [
    'Bận việc đột xuất',
    'Muốn đổi bác sĩ khác',
    'Đã khỏi bệnh',
    'Lịch không phù hợp',
    'Lý do tài chính',
    'Khác',
  ];

  @override
  Widget build(BuildContext context) {
    return AppButton(
      text: 'Hủy lịch hẹn',
      isOutlined: true,
      color: AppColors.error,
      onPressed: () => _showReasonSheet(context),
    );
  }

  void _showReasonSheet(BuildContext context) {
    String? selectedReason;
    final customCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Container(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
          ),
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  margin: const EdgeInsets.only(top: 12),
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.divider,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: AppColors.error.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.cancel_outlined,
                          color: AppColors.error, size: 18),
                    ),
                    const SizedBox(width: 12),
                    Text('Lý do hủy lịch', style: AppTextStyles.subHeading),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  'Vui lòng chọn lý do để chúng tôi cải thiện dịch vụ.',
                  style: AppTextStyles.bodySecondary,
                ),
              ),
              const SizedBox(height: 12),
              ..._reasons.map((reason) => InkWell(
                onTap: () => setSheetState(() => selectedReason = reason),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  child: Row(
                    children: [
                      Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: selectedReason == reason
                                ? AppColors.error
                                : AppColors.divider,
                            width: 2,
                          ),
                        ),
                        child: selectedReason == reason
                            ? Center(
                                child: Container(
                                  width: 10,
                                  height: 10,
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: AppColors.error,
                                  ),
                                ),
                              )
                            : null,
                      ),
                      const SizedBox(width: 12),
                      Text(reason, style: AppTextStyles.body),
                    ],
                  ),
                ),
              )),
              if (selectedReason == 'Khác') ...[
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  child: TextField(
                    controller: customCtrl,
                    maxLines: 2,
                    style: AppTextStyles.body,
                    decoration: InputDecoration(
                      hintText: 'Nhập lý do của bạn...',
                      hintStyle: AppTextStyles.bodySecondary,
                      filled: true,
                      fillColor: AppColors.background,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide:
                            const BorderSide(color: AppColors.divider),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide:
                            const BorderSide(color: AppColors.divider),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(
                            color: AppColors.error, width: 1.5),
                      ),
                    ),
                  ),
                ),
              ],
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(ctx),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          side: const BorderSide(color: AppColors.divider),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                        ),
                        child: Text('Giữ lại',
                            style: AppTextStyles.body.copyWith(
                                color: AppColors.textSecondary)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: selectedReason == null
                            ? null
                            : () async {
                                final reason = selectedReason == 'Khác' &&
                                        customCtrl.text.trim().isNotEmpty
                                    ? customCtrl.text.trim()
                                    : selectedReason!;
                                Navigator.pop(ctx);
                                final ap = context.read<AppointmentsProvider>();
                                final ok = await ap.cancelAppointment(
                                    appointment.id,
                                    cancelReason: reason);
                                if (!context.mounted) return;
                                _showResult(context, ok);
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.error,
                          disabledBackgroundColor:
                              AppColors.error.withValues(alpha: 0.4),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                        ),
                        child: const Text('Xác nhận hủy',
                            style: TextStyle(color: Colors.white)),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showResult(BuildContext context, bool ok) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(ok ? 'Đã hủy lịch hẹn thành công' : 'Hủy lịch hẹn thất bại'),
        backgroundColor: ok ? AppColors.secondary : AppColors.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
    if (ok) context.pop();
  }
}

class _ReviewSection extends StatefulWidget {
  final AppointmentModel appointment;

  const _ReviewSection({required this.appointment});

  @override
  State<_ReviewSection> createState() => _ReviewSectionState();
}

class _ReviewSectionState extends State<_ReviewSection> {
  ReviewModel? _review;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _fetch());
  }

  Future<void> _fetch() async {
    final result = await context
        .read<ReviewsProvider>()
        .getAppointmentReview(widget.appointment.id);
    if (!mounted) return;
    setState(() {
      _review = result;
      _loaded = true;
    });
  }

  Future<void> _openReviewSheet() async {
    final doc = widget.appointment.doctor!;
    final result = await showReviewBottomSheet(
      context,
      appointmentId: widget.appointment.id,
      doctorName: doc.doctorName,
      specialization: doc.specialization,
      avatarUrl: doc.avatarUrl,
    );
    if (result != null && mounted) {
      setState(() => _review = result);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Cảm ơn bạn đã đánh giá!'),
          backgroundColor: AppColors.statusConfirmed,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded) {
      return const SizedBox(
        height: 48,
        child: Center(
          child: SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
          ),
        ),
      );
    }

    if (_review != null) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFFFFBEB),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFFFC107).withValues(alpha: 0.4)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.star_rounded, color: Color(0xFFFFC107), size: 18),
                const SizedBox(width: 6),
                Text('Đánh giá của bạn', style: AppTextStyles.label),
                const Spacer(),
                Row(
                  children: List.generate(5, (i) => Icon(
                    i < _review!.rating ? Icons.star_rounded : Icons.star_outline_rounded,
                    size: 16,
                    color: const Color(0xFFFFC107),
                  )),
                ),
              ],
            ),
            if (_review!.comment != null && _review!.comment!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(_review!.comment!, style: AppTextStyles.body.copyWith(height: 1.4)),
            ],
          ],
        ),
      );
    }

    return GestureDetector(
      onTap: _openReviewSheet,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFFFC107).withValues(alpha: 0.5)),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0xFFFFF8E1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.star_outline_rounded,
                  color: Color(0xFFFFC107), size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Đánh giá bác sĩ', style: AppTextStyles.label),
                  Text('Chia sẻ trải nghiệm của bạn',
                      style: AppTextStyles.caption),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded,
                color: AppColors.textSecondary, size: 20),
          ],
        ),
      ),
    );
  }
}
