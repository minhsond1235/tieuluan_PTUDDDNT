import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../shared/widgets/error_widget.dart';
import '../../../../shared/widgets/loading_widget.dart';
import '../../providers/appointments_provider.dart';
import '../widgets/appointment_card.dart';

class AppointmentsScreen extends StatefulWidget {
  const AppointmentsScreen({super.key});

  @override
  State<AppointmentsScreen> createState() => _AppointmentsScreenState();
}

class _AppointmentsScreenState extends State<AppointmentsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tab;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppointmentsProvider>().loadAppointments();
    });
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Lịch hẹn của tôi'),
        automaticallyImplyLeading: false,
        bottom: TabBar(
          controller: _tab,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
          indicatorColor: AppColors.primary,
          tabs: const [
            Tab(text: 'Sắp tới'),
            Tab(text: 'Hoàn thành'),
            Tab(text: 'Đã hủy'),
          ],
        ),
      ),
      body: Consumer<AppointmentsProvider>(
        builder: (context, ap, _) {
          if (ap.status == AppointmentsStatus.loading) {
            return const LoadingWidget(message: 'Đang tải lịch hẹn...');
          }
          if (ap.status == AppointmentsStatus.error) {
            return AppErrorWidget(
              message: ap.errorMessage ?? 'Lỗi không xác định',
              onRetry: () => ap.loadAppointments(),
            );
          }
          return TabBarView(
            controller: _tab,
            children: [
              _AppointmentList(
                appointments: ap.upcomingAppointments,
                emptyMessage: 'Không có lịch hẹn sắp tới',
                emptyIcon: Icons.calendar_today_outlined,
                onRefresh: () => ap.loadAppointments(),
              ),
              _AppointmentList(
                appointments: ap.completedAppointments,
                emptyMessage: 'Chưa có lịch hẹn hoàn thành',
                emptyIcon: Icons.check_circle_outline,
                onRefresh: () => ap.loadAppointments(),
              ),
              _AppointmentList(
                appointments: ap.cancelledAppointments,
                emptyMessage: 'Không có lịch hẹn đã hủy',
                emptyIcon: Icons.cancel_outlined,
                onRefresh: () => ap.loadAppointments(),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _AppointmentList extends StatelessWidget {
  final List appointments;
  final String emptyMessage;
  final IconData emptyIcon;
  final Future<void> Function() onRefresh;

  const _AppointmentList({
    required this.appointments,
    required this.emptyMessage,
    required this.emptyIcon,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    if (appointments.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(emptyIcon, size: 64, color: AppColors.textSecondary),
            const SizedBox(height: 12),
            Text(emptyMessage, style: AppTextStyles.bodySecondary),
          ],
        ),
      );
    }

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: onRefresh,
      child: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: appointments.length,
        itemBuilder: (context, i) => AppointmentCard(
          appointment: appointments[i],
          onTap: () => context.push(
            '/appointments/${appointments[i].id}',
            extra: appointments[i],
          ),
        ),
      ),
    );
  }
}
