import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/financial_entities.dart';
import '../bloc/notification/notification_bloc.dart';
import '../bloc/notification/notification_event.dart';
import '../bloc/notification/notification_state.dart';

class NotificationBanner extends StatelessWidget {
  final String userId;
  final VoidCallback? onViewAll;

  const NotificationBanner({
    super.key,
    required this.userId,
    this.onViewAll,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NotificationBloc, NotificationState>(
      builder: (context, state) {
        if (state is NotificationsLoaded && state.unreadCount > 0) {
          final unread = state.unreadNotifications;
          if (unread.isEmpty) return const SizedBox.shrink();

          // Mostrar la notificación más importante (mayor prioridad)
          final topNotification = _getTopPriorityNotification(unread);

          return Padding(
            padding: const EdgeInsets.only(bottom: 24),
            child: _buildNotificationCard(context, topNotification, state.unreadCount),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }

  AppNotification _getTopPriorityNotification(List<AppNotification> notifications) {
    // Ordenar por prioridad (critical > high > medium > low)
    final sorted = List<AppNotification>.from(notifications)
      ..sort((a, b) => b.priority.index.compareTo(a.priority.index));
    return sorted.first;
  }

  Widget _buildNotificationCard(
    BuildContext context,
    AppNotification notification,
    int totalUnread,
  ) {
    final theme = Theme.of(context);
    final colors = _getNotificationColors(notification);

    return Container(
      decoration: BoxDecoration(
        color: colors.backgroundColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.borderColor),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _handleTap(context, notification),
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Icono
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: colors.iconColor.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    _getNotificationIcon(notification.type),
                    color: colors.iconColor,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                // Contenido
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              notification.title,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: theme.colorScheme.onSurface,
                                fontSize: 14,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (totalUnread > 1)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: colors.iconColor.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                '+${totalUnread - 1}',
                                style: TextStyle(
                                  color: colors.iconColor,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        notification.message,
                        style: TextStyle(
                          color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                          fontSize: 12,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                // Botón de marcar como leído
                IconButton(
                  onPressed: () => _markAsRead(context, notification),
                  icon: Icon(
                    Icons.check_circle_outline,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                    size: 20,
                  ),
                  tooltip: 'Marcar como leído',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _handleTap(BuildContext context, AppNotification notification) {
    _markAsRead(context, notification);
  }

  void _markAsRead(BuildContext context, AppNotification notification) {
    context.read<NotificationBloc>().add(
      MarkNotificationAsRead(notification.id, userId),
    );
  }

  IconData _getNotificationIcon(NotificationType type) {
    switch (type) {
      case NotificationType.budgetWarning:
        return Icons.warning_amber_rounded;
      case NotificationType.budgetExceeded:
        return Icons.error_outline;
      case NotificationType.budgetOnTrack:
        return Icons.check_circle_outline;
      case NotificationType.goalAchieved:
        return Icons.emoji_events_outlined;
      case NotificationType.reminder:
        return Icons.alarm;
      case NotificationType.tip:
        return Icons.lightbulb_outline;
      case NotificationType.system:
        return Icons.info_outline;
    }
  }

  _NotificationColors _getNotificationColors(AppNotification notification) {
    switch (notification.priority) {
      case NotificationPriority.critical:
        return _NotificationColors(
          backgroundColor: Colors.red.withValues(alpha: 0.1),
          borderColor: Colors.red.withValues(alpha: 0.3),
          iconColor: Colors.redAccent,
        );
      case NotificationPriority.high:
        return _NotificationColors(
          backgroundColor: Colors.orange.withValues(alpha: 0.1),
          borderColor: Colors.orange.withValues(alpha: 0.3),
          iconColor: Colors.orangeAccent,
        );
      case NotificationPriority.medium:
        return _NotificationColors(
          backgroundColor: Colors.blue.withValues(alpha: 0.1),
          borderColor: Colors.blue.withValues(alpha: 0.3),
          iconColor: Colors.blueAccent,
        );
      case NotificationPriority.low:
        return _NotificationColors(
          backgroundColor: Colors.teal.withValues(alpha: 0.1),
          borderColor: Colors.teal.withValues(alpha: 0.3),
          iconColor: Colors.tealAccent,
        );
    }
  }
}

class _NotificationColors {
  final Color backgroundColor;
  final Color borderColor;
  final Color iconColor;

  _NotificationColors({
    required this.backgroundColor,
    required this.borderColor,
    required this.iconColor,
  });
}
