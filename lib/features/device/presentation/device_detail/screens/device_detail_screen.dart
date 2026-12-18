import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../../app/theme/app_colors.dart';
import '../../../../auth/presentation/login/cubit/auth_cubit.dart';
import '../../../../auth/presentation/login/cubit/auth_state.dart';
import '../../../domain/entities/device_entity.dart';
import '../widgets/device_connection_info_section.dart';
import '../widgets/device_detail_app_bar.dart';
import '../widgets/device_detail_header_card.dart';

class DeviceDetailScreen extends StatelessWidget {
  final DeviceEntity device;

  const DeviceDetailScreen({super.key, required this.device});

  void _openConfig(BuildContext context) {
    final routeId = device.imei.isNotEmpty ? device.imei : 'detail';
    context.push('/devices/$routeId/config', extra: device);
  }

  @override
  Widget build(BuildContext context) {
    final formattedTime = device.lastMessageTime != null
        ? DateFormat('dd/MM/yyyy HH:mm').format(device.lastMessageTime!)
        : 'Chưa có dữ liệu';
    final authState = context.watch<AuthCubit>().state;
    final canConfigure =
        authState is Authenticated && authState.user.canConfigureDevices;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: DeviceDetailAppBar(
        onBack: () => context.pop(),
        onConfigTap: canConfigure ? () => _openConfig(context) : null,
      ),
      body: ListView(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
        children: [
          DeviceDetailHeaderCard(device: device, formattedTime: formattedTime),
          SizedBox(height: 20.h),
          DeviceConnectionInfoSection(
            device: device,
            formattedTime: formattedTime,
          ),
        ],
      ),
    );
  }
}
