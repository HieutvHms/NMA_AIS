import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../app/commom/inputs/app_text_field.dart';
import '../../../../../app/theme/app_colors.dart';
import '../../../../../app/theme/text_style.dart';
import '../../../domain/entities/member_entity.dart';
import '../../../domain/entities/member_permissions.dart';
import 'member_form_section_header.dart';
import 'member_permission_section.dart';
import 'member_personal_info_section.dart';
import 'udp_port_list_field.dart';

/// Màn hình tạo mới thành viên con (`POST /user/update` type: 1).
class CreateMemberSheet extends StatefulWidget {
  /// `false` khi Admin tạo tài khoản Level 1 (mặc định đủ quyền, ẩn phần phân quyền).
  /// `true` khi Level 1 tạo tài khoản Level 2 (hiển thị phần phân quyền thiết bị).
  final bool showPermissions;

  const CreateMemberSheet({super.key, this.showPermissions = false});

  static Future<MemberEntity?> show(
    BuildContext context, {
    bool showPermissions = false,
  }) {
    return Navigator.of(context).push<MemberEntity>(
      MaterialPageRoute(
        builder: (_) => CreateMemberSheet(showPermissions: showPermissions),
      ),
    );
  }

  @override
  State<CreateMemberSheet> createState() => _CreateMemberSheetState();
}

class _CreateMemberSheetState extends State<CreateMemberSheet> {
  final _formKey = GlobalKey<FormState>();
  final _udpPortFieldKey = GlobalKey<UdpPortListFieldState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();

  List<String> _udpPorts = [];
  MemberPermissions _permissions = const MemberPermissions();
  bool _hasMinPasswordLength = false;
  bool _isPersonalInfoExpanded = false;

  static final _emailRegex = RegExp(r'^\S+@\S+\.\S+$');

  @override
  void initState() {
    super.initState();
    _passwordController.addListener(_onPasswordChanged);
  }

  @override
  void dispose() {
    _passwordController.removeListener(_onPasswordChanged);
    _usernameController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _onPasswordChanged() {
    final isValid = _passwordController.text.length >= 6;
    if (isValid != _hasMinPasswordLength) {
      setState(() => _hasMinPasswordLength = isValid);
    }
  }

  String? _validateEmail(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isNotEmpty && !_emailRegex.hasMatch(trimmed)) {
      return 'Email không hợp lệ.';
    }
    return null;
  }

  void _submit() {
    final isFormValid = _formKey.currentState?.validate() ?? false;
    final isUdpValid =
        _udpPortFieldKey.currentState?.commitPendingInput() ?? true;

    if (!isFormValid &&
        !_isPersonalInfoExpanded &&
        _validateEmail(_emailController.text) != null) {
      setState(() => _isPersonalInfoExpanded = true);
    }

    if (!isFormValid || !isUdpValid) return;

    Navigator.of(context).pop(
      MemberEntity(
        username: _usernameController.text.trim(),
        password: _passwordController.text,
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
        udpPort: List<String>.from(_udpPorts),
        permissions: widget.showPermissions
            ? _permissions
            : const MemberPermissions.full(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: Icon(
            Icons.arrow_back_ios,
            size: 20.r,
            color: AppColors.textAppbar,
          ),
        ),
        title: Text(
          'Thêm thành viên',
          style: AppTextStyles.s16w600(color: AppColors.textAppbar),
        ),
        shape: const Border(bottom: BorderSide(color: AppColors.border)),
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(12.w, 12.h, 12.w, 24.h),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. TÀI KHOẢN (Bắt buộc)
                const MemberFormSectionHeader(
                  title: 'Tài khoản',
                  isRequired: true,
                ),
                SizedBox(height: 10.h),
                AppTextField(
                  controller: _usernameController,
                  label: 'Tên đăng nhập',
                  isRequired: true,
                  hintText: 'Tên đăng nhập',
                  prefixSvgPath: 'assets/icons/sign_in/ic_user.svg',
                  borderColor: const Color(0xFFCBD5E1),
                  height: 40.h,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Vui lòng nhập tên đăng nhập.';
                    }
                    return null;
                  },
                ),
                SizedBox(height: 14.h),
                AppTextField(
                  controller: _passwordController,
                  label: 'Mật khẩu',
                  isRequired: true,
                  hintText: 'Nhập mật khẩu',
                  prefixSvgPath: 'assets/icons/sign_in/ic_pass.svg',
                  isPassword: true,
                  borderColor: const Color(0xFFCBD5E1),
                  height: 40.h,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Vui lòng nhập mật khẩu.';
                    }
                    if (value.length < 6) {
                      return 'Mật khẩu tối thiểu 6 ký tự.';
                    }
                    return null;
                  },
                ),
                SizedBox(height: 8.h),
                _buildPasswordHelperRow(),
                SizedBox(height: 20.h),

                // 2. KẾT NỐI (Bắt buộc)
                const MemberFormSectionHeader(
                  title: 'Kết nối',
                  isRequired: true,
                ),
                SizedBox(height: 10.h),
                UdpPortListField(
                  key: _udpPortFieldKey,
                  ports: _udpPorts,
                  isRequired: true,
                  hintText: 'vd: 9000',
                  onChanged: (ports) => setState(() => _udpPorts = ports),
                ),
                SizedBox(height: 20.h),

                // 3. QUYỀN THIẾT BỊ (chỉ hiển thị khi Level 1 tạo Level 2)
                if (widget.showPermissions) ...[
                  MemberPermissionSection(
                    permissions: _permissions,
                    onChanged: (updated) =>
                        setState(() => _permissions = updated),
                  ),
                  SizedBox(height: 20.h),
                ],

                // 4. THÔNG TIN CÁ NHÂN (Container đóng/mở)
                MemberPersonalInfoSection(
                  nameController: _nameController,
                  emailController: _emailController,
                  phoneController: _phoneController,
                  isExpanded: _isPersonalInfoExpanded,
                  onToggle: () => setState(
                    () => _isPersonalInfoExpanded = !_isPersonalInfoExpanded,
                  ),
                  emailValidator: _validateEmail,
                ),
                SizedBox(height: 24.h),

                SizedBox(
                  width: double.infinity,
                  height: 44.h,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                    onPressed: _submit,
                    child: Text(
                      'Tạo thành viên',
                      style: AppTextStyles.s15w600(color: Colors.white),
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

  Widget _buildPasswordHelperRow() {
    final statusColor = _hasMinPasswordLength
        ? AppColors.online
        : AppColors.textMuted;

    return Row(
      children: [
        Icon(
          Icons.check_circle_outline_rounded,
          size: 16.r,
          color: statusColor,
        ),
        SizedBox(width: 6.w),
        Text(
          'Tối thiểu 6 ký tự',
          style: AppTextStyles.s12w500(color: statusColor),
        ),
      ],
    );
  }
}
