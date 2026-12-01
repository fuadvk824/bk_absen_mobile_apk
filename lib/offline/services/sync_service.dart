import 'dart:io';

import 'package:bk_absen/core/network/dio_client.dart';
import 'package:bk_absen/core/network/server_checker.dart';
import 'package:bk_absen/core/storage/cache_service.dart';
import 'package:bk_absen/features/home/data/attendance_repository.dart';
import 'package:bk_absen/offline/models/offline_sync_failure_model.dart';
import 'package:bk_absen/offline/repository/offline_repository.dart';
import 'package:bk_absen/offline/repository/offline_sync_failure_repository.dart';
import 'package:dio/dio.dart';
import 'package:uuid/uuid.dart';

class SyncService {
  static bool _syncing = false;
  final OfflineRepository repo = OfflineRepository();
  final AttendanceRepository attendanceRepo = AttendanceRepository();
  final OfflineSyncFailureRepository failureRepo =
      OfflineSyncFailureRepository();
  final Uuid uuid = const Uuid();

  Future<void> _recordFailure(dynamic item, DioException error) async {
    if (item.clientEventId == null || item.clientEventId!.isEmpty) {
      item.clientEventId = uuid.v4();
      await item.save();
    }

    await failureRepo.save(
      OfflineSyncFailureModel(
        reportId: uuid.v4(),
        clientEventId: item.clientEventId!,
        attendanceType: item.type,
        attendanceAt: item.createdAt,
        errorStage: 'upload_attendance',
        httpStatus: error.response?.statusCode,
        errorCode: error.response?.data is Map
            ? error.response?.data['code']?.toString()
            : null,
        errorMessage: error.message ?? 'Gagal sinkronisasi absensi',
        attemptNumber: item.retryCount,
        createdAt: DateTime.now(),
      ),
    );
  }

  Future<void> _uploadPendingFailureLogs() async {
    try {
      final logs = await failureRepo.getPending();

      for (final log in logs) {
        try {
          await DioClient.dio.post(
            '/attendance-sync-logs',
            data: {
              'report_id': log.reportId,
              'client_event_id': log.clientEventId,
              'attendance_type': log.attendanceType,
              'attendance_at': log.attendanceAt?.toUtc().toIso8601String(),
              'error_stage': log.errorStage,
              'http_status': log.httpStatus,
              'error_code': log.errorCode,
              'error_message': log.errorMessage,
              'attempt_number': log.attemptNumber,
              'app_version': log.appVersion,
              'device_info': log.deviceInfo,
              'metadata': log.metadata,
            },
          );

          await failureRepo.delete(log.key);
        } on DioException catch (e) {
          print('Gagal upload sync log: ${e.message}');
          break;
        } catch (e) {
          break;
        }
      }
    } catch (e) {
      // Kegagalan membaca Hive tidak boleh
      // menghentikan sinkronisasi absensi.
    }
  }

  Future<bool> syncPending() async {
    if (_syncing) {
      return false;
    }

    _syncing = true;
    try {
      final alive = await ServerChecker.isAlive();

      if (!alive) {
        return false;
      }

      await _uploadPendingFailureLogs();
      final pending = await repo.getPending();

      if (pending.isEmpty) {
        return false;
      }

      pending.sort((a, b) => a.createdAt.compareTo(b.createdAt));

      for (final item in pending) {
        try {
          if (item.type == "checkin") {
            await attendanceRepo.checkIn(
              employeeId: item.employeeId,
              imagePath: item.imagePath,
              lat: item.latitude,
              lng: item.longitude,
              distance: item.distance,
              locationStatus: item.locationStatus,
              lateReason: item.lateReason,
              lateProof:
                  item.lateProofPath == null || item.lateProofPath!.isEmpty
                  ? null
                  : File(item.lateProofPath!),
              checkinAt: item.createdAt,
            );
          } else if (item.type == "checkout") {
            await attendanceRepo.checkOut(
              employeeId: item.employeeId,
              imagePath: item.imagePath,
              lat: item.latitude,
              lng: item.longitude,
              distance: item.distance,
              locationStatus: item.locationStatus,
              earlyReason: item.earlyReason,
              checkoutAt: item.createdAt,
            );
          } else {
            return false;
          }

          await repo.delete(item.key);
        } on DioException catch (e) {
          final statusCode = e.response?.statusCode;

          if (item.type == "checkin" &&
              statusCode == 400 &&
              e.response?.data is Map &&
              e.response?.data['message'] == 'Sudah checkin hari ini') {
            await repo.delete(item.key);
            continue;
          }

          item.retryCount++;
          await item.save();
          await _recordFailure(item, e);

          if (statusCode != null) {
            break;
          }
          return false;
        } catch (e) {
          return false;
        }
      }
      await _uploadPendingFailureLogs();
      final remaining = await repo.countPending();

      if (remaining == 0) {
        await CacheService.delete("attendance_today");
        return true;
      }

      return false;
    } catch (e) {
      return false;
    } finally {
      _syncing = false;
    }
  }
}
