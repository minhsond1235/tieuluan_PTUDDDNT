import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../shared/widgets/loading_widget.dart';
import '../../data/models/prescription_model.dart';
import '../../providers/prescriptions_provider.dart';

class PrescriptionDetailScreen extends StatefulWidget {
  final String prescriptionId;
  final PrescriptionModel? preloaded;

  const PrescriptionDetailScreen({
    super.key,
    required this.prescriptionId,
    this.preloaded,
  });

  @override
  State<PrescriptionDetailScreen> createState() =>
      _PrescriptionDetailScreenState();
}

class _PrescriptionDetailScreenState extends State<PrescriptionDetailScreen> {
  PrescriptionModel? _prescription;
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (widget.preloaded != null) {
      _prescription = widget.preloaded;
    } else {
      _fetch();
    }
  }

  Future<void> _fetch() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final result = await context
        .read<PrescriptionsProvider>()
        .getById(widget.prescriptionId);
    if (!mounted) return;
    setState(() {
      _loading = false;
      _prescription = result;
      if (result == null) _error = 'Không tìm thấy đơn thuốc';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Đơn thuốc'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: _loading
          ? const LoadingWidget(message: 'Đang tải...')
          : _error != null
              ? _ErrorBody(message: _error!, onRetry: _fetch)
              : _prescription != null
                  ? _PrescriptionBody(prescription: _prescription!)
                  : const SizedBox.shrink(),
    );
  }
}

class _ErrorBody extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorBody({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline_rounded,
              size: 52, color: AppColors.error),
          const SizedBox(height: 12),
          Text(message, style: AppTextStyles.body),
          const SizedBox(height: 16),
          TextButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Thử lại'),
          ),
        ],
      ),
    );
  }
}

class _PrescriptionBody extends StatelessWidget {
  final PrescriptionModel prescription;

  const _PrescriptionBody({required this.prescription});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _HeaderCard(prescription: prescription),
          const SizedBox(height: 16),
          _DoctorPatientCard(prescription: prescription),
          if (prescription.diagnosis != null &&
              prescription.diagnosis!.isNotEmpty) ...[
            const SizedBox(height: 16),
            _DiagnosisCard(diagnosis: prescription.diagnosis!),
          ],
          const SizedBox(height: 16),
          _MedicineListCard(items: prescription.items),
          if (prescription.notes != null &&
              prescription.notes!.isNotEmpty) ...[
            const SizedBox(height: 16),
            _NotesCard(notes: prescription.notes!),
          ],
          const SizedBox(height: 24),
          _FooterNote(),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

// ── Header ──────────────────────────────────────────────────────────────────

class _HeaderCard extends StatelessWidget {
  final PrescriptionModel prescription;

  const _HeaderCard({required this.prescription});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1B7EC2), Color(0xFF1565A8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.medical_services_rounded,
                  color: Colors.white,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'ClinicBook',
                    style: AppTextStyles.label
                        .copyWith(color: Colors.white, fontSize: 16),
                  ),
                  Text(
                    'Đơn thuốc điện tử',
                    style: AppTextStyles.caption
                        .copyWith(color: Colors.white70),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            height: 1,
            color: Colors.white.withValues(alpha: 0.25),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _whiteLabel('Mã đơn', prescription.prescriptionCode),
              _whiteLabel(
                'Ngày kê',
                prescription.formattedDate,
                align: TextAlign.right,
              ),
            ],
          ),
          if (prescription.appointmentTime != null) ...[
            const SizedBox(height: 8),
            _whiteLabel('Giờ khám', prescription.appointmentTime!),
          ],
        ],
      ),
    );
  }

  Widget _whiteLabel(String label, String value,
      {TextAlign align = TextAlign.left}) {
    return Column(
      crossAxisAlignment: align == TextAlign.right
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.caption.copyWith(color: Colors.white60),
          textAlign: align,
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: AppTextStyles.label.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ),
          textAlign: align,
        ),
      ],
    );
  }
}

// ── Doctor / Patient ─────────────────────────────────────────────────────────

class _DoctorPatientCard extends StatelessWidget {
  final PrescriptionModel prescription;

  const _DoctorPatientCard({required this.prescription});

  @override
  Widget build(BuildContext context) {
    final doctor = prescription.doctor;
    return _card(
      child: Column(
        children: [
          _row(
            icon: Icons.person_pin_rounded,
            iconColor: AppColors.primary,
            label: 'Bác sĩ',
            value:
                'BS. ${doctor?.doctorName ?? 'Bác sĩ'}',
            sub: doctor?.specialization,
          ),
          const Divider(height: 24, color: AppColors.divider),
          _row(
            icon: Icons.local_hospital_rounded,
            iconColor: AppColors.secondary,
            label: 'Phòng khám',
            value: 'ClinicBook',
          ),
        ],
      ),
    );
  }

  Widget _row({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String value,
    String? sub,
  }) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: iconColor, size: 20),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: AppTextStyles.caption),
            Text(value,
                style: AppTextStyles.label
                    .copyWith(fontWeight: FontWeight.w600)),
            if (sub != null)
              Text(sub,
                  style: AppTextStyles.caption
                      .copyWith(color: AppColors.textSecondary)),
          ],
        ),
      ],
    );
  }
}

// ── Diagnosis ────────────────────────────────────────────────────────────────

class _DiagnosisCard extends StatelessWidget {
  final String diagnosis;

  const _DiagnosisCard({required this.diagnosis});

  @override
  Widget build(BuildContext context) {
    return _card(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFFFFF7ED),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.biotech_rounded,
                color: Color(0xFFF97316), size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Chẩn đoán', style: AppTextStyles.caption),
                const SizedBox(height: 4),
                Text(
                  diagnosis,
                  style: AppTextStyles.body.copyWith(
                    fontWeight: FontWeight.w600,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Medicine list ─────────────────────────────────────────────────────────────

class _MedicineListCard extends StatelessWidget {
  final List<PrescriptionItemModel> items;

  const _MedicineListCard({required this.items});

  @override
  Widget build(BuildContext context) {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.medication_rounded,
                  color: AppColors.primary, size: 18),
              const SizedBox(width: 8),
              Text(
                'Danh sách thuốc',
                style: AppTextStyles.subHeading.copyWith(fontSize: 15),
              ),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${items.length} loại',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...items.asMap().entries.map(
                (e) => _MedicineItem(
                  item: e.value,
                  index: e.key,
                  isLast: e.key == items.length - 1,
                ),
              ),
        ],
      ),
    );
  }
}

class _MedicineItem extends StatelessWidget {
  final PrescriptionItemModel item;
  final int index;
  final bool isLast;

  const _MedicineItem({
    required this.item,
    required this.index,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.divider),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Medicine name + index
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Text(
                        '${index + 1}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.medicineName,
                          style: AppTextStyles.label.copyWith(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                        if (item.quantity != null &&
                            item.quantity!.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            'Số lượng: ${item.quantity}',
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
              const SizedBox(height: 10),

              // Info grid
              _InfoGrid(item: item),

              // Instructions
              if (item.instructions != null &&
                  item.instructions!.isNotEmpty) ...[
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFFBEB),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                        color: const Color(0xFFFDE68A)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.info_outline_rounded,
                          size: 14, color: Color(0xFFD97706)),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          item.instructions!,
                          style: AppTextStyles.caption.copyWith(
                            color: const Color(0xFF92400E),
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        if (!isLast) const SizedBox(height: 10),
      ],
    );
  }
}

class _InfoGrid extends StatelessWidget {
  final PrescriptionItemModel item;

  const _InfoGrid({required this.item});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 6,
      children: [
        _chip(Icons.scale_rounded, item.dosage, const Color(0xFF6366F1),
            const Color(0xFFEEF2FF)),
        _chip(Icons.schedule_rounded, item.frequency, const Color(0xFF0891B2),
            const Color(0xFFECFEFF)),
        _chip(Icons.date_range_rounded, item.duration, const Color(0xFF059669),
            const Color(0xFFECFDF5)),
      ],
    );
  }

  Widget _chip(IconData icon, String label, Color color, Color bg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: AppTextStyles.caption.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Notes ─────────────────────────────────────────────────────────────────────

class _NotesCard extends StatelessWidget {
  final String notes;

  const _NotesCard({required this.notes});

  @override
  Widget build(BuildContext context) {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.sticky_note_2_rounded,
                  color: AppColors.secondary, size: 18),
              const SizedBox(width: 8),
              Text('Lưu ý', style: AppTextStyles.label),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            notes,
            style: AppTextStyles.body.copyWith(height: 1.6),
          ),
        ],
      ),
    );
  }
}

// ── Footer ────────────────────────────────────────────────────────────────────

class _FooterNote extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF0FDF4),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFBBF7D0)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.verified_rounded,
              color: Color(0xFF16A34A), size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Đơn thuốc này được cấp bởi bác sĩ có chuyên môn tại ClinicBook. '
              'Vui lòng dùng thuốc đúng liều lượng và thời gian quy định. '
              'Liên hệ bác sĩ nếu có bất kỳ triệu chứng bất thường.',
              style: AppTextStyles.caption.copyWith(
                color: const Color(0xFF166534),
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Shared card container ────────────────────────────────────────────────────

Widget _card({required Widget child}) {
  return Container(
    width: double.infinity,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: AppColors.divider),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.04),
          blurRadius: 8,
          offset: const Offset(0, 2),
        ),
      ],
    ),
    child: child,
  );
}
