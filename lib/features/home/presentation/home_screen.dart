import 'package:bk_absen/core/network/server_checker.dart';
import 'package:bk_absen/features/home/provider/attendance_provider.dart';
import 'package:bk_absen/offline/models/offline_attendance_model.dart';
import 'package:bk_absen/offline/provider/sync_provider.dart';
import 'package:bk_absen/utils/app_colors.dart';
import 'package:bk_absen/utils/sync_dialog.dart';
import 'package:bk_absen/utils/toast_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';

import 'check_in_out_screen.dart';
import 'widgets/action_button_section.dart';
import 'widgets/header_section.dart';
import 'widgets/info_section.dart';
import 'widgets/time_section.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with WidgetsBindingObserver {
  bool isPreparing = false;
  bool _serverAvailable = false;
  bool _isRefreshing = false;
  bool _checkingServer = false;
  bool _isRefreshDialogDismissed = false;
  bool _isHolidayReminderDismissed = false;


  late final Box<OfflineAttendanceModel> _offlineBox;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addObserver(this);

    _offlineBox = Hive.box<OfflineAttendanceModel>('offline_attendance');

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      await _refreshConnectionState();

      if (!mounted) return;
      await ref.read(syncManagerProvider).sync();

      if (!mounted) return;
      await _refreshConnectionState();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) async {
    if (state == AppLifecycleState.resumed) {
      await _refreshConnectionState();

      if (!mounted) return;
      await ref.read(syncManagerProvider).sync();

      if (!mounted) return;
      await _refreshConnectionState();
    }
  }

  Future<void> _refreshConnectionState() async {
    if (_checkingServer) return;

    _checkingServer = true;

    try {
      final alive = await ServerChecker.isAlive();

      if (!mounted) return;

      setState(() {
        _serverAvailable = alive;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _serverAvailable = false;
      });
    } finally {
      _checkingServer = false;
    }
  }

  bool _shouldShowRefreshBanner(Box<OfflineAttendanceModel> box) {
    return box.isNotEmpty && _serverAvailable;
  }

  bool _shouldShowHolidayReminder() {
    final day = DateTime.now().day;

    return day >= 21 && day <= 24;
  }

  Future<void> _handleActionTap() async {
    final notifier = ref.read(attendanceProvider.notifier);
    final state = ref.read(attendanceProvider);

    if (isPreparing) return;

    if (state.attendance?.isOff == true) {
      ToastHelper.warning(context, message: 'Hari ini libur');
      return;
    }

    if (state.attendance?.hasShift == false) {
      ToastHelper.warning(context, message: 'Tidak ada shift hari ini');
      return;
    }

    setState(() {
      isPreparing = true;
    });

    try {
      await Future.wait([Future.delayed(const Duration(milliseconds: 800))]);

      if (!mounted) return;
      final savedOffline = await Navigator.push<bool>(
        context,
        MaterialPageRoute(builder: (_) => const CheckInOutScreen()),
      );

      if (!mounted) return;
      await notifier.load();

      if (!mounted) return;

      if (savedOffline == true) {
        _showOfflineSavedDialog();
      }
    } catch (e) {
      if (mounted) {
        ToastHelper.error(context, message: 'Terjadi kesalahan: $e');
      }
    } finally {
      if (mounted) {
        setState(() {
          isPreparing = false;
        });
      }
    }
  }

  Future<void> _handleRefresh() async {
    if (_isRefreshing) return;

    setState(() {
      _isRefreshing = true;
    });

    try {
      await _refreshConnectionState();

      if (!mounted) return;
      await ref.read(syncManagerProvider).sync();

      if (!mounted) return;
      await _refreshConnectionState();

      if (!mounted) return;
      await ref.read(attendanceProvider.notifier).load();
    } catch (e) {
      if (mounted) {
        ToastHelper.error(context, message: 'Gagal melakukan sinkronisasi: $e');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isRefreshing = false;
        });
      }
    }
  }

  void _showOfflineSavedDialog() {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withValues(alpha: 0.55),
      builder: (_) => const SyncDialog(
        title: 'Absensi Belum Terkirim',
        description:
            'Absensi Anda berhasil disimpan, tetapi belum '
            'berhasil dikirim ke server dan belum tercatat oleh HRD. '
            'Hal ini dapat terjadi karena server tidak dapat '
            'diakses atau koneksi internet kurang stabil.\n\n'
            'Data absensi tetap tersimpan di perangkat '
            'sehingga Anda tidak perlu melakukan absensi ulang. '
            'Pastikan penyimpanan internal HP Anda memiliki '
            'ruang yang cukup dan tidak penuh agar bisa tersimpan dimenu Queue.',
        infoTitle: 'Informasi Sinkronisasi',
        infoDescription:
            'Periksa data absensi yang belum terkirim '
            'melalui menu Queue dan lakukan sinkronisasi '
            'kembali saat koneksi dan server tersedia.',
      ),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);

    final bottomSafe = mediaQuery.padding.bottom;
    final screenHeight = mediaQuery.size.height;

    final state = ref.watch(attendanceProvider);
    final notifier = ref.read(attendanceProvider.notifier);

    final isOff = state.attendance?.isOff ?? false;
    final hasShift = state.attendance?.hasShift ?? true;

    final date = DateFormat(
      'EEEE, dd MMMM yyyy',
      'id_ID',
    ).format(DateTime.now());

    final responsiveTopSpace = (screenHeight * 0.025).clamp(12.0, 24.0);

    if (state.isLoading) {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: SizedBox(
          height: screenHeight,
          child: const Center(child: CircularProgressIndicator()),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,

      body: ValueListenableBuilder<Box<OfflineAttendanceModel>>(
        valueListenable: _offlineBox.listenable(),
        builder: (context, box, _) {
          // final showHolidayReminder =
          //     _shouldShowHolidayReminder() && !_isHolidayReminderDismissed;
          final showHolidayReminder =
              _shouldShowHolidayReminder() && !_isHolidayReminderDismissed;

          // final showRefreshDialog =
          //     !_isRefreshDialogDismissed && !showHolidayReminder;
          final showRefreshDialog =
              _shouldShowRefreshBanner(box) &&
              !_isRefreshDialogDismissed &&
              !showHolidayReminder;
          
          return Stack(
            children: [
              SafeArea(
                bottom: false,
                child: RefreshIndicator(
                  onRefresh: _handleRefresh,
                  child: CustomScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    slivers: [
                      SliverToBoxAdapter(
                        child: HeaderSection(
                          user: state.user,
                          onRefresh: _handleRefresh,
                          isRefreshing: _isRefreshing,
                        ),
                      ),

                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: Padding(
                          padding: EdgeInsets.only(
                            top: responsiveTopSpace,
                            bottom: bottomSafe + 30,
                          ),
                          child: Column(
                            children: [
                              TimeSection(
                                time: notifier.getShiftTime(),
                                date: date,
                              ),

                              const Spacer(),

                              ActionButtonSection(
                                label: notifier.getButton(),
                                isLoading: isPreparing,
                                onTap: (isOff || !hasShift)
                                    ? null
                                    : _handleActionTap,
                              ),

                              const Spacer(),

                              InfoSection(attendance: state.attendance),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              if (showRefreshDialog) ...[
                Positioned.fill(
                  child: Container(color: Colors.black.withValues(alpha: 0.55)),
                ),

                Positioned.fill(
                  child: SyncDialog(
                    title: 'Sinkronisasi Diperlukan',
                    description:
                        'Absensi Anda sebelumnya tersimpan di perangkat ini '
                        'karena server sedang tidak dapat diakses.\n\n'
                        'Saat ini koneksi ke server sudah kembali. '
                        'Silakan lakukan sinkronisasi agar data absensi '
                        'Anda terkirim ke server dan terbaca oleh HRD.',
                    infoTitle: 'Informasi Data Absensi',
                    infoDescription:
                        'Silakan periksa menu Queue untuk mengetahui '
                        'apakah masih ada data absensi yang tersimpan '
                        'di perangkat dan belum terkirim ke server.',
                    isRefreshing: _isRefreshing,
                    onClose: () {
                      setState(() {
                        _isRefreshDialogDismissed = true;
                      });
                    },
                    onRefresh: () async {
                      await _handleRefresh();

                      if (!mounted) return;

                      setState(() {
                        _isRefreshDialogDismissed = true;
                      });
                    },
                  ),
                ),
              ],
              if (showHolidayReminder) ...[
                Positioned.fill(
                  child: Container(color: Colors.black.withValues(alpha: 0.55)),
                ),

                Positioned.fill(
                  child: SyncDialog(
                    title: 'Pengingat Pengajuan Hari Libur',
                    description:
                        'Kami mengingatkan Anda untuk segera '
                        'melakukan pengajuan hari libur melalui '
                        'menu Kategori pada bagian Jadwal Libur.\n\n'
                        'Pastikan pengajuan hari libur Anda sudah '
                        'dilakukan sebelum batas waktu yang ditentukan.',
                    infoTitle: 'Batas Waktu Pengajuan',
                    infoDescription:
                        'Pengajuan hari libur paling lambat dilakukan '
                        'pada tanggal 24 setiap bulannya.\n\n'
                        'Mohon segera lakukan pengajuan agar jadwal '
                        'hari libur Anda dapat diproses tepat waktu.',
                    onClose: () {
                      setState(() {
                        _isHolidayReminderDismissed = true;
                      });
                    },
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}
