import 'package:equatable/equatable.dart';
import '../../../domain/entities/financial_entities.dart';

abstract class NotificationEvent extends Equatable {
  const NotificationEvent();

  @override
  List<Object?> get props => [];
}

class LoadNotifications extends NotificationEvent {
  final String userId;
  const LoadNotifications(this.userId);

  @override
  List<Object?> get props => [userId];
}

class LoadUnreadNotifications extends NotificationEvent {
  final String userId;
  const LoadUnreadNotifications(this.userId);

  @override
  List<Object?> get props => [userId];
}

class MarkNotificationAsRead extends NotificationEvent {
  final String notificationId;
  final String userId;
  const MarkNotificationAsRead(this.notificationId, this.userId);

  @override
  List<Object?> get props => [notificationId, userId];
}

class MarkAllAsRead extends NotificationEvent {
  final String userId;
  const MarkAllAsRead(this.userId);

  @override
  List<Object?> get props => [userId];
}

class CreateNotification extends NotificationEvent {
  final AppNotification notification;
  const CreateNotification(this.notification);

  @override
  List<Object?> get props => [notification];
}

class DeleteNotification extends NotificationEvent {
  final String notificationId;
  final String userId;
  const DeleteNotification(this.notificationId, this.userId);

  @override
  List<Object?> get props => [notificationId, userId];
}

class CleanOldNotifications extends NotificationEvent {
  final String userId;
  final int daysOld;
  const CleanOldNotifications(this.userId, {this.daysOld = 30});

  @override
  List<Object?> get props => [userId, daysOld];
}
