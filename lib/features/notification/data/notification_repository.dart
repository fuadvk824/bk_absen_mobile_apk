
import 'package:bk_absen/core/network/dio_client.dart';
import 'package:bk_absen/model/notification_model.dart';
import 'package:dio/dio.dart';

class NotificationPageResult {
  final List<NotificationItem> items;
  final int currentPage;
  final int lastPage;

  const NotificationPageResult({
    required this.items,
    required this.currentPage,
    required this.lastPage,
  });

  bool get hasMore => currentPage < lastPage;
}

class NotificationRepository {
  Future<NotificationPageResult> fetch({
    int page = 1,
    int perPage = 15,
  }) async {
    try {
      final res = await DioClient.dio.get(
        '/notifications',
        queryParameters: {
          'page': page,
          'perPage': perPage,
        },
      );

      final List data = res.data['data'];
      final meta = res.data['meta'];

      return NotificationPageResult(
        items: data
            .map(
              (item) => NotificationItem.fromJson(
                item as Map<String, dynamic>,
              ),
            )
            .toList(),
        currentPage: meta['current_page'] ?? page,
        lastPage: meta['last_page'] ?? page,
      );
    } on DioException catch (e) {
      _handleError(e);
    }
  }

  Future<int> unreadCount() async {
    try {
      final res = await DioClient.dio.get('/notifications/unread-count');

      return res.data['unread_count'] ?? 0;
    } on DioException catch (e) {
      _handleError(e);
    }
  }

  Future<void> markAsRead(int id) async {
    try {
      await DioClient.dio.patch('/notifications/$id/read');
    } on DioException catch (e) {
      _handleError(e);
    }
  }

  Future<int> readAll() async {
    try {
      final res = await DioClient.dio.patch('/notifications/read-all');

      return res.data['updated_count'] ?? 0;
    } on DioException catch (e) {
      _handleError(e);
    }
  }

  Never _handleError(DioException e) {
    if (e.type == DioExceptionType.connectionError ||
        e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.sendTimeout) {
      throw Exception(
        'Tidak dapat terhubung ke server. '
        'Periksa koneksi internet.',
      );
    }

    if (e.response?.statusCode == 401) {
      throw Exception('Sesi login tidak valid. Silakan login kembali.');
    }

    throw Exception('Terjadi kesalahan saat memproses notifikasi.');
  }
}
