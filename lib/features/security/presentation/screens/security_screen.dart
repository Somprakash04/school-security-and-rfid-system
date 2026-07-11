// lib/features/security/presentation/screens/security_screen.dart

import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/shared_widgets.dart';

class SecurityScreen extends StatefulWidget {
  const SecurityScreen({super.key});

  @override
  State<SecurityScreen> createState() => _SecurityScreenState();
}

class _SecurityScreenState extends State<SecurityScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  bool _lockdownActive = false;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  void _toggleLockdown() {
    showDialog(
      context: context,
      builder: (_) => AppConfirmDialog(
        title: _lockdownActive ? 'Lift Lockdown' : 'Activate Lockdown',
        message: _lockdownActive
            ? 'This will restore normal gate access for all RFID cards.'
            : 'This will lock all gates immediately. No entries or exits will be allowed until lifted.',
        confirmLabel: _lockdownActive ? 'Lift Lockdown' : 'Activate',
        confirmColor: _lockdownActive ? AppColors.success : AppColors.error,
        titleLeading: Icon(
          _lockdownActive ? Icons.lock_open_rounded : Icons.lock_rounded,
          color: _lockdownActive ? AppColors.success : AppColors.error,
        ),
        onConfirm: () => setState(() => _lockdownActive = !_lockdownActive),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDeep,
      appBar: AppBar(
        backgroundColor: AppColors.bgDeep,
        title: Text('Security', style: AppTextStyles.titleLarge),
        leading: const BackIconButton(),
        leadingWidth: 64,
        bottom: TabBar(
          controller: _tabCtrl,
          labelColor: AppColors.error,
          unselectedLabelColor: AppColors.textHint,
          indicatorColor: AppColors.error,
          labelStyle: AppTextStyles.labelLarge.copyWith(
            fontWeight: FontWeight.w700,
          ),
          tabs: const [
            Tab(text: 'Alerts'),
            Tab(text: 'Audit Log'),
          ],
        ),
      ),
      body: Column(
        children: [
          // Lockdown banner
          AnimatedContainer(
            duration: const Duration(milliseconds: 400),
            margin: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: _lockdownActive
                  ? AppColors.error.withOpacity(0.10)
                  : AppColors.bgCard,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: _lockdownActive
                    ? AppColors.error.withOpacity(0.4)
                    : AppColors.border,
                width: _lockdownActive ? 1.5 : 1,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color:
                        (_lockdownActive ? AppColors.error : AppColors.textHint)
                            .withOpacity(0.12),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(
                    _lockdownActive
                        ? Icons.lock_rounded
                        : Icons.lock_open_rounded,
                    color: _lockdownActive
                        ? AppColors.error
                        : AppColors.textHint,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _lockdownActive
                            ? 'LOCKDOWN ACTIVE'
                            : 'Lockdown Inactive',
                        style: AppTextStyles.titleMedium.copyWith(
                          color: _lockdownActive
                              ? AppColors.error
                              : AppColors.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        _lockdownActive
                            ? 'All gates are locked — tap to lift'
                            : 'Normal operation — tap to activate',
                        style: AppTextStyles.bodyMedium.copyWith(fontSize: 12),
                      ),
                    ],
                  ),
                ),
                Switch.adaptive(
                  value: _lockdownActive,
                  onChanged: (_) => _toggleLockdown(),
                  activeColor: AppColors.error,
                  activeTrackColor: AppColors.error.withOpacity(0.3),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),

          Expanded(
            child: TabBarView(
              controller: _tabCtrl,
              children: [_AlertsTab(), _AuditLogTab()],
            ),
          ),
        ],
      ),
    );
  }
}

class _AlertsTab extends StatelessWidget {
  final _alerts = const [
    _AlertItem(
      uid: 'XX994422',
      gate: 'Side Gate',
      time: '08:05 AM',
      date: 'Today',
      isNew: true,
    ),
    _AlertItem(
      uid: 'YY113355',
      gate: 'Main Gate',
      time: '07:48 AM',
      date: 'Today',
      isNew: true,
    ),
    _AlertItem(
      uid: 'ZZ226644',
      gate: 'Side Gate',
      time: '03:22 PM',
      date: 'Yesterday',
      isNew: false,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 100),
      children: [
        Text(
          'Unknown Card Scans',
          style: AppTextStyles.titleMedium.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        ..._alerts.map((a) => _UnknownScanTile(alert: a)),
      ],
    );
  }
}

class _AlertItem {
  final String uid, gate, time, date;
  final bool isNew;
  const _AlertItem({
    required this.uid,
    required this.gate,
    required this.time,
    required this.date,
    required this.isNew,
  });
}

class _UnknownScanTile extends StatelessWidget {
  final _AlertItem alert;
  const _UnknownScanTile({required this.alert});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: alert.isNew
            ? AppColors.error.withOpacity(0.06)
            : AppColors.bgCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: alert.isNew
              ? AppColors.error.withOpacity(0.3)
              : AppColors.border,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.error.withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.warning_amber_rounded,
              color: AppColors.error,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Unknown Card',
                  style: AppTextStyles.titleMedium.copyWith(
                    color: AppColors.error,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'UID: ${alert.uid} · ${alert.gate}',
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontFamily: 'monospace',
                    fontSize: 12,
                  ),
                ),
                Text(
                  '${alert.date} at ${alert.time}',
                  style: AppTextStyles.bodyMedium.copyWith(fontSize: 12),
                ),
              ],
            ),
          ),
          Column(
            children: [
              if (alert.isNew)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.error,
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: Text(
                    'NEW',
                    style: AppTextStyles.labelSmall.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              const SizedBox(height: 6),
              GestureDetector(
                onTap: () {},
                child: Text(
                  'Register',
                  style: AppTextStyles.labelLarge.copyWith(
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AuditLogTab extends StatelessWidget {
  final _logs = const [
    _AuditItem(
      action: 'Lockdown lifted',
      actor: 'Admin',
      time: '09:15 AM',
      color: AppColors.success,
    ),
    _AuditItem(
      action: 'Lockdown activated',
      actor: 'Admin',
      time: '09:00 AM',
      color: AppColors.error,
    ),
    _AuditItem(
      action: 'RFID card assigned',
      actor: 'Admin',
      time: '08:30 AM',
      color: AppColors.info,
    ),
    _AuditItem(
      action: 'Student deleted',
      actor: 'Admin',
      time: 'Yesterday',
      color: AppColors.error,
    ),
    _AuditItem(
      action: 'Manual attendance',
      actor: 'Mr. Ahmed',
      time: 'Yesterday',
      color: AppColors.warning,
    ),
    _AuditItem(
      action: 'Device registered',
      actor: 'Admin',
      time: '2 days ago',
      color: AppColors.primary,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 100),
      itemCount: _logs.length,
      itemBuilder: (_, i) => _AuditLogTile(log: _logs[i]),
    );
  }
}

class _AuditItem {
  final String action, actor, time;
  final Color color;
  const _AuditItem({
    required this.action,
    required this.actor,
    required this.time,
    required this.color,
  });
}

class _AuditLogTile extends StatelessWidget {
  final _AuditItem log;
  const _AuditLogTile({required this.log});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 40,
            decoration: BoxDecoration(
              color: log.color,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  log.action,
                  style: AppTextStyles.titleMedium.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  'By ${log.actor}',
                  style: AppTextStyles.bodyMedium.copyWith(fontSize: 12),
                ),
              ],
            ),
          ),
          Text(log.time, style: AppTextStyles.labelSmall),
        ],
      ),
    );
  }
}
