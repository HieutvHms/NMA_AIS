import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../../../../app/commom/dia_logs/app_confirm_dialog.dart';
import '../../../../../app/commom/empty_state/app_empty_state.dart';
import '../../../../../app/commom/empty_state/app_network_error_state.dart';
import '../../../../../app/commom/tabs/app_tab_bar.dart';
import '../../../../../app/di/injection_container.dart';
import '../../../../../app/theme/app_colors.dart';
import '../../../../../app/theme/text_style.dart';
import '../../../../../core/utils/snackbar_helper.dart';
import '../../../../auth/presentation/login/cubit/auth_cubit.dart';
import '../../../../auth/presentation/login/cubit/auth_state.dart';
import '../../../domain/entities/config_station_entity.dart';
import '../../../domain/entities/device_4g_config_entity.dart';
import '../../../domain/entities/virtual_ais_config_entity.dart';
import '../../ais_real/cubit/device_ais_config_cubit.dart';
import '../../ais_real/cubit/device_ais_config_state.dart';
import '../../ais_real/widgets/device_ais_config_tab.dart';
import '../../ais_virtual/cubit/virtual_ais_cubit.dart';
import '../../ais_virtual/cubit/virtual_ais_state.dart';
import '../../ais_virtual/screens/virtual_ais_form_screen.dart';
import '../../ais_virtual/widgets/virtual_ais_list_section.dart';
import '../../common/models/config_feedback.dart';
import '../../common/widgets/config_bottom_action_bar.dart';
import '../../common/widgets/config_form_fields.dart';
import '../../common/widgets/device_config_skeleton.dart';
import '../../common/widgets/station_imei_selector.dart';
import '../../four_g/cubit/device_4g_config_cubit.dart';
import '../../four_g/cubit/device_4g_config_state.dart';
import '../../four_g/widgets/device_4g_config_tab.dart';
import '../cubit/config_station_cubit.dart';
import '../cubit/config_station_state.dart';

class DeviceConfigScreen extends StatelessWidget {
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
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<ConfigStationCubit>(
          create: (_) => sl<ConfigStationCubit>(),
        ),
        BlocProvider<Device4gConfigCubit>(
          create: (_) => sl<Device4gConfigCubit>(),
        ),
        BlocProvider<DeviceAisConfigCubit>(
          create: (_) => sl<DeviceAisConfigCubit>(),
        ),
        BlocProvider<VirtualAisCubit>(create: (_) => sl<VirtualAisCubit>()),
      ],
      child: _DeviceConfigView(
        initialImei: initialImei,
        initialStationName: initialStationName,
        initialIsOnline: initialIsOnline,
        showBackButton: showBackButton,
      ),
    );
  }
}

class _DeviceConfigView extends StatefulWidget {
  final String? initialImei;
  final String? initialStationName;
  final bool? initialIsOnline;
  final bool showBackButton;

  const _DeviceConfigView({
    this.initialImei,
    this.initialStationName,
    this.initialIsOnline,
    required this.showBackButton,
  });

  @override
  State<_DeviceConfigView> createState() => _DeviceConfigViewState();
}

class _DeviceConfigViewState extends State<_DeviceConfigView>
    with SingleTickerProviderStateMixin {
  final _fourGTabKey = GlobalKey<Device4gConfigTabState>();
  final _aisTabKey = GlobalKey<DeviceAisConfigTabState>();
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _initializeAll();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  bool get _canConfig4G {
    final authState = context.read<AuthCubit>().state;
    return authState is! Authenticated || authState.user.canConfig4G;
  }

  bool get _canConfigAIS {
    final authState = context.read<AuthCubit>().state;
    return authState is! Authenticated || authState.user.canConfigAIS;
  }

  Future<void> _initializeAll() async {
    final can4G = _canConfig4G;
    final canAis = _canConfigAIS;
    if (!can4G && !canAis) return;

    final initialTab = can4G ? DeviceConfigTab.fourG : DeviceConfigTab.ais;
    final imei = await context.read<ConfigStationCubit>().initialize(
      initialImei: widget.initialImei,
      initialStationName: widget.initialStationName,
      initialTab: initialTab,
    );
    if (imei != null && mounted) {
      await _loadConfigsForImei(imei);
    }
  }

  Future<void> _loadConfigsForImei(String imei) async {
    await Future.wait([
      if (_canConfig4G) context.read<Device4gConfigCubit>().loadForImei(imei),
      if (_canConfigAIS) ...[
        context.read<DeviceAisConfigCubit>().loadForImei(imei),
        context.read<VirtualAisCubit>().loadForImei(imei),
      ],
    ]);
  }

  bool get _hasAnyUnsavedChanges =>
      context.read<Device4gConfigCubit>().state.isDirty ||
      context.read<DeviceAisConfigCubit>().state.isDirty ||
      context.read<VirtualAisCubit>().state.isDirty;

  bool get _isAnySubmitting =>
      context.read<Device4gConfigCubit>().state.isSubmitting ||
      context.read<DeviceAisConfigCubit>().state.isSubmitting ||
      context.read<VirtualAisCubit>().state.isSubmitting;

  void _showFeedback(DeviceConfigFeedback? fb) {
    if (fb == null) return;
    switch (fb.type) {
      case DeviceConfigFeedbackType.success:
        SnackbarHelper.showSuccess(
          context,
          title: fb.title,
          message: fb.message,
        );
      case DeviceConfigFeedbackType.error:
        SnackbarHelper.showError(context, title: fb.title, message: fb.message);
      case DeviceConfigFeedbackType.info:
        SnackbarHelper.showInfo(context, title: fb.title, message: fb.message);
    }
  }

  Future<void> _onSelectStation(
    ConfigStationState stationState,
    ConfigStationEntity station,
  ) async {
    if (station.imei == stationState.selectedImei) return;

    if (_hasAnyUnsavedChanges) {
      final discard = await AppConfirmDialog.showDiscardChanges(context);
      if (discard != true || !mounted) return;
    }

    context.read<ConfigStationCubit>().selectStation(station.imei);
    await _loadConfigsForImei(station.imei);
  }

  Future<void> _onSwitchTab(
    ConfigStationState stationState,
    DeviceConfigTab targetTab,
  ) async {
    if (targetTab == stationState.activeTab) return;

    final currentIndex = stationState.activeTab == DeviceConfigTab.fourG
        ? 0
        : 1;
    final targetIndex = targetTab == DeviceConfigTab.fourG ? 0 : 1;

    final isCurrentDirty = stationState.activeTab == DeviceConfigTab.fourG
        ? context.read<Device4gConfigCubit>().state.isDirty
        : (context.read<DeviceAisConfigCubit>().state.isDirty ||
              context.read<VirtualAisCubit>().state.isDirty);

    if (isCurrentDirty) {
      _tabController.animateTo(currentIndex);
      final discard = await AppConfirmDialog.showDiscardChanges(context);
      if (discard != true || !mounted) return;
      if (stationState.activeTab == DeviceConfigTab.fourG) {
        context.read<Device4gConfigCubit>().revert(showFeedback: false);
      } else {
        context.read<DeviceAisConfigCubit>().revert(showFeedback: false);
        context.read<VirtualAisCubit>().revert(showFeedback: false);
      }
    }

    if (!mounted) return;
    _tabController.animateTo(targetIndex);
    context.read<ConfigStationCubit>().switchTab(targetTab);
  }

  Future<void> _onSwitchAisMode(
    ConfigStationState stationState,
    AisConfigMode targetMode,
  ) async {
    if (targetMode == stationState.aisMode) return;
    final isCurrentDirty = stationState.aisMode == AisConfigMode.real
        ? context.read<DeviceAisConfigCubit>().state.isDirty
        : context.read<VirtualAisCubit>().state.isDirty;
    if (isCurrentDirty) {
      final discard = await AppConfirmDialog.showDiscardChanges(context);
      if (discard != true || !mounted) return;
      if (stationState.aisMode == AisConfigMode.real) {
        context.read<DeviceAisConfigCubit>().revert(showFeedback: false);
      } else {
        context.read<VirtualAisCubit>().revert(showFeedback: false);
      }
    }
    if (!mounted) return;
    context.read<ConfigStationCubit>().switchAisMode(targetMode);
  }

  Future<void> _onSubmit4g(
    ConfigStationState stationState,
    Device4gConfigState state4g,
  ) async {
    FocusScope.of(context).unfocus();
    if (!(_fourGTabKey.currentState?.validateForm() ?? false)) {
      SnackbarHelper.showError(
        context,
        title: 'Dữ liệu chưa hợp lệ',
        message: 'Vui lòng kiểm tra lại các trường báo đỏ trước khi lưu.',
      );
      return;
    }

    final stationLabel =
        stationState.selectedStation?.displayLabel ??
        stationState.selectedImei ??
        '';
    final cfType = state4g.selectedConfigType;

    final confirmed = await AppConfirmDialog.show(
      context,
      title: 'Lưu cấu hình 4G',
      subtitle:
          'Xác nhận áp dụng cấu hình ${cfType.label.toLowerCase()} (thiết bị 4G) cho trạm:\n$stationLabel?',
      confirmText: 'Lưu cấu hình',
    );
    if (confirmed != true || !mounted) return;

    final saved = await context.read<Device4gConfigCubit>().save();
    if (saved != null &&
        mounted &&
        cfType == Device4gConfigType.name &&
        stationState.selectedImei != null) {
      context.read<ConfigStationCubit>().updateStationName(
        stationState.selectedImei!,
        saved.name,
      );
    }
  }

  Future<void> _onSubmitAis(ConfigStationState stationState) async {
    FocusScope.of(context).unfocus();
    if (!(_aisTabKey.currentState?.validateForm() ?? false)) {
      SnackbarHelper.showError(
        context,
        title: 'Dữ liệu chưa hợp lệ',
        message: 'Vui lòng kiểm tra lại các trường báo đỏ trước khi lưu.',
      );
      return;
    }

    final stationLabel =
        stationState.selectedStation?.displayLabel ??
        stationState.selectedImei ??
        '';
    final confirmed = await AppConfirmDialog.show(
      context,
      title: 'Gửi cấu hình AIS xuống thiết bị',
      subtitle: 'Xác nhận áp dụng cấu hình AIS cho trạm:\n$stationLabel?',
      confirmText: 'Lưu & Gửi',
    );
    if (confirmed != true || !mounted) return;

    await context.read<DeviceAisConfigCubit>().save();
  }

  Future<void> _openVirtualAisForm({
    VirtualAisConfigEntity? initialConfig,
    required int slotNumber,
  }) async {
    final result = await VirtualAisFormScreen.open(
      context,
      initialConfig: initialConfig,
      slotNumber: slotNumber,
    );
    if (result == null || !mounted) return;

    final cubit = context.read<VirtualAisCubit>();
    if (result.action == VirtualAisFormAction.save) {
      cubit.upsertDraft(result.config);
    } else if (result.action == VirtualAisFormAction.delete) {
      cubit.removeDraft(result.config);
    }
  }

  Future<void> _onSubmitVirtualAis(
    ConfigStationState stationState,
    VirtualAisState virtualState,
  ) async {
    FocusScope.of(context).unfocus();
    final stationLabel =
        stationState.selectedStation?.displayLabel ??
        stationState.selectedImei ??
        '';
    final confirmed = await AppConfirmDialog.show(
      context,
      title: 'Gửi danh sách AIS ảo',
      subtitle:
          'Xác nhận gửi danh sách ${virtualState.items.length} thiết bị AIS ảo cho trạm:\n$stationLabel?',
      confirmText: 'Lưu & Gửi',
    );
    if (confirmed != true || !mounted) return;

    await context.read<VirtualAisCubit>().submitAll();
  }

  Future<void> _onBackPressed() async {
    if (_hasAnyUnsavedChanges) {
      final discard = await AppConfirmDialog.showDiscardChanges(context);
      if (discard != true || !mounted) return;
    }
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<Device4gConfigCubit, Device4gConfigState>(
          listenWhen: (prev, curr) =>
              curr.feedback != null && prev.feedback?.id != curr.feedback?.id,
          listener: (_, state) => _showFeedback(state.feedback),
        ),
        BlocListener<DeviceAisConfigCubit, DeviceAisConfigState>(
          listenWhen: (prev, curr) =>
              curr.feedback != null && prev.feedback?.id != curr.feedback?.id,
          listener: (_, state) => _showFeedback(state.feedback),
        ),
        BlocListener<VirtualAisCubit, VirtualAisState>(
          listenWhen: (prev, curr) =>
              curr.feedback != null && prev.feedback?.id != curr.feedback?.id,
          listener: (_, state) => _showFeedback(state.feedback),
        ),
      ],
      child: BlocBuilder<ConfigStationCubit, ConfigStationState>(
        builder: (context, stationState) {
          return PopScope(
            canPop: !widget.showBackButton,
            onPopInvokedWithResult: (didPop, _) async {
              if (didPop || !widget.showBackButton) return;
              await _onBackPressed();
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
                        onPressed: _onBackPressed,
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
              body: _buildBody(context, stationState),
            ),
          );
        },
      ),
    );
  }

  Widget _buildBody(BuildContext context, ConfigStationState stationState) {
    final authState = context.watch<AuthCubit>().state;
    final can4G = authState is! Authenticated || authState.user.canConfig4G;
    final canAis = authState is! Authenticated || authState.user.canConfigAIS;

    if (!can4G && !canAis) {
      return const AppEmptyState.noData(
        entityName: 'quyền cấu hình thiết bị',
        subtitle: 'Tài khoản của bạn chưa được cấp quyền cấu hình 4G hoặc AIS.',
      );
    }

    switch (stationState.loadStatus) {
      case ConfigStationLoadStatus.initial:
      case ConfigStationLoadStatus.loading:
        return const DeviceConfigSkeleton(includeTopHeader: true);

      case ConfigStationLoadStatus.empty:
        return AppEmptyState.noData(
          entityName: 'trạm thiết bị',
          subtitle: 'Chưa có trạm IMEI nào khả dụng để thực hiện cấu hình.',
          actionLabel: 'Tải lại',
          onAction: _initializeAll,
        );

      case ConfigStationLoadStatus.error:
        return AppNetworkErrorState(onRetry: _initializeAll);

      case ConfigStationLoadStatus.loaded:
        return GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: RefreshIndicator.adaptive(
            onRefresh: () =>
                context.read<ConfigStationCubit>().refreshStations(),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: EdgeInsets.fromLTRB(
                12.w,
                10.h,
                12.w,
                MediaQuery.paddingOf(context).bottom + 16.h,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  StationImeiSelector(
                    stations: stationState.stations,
                    selectedStation: stationState.selectedStation,
                    enabled: !_isAnySubmitting,
                    onRefreshStations: () =>
                        context.read<ConfigStationCubit>().refreshStations(),
                    onStationSelected: (s) => _onSelectStation(stationState, s),
                  ),
                  SizedBox(height: 10.h),
                  if (can4G && canAis) ...[
                    AppTabBar(
                      controller: _tabController,
                      height: 36.h,
                      margin: EdgeInsets.zero,
                      tabs: const [
                        AppTabItem(label: 'Thiết bị 4G'),
                        AppTabItem(label: 'Thiết bị AIS'),
                      ],
                      onTap: (index) => _onSwitchTab(
                        stationState,
                        index == 0
                            ? DeviceConfigTab.fourG
                            : DeviceConfigTab.ais,
                      ),
                    ),
                    SizedBox(height: 12.h),
                    if (stationState.activeTab == DeviceConfigTab.fourG)
                      _build4gSection(stationState)
                    else
                      _buildAisSection(stationState),
                  ] else if (can4G) ...[
                    _build4gSection(stationState),
                  ] else ...[
                    _buildAisSection(stationState),
                  ],
                ],
              ),
            ),
          ),
        );
    }
  }

  Widget _build4gSection(ConfigStationState stationState) {
    return BlocBuilder<Device4gConfigCubit, Device4gConfigState>(
      builder: (context, state4g) {
        if (state4g.isLoading) {
          return const DeviceConfigSkeleton(includeTopHeader: false);
        }
        if (state4g.saved == null || state4g.draft == null) {
          return AppEmptyState.noData(
            entityName: 'cấu hình thiết bị 4G',
            subtitle: 'Trạm đã chọn chưa có thông số cấu hình 4G.',
            actionLabel: 'Thử tải lại',
            onAction: () {
              final imei = stationState.selectedImei;
              if (imei != null) {
                context.read<Device4gConfigCubit>().loadForImei(imei);
              }
            },
          );
        }

        final cubit = context.read<Device4gConfigCubit>();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Device4gConfigTab(
              key: _fourGTabKey,
              draft: state4g.draft!,
              selectedConfigType: state4g.selectedConfigType,
              formRevision: state4g.formRevision,
              onConfigTypeChanged: cubit.selectConfigType,
              onChanged: cubit.updateDraft,
            ),
            ConfigBottomActionBar(
              primaryLabel: 'Lưu cấu hình',
              canSubmit: state4g.isDirty && !state4g.isSubmitting,
              canRevert: state4g.isDirty && !state4g.isSubmitting,
              isSubmitting: state4g.isSubmitting,
              onRevert: cubit.revert,
              onSubmit: () => _onSubmit4g(stationState, state4g),
            ),
          ],
        );
      },
    );
  }

  Widget _buildAisSection(ConfigStationState stationState) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BlocBuilder<VirtualAisCubit, VirtualAisState>(
          buildWhen: (prev, curr) => prev.items.length != curr.items.length,
          builder: (_, virtualState) {
            return ConfigSegmentToggle<AisConfigMode>(
              height: 36.h,
              value: stationState.aisMode,
              options: [
                const (value: AisConfigMode.real, label: 'AIS thật'),
                (value: AisConfigMode.virtual, label: 'AIS ảo'),
              ],
              onChanged: (mode) => _onSwitchAisMode(stationState, mode),
            );
          },
        ),
        SizedBox(height: 12.h),
        if (stationState.aisMode == AisConfigMode.virtual)
          BlocBuilder<VirtualAisCubit, VirtualAisState>(
            builder: (context, virtualState) {
              if (virtualState.isLoading) {
                return const DeviceConfigSkeleton(includeTopHeader: false);
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  VirtualAisListSection(
                    items: virtualState.items,
                    enabled: !virtualState.isSubmitting,
                    onAddTap: () => _openVirtualAisForm(
                      slotNumber: virtualState.items.length + 1,
                    ),
                    onEditTap: (item) => _openVirtualAisForm(
                      initialConfig: item,
                      slotNumber: virtualState.items.indexOf(item) + 1,
                    ),
                  ),
                  ConfigBottomActionBar(
                    primaryLabel: 'Lưu & Gửi',
                    canSubmit: !virtualState.isSubmitting,
                    isSubmitting: virtualState.isSubmitting,
                    onSubmit: () =>
                        _onSubmitVirtualAis(stationState, virtualState),
                  ),
                ],
              );
            },
          )
        else
          BlocBuilder<DeviceAisConfigCubit, DeviceAisConfigState>(
            builder: (context, stateAis) {
              if (stateAis.isLoading) {
                return const DeviceConfigSkeleton(includeTopHeader: false);
              }
              if (stateAis.saved == null || stateAis.draft == null) {
                return AppEmptyState.noData(
                  entityName: 'cấu hình module AIS',
                  subtitle: 'Trạm đã chọn chưa có thông số module AIS NAN5000.',
                  actionLabel: 'Thử tải lại',
                  onAction: () {
                    final imei = stationState.selectedImei;
                    if (imei != null) {
                      context.read<DeviceAisConfigCubit>().loadForImei(imei);
                    }
                  },
                );
              }

              final cubit = context.read<DeviceAisConfigCubit>();
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DeviceAisConfigTab(
                    key: _aisTabKey,
                    draft: stateAis.draft!,
                    formRevision: stateAis.formRevision,
                    onChanged: cubit.updateDraft,
                  ),
                  ConfigBottomActionBar(
                    primaryLabel: 'Lưu & Gửi',
                    canSubmit: stateAis.isDirty && !stateAis.isSubmitting,
                    canRevert: stateAis.isDirty && !stateAis.isSubmitting,
                    isSubmitting: stateAis.isSubmitting,
                    onRevert: cubit.revert,
                    onSubmit: () => _onSubmitAis(stationState),
                  ),
                ],
              );
            },
          ),
      ],
    );
  }
}
