import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../shared/widgets/error_widget.dart';
import '../../../../shared/widgets/loading_widget.dart';
import '../../../auth/providers/auth_provider.dart';
import '../../../notifications/providers/notifications_provider.dart';
import '../../providers/home_provider.dart';
import '../widgets/doctor_card.dart';
import '../widgets/greeting_header.dart';
import '../widgets/specialization_filter.dart';

// ─── Shell (Bottom Navigation) ───────────────────────────────────────────────

class HomeShell extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const HomeShell({super.key, required this.navigationShell});

  @override
  Widget build(BuildContext context) {
    final unreadCount =
        context.watch<NotificationsProvider>().unreadCount;

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) => navigationShell.goBranch(
          index,
          initialLocation: index == navigationShell.currentIndex,
        ),
        backgroundColor: AppColors.surface,
        indicatorColor: AppColors.primaryLight,
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded, color: AppColors.primary),
            label: 'Trang chủ',
          ),
          const NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month_rounded,
                color: AppColors.primary),
            label: 'Lịch hẹn',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: unreadCount > 0,
              label: Text(
                unreadCount > 99 ? '99+' : '$unreadCount',
                style: const TextStyle(fontSize: 10),
              ),
              child: const Icon(Icons.notifications_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: unreadCount > 0,
              label: Text(
                unreadCount > 99 ? '99+' : '$unreadCount',
                style: const TextStyle(fontSize: 10),
              ),
              child: const Icon(Icons.notifications_rounded,
                  color: AppColors.primary),
            ),
            label: 'Thông báo',
          ),
          const NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon:
                Icon(Icons.person_rounded, color: AppColors.primary),
            label: 'Hồ sơ',
          ),
        ],
      ),
    );
  }
}

// ─── Home Tab ────────────────────────────────────────────────────────────────

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<HomeProvider>().loadDoctors();
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () => context.read<HomeProvider>().loadDoctors(),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GreetingHeader(
                name: user?.name ?? 'bạn',
                onSearchTap: () => context.push('/home/doctors'),
              ),
              const SizedBox(height: 20),
              _sectionTitle('Chuyên khoa'),
              const SizedBox(height: 12),
              Consumer<HomeProvider>(
                builder: (context, hp, _) => SpecializationFilter(
                  selected: hp.selectedSpecialization,
                  onSelected: (s) => hp.setSpecialization(s),
                ),
              ),
              const SizedBox(height: 20),
              _sectionTitle('Bác sĩ nổi bật'),
              const SizedBox(height: 12),
              _buildBanner(),
              const SizedBox(height: 20),
              _sectionTitle('Danh sách bác sĩ'),
              const SizedBox(height: 12),
              _DoctorList(),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Text(title, style: AppTextStyles.subHeading),
    );
  }

  Widget _buildBanner() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      height: 120,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF4CAF8C), Color(0xFF2E7D5E)],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Khám sức khỏe định kỳ',
                  style: AppTextStyles.subHeading
                      .copyWith(color: Colors.white),
                ),
                const SizedBox(height: 4),
                Text(
                  'Đặt lịch ngay hôm nay!',
                  style: AppTextStyles.caption
                      .copyWith(color: Colors.white70),
                ),
              ],
            ),
          ),
          const Icon(Icons.health_and_safety_rounded,
              size: 56, color: Colors.white30),
        ],
      ),
    );
  }
}

class _DoctorList extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<HomeProvider>(
      builder: (context, hp, _) {
        if (hp.status == HomeStatus.loading) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 32),
            child: LoadingWidget(message: 'Đang tải bác sĩ...'),
          );
        }
        if (hp.status == HomeStatus.error) {
          return AppErrorWidget(
            message: hp.error ?? 'Lỗi không xác định',
            onRetry: () => hp.loadDoctors(),
          );
        }
        if (hp.doctors.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(32),
            child: Center(
              child: Text('Không tìm thấy bác sĩ'),
            ),
          );
        }
        return ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          itemCount: hp.doctors.length,
          separatorBuilder: (ctx, i) => const SizedBox(height: 0),
          itemBuilder: (context, i) {
            final doctor = hp.doctors[i];
            return DoctorCard(
              doctor: doctor,
              onTap: () => context.push(
                '/home/doctors/${doctor.id}',
                extra: doctor,
              ),
            );
          },
        );
      },
    );
  }
}
