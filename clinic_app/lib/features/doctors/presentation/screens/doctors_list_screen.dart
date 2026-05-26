import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../shared/widgets/error_widget.dart';
import '../../../../shared/widgets/loading_widget.dart';
import '../../../home/presentation/widgets/doctor_card.dart';
import '../../../home/presentation/widgets/specialization_filter.dart';
import '../../providers/doctors_provider.dart';

class DoctorsListScreen extends StatefulWidget {
  const DoctorsListScreen({super.key});

  @override
  State<DoctorsListScreen> createState() => _DoctorsListScreenState();
}

class _DoctorsListScreenState extends State<DoctorsListScreen> {
  final _searchCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DoctorsProvider>().loadDoctors(refresh: true);
    });
    _scrollCtrl.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollCtrl.position.pixels >=
        _scrollCtrl.position.maxScrollExtent - 200) {
      final p = context.read<DoctorsProvider>();
      if (p.hasMore && p.listStatus != DoctorsStatus.loading) {
        p.loadDoctors();
      }
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: _SearchBar(controller: _searchCtrl),
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 12),
          Consumer<DoctorsProvider>(
            builder: (context, dp, _) => SpecializationFilter(
              selected: dp.selectedSpecialization,
              onSelected: (s) => dp.setSpecialization(
                s == 'Tất cả' ? null : s,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: Consumer<DoctorsProvider>(
              builder: (context, dp, _) {
                if (dp.listStatus == DoctorsStatus.loading &&
                    dp.doctors.isEmpty) {
                  return const LoadingWidget(
                      message: 'Đang tải bác sĩ...');
                }
                if (dp.listStatus == DoctorsStatus.error &&
                    dp.doctors.isEmpty) {
                  return AppErrorWidget(
                    message: dp.listError ?? 'Lỗi không xác định',
                    onRetry: () => dp.loadDoctors(refresh: true),
                  );
                }
                final doctors = dp.doctors;
                if (doctors.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.search_off_rounded,
                            size: 64, color: AppColors.textSecondary),
                        const SizedBox(height: 12),
                        Text('Không tìm thấy bác sĩ',
                            style: AppTextStyles.bodySecondary),
                      ],
                    ),
                  );
                }
                return RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: () => dp.loadDoctors(refresh: true),
                  child: ListView.builder(
                    controller: _scrollCtrl,
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                    itemCount:
                        doctors.length + (dp.hasMore ? 1 : 0),
                    itemBuilder: (context, i) {
                      if (i == doctors.length) {
                        return const Padding(
                          padding: EdgeInsets.symmetric(vertical: 16),
                          child: Center(
                            child: CircularProgressIndicator(
                                color: AppColors.primary),
                          ),
                        );
                      }
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: DoctorCard(
                          doctor: doctors[i],
                          onTap: () => context.push(
                            '/home/doctors/${doctors[i].id}',
                            extra: doctors[i],
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  final TextEditingController controller;

  const _SearchBar({required this.controller});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      autofocus: true,
      onChanged: (q) => context.read<DoctorsProvider>().setSearchQuery(q),
      style: AppTextStyles.body,
      decoration: InputDecoration(
        hintText: 'Tìm kiếm bác sĩ...',
        hintStyle: AppTextStyles.bodySecondary,
        border: InputBorder.none,
        prefixIcon: const Icon(Icons.search, color: AppColors.textSecondary),
        suffixIcon: ValueListenableBuilder(
          valueListenable: controller,
          builder: (context, value, _) => value.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear, color: AppColors.textSecondary),
                  onPressed: () {
                    controller.clear();
                    context.read<DoctorsProvider>().setSearchQuery('');
                  },
                )
              : const SizedBox.shrink(),
        ),
      ),
    );
  }
}
