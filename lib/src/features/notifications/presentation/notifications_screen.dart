import 'package:flutter/material.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/widgets/app_bottom_nav.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const background = Color(0xFFF1F4F2);
    const primary = Color(0xFF005245);
    const onSurfaceVariant = Color(0xFF3F4946);

    final l10n = context.l10n;
    final items = _sampleNotifications(l10n);
    final unreadCount = items.where((item) => item.isUnread).length;

    return Scaffold(
      backgroundColor: background,
      body: Column(
        children: [
          _TopBar(
            onBack: () => Navigator.of(context).maybePop(),
            onMarkAllRead: () {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(l10n.markAllReadDone)));
            },
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 110),
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: primary,
                        borderRadius: BorderRadius.circular(999),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x22005245),
                            blurRadius: 12,
                            offset: Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Text(
                        l10n.notificationsCountLabel(unreadCount),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    const Spacer(),
                    const Icon(
                      Icons.history,
                      color: onSurfaceVariant,
                      size: 17,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      l10n.last24Hours,
                      style: TextStyle(
                        color: onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                if (items.isEmpty)
                  const _EmptyState()
                else
                  ...items.map((item) => _NotificationCard(item: item)),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: AppBottomNav(
        selectedIndex: -1,
        onTabTap: (index) {
          Navigator.of(context).popUntil((r) => r.isFirst);
        },
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.onBack, required this.onMarkAllRead});

  final VoidCallback onBack;
  final VoidCallback onMarkAllRead;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final topPadding = MediaQuery.paddingOf(context).top;
    return Container(
      padding: EdgeInsets.fromLTRB(16, topPadding + 8, 16, 12),
      decoration: BoxDecoration(
        color: const Color(0xE6005245),
        boxShadow: const [
          BoxShadow(
            color: Color(0x13000000),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: onBack,
            style: IconButton.styleFrom(
              backgroundColor: const Color(0x1FFFFFFF),
              foregroundColor: const Color(0xFFF8FAFC),
            ),
            icon: const Icon(Icons.arrow_back),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              l10n.notificationsTitle,
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 21,
              ),
            ),
          ),
          TextButton(
            onPressed: onMarkAllRead,
            child: Text(
              l10n.markAllRead,
              style: TextStyle(
                color: Color(0xFFD1FAE5),
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({required this.item});

  final _NotificationItem item;

  @override
  Widget build(BuildContext context) {
    final colors = _typeColors(item.type);
    final cardColor = item.isUnread
        ? const Color(0x33A6F1DE)
        : const Color(0xFFFFFFFF);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0x1A005245)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(color: colors.bg, shape: BoxShape.circle),
            child: Icon(colors.icon, color: colors.fg),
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
                        item.title,
                        style: TextStyle(
                          color: const Color(0xFF181C1C),
                          fontSize: 17,
                          fontWeight: item.isUnread
                              ? FontWeight.w800
                              : FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      item.timeLabel,
                      style: const TextStyle(
                        color: Color(0xFF3F4946),
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  item.body,
                  style: const TextStyle(
                    color: Color(0xFF3F4946),
                    fontSize: 13,
                    height: 1.45,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          if (item.isUnread)
            Container(
              width: 10,
              height: 10,
              margin: const EdgeInsets.only(top: 6),
              decoration: const BoxDecoration(
                color: Color(0xFF3B82F6),
                shape: BoxShape.circle,
              ),
            ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 80),
      child: Column(
        children: [
          Icon(Icons.notifications_none, size: 88, color: Color(0xFFBEC9C4)),
          SizedBox(height: 12),
          Text(
            l10n.noNewNotificationsTitle,
            style: TextStyle(
              color: Color(0xFF005245),
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 8),
          Text(
            l10n.noNewNotificationsSubtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Color(0xFF3F4946),
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

_NotificationTypeColors _typeColors(_NotificationType type) {
  switch (type) {
    case _NotificationType.success:
      return const _NotificationTypeColors(
        icon: Icons.check_circle,
        bg: Color(0xFFDCFCE7),
        fg: Color(0xFF16A34A),
      );
    case _NotificationType.warning:
      return const _NotificationTypeColors(
        icon: Icons.notifications_active,
        bg: Color(0xFFFEF3C7),
        fg: Color(0xFFD97706),
      );
    case _NotificationType.error:
      return const _NotificationTypeColors(
        icon: Icons.cancel,
        bg: Color(0xFFFEE2E2),
        fg: Color(0xFFDC2626),
      );
    case _NotificationType.info:
      return const _NotificationTypeColors(
        icon: Icons.schedule,
        bg: Color(0xFFDBEAFE),
        fg: Color(0xFF2563EB),
      );
    case _NotificationType.profile:
      return const _NotificationTypeColors(
        icon: Icons.person_pin,
        bg: Color(0xFFF3E8FF),
        fg: Color(0xFF9333EA),
      );
  }
}

class _NotificationTypeColors {
  const _NotificationTypeColors({
    required this.icon,
    required this.bg,
    required this.fg,
  });

  final IconData icon;
  final Color bg;
  final Color fg;
}

enum _NotificationType { success, info, error, warning, profile }

class _NotificationItem {
  const _NotificationItem({
    required this.title,
    required this.body,
    required this.timeLabel,
    required this.type,
    required this.isUnread,
  });

  final String title;
  final String body;
  final String timeLabel;
  final _NotificationType type;
  final bool isUnread;
}

List<_NotificationItem> _sampleNotifications(AppLocalizations l10n) {
  final isArabic = l10n.locale.languageCode.toLowerCase() == 'ar';
  return [
    _NotificationItem(
      title: isArabic ? 'تم قبول طلب الإجازة' : 'Leave request approved',
      body: isArabic
          ? 'تمت الموافقة على طلب الإجازة السنوية رقم #REF-8842 بنجاح من قبل مدير القسم.'
          : 'Your annual leave request #REF-8842 was approved by your manager.',
      timeLabel: isArabic ? 'منذ ٢ ساعة' : '2h ago',
      type: _NotificationType.success,
      isUnread: true,
    ),
    _NotificationItem(
      title: isArabic ? 'تذكير بتسجيل الحضور' : 'Attendance reminder',
      body: isArabic
          ? 'لم يتم تسجيل حضورك للفترة الصباحية اليوم. يرجى المسح الضوئي لرمز التحقق.'
          : 'Your morning attendance is not recorded yet. Please scan the verification code.',
      timeLabel: isArabic ? 'منذ ٤ ساعة' : '4h ago',
      type: _NotificationType.info,
      isUnread: true,
    ),
    _NotificationItem(
      title: isArabic ? 'تم رفض طلب التصريح' : 'Permit request rejected',
      body: isArabic
          ? 'نأسف، تم رفض طلب تصريح الخروج رقم #EXT-112 لمخالفته سياسة العمل الميداني.'
          : 'Your exit permit #EXT-112 was rejected due to field policy rules.',
      timeLabel: isArabic ? 'أمس' : 'Yesterday',
      type: _NotificationType.error,
      isUnread: false,
    ),
    _NotificationItem(
      title: isArabic ? 'تحديث النظام القادم' : 'Upcoming system maintenance',
      body: isArabic
          ? 'سيتم إيقاف النظام للصيانة الدورية يوم الجمعة القادم من الساعة ١٢ صباحاً.'
          : 'Scheduled maintenance is planned next Friday starting at 12:00 AM.',
      timeLabel: isArabic ? 'منذ ٦ ساعة' : '6h ago',
      type: _NotificationType.warning,
      isUnread: true,
    ),
    _NotificationItem(
      title: isArabic
          ? 'تحديث بيانات الملف الشخصي'
          : 'Profile contact details updated',
      body: isArabic
          ? 'تم تحديث بيانات الاتصال بنجاح. يرجى التحقق من رقم الجوال الجديد.'
          : 'Your contact details were updated successfully. Please review your new mobile number.',
      timeLabel: isArabic ? 'قبل ٢ يوم' : '2 days ago',
      type: _NotificationType.profile,
      isUnread: false,
    ),
  ];
}
