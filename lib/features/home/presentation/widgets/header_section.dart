import 'package:bk_absen/features/notification/presentation/notification_screen.dart';
import 'package:bk_absen/features/notification/provider/notification_provider.dart';
import 'package:bk_absen/model/user_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class HeaderSection extends ConsumerWidget {
  final UserModel user;

  const HeaderSection({super.key, required this.user});

  String _shortenName(String? name, double maxWidth) {
    if (name == null || name.trim().isEmpty) {
      return '-';
    }

    final parts = name.trim().split(RegExp(r'\s+'));

    if (parts.length <= 2) {
      return name.trim();
    }

    final fullName = parts.join(' ');

    final painter = TextPainter(
      text: TextSpan(
        text: fullName,
        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
      ),
      maxLines: 1,
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: maxWidth);
    if (!painter.didExceedMaxLines) {
      return fullName;
    }

    final result = <String>[parts[0], parts[1]];

    for (int i = 2; i < parts.length; i++) {
      final candidate = [...result, '${parts[i][0].toUpperCase()}.'].join(' ');

      final candidatePainter = TextPainter(
        text: TextSpan(
          text: candidate,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        maxLines: 1,
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: maxWidth);

      if (candidatePainter.didExceedMaxLines) {
        break;
      }

      result.add('${parts[i][0].toUpperCase()}.');
    }

    return result.join(' ');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unreadAsync = ref.watch(unreadCountProvider);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Row(
              children: [
                CircleAvatar(
                  radius: 27,
                  backgroundImage: AssetImage(
                    user.jenisKelamin == 'L'
                        ? "assets/images/profile_L.png"
                        : "assets/images/profile_P.png",
                  ),
                ),
                const SizedBox(width: 10),

                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final displayName = _shortenName(
                        user.name,
                        constraints.maxWidth,
                      );

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            displayName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            user.department ?? "-",
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 12),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 10),

          unreadAsync.when(
            loading: () => _notificationButton(context, ref, 0),
            error: (error, stack) => _notificationButton(context, ref, 0),
            data: (count) => _notificationButton(context, ref, count),
          ),
        ],
      ),
    );
  }

  Widget _notificationButton(BuildContext context, WidgetRef ref, int count) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        IconButton(
          onPressed: () {
            ref.read(notificationProvider.notifier).refresh();

            ref.invalidate(unreadCountProvider);
            showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
              builder: (context) {
                return SizedBox(
                  height: MediaQuery.of(context).size.height * 0.85,
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(20),
                    ),
                    child: const NotificationScreen(),
                  ),
                );
              },
            );
          },
          icon: const Icon(Icons.notifications_outlined, size: 27),
        ),

        if (count > 0)
          Positioned(
            right: 5,
            top: 3,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(20),
              ),
              constraints: const BoxConstraints(minWidth: 17, minHeight: 17),
              child: Text(
                count > 99 ? '99+' : '$count',
                textAlign: TextAlign.center,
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
  }
}
 