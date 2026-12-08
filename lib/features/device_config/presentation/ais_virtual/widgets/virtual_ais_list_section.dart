import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../app/commom/empty_state/app_empty_state.dart';
import '../../../../../app/theme/app_colors.dart';
import '../../../../../app/theme/text_style.dart';
import '../../../domain/entities/virtual_ais_config_entity.dart';

/// Danh sách thiết bị AIS ảo (Virtual AtoN, tối đa 10) của trạm đang chọn.
/// Toàn bộ các item và dòng "+ Thêm thiết bị AIS ảo" nằm liền kề trong cùng 1 Container
/// để người dùng soạn đủ danh sách trước khi gửi cả danh sách xuống thiết bị.
class VirtualAisListSection extends StatelessWidget {
  final List<VirtualAisConfigEntity> items;
  final bool enabled;
  final VoidCallback onAddTap;
  final ValueChanged<VirtualAisConfigEntity> onEditTap;

  const VirtualAisListSection({
    super.key,
    required this.items,
    this.enabled = true,
    required this.onAddTap,
    required this.onEditTap,
  });

  bool get _canAdd =>
      enabled && items.length < VirtualAisConfigEntity.maxVirtualAisCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.borderDark),
        boxShadow: [
          BoxShadow(
            color: AppColors.textBlack.withValues(alpha: 0.08),
            blurRadius: 8.r,
            offset: Offset(0, 2.h),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
            child: Text(
              'Thiết bị AIS ảo (${items.length}/${VirtualAisConfigEntity.maxVirtualAisCount})',
              style: AppTextStyles.s14w600(color: AppColors.textPrimary),
            ),
          ),
          const Divider(height: 1, color: AppColors.divider),
          if (items.isEmpty)
            Padding(
              padding: EdgeInsets.symmetric(vertical: 8.h),
              child: const AppEmptyState.noData(
                entityName: 'thiết bị AIS ảo',
                subtitle:
                    'Mỗi thiết bị AIS thật hỗ trợ tối đa ${VirtualAisConfigEntity.maxVirtualAisCount} thiết bị ảo.',
              ),
            )
          else
            ListView.separated(
              padding: EdgeInsets.zero,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: items.length,
              separatorBuilder: (_, _) =>
                  Divider(height: 1, indent: 58.w, color: AppColors.divider),
              itemBuilder: (context, index) {
                final item = items[index];
                return _VirtualAisRow(
                  index: index + 1,
                  item: item,
                  enabled: enabled,
                  onTap: () => onEditTap(item),
                );
              },
            ),
          const Divider(height: 1, color: AppColors.divider),
          InkWell(
            onTap: _canAdd ? onAddTap : null,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 13.h),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.add_circle_outline_rounded,
                    size: 18.r,
                    color: _canAdd ? AppColors.primary : AppColors.textMuted,
                  ),
                  SizedBox(width: 6.w),
                  Text(
                    _canAdd
                        ? 'Thêm thiết bị AIS ảo'
                        : 'Đã đạt tối đa ${VirtualAisConfigEntity.maxVirtualAisCount} thiết bị ảo',
                    style: AppTextStyles.s13w600(
                      color: _canAdd ? AppColors.primary : AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _VirtualAisRow extends StatelessWidget {
  final int index;
  final VirtualAisConfigEntity item;
  final bool enabled;
  final VoidCallback onTap;

  const _VirtualAisRow({
    required this.index,
    required this.item,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: enabled ? onTap : null,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 11.h),
        child: Row(
          children: [
            Container(
              width: 34.r,
              height: 34.r,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Text(
                '$index',
                style: AppTextStyles.s12w600(color: AppColors.primary),
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    item.name.isNotEmpty ? item.name : 'AIS ảo #$index',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.s14w600(color: AppColors.textPrimary),
                  ),
                  SizedBox(height: 3.h),
                  Text(
                    'MMSI: ${item.mmsi}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.s12w500(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: 6.w),
            Icon(
              Icons.chevron_right_rounded,
              size: 20.r,
              color: AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}
