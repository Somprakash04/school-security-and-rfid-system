// lib/features/attendance/presentation/widgets/attendance_widgets.dart

import 'package:flutter/material.dart';
import 'package:school_rfid_system/core/theme/app_colors.dart';
import 'package:school_rfid_system/core/theme/app_text_styles.dart';
import 'package:school_rfid_system/services/websocket_service.dart';
import 'package:school_rfid_system/shared/widgets/shared_widgets.dart';
import 'package:school_rfid_system/features/attendance/domain/attendance_model.dart';

// ─────────────────────────────────────────────────────────
//  WebSocket connection indicator
// ─────────────────────────────────────────────────────────
class WSConnectionBadge extends StatefulWidget {
  final WSStatus status;
  const WSConnectionBadge({super.key, required this.status});

  @override
  State<WSConnectionBadge> createState() => _WSConnectionBadgeState();
}

class _WSConnectionBadgeState extends State<WSConnectionBadge>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _blink;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _blink = Tween<double>(
      begin: 0.3,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Color get _color {
    switch (widget.status) {
      case WSStatus.connected:
        return AppColors.success;
      case WSStatus.connecting:
        return AppColors.warning;
      case WSStatus.disconnected:
        return AppColors.error;
      case WSStatus.error:
        return AppColors.error;
    }
  }

  String get _label {
    switch (widget.status) {
      case WSStatus.connected:
        return 'Live';
      case WSStatus.connecting:
        return 'Connecting…';
      case WSStatus.disconnected:
        return 'Offline';
      case WSStatus.error:
        return 'Error';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLive = widget.status == WSStatus.connected;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: _color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedBuilder(
            animation: _blink,
            builder: (_, _) => Opacity(
              opacity: isLive ? _blink.value : 1.0,
              child: Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: _color,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
          Text(
            _label,
            style: AppTextStyles.labelSmall.copyWith(
              color: _color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
//  Live stat strip (entries / exits / unknown)
// ─────────────────────────────────────────────────────────
class LiveStatStrip extends StatelessWidget {
  final LiveFeedStats stats;
  const LiveStatStrip({super.key, required this.stats});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _StatPill(
          label: 'Entries',
          value: stats.entriesCount,
          icon: Icons.login_rounded,
          color: AppColors.success,
        ),
        const SizedBox(width: 10),
        _StatPill(
          label: 'Exits',
          value: stats.exitsCount,
          icon: Icons.logout_rounded,
          color: AppColors.warning,
        ),
        const SizedBox(width: 10),
        _StatPill(
          label: 'Unknown',
          value: stats.unknownCount,
          icon: Icons.warning_amber_rounded,
          color: AppColors.error,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
            decoration: BoxDecoration(
              color: AppColors.bgCard,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${stats.entriesCount}/${stats.totalExpected}',
                  style: AppTextStyles.titleMedium.copyWith(
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                  ),
                ),
                Text('Present', style: AppTextStyles.labelSmall),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _StatPill extends StatelessWidget {
  final String label;
  final int value;
  final IconData icon;
  final Color color;

  const _StatPill({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Column(
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(height: 4),
          Text(
            '$value',
            style: AppTextStyles.titleMedium.copyWith(
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          Text(label, style: AppTextStyles.labelSmall.copyWith(color: color)),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
//  Live scan event tile  (animated on arrival)
// ─────────────────────────────────────────────────────────
class LiveScanTile extends StatefulWidget {
  final ScanEvent scan;
  final bool isNew; // triggers slide-in animation
  final VoidCallback? onTap;

  const LiveScanTile({
    super.key,
    required this.scan,
    this.isNew = false,
    this.onTap,
  });

  @override
  State<LiveScanTile> createState() => _LiveScanTileState();
}

class _LiveScanTileState extends State<LiveScanTile>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<Offset> _slideAnim;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, -0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));

    _fadeAnim = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeIn));

    if (widget.isNew) {
      _ctrl.forward();
    } else {
      _ctrl.value = 1.0;
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scan = widget.scan;
    final color = scan.scanType.color;

    return FadeTransition(
      opacity: _fadeAnim,
      child: SlideTransition(
        position: _slideAnim,
        child: GestureDetector(
          onTap: widget.onTap,
          child: Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: scan.isUnknown
                  ? AppColors.error.withValues(alpha: 0.06)
                  : AppColors.bgCard,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: scan.isUnknown
                    ? AppColors.error.withValues(alpha: 0.35)
                    : AppColors.border,
              ),
            ),
            child: Row(
              children: [
                // ── Avatar / Icon ──────────────────────
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: color.withValues(alpha: 0.25)),
                  ),
                  child: scan.isUnknown
                      ? Icon(scan.scanType.icon, color: color, size: 22)
                      : Center(
                          child: Text(
                            _initials(scan.studentName ?? '?'),
                            style: AppTextStyles.titleMedium.copyWith(
                              color: color,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                ),
                const SizedBox(width: 12),

                // ── Info ───────────────────────────────
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        scan.isUnknown
                            ? 'Unknown Card — ${scan.cardUid}'
                            : scan.studentName!,
                        style: AppTextStyles.titleMedium.copyWith(
                          fontWeight: FontWeight.w700,
                          color: scan.isUnknown
                              ? AppColors.error
                              : AppColors.textPrimary,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        scan.isUnknown
                            ? '${scan.gateName} · Unregistered'
                            : '${scan.rollNumber} · ${scan.className} · ${scan.gateName}',
                        style: AppTextStyles.bodyMedium.copyWith(
                          fontSize: 11.5,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),

                // ── Badge + time ───────────────────────
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(100),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(scan.scanType.icon, size: 11, color: color),
                          const SizedBox(width: 4),
                          Text(
                            scan.scanType.label,
                            style: AppTextStyles.labelSmall.copyWith(
                              color: color,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(scan.timeAgo, style: AppTextStyles.labelSmall),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _initials(String name) => name
      .trim()
      .split(' ')
      .where((w) => w.isNotEmpty)
      .map((w) => w[0])
      .take(2)
      .join()
      .toUpperCase();
}

// ─────────────────────────────────────────────────────────
//  Daily log tile
// ─────────────────────────────────────────────────────────
class AttendanceLogTile extends StatelessWidget {
  final AttendanceRecord record;
  final VoidCallback? onMarkTap;

  const AttendanceLogTile({super.key, required this.record, this.onMarkTap});

  @override
  Widget build(BuildContext context) {
    final color = record.status.color;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          // Status bar
          Container(
            width: 4,
            height: 48,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 12),

          // Avatar
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Center(
              child: Text(
                _initials(record.studentName),
                style: AppTextStyles.labelLarge.copyWith(
                  color: color,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),

          // Student info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        record.studentName,
                        style: AppTextStyles.titleMedium.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (record.isManual)
                      Container(
                        margin: const EdgeInsets.only(left: 6),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.info.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          'Manual',
                          style: AppTextStyles.labelSmall.copyWith(
                            color: AppColors.info,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${record.className} · ${record.rollNumber}',
                        style: AppTextStyles.bodyMedium.copyWith(
                          fontSize: 11.5,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (record.entryTime != null) ...[
                      const SizedBox(width: 8),
                      Icon(
                        Icons.login_rounded,
                        size: 11,
                        color: AppColors.textHint,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        record.entryTime!,
                        style: AppTextStyles.labelSmall.copyWith(
                          color: AppColors.success,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),

          // Status + action
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              StatusChip(label: record.status.label, color: color),
              if (onMarkTap != null) ...[
                const SizedBox(height: 6),
                GestureDetector(
                  onTap: onMarkTap,
                  child: Text(
                    'Edit',
                    style: AppTextStyles.labelSmall.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  String _initials(String name) => name
      .trim()
      .split(' ')
      .where((w) => w.isNotEmpty)
      .map((w) => w[0])
      .take(2)
      .join()
      .toUpperCase();
}

// ─────────────────────────────────────────────────────────
//  Attendance status filter tab row
// ─────────────────────────────────────────────────────────
class AttendanceFilterTabs extends StatelessWidget {
  final AttendanceStatus? selected;
  final ValueChanged<AttendanceStatus?> onChanged;

  const AttendanceFilterTabs({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _FilterTab(
            label: 'All',
            selected: selected == null,
            color: AppColors.primary,
            onTap: () => onChanged(null),
          ),
          ...AttendanceStatus.values.map(
            (s) => _FilterTab(
              label: s.label,
              selected: selected == s,
              color: s.color,
              onTap: () => onChanged(selected == s ? null : s),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterTab extends StatelessWidget {
  final String label;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  const _FilterTab({
    required this.label,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: 0.14) : AppColors.bgCard,
          borderRadius: BorderRadius.circular(100),
          border: Border.all(color: selected ? color : AppColors.border),
        ),
        child: Text(
          label,
          style: AppTextStyles.labelLarge.copyWith(
            color: selected ? color : AppColors.textHint,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
//  Mark manual attendance bottom sheet
// ─────────────────────────────────────────────────────────
class MarkManualSheet extends StatefulWidget {
  final AttendanceRecord record;
  final void Function(AttendanceStatus status, String? note) onConfirm;

  const MarkManualSheet({
    super.key,
    required this.record,
    required this.onConfirm,
  });

  @override
  State<MarkManualSheet> createState() => _MarkManualSheetState();
}

class _MarkManualSheetState extends State<MarkManualSheet> {
  AttendanceStatus _status = AttendanceStatus.present;
  final _noteCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _status = widget.record.status;
  }

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        20,
        24,
        MediaQuery.of(context).viewInsets.bottom + 32,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const BottomSheetGrabHandle(),

          // Student info
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    widget.record.studentName
                        .split(' ')
                        .map((w) => w.isNotEmpty ? w[0] : '')
                        .take(2)
                        .join()
                        .toUpperCase(),
                    style: AppTextStyles.titleMedium.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.record.studentName,
                    style: AppTextStyles.titleMedium.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    '${widget.record.rollNumber} · ${widget.record.className}',
                    style: AppTextStyles.bodyMedium.copyWith(fontSize: 12),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),

          Text('MARK AS', style: AppTextStyles.labelLarge),
          const SizedBox(height: 12),

          // Status selector
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: AttendanceStatus.values
                .where((s) => s != AttendanceStatus.holiday)
                .map((s) {
                  final sel = _status == s;
                  return GestureDetector(
                    onTap: () => setState(() => _status = s),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: sel
                            ? s.color.withValues(alpha: 0.14)
                            : AppColors.bgCardLight,
                        borderRadius: BorderRadius.circular(100),
                        border: Border.all(
                          color: sel ? s.color : AppColors.border,
                        ),
                      ),
                      child: Text(
                        s.label,
                        style: AppTextStyles.labelLarge.copyWith(
                          color: sel ? s.color : AppColors.textHint,
                          fontWeight: sel ? FontWeight.w700 : FontWeight.w500,
                        ),
                      ),
                    ),
                  );
                })
                .toList(),
          ),
          const SizedBox(height: 20),

          // Note
          Text('NOTE (optional)', style: AppTextStyles.labelLarge),
          const SizedBox(height: 8),
          TextField(
            controller: _noteCtrl,
            style: AppTextStyles.bodyLarge,
            cursorColor: AppColors.primary,
            maxLines: 2,
            decoration: InputDecoration(
              hintText: 'e.g. Sick leave, Family emergency…',
              hintStyle: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textHint,
              ),
            ),
          ),
          const SizedBox(height: 24),

          PrimaryButton(
            label: 'Confirm',
            onPressed: () {
              widget.onConfirm(
                _status,
                _noteCtrl.text.trim().isEmpty ? null : _noteCtrl.text.trim(),
              );
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }
}
