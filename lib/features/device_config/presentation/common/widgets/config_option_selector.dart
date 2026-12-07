import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../app/theme/app_colors.dart';
import '../../../../../app/theme/text_style.dart';

class ConfigSelectOption<T> {
  final T value;
  final String label;
  final String? subtitle;
  final String? badge;

  const ConfigSelectOption({
    required this.value,
    required this.label,
    this.subtitle,
    this.badge,
  });

  /// Hiển thị dạng `"1. Tên thiết bị"` nếu có [badge], ngược lại chỉ [label].
  String get displayText =>
      (badge != null && badge!.isNotEmpty) ? '$badge. $label' : label;
}

/// Widget chọn tuỳ chọn dạng BottomSheet tuỳ biến (dùng cho tab AIS).
class ConfigOptionSelector<T> extends StatelessWidget {
  final String label;
  final String? trailingLabel;
  final String? sheetTitle;
  final T value;
  final List<ConfigSelectOption<T>> options;
  final ValueChanged<T> onChanged;
  final bool enabled;

  const ConfigOptionSelector({
    super.key,
    required this.label,
    this.trailingLabel,
    this.sheetTitle,
    required this.value,
    required this.options,
    required this.onChanged,
    this.enabled = true,
  });

  Future<void> _openPicker(BuildContext context) async {
    if (!enabled || options.isEmpty) return;
    FocusScope.of(context).unfocus();

    final picked = await showModalBottomSheet<T>(
      context: context,
      useRootNavigator: true,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _OptionBottomSheet<T>(
        title: sheetTitle ?? 'Chọn ${label.toLowerCase()}',
        options: options,
        selectedValue: value,
      ),
    );
    if (picked != null && picked != value) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    return _SelectorTrigger<T>(
      label: label,
      trailingLabel: trailingLabel,
      selected: _findSelected(options, value),
      enabled: enabled,
      onTap: () => _openPicker(context),
    );
  }
}

/// Droplist thả xuống tuỳ biến ngay dưới ô chọn (dùng cho tab 4G).
class ConfigCustomDropdown<T> extends StatefulWidget {
  final String label;
  final String? trailingLabel;
  final T value;
  final List<ConfigSelectOption<T>> options;
  final ValueChanged<T> onChanged;
  final bool enabled;

  const ConfigCustomDropdown({
    super.key,
    required this.label,
    this.trailingLabel,
    required this.value,
    required this.options,
    required this.onChanged,
    this.enabled = true,
  });

  @override
  State<ConfigCustomDropdown<T>> createState() =>
      _ConfigCustomDropdownState<T>();
}

class _ConfigCustomDropdownState<T> extends State<ConfigCustomDropdown<T>> {
  final _overlayController = OverlayPortalController();
  final _layerLink = LayerLink();
  final _triggerKey = GlobalKey();
  double _triggerWidth = 0;

  bool get _isOpen => _overlayController.isShowing;

  void _toggle() {
    if (!widget.enabled || widget.options.isEmpty) return;
    FocusScope.of(context).unfocus();
    if (_isOpen) return _close();

    final box = _triggerKey.currentContext?.findRenderObject() as RenderBox?;
    setState(() {
      _triggerWidth = box?.size.width ?? 0;
      _overlayController.show();
    });
  }

  void _close() {
    if (_isOpen) setState(_overlayController.hide);
  }

  @override
  Widget build(BuildContext context) {
    return OverlayPortal(
      controller: _overlayController,
      overlayChildBuilder: (_) => Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: _close,
            ),
          ),
          CompositedTransformFollower(
            link: _layerLink,
            showWhenUnlinked: false,
            targetAnchor: Alignment.bottomLeft,
            followerAnchor: Alignment.topLeft,
            offset: Offset(0, 8.h),
            child: Material(
              color: Colors.transparent,
              child: Container(
                width: _triggerWidth > 0 ? _triggerWidth : null,
                constraints: BoxConstraints(maxHeight: 320.h),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14.r),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.textBlack.withValues(alpha: 0.08),
                      blurRadius: 16.r,
                      offset: Offset(0, 6.h),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14.r),
                  child: ListView.builder(
                    padding: EdgeInsets.symmetric(vertical: 8.h),
                    shrinkWrap: true,
                    itemCount: widget.options.length,
                    itemBuilder: (_, index) {
                      final item = widget.options[index];
                      final isSelected = item.value == widget.value;
                      return InkWell(
                        onTap: () {
                          _close();
                          if (item.value != widget.value) {
                            widget.onChanged(item.value);
                          }
                        },
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 16.w,
                            vertical: 13.h,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  item.displayText,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: isSelected
                                      ? AppTextStyles.s14w600(
                                          color: AppColors.primary,
                                        )
                                      : AppTextStyles.s14w400(
                                          color: AppColors.textPrimary,
                                        ),
                                ),
                              ),
                              if (isSelected) ...[
                                SizedBox(width: 8.w),
                                Icon(
                                  Icons.check_rounded,
                                  size: 20.r,
                                  color: AppColors.primary,
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      child: _SelectorTrigger<T>(
        triggerKey: _triggerKey,
        layerLink: _layerLink,
        label: widget.label,
        trailingLabel: widget.trailingLabel,
        selected: _findSelected(widget.options, widget.value),
        enabled: widget.enabled,
        isOpen: _isOpen,
        onTap: _toggle,
      ),
    );
  }
}

ConfigSelectOption<T>? _findSelected<T>(
  List<ConfigSelectOption<T>> options,
  T value,
) {
  for (final opt in options) {
    if (opt.value == value) return opt;
  }
  return options.isNotEmpty ? options.first : null;
}

class _SelectorTrigger<T> extends StatelessWidget {
  final GlobalKey? triggerKey;
  final LayerLink? layerLink;
  final String label;
  final String? trailingLabel;
  final ConfigSelectOption<T>? selected;
  final bool enabled;
  final bool isOpen;
  final VoidCallback onTap;

  const _SelectorTrigger({
    this.triggerKey,
    this.layerLink,
    required this.label,
    this.trailingLabel,
    required this.selected,
    required this.enabled,
    this.isOpen = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Widget box = Material(
      key: triggerKey,
      color: enabled ? Colors.white : AppColors.surfaceSecondary,
      borderRadius: BorderRadius.circular(12.r),
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(12.r),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(
              color: isOpen ? AppColors.primary : AppColors.border,
              width: isOpen ? 1.2 : 1.0,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  selected?.displayText ?? 'Chọn tuỳ chọn',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.s14w400(color: AppColors.textPrimary),
                ),
              ),
              SizedBox(width: 8.w),
              AnimatedRotation(
                turns: isOpen ? 0.5 : 0.0,
                duration: const Duration(milliseconds: 180),
                child: Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 20.r,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (layerLink != null) {
      box = CompositedTransformTarget(link: layerLink!, child: box);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.s12w500(color: AppColors.textSecondary),
              ),
            ),
            if (trailingLabel != null) ...[
              SizedBox(width: 6.w),
              Text(
                trailingLabel!,
                style: AppTextStyles.s11w500(color: AppColors.textMuted),
              ),
            ],
          ],
        ),
        SizedBox(height: 6.h),
        box,
      ],
    );
  }
}

class _OptionBottomSheet<T> extends StatelessWidget {
  final String title;
  final List<ConfigSelectOption<T>> options;
  final T selectedValue;

  const _OptionBottomSheet({
    required this.title,
    required this.options,
    required this.selectedValue,
  });

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.65,
      ),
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
            children: [
              Container(
                width: 40.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: AppColors.borderDark,
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),
              SizedBox(height: 12.h),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: AppTextStyles.s16w600(
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  InkWell(
                    onTap: () => Navigator.of(context).pop(),
                    borderRadius: BorderRadius.circular(16.r),
                    child: Padding(
                      padding: EdgeInsets.all(4.r),
                      child: Icon(
                        Icons.close_rounded,
                        size: 20.r,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 8.h),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: options.length,
                  itemBuilder: (context, index) {
                    final item = options[index];
                    final isSelected = item.value == selectedValue;
                    return InkWell(
                      onTap: () => Navigator.of(context).pop(item.value),
                      borderRadius: BorderRadius.circular(10.r),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8.w,
                          vertical: 13.h,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                item.displayText,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: isSelected
                                    ? AppTextStyles.s14w600(
                                        color: AppColors.primary,
                                      )
                                    : AppTextStyles.s14w400(
                                        color: AppColors.textPrimary,
                                      ),
                              ),
                            ),
                            if (isSelected) ...[
                              SizedBox(width: 8.w),
                              Icon(
                                Icons.check_rounded,
                                size: 20.r,
                                color: AppColors.primary,
                              ),
                            ],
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
    );
  }
}
