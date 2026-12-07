import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../app/commom/empty_state/app_empty_state.dart';
import '../../../../../app/commom/inputs/app_search_bar.dart';
import '../../../../../app/theme/app_colors.dart';
import '../../../../../app/theme/text_style.dart';
import '../../../domain/entities/config_station_entity.dart';

/// Selector chọn Trạm (IMEI) chung cho cả Thiết bị 4G và Thiết bị AIS.
/// Khi bấm sẽ mở Searchable BottomSheet và tự động làm mới danh sách trạm từ API.
class StationImeiSelector extends StatelessWidget {
  final List<ConfigStationEntity> stations;
  final ConfigStationEntity? selectedStation;
  final ValueChanged<ConfigStationEntity> onStationSelected;
  final Future<List<ConfigStationEntity>> Function()? onRefreshStations;
  final bool enabled;

  const StationImeiSelector({
    super.key,
    required this.stations,
    required this.selectedStation,
    required this.onStationSelected,
    this.onRefreshStations,
    this.enabled = true,
  });

  Future<void> _openStationPicker(BuildContext context) async {
    if (!enabled || (stations.isEmpty && onRefreshStations == null)) return;

    final picked = await showModalBottomSheet<ConfigStationEntity>(
      context: context,
      useRootNavigator: true,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetCtx) => _StationPickerSheet(
        stations: stations,
        selectedImei: selectedStation?.imei,
        onRefreshStations: onRefreshStations,
      ),
    );

    if (picked != null && picked.imei != selectedStation?.imei) {
      onStationSelected(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final station = selectedStation;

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

class _StationPickerSheet extends StatefulWidget {
  final List<ConfigStationEntity> stations;
  final String? selectedImei;
  final Future<List<ConfigStationEntity>> Function()? onRefreshStations;

  const _StationPickerSheet({
    required this.stations,
    required this.selectedImei,
    this.onRefreshStations,
  });

  @override
  State<_StationPickerSheet> createState() => _StationPickerSheetState();
}

class _StationPickerSheetState extends State<_StationPickerSheet> {
  late final TextEditingController _searchController;
  late List<ConfigStationEntity> _stations;
  String _query = '';
  bool _isRefreshing = false;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _stations = List.of(widget.stations);
    if (widget.onRefreshStations != null) {
      _refreshStations();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _refreshStations() async {
    final fetcher = widget.onRefreshStations;
    if (fetcher == null || _isRefreshing) return;

    setState(() => _isRefreshing = true);
    try {
      final latest = await fetcher();
      if (!mounted) return;
      setState(() {
        _stations = latest;
        _isRefreshing = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isRefreshing = false);
    }
  }

  List<ConfigStationEntity> get _filteredStations {
    final q = _query.trim().toLowerCase();
    return _stations.where((station) {
      if (q.isEmpty) return true;
      return station.imei.toLowerCase().contains(q) ||
          station.stationName.toLowerCase().contains(q);
    }).toList();
  }

  void _resetFilters() {
    _searchController.clear();
    setState(() => _query = '');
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
                    if (widget.onRefreshStations != null)
                      _isRefreshing
                          ? SizedBox(
                              width: 18.r,
                              height: 18.r,
                              child: const CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.primary,
                              ),
                            )
                          : InkWell(
                              onTap: _refreshStations,
                              borderRadius: BorderRadius.circular(16.r),
                              child: Padding(
                                padding: EdgeInsets.all(4.r),
                                child: Icon(
                                  Icons.refresh_rounded,
                                  size: 20.r,
                                  color: AppColors.textSecondary,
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
                            onAction: _resetFilters,
                          ),
                        )
                      : RefreshIndicator.adaptive(
                          onRefresh: _refreshStations,
                          child: ListView.separated(
                            shrinkWrap: true,
                            physics: const AlwaysScrollableScrollPhysics(),
                            keyboardDismissBehavior:
                                ScrollViewKeyboardDismissBehavior.onDrag,
                            itemCount: filtered.length,
                            separatorBuilder: (_, _) => SizedBox(height: 8.h),
                            itemBuilder: (context, index) {
                              final item = filtered[index];
                              final isSelected =
                                  item.imei == widget.selectedImei;
                              return InkWell(
                                onTap: () => Navigator.of(context).pop(item),
                                borderRadius: BorderRadius.circular(12.r),
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 12.w,
                                    vertical: 8.h,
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
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
