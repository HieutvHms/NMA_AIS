import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../app/commom/empty_state/app_empty_state.dart';
import '../../../../../app/commom/inputs/app_search_bar.dart';
import '../../../../../app/theme/app_colors.dart';
import '../../../../../app/theme/text_style.dart';
import '../../../domain/entities/config_station_entity.dart';

/// Selector chọn Trạm (IMEI) chung cho cả Thiết bị 4G và Thiết bị AIS.
/// Khi bấm sẽ mở Searchable BottomSheet để tìm nhanh theo IMEI hoặc tên trạm.
class StationImeiSelector extends StatelessWidget {
  final List<ConfigStationEntity> stations;
  final ConfigStationEntity? selectedStation;
  final ValueChanged<ConfigStationEntity> onStationSelected;
  final bool enabled;

  const StationImeiSelector({
    super.key,
    required this.stations,
    required this.selectedStation,
    required this.onStationSelected,
    this.enabled = true,
  });

  Future<void> _openStationPicker(BuildContext context) async {
    if (!enabled || stations.isEmpty) return;

    final picked = await showModalBottomSheet<ConfigStationEntity>(
      context: context,
      useRootNavigator: true,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetCtx) => _StationPickerSheet(
        stations: stations,
        selectedImei: selectedStation?.imei,
      ),
    );

    if (picked != null && picked.imei != selectedStation?.imei) {
      onStationSelected(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final station = selectedStation;
    final dotColor = (station?.isOnline ?? false)
        ? AppColors.online
        : AppColors.offline;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Trạm (IMEI)',
          style: AppTextStyles.s12w500(color: AppColors.textSecondary),
        ),
        SizedBox(height: 6.h),
        Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.r),
          child: InkWell(
            onTap: enabled ? () => _openStationPicker(context) : null,
            borderRadius: BorderRadius.circular(12.r),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 11.h),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  Container(
                    width: 8.r,
                    height: 8.r,
                    decoration: BoxDecoration(
                      color: dotColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text(
                      station?.displayLabel ?? 'Chọn trạm cấu hình',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.s13w500(
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 20.r,
                    color: AppColors.textSecondary,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

enum _StationFilterStatus { all, online, offline }

class _StationPickerSheet extends StatefulWidget {
  final List<ConfigStationEntity> stations;
  final String? selectedImei;

  const _StationPickerSheet({
    required this.stations,
    required this.selectedImei,
  });

  @override
  State<_StationPickerSheet> createState() => _StationPickerSheetState();
}

class _StationPickerSheetState extends State<_StationPickerSheet> {
  late final TextEditingController _searchController;
  String _query = '';
  _StationFilterStatus _statusFilter = _StationFilterStatus.all;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<ConfigStationEntity> get _filteredStations {
    final q = _query.trim().toLowerCase();
    return widget.stations.where((station) {
      final matchesStatus = switch (_statusFilter) {
        _StationFilterStatus.all => true,
        _StationFilterStatus.online => station.isOnline,
        _StationFilterStatus.offline => !station.isOnline,
      };
      if (!matchesStatus) return false;
      if (q.isEmpty) return true;
      return station.imei.toLowerCase().contains(q) ||
          station.stationName.toLowerCase().contains(q);
    }).toList();
  }

  void _resetFilters() {
    _searchController.clear();
    setState(() {
      _query = '';
      _statusFilter = _StationFilterStatus.all;
    });
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredStations;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final maxSheetHeight = MediaQuery.sizeOf(context).height * 0.75;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxSheetHeight),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
          ),
          padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 16.h),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40.w,
                    height: 4.h,
                    decoration: BoxDecoration(
                      color: AppColors.borderDark,
                      borderRadius: BorderRadius.circular(2.r),
                    ),
                  ),
                ),
                SizedBox(height: 12.h),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Chọn trạm cấu hình (IMEI)',
                        style: AppTextStyles.s16w600(
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 12.h),

                // Ô tìm kiếm theo IMEI hoặc tên trạm
                AppSearchBar(
                  controller: _searchController,
                  hintText: 'Tìm theo IMEI hoặc tên trạm...',
                  hintStyle: AppTextStyles.s13w500(
                    color: AppColors.textSecondary,
                  ),
                  height: 36.h,
                  borderRadius: 12.r,
                  backgroundColor: AppColors.surfaceSecondary,
                  border: Border.all(color: AppColors.border),
                  onChanged: (value) => setState(() => _query = value),
                  onClear: () => setState(() => _query = ''),
                ),
                SizedBox(height: 10.h),
                Flexible(
                  child: filtered.isEmpty
                      ? SingleChildScrollView(
                          child: AppEmptyState.noResult(
                            entityName: 'trạm thiết bị',
                            subtitle: 'Không tìm thấy trạm khớp với "$_query".',
                            onAction: _resetFilters,
                          ),
                        )
                      : ListView.separated(
                          shrinkWrap: true,
                          keyboardDismissBehavior:
                              ScrollViewKeyboardDismissBehavior.onDrag,
                          itemCount: filtered.length,
                          separatorBuilder: (_, __) => SizedBox(height: 8.h),
                          itemBuilder: (context, index) {
                            final item = filtered[index];
                            final isSelected = item.imei == widget.selectedImei;
                            return InkWell(
                              onTap: () => Navigator.of(context).pop(item),
                              borderRadius: BorderRadius.circular(12.r),
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 12.w,
                                  vertical: 11.h,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppColors.primaryLight
                                      : AppColors.surfaceSecondary,
                                  borderRadius: BorderRadius.circular(16.r),
                                  border: Border.all(
                                    color: isSelected
                                        ? AppColors.primary
                                        : AppColors.borderDark,
                                    width: isSelected ? 0.8 : 1.0,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 9.r,
                                      height: 9.r,
                                      decoration: BoxDecoration(
                                        color: item.isOnline
                                            ? AppColors.online
                                            : AppColors.offline,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    SizedBox(width: 10.w),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            item.stationName,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: AppTextStyles.s14w600(
                                              color: AppColors.textPrimary,
                                            ),
                                          ),
                                          SizedBox(height: 2.h),
                                          Text(
                                            'IMEI: ${item.imei}',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: AppTextStyles.s12w400(
                                              color: AppColors.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (isSelected)
                                      Icon(
                                        Icons.check_circle_rounded,
                                        size: 20.r,
                                        color: AppColors.primary,
                                      ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
