import 'package:flutter/material.dart';

import '../../../core/localization/app_locale_mode.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/widgets/language_menu_button.dart';
import '../../../core/widgets/app_bottom_nav.dart';
import '../../attendance/models/attendance_today_status.dart';
import '../../attendance/presentation/attendance_details_screen.dart';
import '../../attendance/presentation/face_enrollment_screen.dart';
import '../../account/presentation/account_screen.dart';
import '../../notifications/presentation/notifications_screen.dart';
import '../../requests/presentation/requests_screen.dart';
import '../../tracking/presentation/tracking_screen.dart';
import '../../vehicles/models/vehicles_overview.dart';
import '../../vehicles/presentation/vehicles_screen.dart';
import '../models/dashboard_summary.dart';
import '../models/employee_tracking_summary.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.userName,
    required this.employeeBadge,
    this.userRole,
    required this.summary,
    required this.tracking,
    required this.isBusy,
    this.errorMessage,
    this.vehiclesOverview,
    required this.onLoadVehicles,
    required this.onLoadTracking,
    required this.todayAttendance,
    required this.onLoadTodayAttendance,
    required this.onCheckInWithCurrentLocation,
    required this.onCheckOutWithCurrentLocation,
    required this.onSyncCurrentLocation,
    required this.onRefresh,
    required this.onLogout,
    required this.onResetSetup,
    required this.localeMode,
    required this.onLocaleModeChanged,
    required this.isFaceEnrolled,
    required this.onLoadFaceStatus,
  });

  final String userName;
  final String employeeBadge;
  final String? userRole;
  final DashboardSummary? summary;
  final EmployeeTrackingSummary? tracking;
  final bool isBusy;
  final String? errorMessage;
  final VehiclesOverview? vehiclesOverview;
  final Future<VehiclesOverview?> Function({bool force}) onLoadVehicles;
  final Future<EmployeeTrackingSummary?> Function({
    bool force,
    int hours,
    int limit,
    bool includeHistory,
  })
  onLoadTracking;
  final AttendanceTodayStatus? todayAttendance;
  final Future<AttendanceTodayStatus?> Function({bool force})
  onLoadTodayAttendance;
  final Future<String> Function({
    String? faceImagePath,
    double? confidence,
    double? livenessScore,
  })
  onCheckInWithCurrentLocation;
  final Future<String> Function({
    String? faceImagePath,
    double? confidence,
    double? livenessScore,
  })
  onCheckOutWithCurrentLocation;
  final Future<String> Function() onSyncCurrentLocation;
  final Future<void> Function() onRefresh;
  final Future<void> Function() onLogout;
  final Future<void> Function() onResetSetup;
  final AppLocaleMode localeMode;
  final Future<void> Function(AppLocaleMode mode) onLocaleModeChanged;
  final bool isFaceEnrolled;
  final Future<void> Function() onLoadFaceStatus;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final topPadding = MediaQuery.paddingOf(context).top;

    final stats = [
      _StatCardData(
        icon: Icons.event_available,
        label: l10n.dashboardAttendanceLabel,
        value: '${summary?.attendanceToday ?? 0}',
      ),
      _StatCardData(
        icon: Icons.directions_car,
        label: l10n.dashboardVehiclesLabel,
        value: '${summary?.totalVehicles ?? 0}',
      ),
      _StatCardData(
        icon: Icons.description,
        label: l10n.dashboardRequestsLabel,
        value: '${summary?.pendingOperations ?? 0}',
      ),
      _StatCardData(
        icon: Icons.payments,
        label: l10n.dashboardSalaryLabel,
        value: l10n.dashboardSalaryUnavailable,
        valueFontSize: 17,
        width: 176,
      ),
    ];

    final recentRequests = [
      _RecentRequestData(
        icon: Icons.airplane_ticket,
        title: l10n.requestAnnualLeave,
        date: '12 Oct 2023',
        status: l10n.statusPending,
        statusColor: const Color(0xFFD97706),
      ),
      _RecentRequestData(
        icon: Icons.receipt_long,
        title: l10n.requestCustody,
        date: '10 Oct 2023',
        status: l10n.statusApproved,
        statusColor: const Color(0xFF15803D),
      ),
      _RecentRequestData(
        icon: Icons.minor_crash,
        title: l10n.requestIncident,
        date: '08 Oct 2023',
        status: l10n.statusRejected,
        statusColor: const Color(0xFFB91C1C),
      ),
    ];

    void openTrackingPage() {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => TrackingScreen(
            initialTracking: tracking,
            initialTodayAttendance: todayAttendance,
            onLoadTracking: onLoadTracking,
            onLoadTodayAttendance: onLoadTodayAttendance,
            onCheckInWithCurrentLocation: onCheckInWithCurrentLocation,
            onCheckOutWithCurrentLocation: onCheckOutWithCurrentLocation,
            onSyncCurrentLocation: onSyncCurrentLocation,
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8F7),
      body: RefreshIndicator(
        onRefresh: onRefresh,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: _DashboardHeader(
                topPadding: topPadding,
                userName: userName,
                subtitle: userRole ?? l10n.dashboardUserRole,
                isBusy: isBusy,
                onNotificationsTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const NotificationsScreen(),
                    ),
                  );
                },
                localeMode: localeMode,
                onLocaleModeChanged: onLocaleModeChanged,
                onRefresh: onRefresh,
                onLogout: onLogout,
                onResetSetup: onResetSetup,
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
                child: _StatsScroller(cards: stats),
              ),
            ),
            if (!isFaceEnrolled)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                  child: _FaceEnrollBanner(
                    onEnroll: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const FaceEnrollmentScreen(),
                        ),
                      );
                      await onLoadFaceStatus();
                    },
                  ),
                ),
              ),
            if (errorMessage != null && errorMessage!.isNotEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFE2E2),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFFCA5A5)),
                    ),
                    child: Text(
                      errorMessage!,
                      style: const TextStyle(
                        color: Color(0xFF991B1B),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            if (summary == null)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      l10n.noDataSubtitle,
                      style: const TextStyle(color: Color(0xFF64748B)),
                    ),
                  ),
                ),
              ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: _TrackingStatusCard(
                  tracking: tracking,
                  onOpenTrackingPage: openTrackingPage,
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: _QuickActionsSection(
                  title: l10n.quickAccessTitle,
                  actions: [
                    _QuickActionData(
                      label: l10n.actionCheckIn,
                      icon: Icons.how_to_reg,
                      color: const Color(0xFF1A6B5C),
                      onTap: openTrackingPage,
                    ),
                    _QuickActionData(
                      label: l10n.actionNewRequest,
                      icon: Icons.add_circle,
                      color: const Color(0xFF059669),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => RequestsScreen(
                              userName: userName,
                              employeeBadge: employeeBadge,
                              userRole: userRole,
                              localeMode: localeMode,
                              onLocaleModeChanged: onLocaleModeChanged,
                              onLogout: onLogout,
                              onLoadVehicles: onLoadVehicles,
                              initialOverview: vehiclesOverview,
                            ),
                          ),
                        );
                      },
                    ),
                    _QuickActionData(
                      label: l10n.actionSalaryAdvance,
                      icon: Icons.request_quote,
                      color: const Color(0xFF2563EB),
                      onTap: () => _showSoon(context, l10n.actionSalaryAdvance),
                    ),
                    _QuickActionData(
                      label: l10n.actionVehicleWash,
                      icon: Icons.local_car_wash,
                      color: const Color(0xFFF97316),
                      onTap: () => _showSoon(context, l10n.actionVehicleWash),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 96),
                child: _RecentRequestsSection(
                  title: l10n.recentRequestsTitle,
                  viewAllLabel: l10n.viewAll,
                  requests: recentRequests,
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: AppBottomNav(
        selectedIndex: 0,
        onTabTap: (index) {
          if (index == 0) return;
          if (index == 1) {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const AttendanceDetailsScreen(),
              ),
            );
            return;
          }
          if (index == 2) {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => RequestsScreen(
                  userName: userName,
                  employeeBadge: employeeBadge,
                  userRole: userRole,
                  localeMode: localeMode,
                  onLocaleModeChanged: onLocaleModeChanged,
                  onLogout: onLogout,
                  onLoadVehicles: onLoadVehicles,
                  initialOverview: vehiclesOverview,
                ),
              ),
            );
            return;
          }
          if (index == 3) {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => VehiclesScreen(
                  userName: userName,
                  employeeBadge: employeeBadge,
                  userRole: userRole,
                  localeMode: localeMode,
                  onLocaleModeChanged: onLocaleModeChanged,
                  onLogout: onLogout,
                  onLoadVehicles: onLoadVehicles,
                  initialOverview: vehiclesOverview,
                ),
              ),
            );
            return;
          }
          if (index == 4) {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => AccountScreen(
                  userName: userName,
                  userRole: userRole,
                  employeeBadge: employeeBadge,
                  onLogout: onLogout,
                  localeMode: localeMode,
                  onLocaleModeChanged: onLocaleModeChanged,
                ),
              ),
            );
            return;
          }
        },
      ),
    );
  }

  static void _showSoon(BuildContext context, String action) {
    final l10n = context.l10n;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$action - ${l10n.comingSoonSuffix}')),
    );
  }
}

class _DashboardHeader extends StatelessWidget {
  const _DashboardHeader({
    required this.topPadding,
    required this.userName,
    required this.subtitle,
    required this.isBusy,
    required this.onNotificationsTap,
    required this.localeMode,
    required this.onLocaleModeChanged,
    required this.onRefresh,
    required this.onLogout,
    required this.onResetSetup,
  });

  final double topPadding;
  final String userName;
  final String subtitle;
  final bool isBusy;
  final VoidCallback onNotificationsTap;
  final AppLocaleMode localeMode;
  final Future<void> Function(AppLocaleMode mode) onLocaleModeChanged;
  final Future<void> Function() onRefresh;
  final Future<void> Function() onLogout;
  final Future<void> Function() onResetSetup;

  @override
  Widget build(BuildContext context) {
    final initial = _firstCharacter(userName, context.l10n.defaultUserName);
    final l10n = context.l10n;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(16, topPadding + 14, 16, 56),
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(34)),
        gradient: LinearGradient(
          begin: Alignment.centerRight,
          end: Alignment.centerLeft,
          colors: [const Color(0xFF1A6B5C), const Color(0xFF2D8A78)],
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x24000000),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Stack(
                      children: [
                        CircleAvatar(
                          radius: 28,
                          backgroundColor: Colors.white,
                          child: Text(
                            initial,
                            style: const TextStyle(
                              fontSize: 22,
                              color: Color(0xFF1A6B5C),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        PositionedDirectional(
                          bottom: 0,
                          end: 0,
                          child: Container(
                            width: 14,
                            height: 14,
                            decoration: BoxDecoration(
                              color: const Color(0xFF22C55E),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: const Color(0xFF1A6B5C),
                                width: 2,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.welcomeDashboardUser(userName),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 19,
                              fontWeight: FontWeight.w700,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            subtitle,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.82),
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              _HeaderActionShell(
                withBadge: true,
                child: IconButton(
                  onPressed: onNotificationsTap,
                  tooltip: l10n.notificationsTitle,
                  icon: const Icon(
                    Icons.notifications_outlined,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Text(
                  isBusy ? l10n.updatingData : l10n.quickOverview,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              _HeaderActionShell(
                child: IconButton(
                  onPressed: isBusy ? null : () => onRefresh(),
                  icon: const Icon(Icons.refresh, color: Colors.white),
                  tooltip: l10n.refreshData,
                ),
              ),
              const SizedBox(width: 8),
              _HeaderActionShell(
                child: LanguageMenuButton(
                  localeMode: localeMode,
                  onSelected: onLocaleModeChanged,
                ),
              ),
              const SizedBox(width: 8),
              _HeaderActionShell(
                child: PopupMenuButton<String>(
                  icon: const Icon(
                    Icons.more_horiz_rounded,
                    color: Colors.white,
                  ),
                  onSelected: (value) async {
                    if (value == 'logout') {
                      await onLogout();
                    } else if (value == 'setup') {
                      await onResetSetup();
                    }
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: 'setup',
                      child: Text(context.l10n.changeServerUrl),
                    ),
                    PopupMenuItem(
                      value: 'logout',
                      child: Text(context.l10n.logout),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (isBusy) ...[
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: const LinearProgressIndicator(
                minHeight: 5,
                backgroundColor: Color(0x40FFFFFF),
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            ),
          ],
        ],
      ),
    );
  }

  static String _firstCharacter(String name, String fallback) {
    final value = name.trim().isEmpty ? fallback : name.trim();
    return value.substring(0, 1).toUpperCase();
  }
}

class _HeaderActionShell extends StatelessWidget {
  const _HeaderActionShell({required this.child, this.withBadge = false});

  final Widget child;
  final bool withBadge;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          constraints: const BoxConstraints(minWidth: 42, minHeight: 42),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(99),
          ),
          child: Center(
            child: Theme(
              data: Theme.of(context).copyWith(
                iconButtonTheme: const IconButtonThemeData(
                  style: ButtonStyle(
                    visualDensity: VisualDensity.compact,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
              ),
              child: child,
            ),
          ),
        ),
        if (withBadge)
          PositionedDirectional(
            top: 8,
            end: 8,
            child: Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: Color(0xFFEF4444),
                shape: BoxShape.circle,
              ),
            ),
          ),
      ],
    );
  }
}

class _StatsScroller extends StatelessWidget {
  const _StatsScroller({required this.cards});

  final List<_StatCardData> cards;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 146,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (var i = 0; i < cards.length; i++) ...[
              _StatCard(data: cards[i]),
              if (i != cards.length - 1) const SizedBox(width: 12),
            ],
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.data});

  final _StatCardData data;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: data.width,
      height: 134,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F4),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFD7DEDB)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x10000000),
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: const Color(0xFFDDE5E2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(data.icon, color: const Color(0xFF1A6B5C), size: 20),
          ),
          const Spacer(),
          Text(
            data.value,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: const Color(0xFF111827),
              fontSize: data.valueFontSize,
              fontWeight: FontWeight.w800,
              height: 1,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            data.label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Color(0xFF64748B),
              fontSize: 14,
              fontWeight: FontWeight.w500,
              height: 1.1,
            ),
          ),
        ],
      ),
    );
  }
}

class _TrackingStatusCard extends StatelessWidget {
  const _TrackingStatusCard({
    required this.tracking,
    required this.onOpenTrackingPage,
  });

  final EmployeeTrackingSummary? tracking;
  final VoidCallback onOpenTrackingPage;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final hasTracking = tracking != null;
    final status = tracking?.connectionStatus ?? 'no_data';
    final statusLabel = _statusLabel(l10n, status);
    final statusColor = _statusColor(status);

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x12000000),
            blurRadius: 10,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.location_on, size: 20, color: Color(0xFF1A6B5C)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.trackingStatusTitle,
                  style: const TextStyle(
                    color: Color(0xFF1F2937),
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  statusLabel,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (!hasTracking || !(tracking?.hasLocation ?? false))
            Text(
              l10n.trackingNoData,
              style: const TextStyle(
                color: Color(0xFF64748B),
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            )
          else
            Column(
              children: [
                _TrackingInfoRow(
                  label: l10n.trackingLastUpdateLabel,
                  value: _formatDate(tracking?.recordedAt),
                ),
                if ((tracking?.geofenceName ?? '').isNotEmpty)
                  _TrackingInfoRow(
                    label: l10n.trackingGeofenceLabel,
                    value: tracking!.geofenceName!,
                  ),
                if ((tracking?.vehicleName ?? '').isNotEmpty)
                  _TrackingInfoRow(
                    label: l10n.trackingVehicleLabel,
                    value: tracking!.vehicleName!,
                  ),
                if (tracking?.accuracyMeters != null)
                  _TrackingInfoRow(
                    label: l10n.trackingAccuracyLabel,
                    value:
                        '${tracking!.accuracyMeters!.toStringAsFixed(1)} ${l10n.trackingMetersSuffix}',
                  ),
                if ((tracking?.historyCount ?? 0) > 0)
                  _TrackingInfoRow(
                    label: l10n.trackingHistoryCountLabel,
                    value: '${tracking!.historyCount}',
                  ),
              ],
            ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: onOpenTrackingPage,
              icon: const Icon(Icons.map_outlined),
              label: Text(l10n.trackingViewDetails),
            ),
          ),
        ],
      ),
    );
  }

  static String _statusLabel(AppLocalizations l10n, String status) {
    switch (status) {
      case 'connected':
        return l10n.trackingConnected;
      case 'recently_active':
        return l10n.trackingRecentlyActive;
      case 'disconnected':
        return l10n.trackingDisconnected;
      case 'inactive':
        return l10n.trackingInactive;
      default:
        return l10n.trackingNoDataShort;
    }
  }

  static Color _statusColor(String status) {
    switch (status) {
      case 'connected':
        return const Color(0xFF15803D);
      case 'recently_active':
        return const Color(0xFFD97706);
      case 'disconnected':
        return const Color(0xFFDC2626);
      case 'inactive':
        return const Color(0xFF6B7280);
      default:
        return const Color(0xFF64748B);
    }
  }

  static String _formatDate(DateTime? value) {
    if (value == null) return '-';
    final local = value.toLocal();

    String twoDigits(int n) => n.toString().padLeft(2, '0');

    return '${local.year}-${twoDigits(local.month)}-${twoDigits(local.day)} '
        '${twoDigits(local.hour)}:${twoDigits(local.minute)}';
  }
}

class _TrackingInfoRow extends StatelessWidget {
  const _TrackingInfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: Color(0xFF64748B),
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                color: Color(0xFF111827),
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionsSection extends StatelessWidget {
  const _QuickActionsSection({required this.title, required this.actions});

  final String title;
  final List<_QuickActionData> actions;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: Color(0xFF1F2937),
          ),
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final width = (constraints.maxWidth - 12) / 2;

            return Wrap(
              spacing: 12,
              runSpacing: 12,
              children: actions
                  .map(
                    (action) => SizedBox(
                      width: width,
                      child: _QuickActionCard(data: action),
                    ),
                  )
                  .toList(),
            );
          },
        ),
      ],
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({required this.data});

  final _QuickActionData data;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: data.onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFE5E7EB)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x12000000),
              blurRadius: 10,
              offset: Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: data.color,
                shape: BoxShape.circle,
              ),
              child: Icon(data.icon, color: Colors.white),
            ),
            const SizedBox(height: 10),
            Text(
              data.label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFF334155),
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecentRequestsSection extends StatelessWidget {
  const _RecentRequestsSection({
    required this.title,
    required this.viewAllLabel,
    required this.requests,
  });

  final String title;
  final String viewAllLabel;
  final List<_RecentRequestData> requests;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1F2937),
                ),
              ),
            ),
            TextButton(onPressed: () {}, child: Text(viewAllLabel)),
          ],
        ),
        const SizedBox(height: 8),
        for (final request in requests) ...[
          _RecentRequestTile(data: request),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _RecentRequestTile extends StatelessWidget {
  const _RecentRequestTile({required this.data});

  final _RecentRequestData data;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: const Color(0x1A1A6B5C),
              borderRadius: BorderRadius.circular(99),
            ),
            child: Icon(data.icon, color: const Color(0xFF1A6B5C)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  data.title,
                  style: const TextStyle(
                    color: Color(0xFF1F2937),
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  data.date,
                  style: const TextStyle(
                    color: Color(0xFF94A3B8),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: data.statusColor.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(99),
            ),
            child: Text(
              data.status,
              style: TextStyle(
                color: data.statusColor,
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCardData {
  const _StatCardData({
    required this.icon,
    required this.label,
    required this.value,
    this.width = 156,
    this.valueFontSize = 36,
  });

  final IconData icon;
  final String label;
  final String value;
  final double width;
  final double valueFontSize;
}

class _QuickActionData {
  const _QuickActionData({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
}

class _RecentRequestData {
  const _RecentRequestData({
    required this.icon,
    required this.title,
    required this.date,
    required this.status,
    required this.statusColor,
  });

  final IconData icon;
  final String title;
  final String date;
  final String status;
  final Color statusColor;
}

class _FaceEnrollBanner extends StatelessWidget {
  const _FaceEnrollBanner({required this.onEnroll});

  final VoidCallback onEnroll;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onEnroll,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFF835500).withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: const Color(0xFF835500).withValues(alpha: 0.30),
          ),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.face_retouching_natural,
              color: Color(0xFF835500),
              size: 28,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.faceEnrollCta,
                    style: TextStyle(
                      color: Color(0xFF835500),
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    context.l10n.faceEnrollSubtitle,
                    style: TextStyle(
                      color: const Color(0xFF835500).withValues(alpha: 0.75),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios,
              size: 14,
              color: Color(0xFF835500),
            ),
          ],
        ),
      ),
    );
  }
}
