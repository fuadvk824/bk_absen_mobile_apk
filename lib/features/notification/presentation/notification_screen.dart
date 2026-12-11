import 'package:bk_absen/features/leave/presentation/leave_screen.dart';
import 'package:bk_absen/features/letter/presentation/letter_screen.dart';
import 'package:bk_absen/features/overtime/presentation/overtime_screen.dart';
import 'package:bk_absen/model/notification_model.dart';
import 'package:bk_absen/utils/toast_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'package:bk_absen/utils/app_colors.dart';

import '../provider/notification_provider.dart';
import 'widgets/notification_item.dart';

class NotificationScreen extends ConsumerStatefulWidget {
  const NotificationScreen({super.key});

  @override
  ConsumerState<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends ConsumerState<NotificationScreen> {
  late final ScrollController _scrollController;

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    if (_scrollController.position.extentAfter < 200) {
      ref.read(notificationProvider.notifier).loadMore();
    }
  }

  void _navigateToNotificationTarget(NotificationItem notification) {
    final category = notification.campaign?.category;

    switch (category) {
      case 'leave':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const LeaveScreen(title: 'Cuti')),
        );
        break;

      case 'letter':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const LetterScreen(title: 'SP')),
        );
        break;

      case 'overtime':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const OvertimeScreen(title: 'Lembur'),
          ),
        );
        break;

      default:
        ToastHelper.warning(context, message: 'Halaman tujuan belum tersedia.');
    }
  }

  @override
  void initState() {
    super.initState();

    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final asyncData = ref.watch(notificationProvider);
    final unreadAsync = ref.watch(unreadCountProvider);
    final isLoadingMore = ref.watch(notificationLoadingMoreProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(unreadAsync),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async {
                  await ref.read(notificationProvider.notifier).refresh();
                },
                child: asyncData.when(
                  loading: () => _buildLoading(context),
                  error: (error, stack) => _buildError(context),
                  data: (notifications) {
                    return _buildContent(context, notifications, isLoadingMore);
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(AsyncValue<int> unreadAsync) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Row(
        children: [
          const Icon(LucideIcons.bell, size: 24),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'Notifications',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
          ),
          unreadAsync.when(
            loading: () => const SizedBox.shrink(),
            error: (e, s) => const SizedBox.shrink(),
            data: (count) {
              if (count == 0) return const SizedBox.shrink();

              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: Colors.red,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '$count Unread',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildLoading(BuildContext context) {
    return ListView(
      controller: _scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        SizedBox(
          height: MediaQuery.of(context).size.height * 0.6,
          child: const Center(child: CircularProgressIndicator()),
        ),
      ],
    );
  }

  Widget _buildError(BuildContext context) {
    return ListView(
      controller: _scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        SizedBox(
          height: MediaQuery.of(context).size.height * 0.6,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    LucideIcons.cloudOff,
                    size: 60,
                    color: Colors.grey,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Tidak Dapat Mengambil Notifikasi',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Periksa koneksi internet, kemudian coba kembali.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: () {
                      ref.read(notificationProvider.notifier).refresh();
                    },
                    icon: const Icon(Icons.refresh),
                    label: const Text('Coba Lagi'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildContent(
    BuildContext context,
    List<NotificationItem> notifications,
    bool isLoadingMore,
  ) {
    if (notifications.isEmpty) {
      return ListView(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(
            height: MediaQuery.of(context).size.height * 0.6,
            child: const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(LucideIcons.bellRing, size: 55, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'Belum Ada Notifikasi',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Notifikasi terbaru akan muncul di sini.',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    }

    final itemCount = 1 + notifications.length + (isLoadingMore ? 1 : 0);

    return ListView.builder(
      controller: _scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: itemCount,
      itemBuilder: (context, index) {
        if (index == 0) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () async {
                  try {
                    await ref.read(notificationProvider.notifier).readAll();

                    if (!context.mounted) return;

                    ToastHelper.success(
                      context,
                      message: 'Semua notifikasi sudah dibaca.',
                    );
                  } catch (e) {
                    if (!context.mounted) return;

                    ToastHelper.error(context, message: e.toString());
                  }
                },
                child: const Text(
                  'Tandai semua dibaca',
                  style: TextStyle(fontSize: 12),
                ),
              ),
            ),
          );
        }

        final notificationIndex = index - 1;

        if (notificationIndex < notifications.length) {
          final notification = notifications[notificationIndex];

          return NotificationItemWidget(
            key: ValueKey(notification.id),
            notification: notification,

            onTap: () async {
              if (notification.isRead) return;

              try {
                await ref
                    .read(notificationProvider.notifier)
                    .markAsRead(notification.id);
              } catch (e) {
                if (!context.mounted) return;

                ToastHelper.error(context, message: e.toString());
              }
            },

            onNavigate: () {
              _navigateToNotificationTarget(notification);
            },
          );
        }

        return const Padding(
          padding: EdgeInsets.symmetric(vertical: 20),
          child: Center(child: CircularProgressIndicator()),
        );
      },
    );
  }
}
