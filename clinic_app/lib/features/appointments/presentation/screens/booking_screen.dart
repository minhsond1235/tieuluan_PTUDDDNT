import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'booking_success_screen.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/avatar_widget.dart';
import '../../../../shared/widgets/loading_widget.dart';
import '../../../doctors/data/models/doctor_model.dart'
    show DoctorModel, WorkingScheduleModel;
import '../../../doctors/providers/doctors_provider.dart';
import '../../providers/appointments_provider.dart';
import '../../data/models/appointment_model.dart';
import '../../../doctors/presentation/widgets/slot_picker.dart';

class BookingScreen extends StatefulWidget {
  final DoctorModel doctor;

  const BookingScreen({super.key, required this.doctor});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  DateTime? _selectedDate;
  final _notesCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DoctorsProvider>().resetSlots();
      _autoSelectFirstWorkingDay();
    });
  }

  void _autoSelectFirstWorkingDay() {
    final workingDays = widget.doctor.workingDays;
    if (workingDays.isEmpty) return;
    final now = DateTime.now();
    for (var i = 0; i <= 60; i++) {
      final candidate = now.add(Duration(days: i));
      if (workingDays.contains(candidate.weekday % 7)) {
        setState(() => _selectedDate = candidate);
        context.read<DoctorsProvider>().loadSlots(
              widget.doctor.id,
              AppDateUtils.formatDateForApi(candidate),
            );
        return;
      }
    }
  }

  @override
  void dispose() {
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final workingDays = widget.doctor.workingDays;

    // Find the first selectable date starting from today
    DateTime initialDate = _selectedDate ?? now;
    if (workingDays.isNotEmpty && !workingDays.contains(initialDate.weekday % 7)) {
      for (var i = 0; i <= 60; i++) {
        final candidate = now.add(Duration(days: i));
        if (workingDays.contains(candidate.weekday % 7)) {
          initialDate = candidate;
          break;
        }
      }
    }

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: now,
      lastDate: now.add(const Duration(days: 60)),
      selectableDayPredicate: workingDays.isEmpty
          ? null
          : (day) => workingDays.contains(day.weekday % 7),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(
            primary: AppColors.primary,
            onPrimary: Colors.white,
          ),
        ),
        child: child!,
      ),
    );
    if (picked == null) return;
    setState(() => _selectedDate = picked);
    if (!mounted) return;
    context.read<DoctorsProvider>().loadSlots(
          widget.doctor.id,
          AppDateUtils.formatDateForApi(picked),
        );
  }

  Future<void> _confirm() async {
    final dp = context.read<DoctorsProvider>();
    final ap = context.read<AppointmentsProvider>();

    if (_selectedDate == null) {
      _showSnack('Vui lòng chọn ngày khám', isError: true);
      return;
    }
    if (dp.selectedSlot == null) {
      _showSnack('Vui lòng chọn khung giờ khám', isError: true);
      return;
    }

    // Kiểm tra giới hạn 2 bác sĩ active
    if (!ap.canBookDoctor(widget.doctor.id)) {
      if (!mounted) return;
      _showDoctorLimitSheet(ap);
      return;
    }

    // Kiểm tra trùng giờ với lịch hẹn đang active
    final dateStr = AppDateUtils.formatDateForApi(_selectedDate!);
    if (ap.hasTimeConflict(dateStr, dp.selectedSlot!.startTime, dp.selectedSlot!.endTime)) {
      _showSnack('Bạn đã có lịch hẹn khác vào khung giờ này', isError: true);
      return;
    }

    final appointment = await ap.createAppointment(
      doctorId: widget.doctor.id,
      appointmentDate: dateStr,
      startTime: dp.selectedSlot!.startTime,
      endTime: dp.selectedSlot!.endTime,
      notes: _notesCtrl.text.trim(),
    );

    if (!mounted) return;
    if (appointment != null) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => BookingSuccessScreen(
            doctor: widget.doctor,
            appointmentId: appointment.id,
            appointmentDate: appointment.appointmentDate,
            startTime: appointment.startTime,
            endTime: appointment.endTime,
          ),
        ),
      );
    } else {
      _showSnack(ap.bookingError ?? 'Đặt lịch thất bại', isError: true);
    }
  }

  void _showDoctorLimitSheet(AppointmentsProvider ap) {
    final activeList = ap.upcomingAppointments
        .where((a) => ap.activeDoctorIds.contains(a.doctorId))
        .fold<Map<String, AppointmentModel>>({}, (map, a) {
          map.putIfAbsent(a.doctorId, () => a);
          return map;
        })
        .values
        .toList();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      backgroundColor: AppColors.surface,
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            20, 16, 20,
            MediaQuery.of(ctx).viewInsets.bottom + 16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.divider,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.event_busy_rounded,
                      color: AppColors.primary, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Đã đạt giới hạn lịch hẹn',
                    style: AppTextStyles.label.copyWith(fontSize: 16),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              'Bạn đang có lịch hẹn chưa hoàn thành với ${activeList.length} bác sĩ. Hệ thống chỉ cho phép tối đa 2 bác sĩ cùng lúc để đảm bảo chất lượng khám chữa bệnh.',
              style: AppTextStyles.bodySecondary,
            ),
            const SizedBox(height: 14),
            ...activeList.map((a) => _ActiveDoctorTile(appointment: a)),
            const SizedBox(height: 16),
            Text(
              'Hoàn thành hoặc hủy một lịch hẹn để có thể đặt thêm.',
              style: AppTextStyles.caption.copyWith(
                color: AppColors.textSecondary,
                fontStyle: FontStyle.italic,
              ),
            ),
            const SizedBox(height: 16),
            AppButton(
              text: 'Xem lịch hẹn của tôi',
              onPressed: () {
                Navigator.of(ctx).pop();
                context.go('/appointments');
              },
            ),
          ],
        ),
      ),
    ),
    );
  }

  void _showSnack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? AppColors.error : AppColors.secondary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Đặt lịch khám'),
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
            _DoctorSummary(doctor: widget.doctor),
            const SizedBox(height: 20),
            _sectionLabel('Chọn ngày khám'),
            const SizedBox(height: 10),
            _DateSelector(
              selectedDate: _selectedDate,
              onTap: _pickDate,
            ),
            if (widget.doctor.workingSchedules.isNotEmpty) ...[
              const SizedBox(height: 6),
              _WorkingDaysHint(schedules: widget.doctor.workingSchedules),
            ],
            const SizedBox(height: 20),
            _sectionLabel('Chọn khung giờ'),
            const SizedBox(height: 10),
            _SlotsSection(),
            const SizedBox(height: 20),
            _sectionLabel('Ghi chú (không bắt buộc)'),
            const SizedBox(height: 10),
            TextField(
              controller: _notesCtrl,
              maxLines: 3,
              style: AppTextStyles.body,
              decoration: InputDecoration(
                hintText: 'Mô tả triệu chứng hoặc yêu cầu đặc biệt...',
                hintStyle: AppTextStyles.bodySecondary,
                filled: true,
                fillColor: AppColors.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: AppColors.divider),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: AppColors.divider),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(
                      color: AppColors.primary, width: 1.5),
                ),
              ),
            ),
            const SizedBox(height: 32),
            Consumer<AppointmentsProvider>(
              builder: (context, ap, _) => AppButton(
                text: 'Xác nhận đặt lịch',
                onPressed: _confirm,
                isLoading: ap.isBooking,
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _sectionLabel(String text) {
    return Text(text, style: AppTextStyles.label);
  }
}

class _DoctorSummary extends StatelessWidget {
  final DoctorModel doctor;

  const _DoctorSummary({required this.doctor});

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
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          AvatarWidget(
            imageUrl: doctor.avatarUrl,
            size: 56,
            borderRadius: 10,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('BS. ${doctor.name}', style: AppTextStyles.label),
                const SizedBox(height: 3),
                Text(doctor.specialization, style: AppTextStyles.caption),
                const SizedBox(height: 3),
                Text(
                  'Phí khám: ${_formatFee(doctor.consultationFee)}đ',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatFee(double fee) {
    if (fee >= 1000000) {
      return '${(fee / 1000000).toStringAsFixed(1)}M';
    }
    if (fee >= 1000) return '${(fee / 1000).toStringAsFixed(0)}K';
    return fee.toStringAsFixed(0);
  }
}

class _DateSelector extends StatelessWidget {
  final DateTime? selectedDate;
  final VoidCallback onTap;

  const _DateSelector({this.selectedDate, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selectedDate != null
                ? AppColors.primary
                : AppColors.divider,
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.calendar_today_rounded,
              color: selectedDate != null
                  ? AppColors.primary
                  : AppColors.textSecondary,
              size: 20,
            ),
            const SizedBox(width: 12),
            Text(
              selectedDate != null
                  ? AppDateUtils.formatDateDisplay(selectedDate!)
                  : 'Chọn ngày khám',
              style: AppTextStyles.body.copyWith(
                color: selectedDate != null
                    ? AppColors.textPrimary
                    : AppColors.textSecondary,
              ),
            ),
            const Spacer(),
            const Icon(Icons.chevron_right_rounded,
                color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }
}

class _SlotsSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<DoctorsProvider>(
      builder: (context, dp, _) {
        if (dp.slotsStatus == DoctorsStatus.initial) {
          return Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.divider),
            ),
            child: Center(
              child: Text(
                'Chọn ngày để xem khung giờ trống',
                style: AppTextStyles.bodySecondary,
              ),
            ),
          );
        }
        if (dp.slotsStatus == DoctorsStatus.loading) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: LoadingWidget(message: 'Đang tải khung giờ...'),
          );
        }
        if (dp.slotsStatus == DoctorsStatus.error) {
          return Text(
            dp.slotsError ?? 'Không thể tải khung giờ',
            style: AppTextStyles.bodySecondary
                .copyWith(color: AppColors.error),
          );
        }
        return SlotPicker(
          slots: dp.slots,
          selectedSlot: dp.selectedSlot,
          onSlotSelected: dp.selectSlot,
        );
      },
    );
  }
}

class _ActiveDoctorTile extends StatelessWidget {
  final AppointmentModel appointment;

  const _ActiveDoctorTile({required this.appointment});

  @override
  Widget build(BuildContext context) {
    final doc = appointment.doctor;
    final name = doc?.doctorName ?? 'Bác sĩ';
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        children: [
          AvatarWidget(
            imageUrl: doc?.avatarUrl ?? 'https://ui-avatars.com/api/?name=${Uri.encodeComponent(name)}&background=1B7EC2&color=fff',
            size: 36,
            borderRadius: 8,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('BS. $name', style: AppTextStyles.body),
                if (doc?.specialization != null)
                  Text(doc!.specialization, style: AppTextStyles.caption),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              appointment.status.displayName,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WorkingDaysHint extends StatelessWidget {
  final List<WorkingScheduleModel> schedules;

  const _WorkingDaysHint({required this.schedules});

  static const _dayNames = ['CN', 'Thứ 2', 'Thứ 3', 'Thứ 4', 'Thứ 5', 'Thứ 6', 'Thứ 7'];

  @override
  Widget build(BuildContext context) {
    final sorted = [...schedules]..sort((a, b) => a.dayOfWeek.compareTo(b.dayOfWeek));
    final dayLabels = sorted.map((s) => _dayNames[s.dayOfWeek]).join(', ');

    return Row(
      children: [
        const Icon(Icons.info_outline_rounded,
            size: 13, color: AppColors.textSecondary),
        const SizedBox(width: 5),
        Expanded(
          child: Text(
            'Bác sĩ làm việc: $dayLabels',
            style: AppTextStyles.caption.copyWith(
              color: AppColors.textSecondary,
              fontStyle: FontStyle.italic,
            ),
          ),
        ),
      ],
    );
  }
}
