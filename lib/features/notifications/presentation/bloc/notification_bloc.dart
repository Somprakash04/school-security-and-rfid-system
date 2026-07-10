// lib/features/notifications/presentation/bloc/notification_bloc.dart

import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/notification_model.dart';

// ── Events ──────────────────────────────────────────────
abstract class NotificationEvent {}
class LoadNotifications   extends NotificationEvent {}
class MarkAsRead          extends NotificationEvent { final int id; MarkAsRead(this.id); }
class MarkAllRead         extends NotificationEvent {}
class DeleteNotification  extends NotificationEvent { final int id; DeleteNotification(this.id); }
class ClearAll            extends NotificationEvent {}
class UpdateNotifSettings extends NotificationEvent {
  final NotifSettings settings;
  UpdateNotifSettings(this.settings);
}

// ── States ───────────────────────────────────────────────
abstract class NotificationState {}
class NotificationInitial extends NotificationState {}
class NotificationLoading extends NotificationState {}
class NotificationLoaded  extends NotificationState {
  final List<AppNotification> notifications;
  final NotifSettings         settings;
  final int                   unreadCount;

  NotificationLoaded({
    required this.notifications,
    required this.settings,
  }) : unreadCount = notifications.where((n) => !n.isRead).length;

  NotificationLoaded copyWith({
    List<AppNotification>? notifications,
    NotifSettings?         settings,
  }) => NotificationLoaded(
    notifications: notifications ?? this.notifications,
    settings:      settings      ?? this.settings,
  );
}

// ── BLoC ─────────────────────────────────────────────────
class NotificationBloc extends Bloc<NotificationEvent, NotificationState> {
  NotificationBloc() : super(NotificationInitial()) {
    on<LoadNotifications>  (_onLoad);
    on<MarkAsRead>         (_onMarkRead);
    on<MarkAllRead>        (_onMarkAllRead);
    on<DeleteNotification> (_onDelete);
    on<ClearAll>           (_onClearAll);
    on<UpdateNotifSettings>(_onUpdateSettings);
  }

  Future<void> _onLoad(LoadNotifications e, Emitter<NotificationState> emit) async {
    emit(NotificationLoading());
    await Future.delayed(const Duration(milliseconds: 500));
    emit(NotificationLoaded(
      notifications: AppNotification.mockList,
      settings:      const NotifSettings(),
    ));
  }

  Future<void> _onMarkRead(MarkAsRead e, Emitter<NotificationState> emit) async {
    if (state is! NotificationLoaded) return;
    final cur = state as NotificationLoaded;
    final updated = cur.notifications
        .map((n) => n.id == e.id ? n.copyWith(isRead: true) : n)
        .toList();
    emit(cur.copyWith(notifications: updated));
  }

  Future<void> _onMarkAllRead(MarkAllRead e, Emitter<NotificationState> emit) async {
    if (state is! NotificationLoaded) return;
    final cur = state as NotificationLoaded;
    emit(cur.copyWith(
      notifications: cur.notifications.map((n) => n.copyWith(isRead: true)).toList(),
    ));
  }

  Future<void> _onDelete(DeleteNotification e, Emitter<NotificationState> emit) async {
    if (state is! NotificationLoaded) return;
    final cur = state as NotificationLoaded;
    emit(cur.copyWith(
      notifications: cur.notifications.where((n) => n.id != e.id).toList(),
    ));
  }

  Future<void> _onClearAll(ClearAll e, Emitter<NotificationState> emit) async {
    if (state is! NotificationLoaded) return;
    emit((state as NotificationLoaded).copyWith(notifications: []));
  }

  Future<void> _onUpdateSettings(UpdateNotifSettings e, Emitter<NotificationState> emit) async {
    if (state is! NotificationLoaded) return;
    emit((state as NotificationLoaded).copyWith(settings: e.settings));
  }
}
