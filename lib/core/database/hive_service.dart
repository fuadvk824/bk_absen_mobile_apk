
import 'package:hive_ce_flutter/hive_flutter.dart';

import '../../offline/models/offline_attendance_model.dart';
import '../../offline/models/offline_sync_failure_model.dart';

class HiveService {
  static Future<void> init() async {
    await Hive.initFlutter();

    Hive.registerAdapter(OfflineAttendanceModelAdapter());
    Hive.registerAdapter(OfflineSyncFailureModelAdapter());

    await Hive.openBox<OfflineAttendanceModel>(
      "offline_attendance",
    );

    await Hive.openBox<OfflineSyncFailureModel>(
      "offline_sync_failures",
    );
  }
}
