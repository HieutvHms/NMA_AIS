import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/login/cubit/auth_cubit.dart';
import '../../features/auth/presentation/login/cubit/auth_state.dart';
import 'widgets/app_bottom_nav_bar.dart';

class MainShellScreen extends StatelessWidget {
  final StatefulNavigationShell navigationShell;
  final bool? showBottomNavBar;

  const MainShellScreen({
    super.key,
    required this.navigationShell,
    this.showBottomNavBar,
  });

  void _onTap(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentPath = GoRouterState.of(context).uri.path;
    final isNavVisible =
        showBottomNavBar ?? AppBottomNavBar.shouldShowForLocation(currentPath);

    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, authState) {
        final canConfigure =
            authState is! Authenticated || authState.user.canConfigureDevices;
        final hiddenIndices = canConfigure ? const <int>{} : const <int>{3};

        return Scaffold(
          extendBody: true,
          body: navigationShell,
          bottomNavigationBar: isNavVisible
              ? AppBottomNavBar(
                  currentIndex: navigationShell.currentIndex,
                  isVisible: isNavVisible,
                  transparentBackground: true,
                  hiddenBranchIndices: hiddenIndices,
                  onTap: _onTap,
                )
              : null,
        );
      },
    );
  }
}
