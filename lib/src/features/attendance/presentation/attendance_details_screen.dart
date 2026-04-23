import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/widgets/app_bottom_nav.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../state/app_state.dart';
import '../../notifications/presentation/notifications_screen.dart';
import '../../tracking/presentation/tracking_screen.dart';
import '../models/attendance_details_data.dart';

class AttendanceDetailsScreen extends StatefulWidget {
  const AttendanceDetailsScreen({super.key});

  @override
  State<AttendanceDetailsScreen> createState() =>
      _AttendanceDetailsScreenState();
}

class _AttendanceDetailsScreenState extends State<AttendanceDetailsScreen> {
  late DateTime _selectedMonth;
  late Timer _clockTimer;
  DateTime _now = DateTime.now();
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _selectedMonth = DateTime(DateTime.now().year, DateTime.now().month);
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _now = DateTime.now());
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _load(force: true);
    });
  }

  @override
  void dispose() {
    _clockTimer.cancel();
    super.dispose();
  }

  String get _monthKey =>
      '${_selectedMonth.year}-${_selectedMonth.month.toString().padLeft(2, '0')}';

  Future<void> _load({bool force = false}) async {
    setState(() {
      _loading = true;
      _error = null;
    });

    final state = context.read<AppState>();
    final result = await state.loadAttendanceDetails(
      force: force,
      month: _monthKey,
    );

    if (!mounted) return;
    setState(() {
      _loading = false;
      if (result == null) {
        _error = state.error ?? context.l10n.attendanceLoadFailed;
      }
    });
  }

  void _changeMonth(int delta) {
    setState(() {
      _selectedMonth = DateTime(
        _selectedMonth.year,
        _selectedMonth.month + delta,
      );
    });
    _load(force: true);
  }

  void _openNotifications() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const NotificationsScreen()));
  }

  Future<void> _openCheckInOutPage() async {
    final state = context.read<AppState>();
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => TrackingScreen(
          initialTracking: state.tracking,
          initialTodayAttendance: state.todayAttendance,
          onLoadTracking: state.loadTrackingSummary,
          onLoadTodayAttendance: state.loadTodayAttendance,
          onCheckInWithCurrentLocation: state.checkInWithCurrentLocation,
          onCheckOutWithCurrentLocation: state.checkOutWithCurrentLocation,
          onSyncCurrentLocation: state.syncCurrentLocation,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const primary = Color(0xFF1A6B5C);
    const secondary = Color(0xFFF5A623);
    final l10n = context.l10n;
    final isArabic = l10n.locale.languageCode.toLowerCase() == 'ar';

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF0F172A),
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Row(
          children: [
            const Icon(Icons.fingerprint, color: primary),
            const SizedBox(width: 8),
            Text(
              l10n.attendanceDetailsTitle,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: _openNotifications,
            icon: const Icon(Icons.notifications_outlined),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: Consumer<AppState>(
        builder: (context, state, _) {
          final details = state.attendanceDetails;

          if (_loading) {
            return const Center(
              child: CircularProgressIndicator(color: primary),
            );
          }

          if (_error != null || details == null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: Colors.redAccent,
                      size: 56,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _error ?? l10n.attendanceLoadFailedShort,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0xFF475569),
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 14),
                    FilledButton.icon(
                      onPressed: () => _load(force: true),
                      icon: const Icon(Icons.refresh),
                      label: Text(l10n.retry),
                      style: FilledButton.styleFrom(backgroundColor: primary),
                    ),
                  ],
                ),
              ),
            );
          }

          final today = details.records.isNotEmpty
              ? details.records.first
              : null;
          final hasCheckedInToday =
              today != null && (today.checkIn ?? '').isNotEmpty;
          final hasCheckedOutToday =
              today != null && (today.checkOut ?? '').isNotEmpty;

          final completionRate = details.totalWorkingDays == 0
              ? 0.0
              : (details.presentDays / details.totalWorkingDays).clamp(
                  0.0,
                  1.0,
                );

          final monthName = l10n.monthName(_selectedMonth.month);
          final timeText =
              '${l10n.digits(_two(_now.hour % 12 == 0 ? 12 : _now.hour % 12))}:${l10n.digits(_two(_now.minute))}:${l10n.digits(_two(_now.second))} ${_now.hour < 12 ? l10n.attendanceAm : l10n.attendancePm}';

          return RefreshIndicator(
            onRefresh: () => _load(force: true),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 120),
              children: [
                Container(
                  padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                      colors: [Color(0xFF1A6B5C), Color(0xFF248270)],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x331A6B5C),
                        blurRadius: 24,
                        offset: Offset(0, 9),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Text(
                        '${l10n.weekdayName(_now.weekday)}, ${l10n.digits('${_now.day}')} $monthName ${l10n.digits('${_now.year}')}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        timeText,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 38,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: hasCheckedInToday
                              ? const Color(0x2200FF85)
                              : const Color(0x22F59E0B),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          hasCheckedInToday
                              ? (hasCheckedOutToday
                                    ? l10n.attendanceCheckedInOutToday
                                    : l10n.attendanceCurrentlyAtWork)
                              : l10n.attendanceNotCheckedInToday,
                          style: const TextStyle(
                            color: Color(0xFFE9FFF3),
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        width: 112,
                        height: 112,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: secondary.withValues(alpha: 0.3),
                              blurRadius: 28,
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: _openCheckInOutPage,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.logout,
                                color: secondary,
                                size: 34,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                l10n.attendanceCheckInOutLabel,
                                style: const TextStyle(
                                  color: primary,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: _openCheckInOutPage,
                          icon: const Icon(Icons.how_to_reg),
                          label: Text(l10n.attendanceOpenCheckPage),
                          style: FilledButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: primary,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            textStyle: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        l10n.attendanceLastCheckIn(today?.checkIn ?? '--:--'),
                        style: const TextStyle(
                          color: Color(0xCCFFFFFF),
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                _SectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.attendanceMonthStatsTitle(monthName),
                                  style: const TextStyle(
                                    color: Color(0xFF0F172A),
                                    fontWeight: FontWeight.w800,
                                    fontSize: 15,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  l10n.attendanceMonthlyReportSubtitle,
                                  style: TextStyle(
                                    color: Color(0xFF94A3B8),
                                    fontWeight: FontWeight.w600,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            '${l10n.digits('${details.presentDays}')}/${l10n.digits('${details.totalWorkingDays}')}',
                            style: const TextStyle(
                              color: primary,
                              fontWeight: FontWeight.w900,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(99),
                        child: LinearProgressIndicator(
                          value: completionRate,
                          minHeight: 8,
                          backgroundColor: const Color(0xFFF1F5F9),
                          color: primary,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: _StatMini(
                              title: l10n.attendancePresent,
                              value: l10n.digits('${details.presentDays}'),
                              color: const Color(0xFF16A34A),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _StatMini(
                              title: l10n.attendanceAbsent,
                              value: l10n.digits('${details.absentDays}'),
                              color: const Color(0xFFDC2626),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _StatMini(
                              title: l10n.attendanceLeave,
                              value: l10n.digits('${details.leaveDays}'),
                              color: const Color(0xFF2563EB),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _StatMini(
                              title: l10n.attendanceLate,
                              value: l10n.digits('${details.lateDays}'),
                              color: secondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                _SectionCard(
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '$monthName ${l10n.digits('${_selectedMonth.year}')}',
                              style: const TextStyle(
                                color: Color(0xFF0F172A),
                                fontWeight: FontWeight.w800,
                                fontSize: 16,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: () => _changeMonth(-1),
                            icon: const Icon(Icons.chevron_right_rounded),
                          ),
                          IconButton(
                            onPressed: () => _changeMonth(1),
                            icon: const Icon(Icons.chevron_left_rounded),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      _AttendanceCalendar(
                        records: details.records,
                        l10n: l10n,
                        isArabic: isArabic,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.attendanceRecentLogTitle,
                        style: const TextStyle(
                          color: Color(0xFF0F172A),
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (details.records.isEmpty)
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: Center(
                      child: Text(
                        l10n.attendanceNoMonthRecords,
                        style: TextStyle(
                          color: Color(0xFF64748B),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  )
                else
                  ...details.records.take(12).map((record) {
                    final statusLabel = record.isPresent
                        ? (record.isLate
                              ? l10n.attendanceLate
                              : l10n.attendancePresent)
                        : (record.isAbsent
                              ? l10n.attendanceAbsent
                              : (record.isLeave
                                    ? l10n.attendanceLeave
                                    : l10n.attendanceOtherStatus));

                    final borderColor = record.isPresent
                        ? (record.isLate ? secondary : primary)
                        : (record.isAbsent
                              ? const Color(0xFFDC2626)
                              : const Color(0xFF94A3B8));

                    final noteBg = record.isPresent
                        ? (record.isLate
                              ? const Color(0xFFFFF3D6)
                              : const Color(0xFFDCFCE7))
                        : (record.isAbsent
                              ? const Color(0xFFFFE4E6)
                              : const Color(0xFFF1F5F9));

                    final noteColor = record.isPresent
                        ? (record.isLate ? secondary : const Color(0xFF16A34A))
                        : (record.isAbsent
                              ? const Color(0xFFDC2626)
                              : const Color(0xFF64748B));

                    final dayName = l10n.weekdayName(record.date.weekday);
                    final range =
                        '${record.checkIn ?? '--:--'}  ←  ${record.checkOut ?? '--:--'}';
                    final hoursText = record.hoursWorked > 0
                        ? l10n.attendanceHours(
                            l10n.digits(record.hoursWorked.toStringAsFixed(2)),
                          )
                        : statusLabel;

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _LogItem(
                        day: l10n.digits('${record.date.day}'),
                        monthLabel: l10n.monthName(record.date.month),
                        dayName: dayName,
                        range: range,
                        status: hoursText,
                        note: record.notes?.trim().isNotEmpty == true
                            ? record.notes!.trim()
                            : statusLabel,
                        borderColor: borderColor,
                        noteBg: noteBg,
                        noteColor: noteColor,
                      ),
                    );
                  }),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: AppBottomNav(
        selectedIndex: 1,
        onTabTap: (index) {
          if (index == 1) {
            _openCheckInOutPage();
            return;
          }
          Navigator.of(context).popUntil((r) => r.isFirst);
        },
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: child,
    );
  }
}

class _StatMini extends StatelessWidget {
  const _StatMini({
    required this.title,
    required this.value,
    required this.color,
  });

  final String title;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w900,
              fontSize: 18,
            ),
          ),
          Text(
            title,
            style: const TextStyle(
              color: Color(0xFF64748B),
              fontWeight: FontWeight.w700,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}

class _AttendanceCalendar extends StatelessWidget {
  const _AttendanceCalendar({
    required this.records,
    required this.l10n,
    required this.isArabic,
  });

  final List<AttendanceRecordEntry> records;
  final AppLocalizations l10n;
  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    final byDay = <int, AttendanceRecordEntry>{
      for (final record in records) record.date.day: record,
    };

    final firstOfMonth = records.isNotEmpty
        ? DateTime(records.first.date.year, records.first.date.month, 1)
        : DateTime(DateTime.now().year, DateTime.now().month, 1);
    final daysInMonth = DateUtils.getDaysInMonth(
      firstOfMonth.year,
      firstOfMonth.month,
    );

    final labels = isArabic
        ? const ['ح', 'ن', 'ث', 'ر', 'خ', 'ج', 'س']
        : const ['S', 'M', 'T', 'W', 'T', 'F', 'S'];

    return Column(
      children: [
        Row(
          children: [
            for (final item in labels)
              Expanded(
                child: Center(
                  child: Text(
                    item,
                    style: const TextStyle(
                      color: Color(0xFF94A3B8),
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: daysInMonth,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            mainAxisSpacing: 8,
            crossAxisSpacing: 4,
            childAspectRatio: 1,
          ),
          itemBuilder: (context, index) {
            final dayNumber = index + 1;
            final record = byDay[dayNumber];
            final today = DateTime.now();
            final isToday =
                today.year == firstOfMonth.year &&
                today.month == firstOfMonth.month &&
                today.day == dayNumber;

            Color bg = Colors.transparent;
            Color fg = const Color(0xFF475569);
            Color border = Colors.transparent;

            if (record != null) {
              if (record.isPresent && !record.isLate) {
                bg = const Color(0xFF22C55E);
                fg = Colors.white;
              } else if (record.isLate) {
                bg = const Color(0xFFFFF7ED);
                fg = const Color(0xFFF5A623);
                border = const Color(0xFFFDE68A);
              } else if (record.isAbsent) {
                bg = const Color(0xFFFFF1F2);
                fg = const Color(0xFFDC2626);
                border = const Color(0xFFFECACA);
              } else if (record.isLeave) {
                bg = const Color(0xFFF1F5F9);
                fg = const Color(0xFF64748B);
              }
            }

            if (isToday) {
              border = const Color(0xFF1A6B5C);
              if (bg == Colors.transparent) {
                bg = const Color(0xFFEFFCF8);
                fg = const Color(0xFF1A6B5C);
              }
            }

            return Container(
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: border,
                  width: border == Colors.transparent ? 0 : 1.5,
                ),
              ),
              child: Center(
                child: Text(
                  l10n.digits('$dayNumber'),
                  style: TextStyle(
                    color: fg,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 12),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 16,
          runSpacing: 8,
          children: [
            _LegendDot(color: Color(0xFF22C55E), label: l10n.attendancePresent),
            _LegendDot(color: Color(0xFFEF4444), label: l10n.attendanceAbsent),
            _LegendDot(color: Color(0xFFF5A623), label: l10n.attendanceLate),
            _LegendDot(
              color: Color(0xFFCBD5E1),
              label: l10n.attendanceLegendLeaveHoliday,
            ),
          ],
        ),
      ],
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF64748B),
            fontSize: 10,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _LogItem extends StatelessWidget {
  const _LogItem({
    required this.day,
    required this.monthLabel,
    required this.dayName,
    required this.range,
    required this.status,
    required this.note,
    required this.borderColor,
    required this.noteBg,
    required this.noteColor,
  });

  final String day;
  final String monthLabel;
  final String dayName;
  final String range;
  final String status;
  final String note;
  final Color borderColor;
  final Color noteBg;
  final Color noteColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border(right: BorderSide(color: borderColor, width: 5)),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  day,
                  style: const TextStyle(
                    color: Color(0xFF334155),
                    fontWeight: FontWeight.w900,
                    fontSize: 12,
                  ),
                ),
                Text(
                  monthLabel,
                  style: TextStyle(
                    color: Color(0xFF94A3B8),
                    fontWeight: FontWeight.w700,
                    fontSize: 9,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  dayName,
                  style: const TextStyle(
                    color: Color(0xFF0F172A),
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  status,
                  style: const TextStyle(
                    color: Color(0xFF94A3B8),
                    fontWeight: FontWeight.w700,
                    fontSize: 10,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: noteBg,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    note,
                    style: TextStyle(
                      color: noteColor,
                      fontWeight: FontWeight.w700,
                      fontSize: 10,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            range,
            style: const TextStyle(
              color: Color(0xFF334155),
              fontWeight: FontWeight.w800,
              fontSize: 11,
            ),
            textAlign: TextAlign.left,
          ),
        ],
      ),
    );
  }
}

String _two(int n) => n.toString().padLeft(2, '0');
