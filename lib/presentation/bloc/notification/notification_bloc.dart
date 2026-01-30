import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/repositories/i_notification_repository.dart';
import 'notification_event.dart';
import 'notification_state.dart';

class NotificationBloc extends Bloc<NotificationEvent, NotificationState> {
  final INotificationRepository repository;

  NotificationBloc({required this.repository}) : super(NotificationInitial()) {
    on<LoadNotifications>(_onLoadNotifications);
    on<LoadUnreadNotifications>(_onLoadUnreadNotifications);
    on<MarkNotificationAsRead>(_onMarkAsRead);
    on<MarkAllAsRead>(_onMarkAllAsRead);
    on<CreateNotification>(_onCreateNotification);
    on<DeleteNotification>(_onDeleteNotification);
    on<CleanOldNotifications>(_onCleanOldNotifications);
  }

  Future<void> _onLoadNotifications(
    LoadNotifications event,
    Emitter<NotificationState> emit,
  ) async {
    emit(NotificationLoading());

    final result = await repository.getNotifications(event.userId);
    final countResult = await repository.getUnreadCount(event.userId);

    result.fold(
      (failure) => emit(const NotificationError('Error al cargar notificaciones')),
      (notifications) {
        final unreadCount = countResult.fold((_) => 0, (count) => count);
        emit(NotificationsLoaded(
          notifications: notifications,
          unreadCount: unreadCount,
        ));
      },
    );
  }

  Future<void> _onLoadUnreadNotifications(
    LoadUnreadNotifications event,
    Emitter<NotificationState> emit,
  ) async {
    emit(NotificationLoading());

    final result = await repository.getUnreadNotifications(event.userId);

    result.fold(
      (failure) => emit(const NotificationError('Error al cargar notificaciones')),
      (notifications) => emit(NotificationsLoaded(
        notifications: notifications,
        unreadCount: notifications.length,
      )),
    );
  }

  Future<void> _onMarkAsRead(
    MarkNotificationAsRead event,
    Emitter<NotificationState> emit,
  ) async {
    final result = await repository.markAsRead(event.notificationId);

    result.fold(
      (failure) => emit(const NotificationError('Error al marcar como leída')),
      (_) => add(LoadNotifications(event.userId)),
    );
  }

  Future<void> _onMarkAllAsRead(
    MarkAllAsRead event,
    Emitter<NotificationState> emit,
  ) async {
    final result = await repository.markAllAsRead(event.userId);

    result.fold(
      (failure) => emit(const NotificationError('Error al marcar todas como leídas')),
      (_) => add(LoadNotifications(event.userId)),
    );
  }

  Future<void> _onCreateNotification(
    CreateNotification event,
    Emitter<NotificationState> emit,
  ) async {
    final result = await repository.createNotification(event.notification);

    result.fold(
      (failure) => emit(const NotificationError('Error al crear notificación')),
      (_) {
        // No emitimos success, solo recargamos si hay un estado previo
        if (state is NotificationsLoaded) {
          add(LoadNotifications(event.notification.userId));
        }
      },
    );
  }

  Future<void> _onDeleteNotification(
    DeleteNotification event,
    Emitter<NotificationState> emit,
  ) async {
    final result = await repository.deleteNotification(event.notificationId);

    result.fold(
      (failure) => emit(const NotificationError('Error al eliminar notificación')),
      (_) => add(LoadNotifications(event.userId)),
    );
  }

  Future<void> _onCleanOldNotifications(
    CleanOldNotifications event,
    Emitter<NotificationState> emit,
  ) async {
    await repository.deleteOldNotifications(event.userId, event.daysOld);
    // No emitimos nada, es una operación de limpieza silenciosa
  }
}
