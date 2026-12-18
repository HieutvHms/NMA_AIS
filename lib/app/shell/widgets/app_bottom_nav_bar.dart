import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../theme/app_colors.dart';
import 'nav_bar_item.dart';

class AppBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final bool isVisible;
  final bool transparentBackground;
  final Set<int> hiddenBranchIndices;

  const AppBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.isVisible = true,
    this.transparentBackground = false,
    this.hiddenBranchIndices = const {},
  });

  static const List<NavBarItemData> tabs = [
    NavBarItemData(
      path: '/overview',
      label: 'Trang chủ',
      svgPath: 'assets/icons/navbar/ic_home.svg',
    ),
    NavBarItemData(
      path: '/devices',
      label: 'Thiết bị',
      svgPath: 'assets/icons/navbar/ic_device.svg',
    ),
    NavBarItemData(
      path: '/monitoring',
      label: 'Giám sát',
      svgPath: 'assets/icons/navbar/ic_map.svg',
    ),
    NavBarItemData(
      path: '/device-config',
      label: 'Cấu hình',
      svgPath: 'assets/icons/navbar/ic_config.svg',
    ),
    NavBarItemData(
      path: '/profile',
      label: 'Tài khoản',
      svgPath: 'assets/icons/navbar/ic_user.svg',
    ),
  ];

  /// Kiểm tra đường dẫn hiện tại có thuộc danh sách các tab gốc hay không.
  /// Nếu mở màn hình con (chi tiết, cấu hình,...) không trùng path của tab thì ẩn Navbar.
  static bool shouldShowForLocation(String location) {
    final normalized = location.endsWith('/') && location.length > 1
        ? location.substring(0, location.length - 1)
        : location;
    return tabs.any((tab) => tab.path == normalized);
  }

  @override
  Widget build(BuildContext context) {
    if (!isVisible) {
      return const SizedBox.shrink();
    }

    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final hasBottomInset = bottomInset > 0;
    final bottomPadding = hasBottomInset
        ? (bottomInset - 14.h).clamp(16.h, 24.h)
        : 10.h;

    return Container(
      color: transparentBackground ? Colors.transparent : AppColors.background,
      child: SafeArea(
        top: false,
        bottom: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(10.w, 4.h, 10.w, bottomPadding),
          child: Container(
            height: 58.h,
            padding: EdgeInsets.symmetric(horizontal: 6.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(30.r),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF0D3B7A).withValues(alpha: 0.12),
                  blurRadius: 18.r,
                  offset: Offset(0, 6.h),
                ),
              ],
            ),
            child: Row(
              children: [
                for (var index = 0; index < tabs.length; index++)
                  if (!hiddenBranchIndices.contains(index))
                    NavBarItem(
                      item: tabs[index],
                      isSelected: currentIndex == index,
                      onTap: () => onTap(index),
                    ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
