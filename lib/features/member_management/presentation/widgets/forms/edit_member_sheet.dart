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

class EditMemberSheet extends StatefulWidget {
  final MemberEntity member;

  /// `false` khi Admin chỉnh sửa tài khoản Level 1 (mặc định đủ quyền, ẩn phần phân quyền).
  /// `true` khi Level 1 chỉnh sửa tài khoản Level 2 (hiển thị phần phân quyền thiết bị).
  final bool showPermissions;

  const EditMemberSheet({
    super.key,
    required this.member,
    this.showPermissions = false,
  });

  static Future<MemberEntity?> show(
    BuildContext context,
    MemberEntity member, {
    bool showPermissions = false,
  }) {
    return Navigator.of(context).push<MemberEntity>(
      MaterialPageRoute(
        builder: (_) =>
            EditMemberSheet(member: member, showPermissions: showPermissions),
      ),
    );
  }

  @override
  State<EditMemberSheet> createState() => _EditMemberSheetState();
}

class _EditMemberSheetState extends State<EditMemberSheet> {
  final _formKey = GlobalKey<FormState>();
  final _udpPortFieldKey = GlobalKey<UdpPortListFieldState>();
  late final TextEditingController _usernameController;
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  late List<String> _udpPorts;
  late MemberPermissions _permissions;
  bool _isPersonalInfoExpanded = true;

  static final _emailRegex = RegExp(r'^\S+@\S+\.\S+$');

  @override
  void initState() {
    super.initState();
    _usernameController = TextEditingController(text: widget.member.username);
    _nameController = TextEditingController(text: widget.member.name);
    _emailController = TextEditingController(text: widget.member.email);
    _phoneController = TextEditingController(text: widget.member.phone);
    _udpPorts = List<String>.from(widget.member.udpPort);
    _permissions = widget.member.permissions;
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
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
      widget.member.copyWith(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
        udpPort: List<String>.from(_udpPorts),
        permissions: widget.showPermissions
            ? _permissions
            : widget.member.permissions,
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
          'Chỉnh sửa thành viên',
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
                  prefixSvgPath: 'assets/icons/sign_in/ic_user.svg',
                  enabled: false,
                  fillColor: const Color(0xFFF1F5F9),
                  borderColor: const Color(0xFFCBD5E1),
                  height: 40.h,
                ),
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

                // 3. QUYỀN THIẾT BỊ (chỉ hiển thị khi Level 1 sửa Level 2)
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
                  phoneHintText: '0900000002',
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
                      'Lưu thay đổi',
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
}
