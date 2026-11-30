import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/commom/dia_logs/app_confirm_dialog.dart';
import '../../../../app/commom/empty_state/app_empty_state.dart';
import '../../../../app/commom/tabs/app_tab_bar.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/text_style.dart';
import '../../../../core/utils/snackbar_helper.dart';
import '../../domain/entities/config_station_entity.dart';
import '../cubit/device_config_cubit.dart';
import '../cubit/device_config_state.dart';
import '../widgets/ais/device_ais_config_tab.dart';
import '../widgets/common/config_bottom_action_bar.dart';
import '../widgets/common/device_config_skeleton.dart';
import '../widgets/common/station_imei_selector.dart';
import '../widgets/4g/device_4g_config_tab.dart';

class DeviceConfigScreen extends StatefulWidget {
  final String? initialImei;
  final String? initialStationName;
  final bool? initialIsOnline;
  final bool showBackButton;

  const DeviceConfigScreen({
    super.key,
    this.initialImei,
    this.initialStationName,
    this.initialIsOnline,
    this.showBackButton = false,
  });

  @override
  State<DeviceConfigScreen> createState() => _DeviceConfigScreenState();
}

class _DeviceConfigScreenState extends State<DeviceConfigScreen>
    with SingleTickerProviderStateMixin {
  final _fourGTabKey = GlobalKey<Device4gConfigTabState>();
  final _aisTabKey = GlobalKey<DeviceAisConfigTabState>();
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    context.read<DeviceConfigCubit>().initialize(
      initialImei: widget.initialImei,
      initialStationName: widget.initialStationName,
      initialIsOnline: widget.initialIsOnline,
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _onSelectStation(
    DeviceConfigState state,
    ConfigStationEntity station,
  ) async {
    if (station.imei == state.selectedImei) return;

    if (state.hasAnyUnsavedChanges) {
      final discard = await AppConfirmDialog.showDiscardChanges(context);
      if (discard != true || !mounted) return;
    }

    context.read<DeviceConfigCubit>().selectStation(station.imei);
  }

  Future<void> _onSwitchTab(
    DeviceConfigState state,
    DeviceConfigTab targetTab,
  ) async {
    final currentIndex = state.activeTab == DeviceConfigTab.fourG ? 0 : 1;
    final targetIndex = targetTab == DeviceConfigTab.fourG ? 0 : 1;

    if (targetTab == state.activeTab) return;

    if (state.isActiveTabDirty) {
      // Giữ indicator ở tab hiện tại trong khi chờ người dùng xác nhận
      _tabController.animateTo(currentIndex);
      final discard = await AppConfirmDialog.showDiscardChanges(context);
      if (discard != true || !mounted) return;
      context.read<DeviceConfigCubit>().revertActiveTab();
    }

    if (!mounted) return;
    _tabController.animateTo(targetIndex);
    context.read<DeviceConfigCubit>().switchTab(targetTab);
  }

  Future<void> _onSubmit(DeviceConfigState state) async {
    FocusScope.of(context).unfocus();

    final isValid = state.activeTab == DeviceConfigTab.fourG
        ? (_fourGTabKey.currentState?.validateForm() ?? false)
        : (_aisTabKey.currentState?.validateForm() ?? false);

    if (!isValid) {
      SnackbarHelper.showError(
        context,
        title: 'Dữ liệu chưa hợp lệ',
        message: 'Vui lòng kiểm tra lại các trường báo đỏ trước khi lưu.',
      );
      return;
    }

    final targetLabel = state.activeTab == DeviceConfigTab.fourG
        ? 'thiết bị 4G'
        : 'module AIS (NAN5000)';
    final stationLabel =
        state.selectedStation?.displayLabel ?? state.selectedImei ?? '';

    final confirmed = await AppConfirmDialog.show(
      context,
      title: state.activeTab == DeviceConfigTab.fourG
          ? 'Lưu cấu hình 4G'
          : 'Gửi cấu hình AIS xuống thiết bị',
      subtitle:
          'Xác nhận áp dụng cấu hình $targetLabel cho trạm:\n$stationLabel?',
      confirmText: state.activeTab == DeviceConfigTab.fourG
          ? 'Lưu cấu hình'
          : 'Lưu & Gửi',
    );

    if (confirmed != true || !mounted) return;
    context.read<DeviceConfigCubit>().saveActiveConfig();
  }

  Future<void> _onBackPressed(DeviceConfigState state) async {
    if (state.hasAnyUnsavedChanges) {
      final discard = await AppConfirmDialog.showDiscardChanges(context);
      if (discard != true || !mounted) return;
    }
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<DeviceConfigCubit, DeviceConfigState>(
      listenWhen: (prev, curr) =>
          curr.feedback != null && prev.feedback?.id != curr.feedback?.id,
      listener: (context, state) {
        final fb = state.feedback;
        if (fb == null) return;
        switch (fb.type) {
          case DeviceConfigFeedbackType.success:
            SnackbarHelper.showSuccess(
              context,
              title: fb.title,
              message: fb.message,
            );
          case DeviceConfigFeedbackType.error:
            SnackbarHelper.showError(
              context,
              title: fb.title,
              message: fb.message,
            );
          case DeviceConfigFeedbackType.info:
            SnackbarHelper.showInfo(
              context,
              title: fb.title,
              message: fb.message,
            );
        }
      },
      builder: (context, state) {
        return PopScope(
          canPop: !widget.showBackButton || !state.hasAnyUnsavedChanges,
          onPopInvokedWithResult: (didPop, _) async {
            if (didPop || !widget.showBackButton) return;
            await _onBackPressed(state);
          },
          child: Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(
              backgroundColor: AppColors.background,
              elevation: 0,
              scrolledUnderElevation: 0,
              centerTitle: true,
              leading: widget.showBackButton
                  ? IconButton(
                      icon: const Icon(
                        Icons.arrow_back_ios,
                        size: 18,
                        color: AppColors.textAppbar,
                      ),
                      onPressed: () => _onBackPressed(state),
                    )
                  : null,
              title: Text(
                'Cấu hình thiết bị',
                style: AppTextStyles.s16w600(color: AppColors.textAppbar),
              ),
              shape: const Border(
                bottom: BorderSide(color: AppColors.border, width: 1),
              ),
            ),
            body: _buildBody(context, state),
          ),
        );
      },
    );
  }

  bool _shouldShowBottomBar(DeviceConfigState state) {
    if (state.loadStatus != DeviceConfigLoadStatus.loaded ||
        state.isSwitchingStation) {
      return false;
    }
    if (state.activeTab == DeviceConfigTab.fourG) {
      return state.saved4g != null && state.draft4g != null;
    }
    return state.savedAis != null && state.draftAis != null;
  }

  Widget _buildBody(BuildContext context, DeviceConfigState state) {
    switch (state.loadStatus) {
      case DeviceConfigLoadStatus.initial:
      case DeviceConfigLoadStatus.loading:
        return const DeviceConfigSkeleton(includeTopHeader: true);

      case DeviceConfigLoadStatus.empty:
        return AppEmptyState.noData(
          entityName: 'trạm thiết bị',
          subtitle: 'Chưa có trạm IMEI nào khả dụng để thực hiện cấu hình.',
          actionLabel: 'Tải lại',
          onAction: () => context.read<DeviceConfigCubit>().initialize(
            initialImei: widget.initialImei,
            initialStationName: widget.initialStationName,
            initialIsOnline: widget.initialIsOnline,
          ),
        );

      case DeviceConfigLoadStatus.error:
        return AppEmptyState(
          icon: Icons.cloud_off_rounded,
          iconColor: AppColors.error,
          title: 'Không thể tải cấu hình',
          subtitle:
              state.errorMessage ?? 'Đã xảy ra lỗi. Vui lòng thử lại sau.',
          actionLabel: 'Thử lại',
          onAction: () => context.read<DeviceConfigCubit>().initialize(
            initialImei: widget.initialImei,
            initialStationName: widget.initialStationName,
            initialIsOnline: widget.initialIsOnline,
          ),
        );

      case DeviceConfigLoadStatus.loaded:
        return Column(
          children: [
            // Khu vực cố định phía trên: Trạm (IMEI) + Segmented Tab (Thiết bị 4G | Thiết bị AIS)
            Container(
              color: AppColors.background,
              padding: EdgeInsets.fromLTRB(12.w, 10.h, 12.w, 10.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  StationImeiSelector(
                    stations: state.stations,
                    selectedStation: state.selectedStation,
                    enabled: !state.isBusy && !state.isSwitchingStation,
                    onStationSelected: (s) => _onSelectStation(state, s),
                  ),
                  SizedBox(height: 10.h),
                  AppTabBar(
                    controller: _tabController,
                    height: 36.h,
                    margin: EdgeInsets.zero,
                    tabs: const [
                      AppTabItem(label: 'Thiết bị 4G'),
                      AppTabItem(label: 'Thiết bị AIS'),
                    ],
                    onTap: (index) => _onSwitchTab(
                      state,
                      index == 0 ? DeviceConfigTab.fourG : DeviceConfigTab.ais,
                    ),
                  ),
                ],
              ),
            ),

            // Nội dung form cấu hình có thể cuộn
            Expanded(
              child: state.isSwitchingStation
                  ? const DeviceConfigSkeleton(includeTopHeader: false)
                  : GestureDetector(
                      onTap: () => FocusScope.of(context).unfocus(),
                      child: SingleChildScrollView(
                        padding: EdgeInsets.fromLTRB(12.w, 4.h, 12.w, 24.h),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _buildActiveTabContent(context, state),
                            if (_shouldShowBottomBar(state))
                              ConfigBottomActionBar(
                                primaryLabel:
                                    state.activeTab == DeviceConfigTab.fourG
                                    ? 'Lưu cấu hình'
                                    : 'Lưu & Gửi',
                                canSubmit:
                                    state.isActiveTabDirty && !state.isBusy,
                                canRevert:
                                    state.isActiveTabDirty && !state.isBusy,
                                isSubmitting: state.isSubmitting,
                                onRevert: () => context
                                    .read<DeviceConfigCubit>()
                                    .revertActiveTab(),
                                onSubmit: () => _onSubmit(state),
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

  Widget _buildActiveTabContent(BuildContext context, DeviceConfigState state) {
    final cubit = context.read<DeviceConfigCubit>();

    if (state.activeTab == DeviceConfigTab.fourG) {
      if (state.saved4g == null || state.draft4g == null) {
        return AppEmptyState.noData(
          entityName: 'cấu hình thiết bị 4G',
          subtitle: 'Trạm đã chọn chưa có thông số cấu hình 4G.',
          actionLabel: 'Thử tải lại',
          onAction: () {
            final imei = state.selectedImei;
            if (imei != null) cubit.selectStation(imei);
          },
        );
      }

      return Device4gConfigTab(
        key: _fourGTabKey,
        draft: state.draft4g!,
        formRevision: state.formRevision,
        isRefreshing: state.isRefreshing,
        isRebooting: state.isRebooting,
        onChanged: cubit.updateDraft4g,
        onReloadConfig: cubit.reloadActiveConfig,
        onRebootDevice: cubit.rebootSelectedDevice,
      );
    }

    if (state.savedAis == null || state.draftAis == null) {
      return AppEmptyState.noData(
        entityName: 'cấu hình module AIS',
        subtitle: 'Trạm đã chọn chưa có thông số module AIS NAN5000.',
        actionLabel: 'Thử tải lại',
        onAction: () {
          final imei = state.selectedImei;
          if (imei != null) cubit.selectStation(imei);
        },
      );
    }

    return DeviceAisConfigTab(
      key: _aisTabKey,
      draft: state.draftAis!,
      formRevision: state.formRevision,
      onChanged: cubit.updateDraftAis,
    );
  }
}
