import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/login/cubit/auth_cubit.dart';
import '../../features/auth/presentation/login/cubit/auth_state.dart';
import '../../features/auth/presentation/change_password/cubit/change_password_cubit.dart';
import '../../features/auth/presentation/change_password/pages/change_password_page.dart';
import '../../features/auth/presentation/login/screens/login_screen.dart';
import '../../features/device_config/presentation/cubit/device_config_cubit.dart';
import '../../features/device_config/presentation/screens/device_config_screen.dart';
import '../../features/device/presentation/device_list/cubit/device_list_cubit.dart';
import '../../features/device/domain/entities/device_entity.dart';
import '../../features/device/presentation/device_detail/screens/device_detail_screen.dart';
import '../../features/device/presentation/device_list/screens/device_list_screen.dart';
import '../../features/device/presentation/device_table/screens/device_table_screen.dart';
import '../../features/monitoring/presentation/cubit/map_monitoring_cubit.dart';
import '../../features/monitoring/presentation/screens/map_monitoring_screen.dart';
import '../../features/overview/presentation/cubit/overview_cubit.dart';
import '../../features/overview/presentation/screens/overview_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/device_management/domain/entities/managed_device_entity.dart';
import '../../features/device_management/presentation/cubit/device_management_cubit.dart';
import '../../features/device_management/presentation/screens/device_management_screen.dart';
import '../../features/device_management/presentation/widgets/managed_device_form_screen.dart';
import '../../features/member_management/presentation/cubit/member_management_cubit.dart';
import '../../features/member_management/presentation/screens/member_management_screen.dart';
import '../di/injection_container.dart';
import '../shell/main_shell_screen.dart';
import '../shell/widgets/app_bottom_nav_bar.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    _subscription = stream.asBroadcastStream().listen((_) => notifyListeners());
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

GoRouter createRouter(AuthCubit authCubit) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/overview',
    refreshListenable: GoRouterRefreshStream(authCubit.stream),
    redirect: (context, state) {
      final authState = authCubit.state;
      if (authState is AuthInitial) return null;

      final isAuthenticated = authState is Authenticated;
      final isLoggingIn = state.matchedLocation == '/login';

      if (!isAuthenticated && !isLoggingIn) {
        return '/login';
      }
      if (isAuthenticated && isLoggingIn) {
        return '/overview';
      }
      return null;
    },
    routes: [
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          final showNav = AppBottomNavBar.shouldShowForLocation(state.uri.path);
          return MainShellScreen(
            navigationShell: navigationShell,
            showBottomNavBar: showNav,
          );
        },
        branches: [
          // Tab 0: Tổng quan
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/overview',
                builder: (context, state) => BlocProvider(
                  create: (_) => sl<OverviewCubit>()..loadOverview(),
                  child: const OverviewScreen(),
                ),
              ),
            ],
          ),
          // Tab 1: Thiết bị
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/devices',
                builder: (context, state) => BlocProvider(
                  create: (_) => sl<DeviceListCubit>(),
                  child: const DeviceListScreen(),
                ),
                routes: [
                  GoRoute(
                    path: 'table',
                    parentNavigatorKey: _rootNavigatorKey,
                    builder: (context, state) {
                      final existingCubit = state.extra;
                      if (existingCubit is DeviceListCubit) {
                        return BlocProvider.value(
                          value: existingCubit,
                          child: const DeviceTableScreen(),
                        );
                      }
                      return BlocProvider(
                        create: (_) => sl<DeviceListCubit>(),
                        child: const DeviceTableScreen(),
                      );
                    },
                  ),
                  GoRoute(
                    path: ':id',
                    parentNavigatorKey: _rootNavigatorKey,
                    redirect: (context, state) =>
                        state.extra is DeviceEntity ? null : '/devices',
                    builder: (context, state) {
                      final device = state.extra as DeviceEntity;
                      return DeviceDetailScreen(device: device);
                    },
                    routes: [
                      GoRoute(
                        path: 'config',
                        parentNavigatorKey: _rootNavigatorKey,
                        redirect: (context, state) =>
                            state.extra is DeviceEntity ? null : '/devices',
                        builder: (context, state) {
                          final device = state.extra as DeviceEntity;
                          return BlocProvider(
                            create: (_) => sl<DeviceConfigCubit>(),
                            child: DeviceConfigScreen(
                              initialImei: device.imei,
                              initialStationName: device.stationName,
                              initialIsOnline: device.isOnline,
                              showBackButton: true,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          // Tab 2: Giám sát trên bản đồ Google Maps
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/monitoring',
                builder: (context, state) => BlocProvider(
                  create: (_) => sl<MapMonitoringCubit>(),
                  child: const MapMonitoringScreen(),
                ),
              ),
            ],
          ),

          // Tab 3: Cấu hình thiết bị 4G & AIS
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/device-config',
                builder: (context, state) => BlocProvider(
                  create: (_) => sl<DeviceConfigCubit>(),
                  child: const DeviceConfigScreen(),
                ),
              ),
            ],
          ),

          // Tab 4: Cá nhân
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) => const ProfileScreen(),
                routes: [
                  GoRoute(
                    path: 'device-management',
                    parentNavigatorKey: _rootNavigatorKey,
                    builder: (context, state) => BlocProvider(
                      create: (_) => sl<DeviceManagementCubit>()..loadDevices(),
                      child: const DeviceManagementScreen(),
                    ),
                    routes: [
                      GoRoute(
                        path: 'form',
                        parentNavigatorKey: _rootNavigatorKey,
                        builder: (context, state) {
                          final extra = state.extra;
                          final initialDevice = extra is ManagedDeviceEntity
                              ? extra
                              : null;
                          return ManagedDeviceFormScreen(
                            initialDevice: initialDevice,
                          );
                        },
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'member-management',
                    parentNavigatorKey: _rootNavigatorKey,
                    redirect: (context, state) {
                      final authState = authCubit.state;
                      final isAdmin =
                          authState is Authenticated && authState.user.isAdmin;
                      return isAdmin ? null : '/profile';
                    },
                    builder: (context, state) => BlocProvider(
                      create: (_) => sl<MemberManagementCubit>(),
                      child: const MemberManagementScreen(),
                    ),
                  ),
                  GoRoute(
                    path: 'change-password',
                    parentNavigatorKey: _rootNavigatorKey,
                    builder: (context, state) => BlocProvider(
                      create: (_) => sl<ChangePasswordCubit>(),
                      child: const ChangePasswordPage(),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
