import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../entities/financial_entities.dart';

abstract class INotificationRepository {
  /// Obtiene todas las notificaciones de un usuario
  Future<Either<Failure, List<AppNotification>>> getNotifications(String userId);

  /// Obtiene solo las notificaciones no leídas
  Future<Either<Failure, List<AppNotification>>> getUnreadNotifications(String userId);

  /// Obtiene el conteo de notificaciones no leídas
  Future<Either<Failure, int>> getUnreadCount(String userId);

  /// Crea una nueva notificación
  Future<Either<Failure, void>> createNotification(AppNotification notification);

  /// Marca una notificación como leída
  Future<Either<Failure, void>> markAsRead(String notificationId);

  /// Marca todas las notificaciones como leídas
  Future<Either<Failure, void>> markAllAsRead(String userId);

  /// Elimina una notificación
  Future<Either<Failure, void>> deleteNotification(String notificationId);

  /// Elimina notificaciones antiguas (más de X días)
  Future<Either<Failure, void>> deleteOldNotifications(String userId, int daysOld);

  /// Verifica si ya existe una notificación para una entidad específica hoy
  Future<Either<Failure, bool>> existsForEntityToday(
    String userId,
    String relatedEntityId,
    NotificationType type,
  );
}
