import 'package:equatable/equatable.dart';
import '../../../domain/entities/financial_entities.dart';

abstract class NotificationState extends Equatable {
  const NotificationState();

  @override
  List<Object?> get props => [];
}

class NotificationInitial extends NotificationState {}

class NotificationLoading extends NotificationState {}

class NotificationsLoaded extends NotificationState {
  final List<AppNotification> notifications;
  final int unreadCount;

  const NotificationsLoaded({
    required this.notifications,
    required this.unreadCount,
  });

  @override
  List<Object?> get props => [notifications, unreadCount];

  /// Obtiene solo las no leídas
  List<AppNotification> get unreadNotifications =>
      notifications.where((n) => !n.isRead).toList();

  /// Obtiene las leídas (historial)
  List<AppNotification> get readNotifications =>
      notifications.where((n) => n.isRead).toList();

  /// Verifica si hay notificaciones críticas
  bool get hasCriticalNotifications =>
      notifications.any((n) => n.priority == NotificationPriority.critical && !n.isRead);

  /// Verifica si hay notificaciones de alta prioridad
  bool get hasHighPriorityNotifications =>
      notifications.any((n) => n.priority == NotificationPriority.high && !n.isRead);
}

class NotificationError extends NotificationState {
  final String message;
  const NotificationError(this.message);

  @override
  List<Object?> get props => [message];
}

class NotificationOperationSuccess extends NotificationState {}
