import 'dart:convert';

import 'package:dartz/dartz.dart';
import 'package:drift/drift.dart';
import '../../core/error/failures.dart';
import '../../domain/entities/financial_entities.dart';
import '../../domain/repositories/i_notification_repository.dart';
import '../datasources/local/database.dart';

class NotificationRepositoryImpl implements INotificationRepository {
  final AppDatabase database;

  NotificationRepositoryImpl(this.database);

  @override
  Future<Either<Failure, List<AppNotification>>> getNotifications(
    String userId,
  ) async {
    try {
      final query = database.select(database.notifications)
        ..where((t) => t.userId.equals(userId))
        ..orderBy([
          (t) => OrderingTerm(expression: t.createdAt, mode: OrderingMode.desc),
        ]);

      final results = await query.get();
      return Right(results.map(_mapToEntity).toList());
    } catch (e) {
      return Left(DatabaseFailure());
    }
  }

  @override
  Future<Either<Failure, List<AppNotification>>> getUnreadNotifications(
    String userId,
  ) async {
    try {
      final query = database.select(database.notifications)
        ..where((t) => t.userId.equals(userId) & t.isRead.equals(false))
        ..orderBy([
          (t) => OrderingTerm(expression: t.createdAt, mode: OrderingMode.desc),
        ]);

      final results = await query.get();
      return Right(results.map(_mapToEntity).toList());
    } catch (e) {
      return Left(DatabaseFailure());
    }
  }

  @override
  Future<Either<Failure, int>> getUnreadCount(String userId) async {
    try {
      final query = database.select(database.notifications)
        ..where((t) => t.userId.equals(userId) & t.isRead.equals(false));

      final results = await query.get();
      return Right(results.length);
    } catch (e) {
      return Left(DatabaseFailure());
    }
  }

  @override
  Future<Either<Failure, void>> createNotification(
    AppNotification notification,
  ) async {
    try {
      await database.into(database.notifications).insert(
            NotificationsCompanion.insert(
              id: notification.id,
              userId: notification.userId,
              type: notification.type.name,
              priority: notification.priority.name,
              title: notification.title,
              message: notification.message,
              createdAt: notification.createdAt,
              readAt: Value(notification.readAt),
              isRead: Value(notification.isRead),
              actionRoute: Value(notification.actionRoute),
              relatedEntityId: Value(notification.relatedEntityId),
              metadata: Value(
                notification.metadata != null
                    ? jsonEncode(notification.metadata)
                    : null,
              ),
            ),
          );
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure());
    }
  }

  @override
  Future<Either<Failure, void>> markAsRead(String notificationId) async {
    try {
      await (database.update(database.notifications)
            ..where((t) => t.id.equals(notificationId)))
          .write(
        NotificationsCompanion(
          isRead: const Value(true),
          readAt: Value(DateTime.now()),
        ),
      );
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure());
    }
  }

  @override
  Future<Either<Failure, void>> markAllAsRead(String userId) async {
    try {
      await (database.update(database.notifications)
            ..where((t) => t.userId.equals(userId) & t.isRead.equals(false)))
          .write(
        NotificationsCompanion(
          isRead: const Value(true),
          readAt: Value(DateTime.now()),
        ),
      );
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure());
    }
  }

  @override
  Future<Either<Failure, void>> deleteNotification(String notificationId) async {
    try {
      await (database.delete(database.notifications)
            ..where((t) => t.id.equals(notificationId)))
          .go();
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure());
    }
  }

  @override
  Future<Either<Failure, void>> deleteOldNotifications(
    String userId,
    int daysOld,
  ) async {
    try {
      final cutoffDate = DateTime.now().subtract(Duration(days: daysOld));
      await (database.delete(database.notifications)
            ..where(
              (t) =>
                  t.userId.equals(userId) &
                  t.createdAt.isSmallerThanValue(cutoffDate) &
                  t.isRead.equals(true),
            ))
          .go();
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure());
    }
  }

  @override
  Future<Either<Failure, bool>> existsForEntityToday(
    String userId,
    String relatedEntityId,
    NotificationType type,
  ) async {
    try {
      final today = DateTime.now();
      final startOfDay = DateTime(today.year, today.month, today.day);
      final endOfDay = startOfDay.add(const Duration(days: 1));

      final query = database.select(database.notifications)
        ..where(
          (t) =>
              t.userId.equals(userId) &
              t.relatedEntityId.equals(relatedEntityId) &
              t.type.equals(type.name) &
              t.createdAt.isBiggerOrEqualValue(startOfDay) &
              t.createdAt.isSmallerThanValue(endOfDay),
        );

      final results = await query.get();
      return Right(results.isNotEmpty);
    } catch (e) {
      return Left(DatabaseFailure());
    }
  }

  AppNotification _mapToEntity(NotificationData data) {
    return AppNotification(
      id: data.id,
      userId: data.userId,
      type: NotificationType.values.firstWhere(
        (t) => t.name == data.type,
        orElse: () => NotificationType.system,
      ),
      priority: NotificationPriority.values.firstWhere(
        (p) => p.name == data.priority,
        orElse: () => NotificationPriority.medium,
      ),
      title: data.title,
      message: data.message,
      createdAt: data.createdAt,
      readAt: data.readAt,
      isRead: data.isRead,
      actionRoute: data.actionRoute,
      relatedEntityId: data.relatedEntityId,
      metadata: data.metadata != null
          ? jsonDecode(data.metadata!) as Map<String, dynamic>
          : null,
    );
  }
}
