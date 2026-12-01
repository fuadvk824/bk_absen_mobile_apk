import 'package:bk_absen/app/app_router.dart';
import 'package:bk_absen/core/database/hive_service.dart';
import 'package:bk_absen/core/network/connectivity_service.dart';
import 'package:bk_absen/offline/services/sync_service.dart';
import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/network/dio_client.dart';
import 'core/storage/cache_service.dart';
import 'core/storage/token_manager.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await initializeDateFormatting('id_ID', null);
  await dotenv.load(fileName: ".env");
  await CacheService.init();
  await TokenManager.init();

  await HiveService.init();

  DioClient.init();
  final syncService = SyncService();
  final connectivity = ConnectivityService();

  connectivity.listen(() async {
    await syncService.syncPending();
  });

  runApp(const ProviderScope(child: MyApp()));
}


class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Absensi App',
      theme: ThemeData(primarySwatch: Colors.blue),
      debugShowCheckedModeBanner: false,
      home: const AppRouter(),
    );
  }
}
