import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/avatar_widget.dart';
import '../../../../shared/widgets/error_widget.dart';
import '../../../../shared/widgets/loading_widget.dart';
import '../../data/models/doctor_model.dart';
import '../../providers/doctors_provider.dart';
import '../widgets/doctor_info_card.dart';
import '../widgets/working_schedule_card.dart';
import '../../../reviews/data/models/review_model.dart';
import '../../../reviews/providers/reviews_provider.dart';

class DoctorDetailScreen extends StatefulWidget {
  final String doctorId;
  final DoctorModel? preloadedDoctor;

  const DoctorDetailScreen({
    super.key,
    required this.doctorId,
    this.preloadedDoctor,
  });

  @override
  State<DoctorDetailScreen> createState() => _DoctorDetailScreenState();
}

class _DoctorDetailScreenState extends State<DoctorDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context
          .read<DoctorsProvider>()
          .loadDoctorDetail(widget.doctorId);
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<DoctorsProvider>(
      builder: (context, dp, _) {
        final doctor =
            dp.selectedDoctor ?? widget.preloadedDoctor;

        if (dp.detailStatus == DoctorsStatus.loading && doctor == null) {
          return const Scaffold(
            body: LoadingWidget(message: 'Đang tải thông tin bác sĩ...'),
          );
        }
        if (dp.detailStatus == DoctorsStatus.error && doctor == null) {
          return Scaffold(
            appBar: AppBar(),
            body: AppErrorWidget(
              message: dp.detailError ?? 'Lỗi không xác định',
              onRetry: () =>
                  dp.loadDoctorDetail(widget.doctorId),
            ),
          );
        }
        if (doctor == null) return const Scaffold();

        return Scaffold(
          backgroundColor: AppColors.background,
          body: NestedScrollView(
            headerSliverBuilder: (context, _) => [
              _buildSliverAppBar(context, doctor),
            ],
            body: Column(
              children: [
                _DoctorHeader(doctor: doctor),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: DoctorInfoCard(doctor: doctor),
                ),
                const SizedBox(height: 8),
                TabBar(
                  controller: _tabController,
                  labelColor: AppColors.primary,
                  unselectedLabelColor: AppColors.textSecondary,
                  indicatorColor: AppColors.primary,
                  tabs: [
                    const Tab(text: 'Lịch làm việc'),
                    const Tab(text: 'Giới thiệu'),
                    Tab(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('Đánh giá'),
                          if (doctor.reviewCount > 0) ...[
                            const SizedBox(width: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 5, vertical: 1),
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                '${doctor.reviewCount}',
                                style: const TextStyle(
                                    color: Colors.white, fontSize: 10),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: WorkingScheduleCard(
                          schedules: doctor.workingSchedules,
                        ),
                      ),
                      SingleChildScrollView(
                        padding: const EdgeInsets.all(20),
                        child: _BioTab(bio: doctor.bio),
                      ),
                      _ReviewsTab(doctorId: doctor.id, rating: doctor.rating),
                    ],
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: AppButton(
                text: 'Đặt lịch khám',
                icon: Icons.calendar_today_rounded,
                onPressed: () => context.push(
                  '/home/doctors/${doctor.id}/book',
                  extra: doctor,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSliverAppBar(BuildContext context, DoctorModel doctor) {
    return SliverAppBar(
      expandedHeight: 200,
      pinned: true,
      backgroundColor: AppColors.primary,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
        onPressed: () => context.pop(),
      ),
      flexibleSpace: FlexibleSpaceBar(
        background: CachedNetworkImage(
          imageUrl: doctor.bannerUrl,
          fit: BoxFit.cover,
          placeholder: (ctx, url) => Container(color: AppColors.primary),
          errorWidget: (ctx, url, err) => Container(
            color: AppColors.primary,
            child: const Icon(Icons.local_hospital_rounded,
                size: 64, color: Colors.white24),
          ),
        ),
      ),
    );
  }
}

class _DoctorHeader extends StatelessWidget {
  final DoctorModel doctor;

  const _DoctorHeader({required this.doctor});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      child: Row(
        children: [
          AvatarWidget(
            imageUrl: doctor.avatarUrl,
            size: 72,
            borderRadius: 12,
            border: Border.all(color: AppColors.primary, width: 2),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'BS. ${doctor.name}',
                  style: AppTextStyles.subHeading,
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    doctor.specialization,
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (doctor.clinicAddress != null) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined,
                          size: 12, color: AppColors.textSecondary),
                      const SizedBox(width: 3),
                      Expanded(
                        child: Text(
                          doctor.clinicAddress!,
                          style: AppTextStyles.caption,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ReviewsTab extends StatefulWidget {
  final String doctorId;
  final double rating;

  const _ReviewsTab({required this.doctorId, required this.rating});

  @override
  State<_ReviewsTab> createState() => _ReviewsTabState();
}

class _ReviewsTabState extends State<_ReviewsTab>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ReviewsProvider>().loadDoctorReviews(widget.doctorId);
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Consumer<ReviewsProvider>(
      builder: (context, provider, _) {
        final reviews = provider.doctorReviews;

        if (reviews.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.star_outline_rounded,
                    size: 48, color: AppColors.textSecondary),
                const SizedBox(height: 12),
                Text('Chưa có đánh giá nào',
                    style: AppTextStyles.bodySecondary),
              ],
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: reviews.length,
          separatorBuilder: (_, index) => const SizedBox(height: 10),
          itemBuilder: (_, i) => _ReviewCard(review: reviews[i]),
        );
      },
    );
  }
}

class _ReviewCard extends StatelessWidget {
  final ReviewModel review;

  const _ReviewCard({required this.review});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundImage: NetworkImage(review.avatarUrl),
                backgroundColor: AppColors.primaryLight,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(review.patientName ?? 'Bệnh nhân',
                        style: AppTextStyles.label),
                    Row(
                      children: List.generate(
                        5,
                        (i) => Icon(
                          i < review.rating
                              ? Icons.star_rounded
                              : Icons.star_outline_rounded,
                          size: 14,
                          color: const Color(0xFFFFC107),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (review.comment != null && review.comment!.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(review.comment!,
                style: AppTextStyles.body.copyWith(height: 1.4)),
          ],
        ],
      ),
    );
  }
}

class _BioTab extends StatelessWidget {
  final String? bio;

  const _BioTab({this.bio});

  @override
  Widget build(BuildContext context) {
    if (bio == null || bio!.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.info_outline,
                size: 48, color: AppColors.textSecondary),
            const SizedBox(height: 12),
            Text('Chưa có thông tin giới thiệu',
                style: AppTextStyles.bodySecondary),
          ],
        ),
      );
    }
    return Text(bio!, style: AppTextStyles.body.copyWith(height: 1.6));
  }
}
