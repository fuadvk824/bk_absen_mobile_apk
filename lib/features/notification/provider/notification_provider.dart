
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bk_absen/model/notification_model.dart';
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

final notificationLoadingMoreProvider = StateProvider<bool>((ref) => false);

final notificationHasMoreProvider = StateProvider<bool>((ref) => true);

class NotificationNotifier extends AsyncNotifier<List<NotificationItem>> {
  late final repo = ref.read(notificationRepositoryProvider);

  int _currentPage = 1;
  int _lastPage = 1;
  final int _perPage = 15;

  @override
  Future<List<NotificationItem>> build() async {
    final result = await repo.fetch(
      page: 1,
      perPage: _perPage,
    );

    _currentPage = result.currentPage;
    _lastPage = result.lastPage;

    return result.items;
  }

  Future<void> refresh() async {
    state = const AsyncLoading();

    ref.read(notificationLoadingMoreProvider.notifier).state = false;

    try {
      final result = await repo.fetch(
        page: 1,
        perPage: _perPage,
      );

      _currentPage = result.currentPage;
      _lastPage = result.lastPage;

      state = AsyncData(result.items);

      ref.read(notificationHasMoreProvider.notifier).state =
          result.hasMore;

      ref.invalidate(unreadCountProvider);
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }

  Future<void> loadMore() async {
    if (ref.read(notificationLoadingMoreProvider) ||
        !ref.read(notificationHasMoreProvider)) {
      return;
    }

    final currentData = state.valueOrNull;

    if (currentData == null || currentData.isEmpty) return;

    if (_currentPage >= _lastPage) {
      ref.read(notificationHasMoreProvider.notifier).state = false;
      return;
    }

    ref.read(notificationLoadingMoreProvider.notifier).state = true;

    try {
      final nextPage = _currentPage + 1;

      final result = await repo.fetch(
        page: nextPage,
        perPage: _perPage,
      );

      final existingIds = currentData.map((item) => item.id).toSet();

      final newItems = result.items
          .where((item) => !existingIds.contains(item.id))
          .toList();

      state = AsyncData([
        ...currentData,
        ...newItems,
      ]);

      _currentPage = result.currentPage;
      _lastPage = result.lastPage;

      ref.read(notificationHasMoreProvider.notifier).state =
          result.hasMore;
    } catch (e) {
      // Data halaman sebelumnya tetap ditampilkan.
      // Pengguna bisa mencoba scroll lagi.
    } finally {
      ref.read(notificationLoadingMoreProvider.notifier).state = false;
    }
  }

  Future<void> markAsRead(int id) async {
    await repo.markAsRead(id);

    state.whenData((notifications) {
      state = AsyncData(
        notifications.map((item) {
          if (item.id == id) {
            return item.copyWith(
              readAt: DateTime.now(),
              isRead: true,
            );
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
