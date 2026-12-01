import 'package:bk_absen/core/network/dio_client.dart';
import 'package:bk_absen/model/notification_model.dart';
import 'package:dio/dio.dart';

class NotificationRepository {
  Future<List<NotificationItem>> fetch({int perPage = 50}) async {
    try {
      final res = await DioClient.dio.get(
        '/notifications',
        queryParameters: {'perPage': perPage},
      );

      final List data = res.data['data'];

      return data
          .map(
            (item) => NotificationItem.fromJson(item as Map<String, dynamic>),
          )
          .toList();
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
