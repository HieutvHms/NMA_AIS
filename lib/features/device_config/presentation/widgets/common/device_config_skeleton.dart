import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../app/commom/skeleton/app_skeleton.dart';
import '../../../../../app/theme/app_colors.dart';

/// Skeleton loading riêng cho màn hình cấu hình thiết bị.
class DeviceConfigSkeleton extends StatelessWidget {
  final bool includeTopHeader;

  const DeviceConfigSkeleton({super.key, this.includeTopHeader = true});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.all(14.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (includeTopHeader) ...[
              AppSkeletonBox(width: 90.w, height: 12.h, borderRadius: 4),
              SizedBox(height: 8.h),
              AppSkeletonBox(height: 44.h, borderRadius: 12),
              SizedBox(height: 12.h),
              AppSkeletonBox(height: 40.h, borderRadius: 12),
              SizedBox(height: 14.h),
            ],
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                AppSkeletonBox(width: 140.w, height: 24.h, borderRadius: 12),
                AppSkeletonBox(width: 100.w, height: 16.h, borderRadius: 6),
              ],
            ),
            SizedBox(height: 14.h),
            _buildCardSkeleton(height: 52.h),
            SizedBox(height: 10.h),
            _buildCardSkeleton(height: 210.h),
            SizedBox(height: 10.h),
            _buildCardSkeleton(height: 52.h),
            SizedBox(height: 10.h),
            _buildCardSkeleton(height: 52.h),
          ],
        ),
      ),
    );
  }

  Widget _buildCardSkeleton({required double height}) {
    return Container(
      width: double.infinity,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.border),
      ),
    );
  }
}
