import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../app/commom/empty_state/app_empty_state.dart';
import '../../../../../app/theme/app_colors.dart';
import '../../../../../app/theme/text_style.dart';
import '../../../domain/entities/ais_module_config_entity.dart';
import '../../../domain/entities/virtual_ais_config_entity.dart';

/// Danh sách thiết bị AIS ảo (Virtual AtoN, tối đa 10) của trạm đang chọn.
class VirtualAisListSection extends StatelessWidget {
  final List<VirtualAisConfigEntity> items;
  final bool enabled;
  final VoidCallback onAddTap;
  final ValueChanged<VirtualAisConfigEntity> onEditTap;
  final ValueChanged<VirtualAisConfigEntity> onDeleteTap;

  const VirtualAisListSection({
    super.key,
    required this.items,
    this.enabled = true,
    required this.onAddTap,
    required this.onEditTap,
    required this.onDeleteTap,
  });

  bool get _canAdd =>
      enabled && items.length < VirtualAisConfigEntity.maxVirtualAisCount;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Thiết bị AIS ảo (${items.length}/${VirtualAisConfigEntity.maxVirtualAisCount})',
                style: AppTextStyles.s14w600(color: AppColors.textPrimary),
              ),
            ),
            Material(
              color: _canAdd
                  ? AppColors.primary
                  : AppColors.primary.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(10.r),
              child: InkWell(
                onTap: _canAdd ? onAddTap : null,
                borderRadius: BorderRadius.circular(10.r),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 7.h,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.add_rounded, size: 16.r, color: Colors.white),
                      SizedBox(width: 4.w),
                      Text(
                        'Thêm mới',
                        style: AppTextStyles.s12w600(color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 10.h),
        if (items.isEmpty)
          Container(
            padding: EdgeInsets.symmetric(vertical: 12.h),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(color: AppColors.border),
            ),
            child: AppEmptyState.noData(
              entityName: 'thiết bị AIS ảo',
              actionLabel: 'Thêm thiết bị ảo',
              onAction: _canAdd ? onAddTap : null,
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: items.length,
            separatorBuilder: (_, _) => SizedBox(height: 8.h),
            itemBuilder: (context, index) {
              final item = items[index];
              return _VirtualAisCard(
                index: index + 1,
                item: item,
                typeLabel: AisConfigOptions.labelForMessageType(
                  item.messageType,
                ),
                enabled: enabled,
                onTap: () => onEditTap(item),
                onDelete: () => onDeleteTap(item),
              );
            },
          ),
      ],
    );
  }
}

class _VirtualAisCard extends StatelessWidget {
  final int index;
  final VirtualAisConfigEntity item;
  final String typeLabel;
  final bool enabled;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _VirtualAisCard({
    required this.index,
    required this.item,
    required this.typeLabel,
    required this.enabled,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14.r),
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(14.r),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 11.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Container(
                width: 32.r,
                height: 32.r,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Text(
                  '#$index',
                  style: AppTextStyles.s12w600(color: AppColors.primary),
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      item.name.isNotEmpty ? item.name : 'AIS ảo #$index',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.s14w600(
                        color: AppColors.textPrimary,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      'MMSI: ${item.mmsi} · ${item.interval} phút',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.s12w500(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      item.formattedCoordinate,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.s11w400(color: AppColors.textMuted),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      typeLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.s11w400(color: AppColors.textMuted),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 6.w),
              IconButton(
                tooltip: 'Xoá thiết bị ảo',
                onPressed: enabled ? onDelete : null,
                padding: EdgeInsets.all(6.r),
                constraints: const BoxConstraints(),
                icon: Icon(
                  Icons.delete_outline_rounded,
                  size: 20.r,
                  color: AppColors.error,
                ),
              ),
              SizedBox(width: 2.w),
              Icon(
                Icons.chevron_right_rounded,
                size: 20.r,
                color: AppColors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
