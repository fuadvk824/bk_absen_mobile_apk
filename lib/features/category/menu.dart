import 'package:bk_absen/features/category/payroll.dart';
import 'package:bk_absen/features/leave/presentation/leave_screen.dart';
import 'package:bk_absen/features/letter/presentation/letter_screen.dart';
import 'package:bk_absen/features/letter/provider/letter_provider.dart';
import 'package:bk_absen/features/offday/presentation/offday_screen.dart';
import 'package:bk_absen/features/overtime/presentation/overtime_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'package:bk_absen/utils/app_colors.dart';

class MenuItem {
  final String title;
  final IconData icon;
  final Widget page;

  const MenuItem({required this.title, required this.icon, required this.page});
}

class Menu extends ConsumerWidget {
  const Menu({super.key});

  static const List<MenuItem> menus = [
    MenuItem(
      title: "Lembur",
      icon: LucideIcons.clockPlus,
      page: OvertimeScreen(title: 'Lembur'),
    ),
    MenuItem(
      title: "Cuti",
      icon: LucideIcons.calendarX,
      page: LeaveScreen(title: 'Cuti'),
    ),
    MenuItem(
      title: "Jadwal Libur",
      icon: LucideIcons.calendarSync,
      page: OffdayScreen(title: 'Jadwal Libur'),
    ),
    MenuItem(
      title: "Surat",
      icon: LucideIcons.mailWarning,
      page: LetterScreen(title: 'SP'),
    ),

    MenuItem(
      title: "Payroll",
      icon: LucideIcons.receipt,
      page: Payroll(title: 'Payroll'),
    ),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 10),

            const Text(
              "Category",
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 20),
            ),

            Expanded(
              child: GridView.builder(
                itemCount: menus.length,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 16,
                ),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  childAspectRatio: 0.8,
                ),
                itemBuilder: (context, index) {
                  final menu = menus[index];

                  return InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => menu.page),
                      );
                    },
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Builder(
                          builder: (context) {
                            final unreadCount = menu.title == 'Surat'
                                ? ref.watch(letterProvider).unreadCount
                                : 0;

                            return Stack(
                              clipBehavior: Clip.none,
                              children: [
                                Container(
                                  height: 60,
                                  width: 60,
                                  decoration: BoxDecoration(
                                    color: AppColors.primary,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(
                                    menu.icon,
                                    color: Colors.white,
                                    size: 28,
                                  ),
                                ),

                                if (unreadCount > 0)
                                  Positioned(
                                    top: -9,
                                    right: -9,
                                    child: Container(
                                      constraints: const BoxConstraints(
                                        minWidth: 23,
                                        minHeight: 23,
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 5,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.red,
                                        borderRadius: BorderRadius.circular(20),
                                        border: Border.all(
                                          color: Colors.white,
                                          width: 2,
                                        ),
                                      ),
                                      alignment: Alignment.center,
                                      child: Text(
                                        unreadCount > 99
                                            ? '99+'
                                            : '$unreadCount',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            );
                          },
                        ),

                        const SizedBox(height: 8),

                        Text(
                          menu.title,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
