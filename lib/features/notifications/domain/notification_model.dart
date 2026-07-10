// lib/features/notifications/domain/notification_model.dart

import 'package:flutter/material.dart';

enum NotifType {
  entryAlert,
  exitAlert,
  unknownCard,
  absentAlert,
  lateAlert,
  deviceOffline,
  systemAlert,
}

extension NotifTypeExt on NotifType {
  String get label {
    switch (this) {
      case NotifType.entryAlert:    return 'Entry';
      case NotifType.exitAlert:     return 'Exit';
      case NotifType.unknownCard:   return 'Security';
      case NotifType.absentAlert:   return 'Absent';
      case NotifType.lateAlert:     return 'Late';
      case NotifType.deviceOffline: return 'Device';
      case NotifType.systemAlert:   return 'System';
    }
  }

  Color get color {
    switch (this) {
      case NotifType.entryAlert:    return const Color(0xFF00D4AA);
      case NotifType.exitAlert:     return const Color(0xFFF5A623);
      case NotifType.unknownCard:   return const Color(0xFFFF4757);
      case NotifType.absentAlert:   return const Color(0xFFFF4757);
      case NotifType.lateAlert:     return const Color(0xFFF5A623);
      case NotifType.deviceOffline: return const Color(0xFF378ADD);
      case NotifType.systemAlert:   return const Color(0xFF7F77DD);
    }
  }

  IconData get icon {
    switch (this) {
      case NotifType.entryAlert:    return Icons.login_rounded;
      case NotifType.exitAlert:     return Icons.logout_rounded;
      case NotifType.unknownCard:   return Icons.warning_amber_rounded;
      case NotifType.absentAlert:   return Icons.person_off_rounded;
      case NotifType.lateAlert:     return Icons.schedule_rounded;
      case NotifType.deviceOffline: return Icons.router_rounded;
      case NotifType.systemAlert:   return Icons.info_rounded;
    }
  }
}

class AppNotification {
  final int       id;
  final String    title;
  final String    body;
  final NotifType type;
  final DateTime  createdAt;
  final bool      isRead;
  final Map<String, dynamic>? payload; // e.g. studentId, scanId

  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.createdAt,
    required this.isRead,
    this.payload,
  });

  AppNotification copyWith({bool? isRead}) => AppNotification(
    id:        id,
    title:     title,
    body:      body,
    type:      type,
    createdAt: createdAt,
    isRead:    isRead ?? this.isRead,
    payload:   payload,
  );

  String get timeAgo {
    final d = DateTime.now().difference(createdAt);
    if (d.inSeconds < 60)  return 'Just now';
    if (d.inMinutes < 60)  return '${d.inMinutes}m ago';
    if (d.inHours   < 24)  return '${d.inHours}h ago';
    return '${d.inDays}d ago';
  }

  static List<AppNotification> get mockList => [
    AppNotification(
      id: 1, type: NotifType.entryAlert,
      title: 'Aisha Khan entered school',
      body:  'Entry scanned at Main Gate — 07:52 AM',
      createdAt: DateTime.now().subtract(const Duration(minutes: 3)),
      isRead: false,
    ),
    AppNotification(
      id: 2, type: NotifType.unknownCard,
      title: 'Unknown RFID card scanned',
      body:  'Unregistered UID: XX994422 at Side Gate',
      createdAt: DateTime.now().subtract(const Duration(minutes: 8)),
      isRead: false,
    ),
    AppNotification(
      id: 3, type: NotifType.absentAlert,
      title: '52 students absent today',
      body:  'Daily absence report — Class 7-C has highest rate',
      createdAt: DateTime.now().subtract(const Duration(hours: 1)),
      isRead: true,
    ),
    AppNotification(
      id: 4, type: NotifType.exitAlert,
      title: 'Hassan Raza left school',
      body:  'Exit scanned at Main Gate — 03:28 PM',
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      isRead: true,
    ),
    AppNotification(
      id: 5, type: NotifType.deviceOffline,
      title: 'Device offline: Side Gate',
      body:  'ESP32 (ID: 2) has not pinged in 15 minutes',
      createdAt: DateTime.now().subtract(const Duration(hours: 3)),
      isRead: true,
    ),
    AppNotification(
      id: 6, type: NotifType.lateAlert,
      title: '16 late arrivals today',
      body:  'Students arrived after 08:00 AM cutoff',
      createdAt: DateTime.now().subtract(const Duration(hours: 5)),
      isRead: true,
    ),
  ];
}

class NotifSettings {
  final bool entryAlerts;
  final bool exitAlerts;
  final bool unknownCardAlerts;
  final bool absentAlerts;
  final bool lateAlerts;
  final bool deviceAlerts;
  final bool dailySummary;
  final String summaryTime; // "07:00"

  const NotifSettings({
    this.entryAlerts       = true,
    this.exitAlerts        = true,
    this.unknownCardAlerts = true,
    this.absentAlerts      = true,
    this.lateAlerts        = true,
    this.deviceAlerts      = true,
    this.dailySummary      = true,
    this.summaryTime       = '07:00',
  });

  NotifSettings copyWith({
    bool?   entryAlerts,
    bool?   exitAlerts,
    bool?   unknownCardAlerts,
    bool?   absentAlerts,
    bool?   lateAlerts,
    bool?   deviceAlerts,
    bool?   dailySummary,
    String? summaryTime,
  }) => NotifSettings(
    entryAlerts:       entryAlerts       ?? this.entryAlerts,
    exitAlerts:        exitAlerts        ?? this.exitAlerts,
    unknownCardAlerts: unknownCardAlerts ?? this.unknownCardAlerts,
    absentAlerts:      absentAlerts      ?? this.absentAlerts,
    lateAlerts:        lateAlerts        ?? this.lateAlerts,
    deviceAlerts:      deviceAlerts      ?? this.deviceAlerts,
    dailySummary:      dailySummary      ?? this.dailySummary,
    summaryTime:       summaryTime       ?? this.summaryTime,
  );
}
