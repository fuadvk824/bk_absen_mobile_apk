class NotificationItem {
  final int id;
  final int campaignId;
  final int employeeId;
  final DateTime? readAt;
  final DateTime? createdAt;
  final bool isRead;

  final NotificationCampaign? campaign;

  NotificationItem({
    required this.id,
    required this.campaignId,
    required this.employeeId,
    required this.readAt,
    required this.createdAt,
    required this.isRead,
    this.campaign,
  });

  factory NotificationItem.fromJson(Map<String, dynamic> json) {
    return NotificationItem(
      id: json['id'],
      campaignId: json['campaign_id'],
      employeeId: json['employee_id'],
      readAt: json['read_at'] != null
          ? DateTime.parse(json['read_at']).toLocal()
          : null,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at']).toLocal()
          : null,
      isRead: json['is_read'] ?? false,
      campaign: json['campaign'] != null
          ? NotificationCampaign.fromJson(json['campaign'])
          : null,
    );
  }

  NotificationItem copyWith({DateTime? readAt, bool? isRead}) {
    return NotificationItem(
      id: id,
      campaignId: campaignId,
      employeeId: employeeId,
      readAt: readAt ?? this.readAt,
      createdAt: createdAt,
      isRead: isRead ?? this.isRead,
      campaign: campaign,
    );
  }
}

class NotificationCampaign {
  final int id;
  final String title;
  final String message;
  final String category;
  final String priority;
  final DateTime? sentAt;

  NotificationCampaign({
    required this.id,
    required this.title,
    required this.message,
    required this.category,
    required this.priority,
    this.sentAt,
  });

  factory NotificationCampaign.fromJson(Map<String, dynamic> json) {
    return NotificationCampaign(
      id: json['id'],
      title: json['title'] ?? '',
      message: json['message'] ?? '',
      category: json['category'] ?? 'announcement',
      priority: json['priority'] ?? 'normal',
      sentAt: json['sent_at'] != null
          ? DateTime.parse(json['sent_at']).toLocal()
          : null,
    );
  }
}
