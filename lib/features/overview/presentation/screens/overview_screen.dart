import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/commom/empty_state/app_empty_state.dart';
import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/text_style.dart';
import '../../../../core/constants/app_assets.dart';
import '../cubit/overview_cubit.dart';
import '../cubit/overview_state.dart';
import '../widgets/overview_alerts_section.dart';
import '../widgets/overview_kpi_card.dart';
import '../widgets/overview_live_minimap_card.dart';
import '../widgets/overview_skeleton.dart';

class OverviewScreen extends StatelessWidget {
  const OverviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        title: Text(
          'Trang chủ',
          style: AppTextStyles.s16w600(color: AppColors.textAppbar),
        ),
        shape: const Border(
          bottom: BorderSide(color: AppColors.border, width: 1),
        ),
      ),
      body: BlocBuilder<OverviewCubit, OverviewState>(
        buildWhen: (prev, curr) =>
            prev.isLoading != curr.isLoading ||
            prev.devices != curr.devices ||
            prev.aisTargets != curr.aisTargets ||
            prev.devicesError != curr.devicesError ||
            prev.aisError != curr.aisError,
        builder: (context, state) {
          return RefreshIndicator.adaptive(
            color: AppColors.primary,
            onRefresh: () =>
                context.read<OverviewCubit>().loadOverview(isRefresh: true),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(
                12.w,
                12.h,
                12.w,
                MediaQuery.paddingOf(context).bottom + 16.h,
              ),
              children: [
                if (state.isLoading)
                  const OverviewSkeleton()
                else if (state.hasBothErrors)
                  Container(
                    padding: EdgeInsets.symmetric(vertical: 8.h),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(18.r),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: AppEmptyState(
                      icon: Icons.wifi_off_rounded,
                      iconColor: AppColors.error,
                      iconSize: 44.r,
                      title: 'Không thể tải dữ liệu tổng quan',
                      subtitle:
                          state.devicesError ??
                          state.aisError ??
                          'Vui lòng kiểm tra kết nối và thử lại.',
                      actionLabel: 'Thử lại',
                      onAction: () => context
                          .read<OverviewCubit>()
                          .loadOverview(isRefresh: true),
                    ),
                  )
                else ...[
                  if (state.devicesError != null || state.aisError != null)
                    _OverviewPartialErrorBanner(
                      message: state.devicesError ?? state.aisError!,
                      onRetry: () => context.read<OverviewCubit>().loadOverview(
                        isRefresh: true,
                      ),
                    ),
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: OverviewKpiCard(
                            icon: Icons.router_rounded,
                            iconColor: AppColors.primary,
                            iconBgColor: AppColors.primaryLight,
                            bannerAsset: AppAssets.kpi4gBanner,
                            count: state.totalDevices,
                            title: 'Thiết bị 4G',
                            hasError: state.devicesError != null,
                            metrics: [
                              OverviewKpiMetric(
                                dotColor: AppColors.online,
                                label: '${state.onlineDevices} trực tuyến',
                              ),
                              OverviewKpiMetric(
                                dotColor: AppColors.offline,
                                label: '${state.offlineDevices} ngoại tuyến',
                              ),
                            ],
                            onTap: () => context.go(RouteNames.devices),
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Expanded(
                          child: OverviewKpiCard(
                            icon: Icons.radar_rounded,
                            iconColor: AppColors.aisAccent,
                            iconBgColor: AppColors.aisAccentBg,
                            bannerAsset: AppAssets.kpiAisBanner,
                            count: state.totalAisTargets,
                            title: 'Tàu và Phao AIS',
                            hasError: state.aisError != null,
                            metrics: [
                              OverviewKpiMetric(
                                dotColor: AppColors.primaryDark,
                                label: '${state.vesselCount} Tàu thuyền',
                              ),
                              OverviewKpiMetric(
                                dotColor: AppColors.primaryDark,
                                label: '${state.stationOrAtonCount} Phao / Đèn',
                              ),
                            ],
                            onTap: () => context.go(RouteNames.monitoring),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 16.h),
                  OverviewLiveMinimapCard(
                    targets: state.aisTargets,
                    onOpenMapTap: () => context.go(RouteNames.monitoring),
                  ),
                  SizedBox(height: 20.h),
                  OverviewAlertsSection(
                    offlineDevices: state.offlineDeviceList,
                    abnormalAtons: state.abnormalAtonList,
                    onViewAllDevicesTap: () => context.go(RouteNames.devices),
                    onDeviceTap: (device) => context.push(
                      '${RouteNames.devices}/${device.imei}',
                      extra: device,
                    ),
                    onAtonTap: () => context.go(RouteNames.monitoring),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _OverviewPartialErrorBanner extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _OverviewPartialErrorBanner({
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 9.h),
      decoration: BoxDecoration(
        color: AppColors.offlineBg.withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(Icons.warning_amber_rounded, size: 18.r, color: AppColors.error),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              message.replaceAll('\n', ' '),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.s12w500(color: AppColors.textPrimary),
            ),
          ),
          SizedBox(width: 8.w),
          GestureDetector(
            onTap: onRetry,
            child: Text(
              'Thử lại',
              style: AppTextStyles.s12w600(color: AppColors.primary),
            ),
          ),
        ],
      ),
    );
  }
}
