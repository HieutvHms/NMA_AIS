import 'package:ais/app/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../app/theme/text_style.dart';
import '../../../../../core/config/app_config.dart';
import '../widgets/login_background.dart';
import '../widgets/login_form.dart';
import '../widgets/login_header.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final bottomInset = mediaQuery.viewInsets.bottom;
    final bottomSafeArea = mediaQuery.padding.bottom;
    final isKeyboardOpen = bottomInset > 0;

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      behavior: HitTestBehavior.translucent,
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        body: LoginBackground(
          child: SafeArea(
            bottom: false,
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Stack(
                  children: [
                    // Phiên bản cố định ở đáy màn hình
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: bottomSafeArea + 12.h,
                      child: Center(
                        child: Text(
                          'Phiên bản ${AppConfig.appFullVersion}',
                          style: AppTextStyles.s11w500(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                    // Header cố định phía trên, chỉ đẩy phần LoginForm lên khi mở bàn phím
                    Column(
                      children: [
                        SizedBox(height: constraints.maxHeight * 0.07),
                        const LoginHeader(),
                        Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(
                              bottom: isKeyboardOpen
                                  ? bottomInset
                                  : bottomSafeArea + 32.h,
                            ),
                            child: LayoutBuilder(
                              builder: (context, formConstraints) {
                                return SingleChildScrollView(
                                  keyboardDismissBehavior:
                                      ScrollViewKeyboardDismissBehavior.onDrag,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 28,
                                  ),
                                  child: ConstrainedBox(
                                    constraints: BoxConstraints(
                                      minHeight: formConstraints.maxHeight,
                                    ),
                                    child: IntrinsicHeight(
                                      child: Column(
                                        children: [
                                          SizedBox(height: 12.h),
                                          Spacer(flex: isKeyboardOpen ? 1 : 2),
                                          const LoginForm(),
                                          const Spacer(flex: 1),
                                          SizedBox(height: 12.h),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
