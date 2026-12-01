import 'package:bk_absen/model/notification_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bk_absen/features/notification/data/notification_repository.dart';

final notificationRepositoryProvider = Provider(
  (ref) => NotificationRepository(),
);

final notificationProvider =
    AsyncNotifierProvider<NotificationNotifier, List<NotificationItem>>(
      NotificationNotifier.new,
    );

final unreadCountProvider = FutureProvider<int>((ref) async {
  final repo = ref.read(notificationRepositoryProvider);

  return repo.unreadCount();
});

class NotificationNotifier extends AsyncNotifier<List<NotificationItem>> {
  late final repo = ref.read(notificationRepositoryProvider);

  @override
  Future<List<NotificationItem>> build() async {
    return fetch();
  }

  Future<List<NotificationItem>> fetch() async {
    return await repo.fetch();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();

    try {
      final data = await fetch();

      state = AsyncData(data);

      ref.invalidate(unreadCountProvider);
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }

  Future<void> markAsRead(int id) async {
    await repo.markAsRead(id);

    state.whenData((notifications) {
      state = AsyncData(
        notifications.map((item) {
          if (item.id == id) {
            return item.copyWith(readAt: DateTime.now(), isRead: true);
          }

          return item;
        }).toList(),
      );
    });

    ref.invalidate(unreadCountProvider);
  }

  Future<void> readAll() async {
    await repo.readAll();

    state.whenData((notifications) {
      state = AsyncData(
        notifications.map((item) {
          return item.copyWith(
            readAt: item.readAt ?? DateTime.now(),
            isRead: true,
          );
        }).toList(),
      );
    });

    ref.invalidate(unreadCountProvider);
  }
}
