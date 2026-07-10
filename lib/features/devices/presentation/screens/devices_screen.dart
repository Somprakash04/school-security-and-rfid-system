// lib/features/devices/presentation/screens/devices_screen.dart

import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/shared_widgets.dart';

class DevicesScreen extends StatefulWidget {
  const DevicesScreen({super.key});

  @override
  State<DevicesScreen> createState() => _DevicesScreenState();
}

class _DevicesScreenState extends State<DevicesScreen> {
  final _devices = [
    _DeviceItem(id: 1, name: 'Main Gate Reader', gate: 'Main Gate',
        ip: '192.168.1.101', isOnline: true,  lastPing: '5 sec ago',  firmware: 'v2.1.0'),
    _DeviceItem(id: 2, name: 'Side Gate Reader', gate: 'Side Gate',
        ip: '192.168.1.102', isOnline: false, lastPing: '18 min ago', firmware: 'v2.0.5'),
    _DeviceItem(id: 3, name: 'Back Gate Reader', gate: 'Back Gate',
        ip: '192.168.1.103', isOnline: true,  lastPing: '2 sec ago',  firmware: 'v2.1.0'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDeep,
      appBar: AppBar(
        backgroundColor: AppColors.bgDeep,
        title: Text('ESP32 Devices', style: AppTextStyles.titleLarge),
        leading: const BackIconButton(),
        leadingWidth: 64,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Summary strip
          Row(
            children: [
              _DeviceStat(
                value: '${_devices.where((d) => d.isOnline).length}',
                label: 'Online',
                color: AppColors.success,
              ),
              const SizedBox(width: 12),
              _DeviceStat(
                value: '${_devices.where((d) => !d.isOnline).length}',
                label: 'Offline',
                color: AppColors.error,
              ),
              const SizedBox(width: 12),
              _DeviceStat(
                value: '${_devices.length}',
                label: 'Total',
                color: AppColors.primary,
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text('Registered Devices',
            style: AppTextStyles.titleMedium.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          ..._devices.map((d) => _DeviceCard(device: d)),
          const SizedBox(height: 16),
          PrimaryButton(
            label:     'Register New Device',
            icon:      Icons.add_rounded,
            onPressed: () => _showAddDeviceSheet(context),
          ),
        ],
      ),
    );
  }

  void _showAddDeviceSheet(BuildContext context) {
    final nameCtrl = TextEditingController();
    final ipCtrl   = TextEditingController();
    showModalBottomSheet(
      context:            context,
      backgroundColor:    AppColors.bgCard,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => Padding(
        padding: EdgeInsets.fromLTRB(
          24, 20, 24,
          MediaQuery.of(context).viewInsets.bottom + 32,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: Container(
              width: 40, height: 4, margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(color: AppColors.border,
                borderRadius: BorderRadius.circular(2)),
            )),
            Text('Add New Device',
              style: AppTextStyles.titleLarge.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 20),
            AppTextField(controller: nameCtrl, label: 'Device Name',
              hint: 'e.g. Main Gate Reader',
              prefixIcon: const Padding(padding: EdgeInsets.all(14),
                child: Icon(Icons.router_rounded, size: 20, color: AppColors.textHint)),
            ),
            const SizedBox(height: 16),
            AppTextField(controller: ipCtrl, label: 'IP Address',
              hint: '192.168.1.101',
              keyboardType: TextInputType.number,
              prefixIcon: const Padding(padding: EdgeInsets.all(14),
                child: Icon(Icons.wifi_rounded, size: 20, color: AppColors.textHint)),
            ),
            const SizedBox(height: 24),
            PrimaryButton(
              label: 'Register Device',
              icon:  Icons.add_rounded,
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }
}

class _DeviceItem {
  final int    id;
  final String name, gate, ip, lastPing, firmware;
  final bool   isOnline;
  const _DeviceItem({
    required this.id,
    required this.name,
    required this.gate,
    required this.ip,
    required this.isOnline,
    required this.lastPing,
    required this.firmware,
  });
}

class _DeviceStat extends StatelessWidget {
  final String value, label;
  final Color  color;
  const _DeviceStat({required this.value, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding:    const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color:        color.withOpacity(0.10),
          borderRadius: BorderRadius.circular(12),
          border:       Border.all(color: color.withOpacity(0.25)),
        ),
        child: Column(children: [
          Text(value, style: AppTextStyles.headlineMedium.copyWith(
            color: color, fontSize: 22)),
          Text(label, style: AppTextStyles.labelSmall.copyWith(color: color)),
        ]),
      ),
    );
  }
}

class _DeviceCard extends StatelessWidget {
  final _DeviceItem device;
  const _DeviceCard({required this.device});

  @override
  Widget build(BuildContext context) {
    final color = device.isOnline ? AppColors.success : AppColors.error;
    return Container(
      margin:  const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color:        AppColors.bgCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: device.isOnline
              ? AppColors.border
              : AppColors.error.withOpacity(0.3),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width:  46, height: 46,
                decoration: BoxDecoration(
                  color:        color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.router_rounded, color: color, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(device.name, style: AppTextStyles.titleMedium.copyWith(
                      fontWeight: FontWeight.w700)),
                    Text(device.gate, style: AppTextStyles.bodyMedium.copyWith(fontSize: 12)),
                  ],
                ),
              ),
              StatusChip(
                label: device.isOnline ? 'Online' : 'Offline',
                color: color,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(height: 1, color: AppColors.border),
          const SizedBox(height: 12),
          Row(
            children: [
              _InfoChip(icon: Icons.wifi_rounded,        label: device.ip),
              const SizedBox(width: 8),
              _InfoChip(icon: Icons.access_time_rounded, label: device.lastPing),
              const SizedBox(width: 8),
              _InfoChip(icon: Icons.update_rounded,      label: device.firmware),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String   label;
  const _InfoChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color:        AppColors.bgCardLight,
        borderRadius: BorderRadius.circular(8),
        border:       Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: AppColors.textHint),
          const SizedBox(width: 4),
          Text(label, style: AppTextStyles.labelSmall),
        ],
      ),
    );
  }
}
