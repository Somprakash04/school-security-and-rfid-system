// lib/features/notifications/presentation/screens/notification_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/notification_bloc.dart';
import '../../domain/notification_model.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/shared_widgets.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  @override
  void initState() {
    super.initState();
    context.read<NotificationBloc>().add(LoadNotifications());
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NotificationBloc, NotificationState>(
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColors.bgDeep,
          appBar: AppBar(
            backgroundColor: AppColors.bgDeep,
            title: Row(
              children: [
                Text('Notifications', style: AppTextStyles.titleLarge),
                if (state is NotificationLoaded && state.unreadCount > 0) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color:        AppColors.error,
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: Text(
                      '${state.unreadCount}',
                      style: AppTextStyles.labelSmall.copyWith(
                        color: Colors.white, fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            leading: const BackIconButton(),
            leadingWidth: 64,
            actions: [
              if (state is NotificationLoaded && state.unreadCount > 0)
                TextButton(
                  onPressed: () =>
                      context.read<NotificationBloc>().add(MarkAllRead()),
                  child: Text('Mark all read',
                    style: AppTextStyles.labelLarge.copyWith(
                      color: AppColors.primary,
                    )),
                ),
              if (state is NotificationLoaded && state.notifications.isNotEmpty)
                IconButton(
                  icon: const Icon(Icons.delete_sweep_rounded,
                    color: AppColors.textHint, size: 22),
                  onPressed: () => _confirmClearAll(context),
                ),
            ],
          ),
          body: Builder(builder: (_) {
            if (state is NotificationLoading) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              );
            }
            if (state is NotificationLoaded) {
              if (state.notifications.isEmpty) {
                return _EmptyNotifications();
              }
              return ListView.builder(
                padding:     const EdgeInsets.fromLTRB(16, 8, 16, 100),
                itemCount:   state.notifications.length,
                itemBuilder: (_, i) => _NotificationTile(
                  notif: state.notifications[i],
                  onTap: () => context
                      .read<NotificationBloc>()
                      .add(MarkAsRead(state.notifications[i].id)),
                  onDismiss: () => context
                      .read<NotificationBloc>()
                      .add(DeleteNotification(state.notifications[i].id)),
                ),
              );
            }
            return const SizedBox.shrink();
          }),
        );
      },
    );
  }

  void _confirmClearAll(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text('Clear All Notifications', style: AppTextStyles.titleLarge),
        content: Text('This will remove all notifications.',
          style: AppTextStyles.bodyMedium),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel',
              style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecond)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<NotificationBloc>().add(ClearAll());
            },
            child: Text('Clear All',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.error, fontWeight: FontWeight.w700,
              )),
          ),
        ],
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  final AppNotification notif;
  final VoidCallback    onTap;
  final VoidCallback    onDismiss;

  const _NotificationTile({
    required this.notif,
    required this.onTap,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key:       Key('notif_${notif.id}'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDismiss(),
      background: Container(
        alignment: Alignment.centerRight,
        padding:   const EdgeInsets.only(right: 20),
        margin:    const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color:        AppColors.error.withOpacity(0.15),
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Icon(Icons.delete_rounded, color: AppColors.error),
      ),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin:  const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: notif.isRead
                ? AppColors.bgCard
                : notif.type.color.withOpacity(0.06),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: notif.isRead
                  ? AppColors.border
                  : notif.type.color.withOpacity(0.25),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Icon
              Container(
                width:  44, height: 44,
                decoration: BoxDecoration(
                  color:        notif.type.color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(notif.type.icon, color: notif.type.color, size: 22),
              ),
              const SizedBox(width: 12),
              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(notif.title,
                            style: AppTextStyles.titleMedium.copyWith(
                              fontWeight: notif.isRead
                                  ? FontWeight.w500
                                  : FontWeight.w700,
                            )),
                        ),
                        if (!notif.isRead)
                          Container(
                            width:  8, height: 8,
                            margin: const EdgeInsets.only(left: 6),
                            decoration: BoxDecoration(
                              color: notif.type.color,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(notif.body,
                      style: AppTextStyles.bodyMedium.copyWith(fontSize: 12.5),
                      maxLines: 2, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color:        notif.type.color.withOpacity(0.10),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(notif.type.label,
                            style: AppTextStyles.labelSmall.copyWith(
                              color: notif.type.color, fontWeight: FontWeight.w600,
                            )),
                        ),
                        const Spacer(),
                        Text(notif.timeAgo, style: AppTextStyles.labelSmall),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyNotifications extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width:  80, height: 80,
            decoration: BoxDecoration(
              color:        AppColors.bgCard,
              borderRadius: BorderRadius.circular(22),
              border:       Border.all(color: AppColors.border),
            ),
            child: const Icon(Icons.notifications_off_outlined,
              size: 36, color: AppColors.textHint),
          ),
          const SizedBox(height: 20),
          Text('All caught up!', style: AppTextStyles.headlineMedium),
          const SizedBox(height: 8),
          Text('No notifications yet', style: AppTextStyles.bodyMedium),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
//  Notification Settings Screen
// ─────────────────────────────────────────────────────────
class NotificationSettingsScreen extends StatelessWidget {
  const NotificationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NotificationBloc, NotificationState>(
      builder: (context, state) {
        if (state is! NotificationLoaded) return const SizedBox.shrink();
        final s = state.settings;
        return Scaffold(
          backgroundColor: AppColors.bgDeep,
          appBar: AppBar(
            backgroundColor: AppColors.bgDeep,
            title: Text('Notification Settings', style: AppTextStyles.titleLarge),
            leading: const BackIconButton(),
            leadingWidth: 64,
          ),
          body: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              _SettingSection(
                title: 'Attendance Alerts',
                children: [
                  _ToggleTile(
                    icon:    Icons.login_rounded,
                    color:   AppColors.success,
                    label:   'Entry Notifications',
                    sub:     'When your child enters school',
                    value:   s.entryAlerts,
                    onChanged: (v) => context.read<NotificationBloc>().add(
                      UpdateNotifSettings(s.copyWith(entryAlerts: v)),
                    ),
                  ),
                  _ToggleTile(
                    icon:    Icons.logout_rounded,
                    color:   AppColors.warning,
                    label:   'Exit Notifications',
                    sub:     'When your child leaves school',
                    value:   s.exitAlerts,
                    onChanged: (v) => context.read<NotificationBloc>().add(
                      UpdateNotifSettings(s.copyWith(exitAlerts: v)),
                    ),
                  ),
                  _ToggleTile(
                    icon:    Icons.person_off_rounded,
                    color:   AppColors.error,
                    label:   'Absent Alerts',
                    sub:     'Daily absence notifications',
                    value:   s.absentAlerts,
                    onChanged: (v) => context.read<NotificationBloc>().add(
                      UpdateNotifSettings(s.copyWith(absentAlerts: v)),
                    ),
                  ),
                  _ToggleTile(
                    icon:    Icons.schedule_rounded,
                    color:   AppColors.warning,
                    label:   'Late Arrival Alerts',
                    sub:     'When student arrives after cutoff',
                    value:   s.lateAlerts,
                    onChanged: (v) => context.read<NotificationBloc>().add(
                      UpdateNotifSettings(s.copyWith(lateAlerts: v)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _SettingSection(
                title: 'Security Alerts',
                children: [
                  _ToggleTile(
                    icon:    Icons.warning_amber_rounded,
                    color:   AppColors.error,
                    label:   'Unknown Card Alerts',
                    sub:     'Unregistered RFID card scanned',
                    value:   s.unknownCardAlerts,
                    onChanged: (v) => context.read<NotificationBloc>().add(
                      UpdateNotifSettings(s.copyWith(unknownCardAlerts: v)),
                    ),
                  ),
                  _ToggleTile(
                    icon:    Icons.router_rounded,
                    color:   AppColors.info,
                    label:   'Device Offline Alerts',
                    sub:     'When ESP32 reader goes offline',
                    value:   s.deviceAlerts,
                    onChanged: (v) => context.read<NotificationBloc>().add(
                      UpdateNotifSettings(s.copyWith(deviceAlerts: v)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _SettingSection(
                title: 'Reports',
                children: [
                  _ToggleTile(
                    icon:    Icons.bar_chart_rounded,
                    color:   AppColors.adminColor,
                    label:   'Daily Summary',
                    sub:     'End-of-day attendance summary',
                    value:   s.dailySummary,
                    onChanged: (v) => context.read<NotificationBloc>().add(
                      UpdateNotifSettings(s.copyWith(dailySummary: v)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SettingSection extends StatelessWidget {
  final String       title;
  final List<Widget> children;
  const _SettingSection({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Text(title.toUpperCase(),
            style: AppTextStyles.labelLarge.copyWith(
              color: AppColors.textHint, letterSpacing: 0.1,
            )),
        ),
        Container(
          decoration: BoxDecoration(
            color:        AppColors.bgCard,
            borderRadius: BorderRadius.circular(16),
            border:       Border.all(color: AppColors.border),
          ),
          child: Column(
            children: List.generate(children.length * 2 - 1, (i) {
              if (i.isOdd) return const Divider(height: 1);
              return children[i ~/ 2];
            }),
          ),
        ),
      ],
    );
  }
}

class _ToggleTile extends StatelessWidget {
  final IconData   icon;
  final Color      color;
  final String     label;
  final String     sub;
  final bool       value;
  final ValueChanged<bool> onChanged;

  const _ToggleTile({
    required this.icon,
    required this.color,
    required this.label,
    required this.sub,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            width:  36, height: 36,
            decoration: BoxDecoration(
              color:        color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AppTextStyles.titleMedium),
                Text(sub, style: AppTextStyles.bodyMedium.copyWith(fontSize: 12)),
              ],
            ),
          ),
          Switch.adaptive(
            value:           value,
            onChanged:       onChanged,
            activeColor:     AppColors.primary,
            activeTrackColor:AppColors.primary.withOpacity(0.3),
          ),
        ],
      ),
    );
  }
}
