import 'package:bk_absen/model/notification_model.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class NotificationItemWidget extends StatefulWidget {
  final NotificationItem notification;
  final VoidCallback onTap;
  final VoidCallback? onNavigate;

  const NotificationItemWidget({
    super.key,
    required this.notification,
    required this.onTap,
    this.onNavigate,
  });

  @override
  State<NotificationItemWidget> createState() => _NotificationItemWidgetState();
}

class _NotificationItemWidgetState extends State<NotificationItemWidget> {
  bool _isExpanded = false;

  IconData get categoryIcon {
    switch (widget.notification.campaign?.category) {
      case 'announcement':
        return LucideIcons.megaphone;
      case 'sp':
        return LucideIcons.triangleAlert;
      default:
        return LucideIcons.bell;
    }
  }

  Color get priorityColor {
    switch (widget.notification.campaign?.priority) {
      case 'urgent':
        return Colors.red;
      case 'high':
        return Colors.orange;
      case 'normal':
        return Colors.blue;
      case 'low':
        return Colors.grey;
      default:
        return Colors.black;
    }
  }

  String get timeAgo {
    final date = widget.notification.createdAt;

    if (date == null) return '';

    final difference = DateTime.now().difference(date);

    if (difference.inMinutes < 1) {
      return 'Baru saja';
    }

    if (difference.inHours < 1) {
      return '${difference.inMinutes} menit lalu';
    }

    if (difference.inDays < 1) {
      return '${difference.inHours} jam lalu';
    }

    if (difference.inDays < 7) {
      return '${difference.inDays} hari lalu';
    }

    return '${date.day}/${date.month}/${date.year}';
  }

  bool get isAnnouncement =>
      widget.notification.campaign?.category == 'announcement';

  String get actionLabel {
    switch (widget.notification.campaign?.category) {
      case 'leave':
        return 'Lihat Pengajuan';

      case 'overtime':
        return 'Lihat Lembur';
      case 'sp':
        return 'Lihat Detail SP';
      default:
        return 'Lihat Detail';
    }
  }

  String get navigationHint {
    switch (widget.notification.campaign?.category) {
      case 'leave':
        return 'Lihat pengajuan cuti';
      case 'overtime':
        return 'Lihat pengajuan lembur';
      case 'sp':
        return 'Lihat detail SP';
      default:
        return 'Lihat detail';
    }
  }

  Future<void> _handleTap() async {
    if (isAnnouncement) {
      setState(() {
        _isExpanded = !_isExpanded;
      });
    } else {
      widget.onNavigate?.call();
    }

    if (!widget.notification.isRead) {
      widget.onTap();
    }
  }

  @override
  Widget build(BuildContext context) {
    final notification = widget.notification;
    final campaign = notification.campaign;

    return InkWell(
      onTap: _handleTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: notification.isRead ? Colors.white : const Color(0xffeff6ff),
          border: const Border(bottom: BorderSide(color: Color(0xffeeeeee))),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: priorityColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(categoryIcon, color: priorityColor, size: 22),
            ),

            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          campaign?.title ?? 'Notifikasi',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: notification.isRead
                                ? FontWeight.w500
                                : FontWeight.bold,
                          ),
                        ),
                      ),
                      if (!notification.isRead)
                        Container(
                          width: 9,
                          height: 9,
                          decoration: BoxDecoration(
                            color: priorityColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),

                  const SizedBox(height: 6),

                  AnimatedSize(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeInOut,
                    child: Text(
                      campaign?.message ?? '',
                      maxLines: _isExpanded ? null : 2,
                      overflow: _isExpanded
                          ? TextOverflow.visible
                          : TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Colors.black54,
                        height: 1.4,
                      ),
                    ),
                  ),

                  const SizedBox(height: 8),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        timeAgo,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.grey,
                        ),
                      ),

                      if (isAnnouncement)
                        _buildExpandButton()
                      else
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              navigationHint,
                              style: TextStyle(
                                fontSize: 11,
                                color: priorityColor,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(width: 3),
                            Icon(
                              Icons.arrow_forward,
                              size: 14,
                              color: priorityColor,
                            ),
                          ],
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExpandButton() {
    return InkWell(
      onTap: () {
        setState(() {
          _isExpanded = !_isExpanded;
        });
      },
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            _isExpanded ? 'Lebih sedikit' : 'Selengkapnya',
            style: TextStyle(
              fontSize: 11,
              color: priorityColor,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 3),
          Icon(
            _isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
            size: 16,
            color: priorityColor,
          ),
        ],
      ),
    );
  }
}
