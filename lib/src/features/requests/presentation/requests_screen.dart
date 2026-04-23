import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/localization/app_locale_mode.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/widgets/app_bottom_nav.dart';
import '../../../core/network/network_exceptions.dart';
import '../../../state/app_state.dart';
import '../../account/presentation/account_screen.dart';
import '../models/employee_request_summary.dart';
import '../models/request_item.dart';
import '../../vehicles/models/vehicles_overview.dart';
import '../../vehicles/presentation/vehicles_screen.dart';
import 'car_wash_request_screen.dart';
import 'maintenance_request_screen.dart';

class RequestsScreen extends StatefulWidget {
  const RequestsScreen({
    super.key,
    required this.userName,
    required this.employeeBadge,
    required this.userRole,
    required this.localeMode,
    required this.onLocaleModeChanged,
    required this.onLogout,
    required this.onLoadVehicles,
    this.initialOverview,
  });

  final String userName;
  final String employeeBadge;
  final String? userRole;
  final AppLocaleMode localeMode;
  final Future<void> Function(AppLocaleMode mode) onLocaleModeChanged;
  final Future<void> Function() onLogout;
  final Future<VehiclesOverview?> Function({bool force}) onLoadVehicles;
  final VehiclesOverview? initialOverview;

  @override
  State<RequestsScreen> createState() => _RequestsScreenState();
}

class _RequestsScreenState extends State<RequestsScreen> {
  static const Color _primary = Color(0xFF1A6B5C);
  static const Color _pageBackground = Color(0xFFF1F5F9);

  List<RequestItem> _allRequests = const [];
  RequestCategory _selectedTab = RequestCategory.all;
  _DateFilter _dateFilter = _DateFilter.all;
  RequestSort _sort = RequestSort.newest;
  String? _selectedTypeFilter;
  bool _loadingRequests = false;
  bool _submittingLeave = false;
  String? _loadError;

  List<RequestItem> get _filteredRequests {
    Iterable<RequestItem> sequence = _allRequests;

    if (_selectedTab != RequestCategory.all) {
      sequence = sequence.where((item) {
        return switch (_selectedTab) {
          RequestCategory.pending => item.status == RequestStatus.pending,
          RequestCategory.approved => item.status == RequestStatus.approved,
          RequestCategory.rejected => item.status == RequestStatus.rejected,
          _ => true,
        };
      });
    }

    if (_selectedTypeFilter != null) {
      sequence = sequence.where(
        (item) => item.requestType == _selectedTypeFilter,
      );
    }

    if (_dateFilter != _DateFilter.all) {
      final now = DateTime.now();
      final cutoff = switch (_dateFilter) {
        _DateFilter.thisWeek => now.subtract(const Duration(days: 7)),
        _DateFilter.thisMonth => DateTime(now.year, now.month, 1),
        _DateFilter.last3Months => DateTime(now.year, now.month - 3, now.day),
        _DateFilter.all => null,
      };
      if (cutoff != null) {
        sequence = sequence.where((item) => item.date.isAfter(cutoff));
      }
    }

    if (_sort == RequestSort.oldest) {
      return sequence.toList(growable: false)
        ..sort((a, b) => a.date.compareTo(b.date));
    }
    return sequence.toList(growable: false)
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _loadRequests(force: true),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: _pageBackground,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: Text(
          context.l10n.requestsTitle,
          style: const TextStyle(color: _primary, fontWeight: FontWeight.w800),
        ),
        leading: IconButton(
          onPressed: _showSearchSoon,
          icon: const Icon(Icons.search, color: Color(0xFF334155)),
        ),
        actions: [
          IconButton(
            onPressed: _showMoreSoon,
            icon: const Icon(Icons.more_vert, color: Color(0xFF334155)),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildTabs(),
          _buildFilterChips(),
          Expanded(
            child: _loadingRequests
                ? const Center(child: CircularProgressIndicator())
                : _loadError != null
                ? _RequestsErrorState(
                    message: _loadError!,
                    onRetry: () => _loadRequests(force: true),
                  )
                : _filteredRequests.isEmpty
                ? _RequestsEmptyState()
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 112),
                    itemBuilder: (context, index) {
                      final item = _filteredRequests[index];
                      return _RequestTile(item: item);
                    },
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 10),
                    itemCount: _filteredRequests.length,
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _submittingLeave ? null : _createNewRequest,
        backgroundColor: _primary,
        foregroundColor: Colors.white,
        child: _submittingLeave
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2.2,
                  color: Colors.white,
                ),
              )
            : const Icon(Icons.add, size: 30),
      ),
      bottomNavigationBar: AppBottomNav(
        selectedIndex: 2,
        onTabTap: (index) {
          if (index == 2) return;
          if (index == 0) {
            Navigator.of(context).popUntil((route) => route.isFirst);
            return;
          }
          if (index == 3) {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder: (_) => VehiclesScreen(
                  userName: widget.userName,
                  employeeBadge: widget.employeeBadge,
                  userRole: widget.userRole,
                  localeMode: widget.localeMode,
                  onLocaleModeChanged: widget.onLocaleModeChanged,
                  onLogout: widget.onLogout,
                  onLoadVehicles: widget.onLoadVehicles,
                  initialOverview: widget.initialOverview,
                ),
              ),
            );
            return;
          }
          if (index == 4) {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => AccountScreen(
                  userName: widget.userName,
                  userRole: widget.userRole,
                  employeeBadge: widget.employeeBadge,
                  onLogout: widget.onLogout,
                  localeMode: widget.localeMode,
                  onLocaleModeChanged: widget.onLocaleModeChanged,
                ),
              ),
            );
            return;
          }
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                '${l10n.bottomNavAttendance} - ${l10n.comingSoonSuffix}',
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTabs() {
    final l10n = context.l10n;
    final tabs = [
      (RequestCategory.all, l10n.requestsTabAll),
      (RequestCategory.pending, l10n.requestsTabPending),
      (RequestCategory.approved, l10n.requestsTabApproved),
      (RequestCategory.rejected, l10n.requestsTabRejected),
    ];

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Row(
        children: tabs
            .map((entry) {
              final selected = _selectedTab == entry.$1;
              return Expanded(
                child: InkWell(
                  onTap: () => setState(() => _selectedTab = entry.$1),
                  child: Container(
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          width: 3,
                          color: selected ? _primary : Colors.transparent,
                        ),
                      ),
                    ),
                    child: Text(
                      entry.$2,
                      style: TextStyle(
                        color: selected ? _primary : const Color(0xFF64748B),
                        fontWeight: selected
                            ? FontWeight.w800
                            : FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              );
            })
            .toList(growable: false),
      ),
    );
  }

  String _typeLabelFromFilter(AppLocalizations l10n) {
    return switch (_selectedTypeFilter) {
      'ADVANCE_PAYMENT' => l10n.requestTypeAdvancePayment,
      'INVOICE' => l10n.requestTypeInvoice,
      'CAR_WASH' => l10n.requestTypeCarWash,
      'CAR_INSPECTION' => l10n.requestTypeInspection,
      'LEAVE' => l10n.requestTypeLeaveSheet,
      _ => l10n.filterByType,
    };
  }

  String _dateLabelFromFilter(AppLocalizations l10n) {
    return switch (_dateFilter) {
      _DateFilter.all => l10n.filterByDate,
      _DateFilter.thisWeek => l10n.filterThisWeek,
      _DateFilter.thisMonth => l10n.filterThisMonth,
      _DateFilter.last3Months => l10n.filterLast3Months,
    };
  }

  Widget _buildFilterChips() {
    final l10n = context.l10n;
    return Container(
      color: _pageBackground,
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _FilterChipButton(
            label: _typeLabelFromFilter(l10n),
            active: _selectedTypeFilter != null,
            icon: Icons.keyboard_arrow_down,
            onTap: _pickType,
          ),
          const SizedBox(width: 8),
          _FilterChipButton(
            label: _dateLabelFromFilter(l10n),
            active: _dateFilter != _DateFilter.all,
            icon: Icons.keyboard_arrow_down,
            onTap: _pickDateFilter,
          ),
          const SizedBox(width: 8),
          _FilterChipButton(
            label: _sort == RequestSort.newest
                ? l10n.filterNewest
                : l10n.filterOldest,
            active: _sort == RequestSort.newest,
            icon: Icons.sort,
            onTap: _toggleSort,
          ),
        ],
      ),
    );
  }

  Future<void> _pickType() async {
    final l10n = context.l10n;
    final typeOptions = <(String, String?)>[
      (l10n.filterByType, null),
      (l10n.requestTypeAdvancePayment, 'ADVANCE_PAYMENT'),
      (l10n.requestTypeInvoice, 'INVOICE'),
      (l10n.requestTypeCarWash, 'CAR_WASH'),
      (l10n.requestTypeInspection, 'CAR_INSPECTION'),
      (l10n.requestTypeLeaveSheet, 'LEAVE'),
    ];
    final selected = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => _SimplePickerSheet(
        title: l10n.filterByTypeTitle,
        options: typeOptions.map((e) => e.$1).toList(),
      ),
    );
    if (!mounted || selected == null) return;
    final filterValue = typeOptions
        .where((e) => e.$1 == selected)
        .firstOrNull
        ?.$2;
    setState(() => _selectedTypeFilter = filterValue);
  }

  Future<void> _pickDateFilter() async {
    final l10n = context.l10n;
    final dateOptions = <(String, _DateFilter)>[
      (l10n.filterByDate, _DateFilter.all),
      (l10n.filterThisWeek, _DateFilter.thisWeek),
      (l10n.filterThisMonth, _DateFilter.thisMonth),
      (l10n.filterLast3Months, _DateFilter.last3Months),
    ];
    final selected = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => _SimplePickerSheet(
        title: l10n.filterByDateTitle,
        options: dateOptions.map((e) => e.$1).toList(),
      ),
    );
    if (!mounted || selected == null) return;
    final filterValue =
        dateOptions.where((e) => e.$1 == selected).firstOrNull?.$2 ??
        _DateFilter.all;
    setState(() => _dateFilter = filterValue);
  }

  void _toggleSort() {
    setState(() {
      _sort = _sort == RequestSort.newest
          ? RequestSort.oldest
          : RequestSort.newest;
    });
  }

  void _showSearchSoon() {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(context.l10n.requestsSearchDev)));
  }

  void _showMoreSoon() {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(context.l10n.requestsMoreSoon)));
  }

  Future<void> _loadRequests({bool force = false}) async {
    if (_loadingRequests) return;

    setState(() {
      _loadingRequests = true;
      if (force) {
        _loadError = null;
      }
    });

    try {
      final appState = context.read<AppState>();
      final requests = await appState.fetchEmployeeRequests(includeLeave: true);
      if (!mounted) return;

      setState(() {
        _allRequests = requests.map(_toRequestItem).toList(growable: false);
        _loadError = null;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _loadError = e.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loadError = context.l10n.requestsLoadError;
      });
    } finally {
      if (mounted) {
        setState(() {
          _loadingRequests = false;
        });
      }
    }
  }

  RequestItem _toRequestItem(EmployeeRequestSummary summary) {
    final normalizedType = summary.type.toUpperCase();

    final iconData = switch (normalizedType) {
      'ADVANCE_PAYMENT' => Icons.payments_outlined,
      'INVOICE' => Icons.receipt_long,
      'CAR_WASH' => Icons.auto_awesome,
      'CAR_INSPECTION' => Icons.build,
      'LEAVE' => Icons.beach_access,
      'GENERAL' => Icons.assignment_outlined,
      _ => Icons.assignment,
    };

    final iconColor = switch (normalizedType) {
      'ADVANCE_PAYMENT' => const Color(0xFF16A34A),
      'INVOICE' => const Color(0xFF2563EB),
      'CAR_WASH' => const Color(0xFF0891B2),
      'CAR_INSPECTION' => const Color(0xFFEA580C),
      'LEAVE' => const Color(0xFF7C3AED),
      'GENERAL' => const Color(0xFF0F766E),
      _ => const Color(0xFF475569),
    };

    final iconBackground = switch (normalizedType) {
      'ADVANCE_PAYMENT' => const Color(0xFFE9FBEF),
      'INVOICE' => const Color(0xFFEAF1FF),
      'CAR_WASH' => const Color(0xFFE0F2FE),
      'CAR_INSPECTION' => const Color(0xFFFFEDD5),
      'LEAVE' => const Color(0xFFF3E8FF),
      'GENERAL' => const Color(0xFFCCFBF1),
      _ => const Color(0xFFE2E8F0),
    };

    return RequestItem(
      id: summary.id,
      requestType: normalizedType,
      type: summary.typeDisplay.isNotEmpty
          ? summary.typeDisplay
          : summary.title,
      date: summary.createdAt,
      amount: summary.amount == null
          ? null
          : NumberFormat.decimalPattern('ar').format(summary.amount),
      status: switch (summary.status.toUpperCase()) {
        'APPROVED' || 'COMPLETED' || 'CLOSED' => RequestStatus.approved,
        'REJECTED' => RequestStatus.rejected,
        _ => RequestStatus.pending,
      },
      icon: iconData,
      iconColor: iconColor,
      iconBackground: iconBackground,
    );
  }

  Future<void> _createNewRequest() async {
    final selected = await showModalBottomSheet<_RequestFormAction>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.40),
      builder: (context) => const _RequestTypeSheet(),
    );

    if (!mounted || selected == null) return;
    await _handleRequestFormAction(selected);
  }

  Future<void> _handleRequestFormAction(_RequestFormAction action) async {
    switch (action) {
      case _RequestFormAction.financialAdvance:
        await _submitAdvancePaymentFlow();
        return;
      case _RequestFormAction.purchaseInvoice:
        await _submitInvoiceFlow();
        return;
      case _RequestFormAction.generalRequest:
        await _submitGeneralRequestFlow();
        return;
      case _RequestFormAction.leave:
        await _submitLeaveRequestFlow();
        return;
      case _RequestFormAction.carWash:
        final result = await _openVehicleBoundRequestForm(
          builder: (vehicle) => CarWashRequestScreen(vehicle: vehicle),
        );
        if (result == true && mounted) {
          await _loadRequests(force: true);
        }
        return;
      case _RequestFormAction.vehicleInspection:
        final result = await _openVehicleBoundRequestForm(
          builder: (vehicle) => MaintenanceRequestScreen(vehicle: vehicle),
        );
        if (result == true && mounted) {
          await _loadRequests(force: true);
        }
        return;
    }
  }

  Future<void> _submitAdvancePaymentFlow() async {
    final input = await showModalBottomSheet<_AdvancePaymentInput>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const _AdvancePaymentSheet(),
    );
    if (!mounted || input == null) return;

    setState(() => _submittingLeave = true);
    try {
      final appState = context.read<AppState>();
      final message = await appState.submitAdvancePaymentRequest(
        amount: input.amount,
        reason: input.reason,
        installments: input.installments,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.green),
      );
      await _loadRequests(force: true);
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _submittingLeave = false);
    }
  }

  Future<void> _submitInvoiceFlow() async {
    final input = await showModalBottomSheet<_InvoiceInput>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const _InvoiceSheet(),
    );
    if (!mounted || input == null) return;

    setState(() => _submittingLeave = true);
    try {
      final appState = context.read<AppState>();
      final message = await appState.submitInvoiceRequest(
        amount: input.amount,
        attachmentPath: input.attachmentPath,
        vendorName: input.vendorName,
        invoiceDate: input.invoiceDate,
        description: input.description,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.green),
      );
      await _loadRequests(force: true);
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _submittingLeave = false);
    }
  }

  Future<void> _submitGeneralRequestFlow() async {
    final input = await showModalBottomSheet<_GeneralRequestInput>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const _GeneralRequestSheet(),
    );
    if (!mounted || input == null) return;

    setState(() => _submittingLeave = true);
    try {
      final appState = context.read<AppState>();
      final message = await appState.submitGeneralRequest(
        title: input.title,
        description: input.description,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.green),
      );
      await _loadRequests(force: true);
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _submittingLeave = false);
    }
  }

  Future<void> _submitLeaveRequestFlow() async {
    final input = await showModalBottomSheet<_LeaveRequestInput>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const _LeaveRequestSheet(),
    );

    if (!mounted || input == null) return;

    setState(() => _submittingLeave = true);
    try {
      final appState = context.read<AppState>();
      final message = await appState.submitLeaveRequest(
        leaveType: input.leaveType,
        startDate: input.startDate,
        endDate: input.endDate,
        reason: input.reason,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.green),
      );
      await _loadRequests(force: true);
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) {
        setState(() => _submittingLeave = false);
      }
    }
  }

  Future<bool?> _openVehicleBoundRequestForm({
    required Widget Function(AssignedVehicle vehicle) builder,
  }) async {
    final vehicle = await _resolvePreferredVehicle();
    if (!mounted) return null;

    if (vehicle == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.requestsNoVehicle)));
      return null;
    }

    return Navigator.of(
      context,
    ).push<bool>(MaterialPageRoute(builder: (_) => builder(vehicle)));
  }

  Future<AssignedVehicle?> _resolvePreferredVehicle() async {
    AssignedVehicle? extractFrom(VehiclesOverview? overview) {
      if (overview == null) return null;
      return overview.currentVehicle ??
          (overview.assignedVehicles.isNotEmpty
              ? overview.assignedVehicles.first
              : null);
    }

    final initial = extractFrom(widget.initialOverview);
    if (initial != null) return initial;

    final cached = await widget.onLoadVehicles(force: false);
    final cachedVehicle = extractFrom(cached);
    if (cachedVehicle != null) return cachedVehicle;

    final refreshed = await widget.onLoadVehicles(force: true);
    return extractFrom(refreshed);
  }
}

// ---------------------------------------------------------------------------
// Enums
// ---------------------------------------------------------------------------

enum _DateFilter { all, thisWeek, thisMonth, last3Months }

// ---------------------------------------------------------------------------
// File-level widget classes
// ---------------------------------------------------------------------------

class _RequestTile extends StatelessWidget {
  const _RequestTile({required this.item});

  final RequestItem item;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0x140F4C43)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x11000000),
            blurRadius: 12,
            offset: Offset(0, 3),
          ),
        ],
      ),
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: item.iconBackground,
              shape: BoxShape.circle,
            ),
            child: Icon(item.icon, color: item.iconColor, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.type,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '#${item.id}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF64748B),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  DateFormat('dd MMM yyyy', 'ar').format(item.date),
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF94A3B8),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                item.amountLabel,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1A6B5C),
                ),
              ),
              const SizedBox(height: 4),
              _StatusBadge(status: item.status),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});

  final RequestStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (label, color, bg) = switch (status) {
      RequestStatus.pending => (
        l10n.statusPending,
        const Color(0xFFB45309),
        const Color(0xFFFEF3C7),
      ),
      RequestStatus.approved => (
        l10n.statusApproved,
        const Color(0xFF166534),
        const Color(0xFFDCFCE7),
      ),
      RequestStatus.rejected => (
        l10n.statusRejected,
        const Color(0xFFB91C1C),
        const Color(0xFFFEE2E2),
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _FilterChipButton extends StatelessWidget {
  const _FilterChipButton({
    required this.label,
    required this.active,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final bool active;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Material(
        color: active ? const Color(0x261A6B5C) : const Color(0xFFE2E8F0),
        borderRadius: BorderRadius.circular(999),
        child: InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            child: Row(
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: active
                        ? const Color(0xFF1A6B5C)
                        : const Color(0xFF334155),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  icon,
                  size: 18,
                  color: active
                      ? const Color(0xFF1A6B5C)
                      : const Color(0xFF334155),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SimplePickerSheet extends StatelessWidget {
  const _SimplePickerSheet({required this.title, required this.options});

  final String title;
  final List<String> options;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            for (final option in options)
              ListTile(
                title: Text(option),
                onTap: () => Navigator.of(context).pop(option),
              ),
          ],
        ),
      ),
    );
  }
}

enum _RequestFormAction {
  financialAdvance,
  purchaseInvoice,
  carWash,
  vehicleInspection,
  generalRequest,
  leave,
}

class _RequestTypeOption {
  const _RequestTypeOption({
    required this.title,
    required this.icon,
    required this.action,
    required this.iconColor,
    required this.iconBackground,
  });

  final String title;
  final IconData icon;
  final _RequestFormAction action;
  final Color iconColor;
  final Color iconBackground;
}

class _RequestTypeSheet extends StatelessWidget {
  const _RequestTypeSheet();

  static const Color _primary = Color(0xFF1A6B5C);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final options = [
      _RequestTypeOption(
        title: l10n.requestTypeFinancialAdvance,
        icon: Icons.payments,
        action: _RequestFormAction.financialAdvance,
        iconColor: const Color(0xFF059669),
        iconBackground: const Color(0xFFD1FAE5),
      ),
      _RequestTypeOption(
        title: l10n.requestTypePurchaseInvoice,
        icon: Icons.receipt_long,
        action: _RequestFormAction.purchaseInvoice,
        iconColor: const Color(0xFF2563EB),
        iconBackground: const Color(0xFFDBEAFE),
      ),
      _RequestTypeOption(
        title: l10n.requestTypeCarWashSheet,
        icon: Icons.auto_awesome,
        action: _RequestFormAction.carWash,
        iconColor: const Color(0xFF0891B2),
        iconBackground: const Color(0xFFE0F2FE),
      ),
      _RequestTypeOption(
        title: l10n.requestTypeCarInspection,
        icon: Icons.build,
        action: _RequestFormAction.vehicleInspection,
        iconColor: const Color(0xFFEA580C),
        iconBackground: const Color(0xFFFFEDD5),
      ),
      _RequestTypeOption(
        title: l10n.requestTypeGeneralRequest,
        icon: Icons.assignment,
        action: _RequestFormAction.generalRequest,
        iconColor: const Color(0xFF475569),
        iconBackground: const Color(0xFFE2E8F0),
      ),
      _RequestTypeOption(
        title: l10n.requestTypeLeaveSheet,
        icon: Icons.beach_access,
        action: _RequestFormAction.leave,
        iconColor: const Color(0xFF7C3AED),
        iconBackground: const Color(0xFFEDE9FE),
      ),
    ];
    final size = MediaQuery.sizeOf(context);

    return Container(
      height: size.height * 0.85,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            const SizedBox(height: 10),
            Container(
              width: 48,
              height: 6,
              decoration: BoxDecoration(
                color: const Color(0xFFE2E8F0),
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.requestTypeSheetTitle,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1,
                ),
                itemCount: options.length,
                itemBuilder: (context, index) {
                  final option = options[index];
                  return _RequestTypeCard(option: option);
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 22),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: _primary,
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(54),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(
                    l10n.cancel,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RequestTypeCard extends StatelessWidget {
  const _RequestTypeCard({required this.option});

  final _RequestTypeOption option;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFF8FAFC),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => Navigator.of(context).pop(option.action),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: option.iconBackground,
                  shape: BoxShape.circle,
                ),
                child: Icon(option.icon, size: 30, color: option.iconColor),
              ),
              const SizedBox(height: 10),
              Text(
                option.title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFF0F172A),
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RequestsEmptyState extends StatelessWidget {
  const _RequestsEmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.inbox_outlined,
              size: 42,
              color: Color(0xFF94A3B8),
            ),
            const SizedBox(height: 10),
            Text(
              context.l10n.requestsNoMatch,
              style: const TextStyle(
                color: Color(0xFF475569),
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RequestsErrorState extends StatelessWidget {
  const _RequestsErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.wifi_off_rounded,
              size: 42,
              color: Color(0xFF94A3B8),
            ),
            const SizedBox(height: 10),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFF475569),
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 14),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: Text(context.l10n.retry),
            ),
          ],
        ),
      ),
    );
  }
}

class _LeaveRequestInput {
  const _LeaveRequestInput({
    required this.leaveType,
    required this.startDate,
    required this.endDate,
    required this.reason,
  });

  final String leaveType;
  final DateTime startDate;
  final DateTime endDate;
  final String reason;
}

class _LeaveRequestSheet extends StatefulWidget {
  const _LeaveRequestSheet();

  @override
  State<_LeaveRequestSheet> createState() => _LeaveRequestSheetState();
}

class _LeaveRequestSheetState extends State<_LeaveRequestSheet> {
  static List<String> _leaveTypes(AppLocalizations l10n) => [
    l10n.leaveTypeAnnual,
    l10n.leaveTypeSick,
    l10n.leaveTypeEmergency,
  ];
  static const _primary = Color(0xFF1A6B5C);

  final _reasonController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  late String _selectedType;
  DateTime? _startDate;
  DateTime? _endDate;

  @override
  void initState() {
    super.initState();
    _selectedType = '';
  }

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final leaveTypes = _leaveTypes(l10n);
    final insets = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(16, 12, 16, 16 + insets),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  child: Container(
                    width: 48,
                    height: 6,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE2E8F0),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  l10n.leaveRequestTitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: _selectedType,
                  decoration: InputDecoration(
                    labelText: l10n.leaveTypeLabel,
                    border: const OutlineInputBorder(),
                  ),
                  items: leaveTypes
                      .map(
                        (type) =>
                            DropdownMenuItem(value: type, child: Text(type)),
                      )
                      .toList(growable: false),
                  onChanged: (value) {
                    if (value == null) return;
                    setState(() => _selectedType = value);
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.event),
                        label: Text(
                          _startDate == null
                              ? l10n.leaveStartDate
                              : DateFormat('yyyy-MM-dd').format(_startDate!),
                        ),
                        onPressed: () => _pickDate(isStart: true),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.event_available),
                        label: Text(
                          _endDate == null
                              ? l10n.leaveEndDate
                              : DateFormat('yyyy-MM-dd').format(_endDate!),
                        ),
                        onPressed: () => _pickDate(isStart: false),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _reasonController,
                  minLines: 3,
                  maxLines: 5,
                  decoration: InputDecoration(
                    labelText: l10n.leaveReasonLabel,
                    border: const OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return l10n.leaveReasonRequired;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                FilledButton(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(50),
                    backgroundColor: _primary,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: _submit,
                  child: Text(l10n.sendRequest),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _pickDate({required bool isStart}) async {
    final now = DateTime.now();
    final initialDate = isStart
        ? (_startDate ?? now)
        : (_endDate ?? _startDate ?? now);

    final selected = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 3),
    );

    if (!mounted || selected == null) return;

    setState(() {
      if (isStart) {
        _startDate = selected;
        if (_endDate != null && _endDate!.isBefore(selected)) {
          _endDate = selected;
        }
      } else {
        _endDate = selected;
      }
    });
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    if (_startDate == null || _endDate == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.leaveDatesRequired)));
      return;
    }
    if (_endDate!.isBefore(_startDate!)) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.leaveEndBeforeStart)));
      return;
    }

    Navigator.of(context).pop(
      _LeaveRequestInput(
        leaveType: _selectedType,
        startDate: _startDate!,
        endDate: _endDate!,
        reason: _reasonController.text.trim(),
      ),
    );
  }
}

// ─── Advance Payment ────────────────────────────────────────────────────────

class _AdvancePaymentInput {
  const _AdvancePaymentInput({
    required this.amount,
    required this.reason,
    this.installments,
  });
  final double amount;
  final String reason;
  final int? installments;
}

class _AdvancePaymentSheet extends StatefulWidget {
  const _AdvancePaymentSheet();
  @override
  State<_AdvancePaymentSheet> createState() => _AdvancePaymentSheetState();
}

class _AdvancePaymentSheetState extends State<_AdvancePaymentSheet> {
  static const _primary = Color(0xFF1A6B5C);
  static const _installmentOptions = [1, 2, 3, 6, 12];

  final _amountController = TextEditingController();
  final _reasonController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  int? _selectedInstallments;

  @override
  void dispose() {
    _amountController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final insets = MediaQuery.of(context).viewInsets.bottom;
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(16, 12, 16, 16 + insets),
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    child: Container(
                      width: 48,
                      height: 6,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE2E8F0),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    l10n.advancePaymentTitle,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _amountController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: l10n.advanceAmountLabel,
                      border: const OutlineInputBorder(),
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return l10n.advanceAmountRequired;
                      }
                      final p = double.tryParse(v.trim());
                      if (p == null || p <= 0) return l10n.advanceAmountInvalid;
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _reasonController,
                    minLines: 3,
                    maxLines: 5,
                    decoration: InputDecoration(
                      labelText: l10n.advanceReasonLabel,
                      border: const OutlineInputBorder(),
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return l10n.advanceReasonRequired;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<int?>(
                    initialValue: _selectedInstallments,
                    decoration: InputDecoration(
                      labelText: l10n.advanceInstallmentsLabel,
                      border: const OutlineInputBorder(),
                    ),
                    items: [
                      DropdownMenuItem<int?>(
                        value: null,
                        child: Text(l10n.advanceNoInstallments),
                      ),
                      ..._installmentOptions.map(
                        (n) => DropdownMenuItem<int?>(
                          value: n,
                          child: Text(l10n.advanceMonthsLabel(n)),
                        ),
                      ),
                    ],
                    onChanged: (v) => setState(() => _selectedInstallments = v),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(50),
                      backgroundColor: _primary,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: _submit,
                    child: Text(l10n.sendRequest),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(
      _AdvancePaymentInput(
        amount: double.parse(_amountController.text.trim()),
        reason: _reasonController.text.trim(),
        installments: _selectedInstallments,
      ),
    );
  }
}

// ─── Invoice ─────────────────────────────────────────────────────────────────

class _InvoiceInput {
  const _InvoiceInput({
    required this.amount,
    required this.attachmentPath,
    required this.attachmentName,
    this.vendorName,
    this.invoiceDate,
    this.description,
  });
  final double amount;
  final String attachmentPath;
  final String attachmentName;
  final String? vendorName;
  final DateTime? invoiceDate;
  final String? description;
}

class _InvoiceSheet extends StatefulWidget {
  const _InvoiceSheet();
  @override
  State<_InvoiceSheet> createState() => _InvoiceSheetState();
}

class _InvoiceSheetState extends State<_InvoiceSheet> {
  static const _primary = Color(0xFF1A6B5C);

  final _amountController = TextEditingController();
  final _vendorController = TextEditingController();
  final _descController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  DateTime? _invoiceDate;
  String? _attachmentPath;
  String? _attachmentName;

  @override
  void dispose() {
    _amountController.dispose();
    _vendorController.dispose();
    _descController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final insets = MediaQuery.of(context).viewInsets.bottom;
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(16, 12, 16, 16 + insets),
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    child: Container(
                      width: 48,
                      height: 6,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE2E8F0),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    l10n.invoiceRequestTitle,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _amountController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: l10n.invoiceAmountLabel,
                      border: const OutlineInputBorder(),
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return l10n.advanceAmountRequired;
                      }
                      final p = double.tryParse(v.trim());
                      if (p == null || p <= 0) return l10n.advanceAmountInvalid;
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _vendorController,
                    decoration: InputDecoration(
                      labelText: l10n.invoiceVendorLabel,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.calendar_today, size: 18),
                    label: Text(
                      _invoiceDate == null
                          ? l10n.invoiceDateLabel
                          : DateFormat('yyyy-MM-dd').format(_invoiceDate!),
                    ),
                    onPressed: _pickDate,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _descController,
                    minLines: 2,
                    maxLines: 4,
                    decoration: InputDecoration(
                      labelText: l10n.invoiceDescLabel,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.attach_file, size: 18),
                    label: Text(
                      _attachmentName == null
                          ? l10n.invoiceAttachLabel
                          : l10n.invoiceAttachSelected(_attachmentName!),
                    ),
                    onPressed: _pickAttachment,
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(50),
                      backgroundColor: _primary,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: _submit,
                    child: Text(l10n.sendRequest),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final selected = await showDatePicker(
      context: context,
      initialDate: _invoiceDate ?? now,
      firstDate: DateTime(now.year - 5),
      lastDate: now,
    );
    if (!mounted || selected == null) return;
    setState(() => _invoiceDate = selected);
  }

  Future<void> _pickAttachment() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['jpg', 'jpeg', 'png', 'heic', 'pdf'],
      allowMultiple: false,
    );

    if (!mounted || result == null || result.files.isEmpty) return;
    final file = result.files.first;
    if (file.path == null || file.path!.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.invoiceFileError)));
      return;
    }

    setState(() {
      _attachmentPath = file.path!.trim();
      _attachmentName = file.name;
    });
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    if (_attachmentPath == null || _attachmentPath!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.invoiceAttachRequired)),
      );
      return;
    }

    final vendor = _vendorController.text.trim();
    final desc = _descController.text.trim();
    Navigator.of(context).pop(
      _InvoiceInput(
        amount: double.parse(_amountController.text.trim()),
        attachmentPath: _attachmentPath!,
        attachmentName: _attachmentName ?? 'invoice_attachment',
        vendorName: vendor.isEmpty ? null : vendor,
        invoiceDate: _invoiceDate,
        description: desc.isEmpty ? null : desc,
      ),
    );
  }
}

// ─── General Request ──────────────────────────────────────────────────────────

class _GeneralRequestInput {
  const _GeneralRequestInput({required this.title, required this.description});
  final String title;
  final String description;
}

class _GeneralRequestSheet extends StatefulWidget {
  const _GeneralRequestSheet();
  @override
  State<_GeneralRequestSheet> createState() => _GeneralRequestSheetState();
}

class _GeneralRequestSheetState extends State<_GeneralRequestSheet> {
  static const _primary = Color(0xFF1A6B5C);

  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final insets = MediaQuery.of(context).viewInsets.bottom;
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(16, 12, 16, 16 + insets),
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    child: Container(
                      width: 48,
                      height: 6,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE2E8F0),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    l10n.generalRequestTitle,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _titleController,
                    decoration: InputDecoration(
                      labelText: l10n.generalSubjectLabel,
                      border: const OutlineInputBorder(),
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return l10n.generalSubjectRequired;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _descController,
                    minLines: 3,
                    maxLines: 6,
                    decoration: InputDecoration(
                      labelText: l10n.generalDetailsLabel,
                      border: const OutlineInputBorder(),
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return l10n.generalDetailsRequired;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(50),
                      backgroundColor: _primary,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: _submit,
                    child: Text(l10n.sendRequest),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(
      _GeneralRequestInput(
        title: _titleController.text.trim(),
        description: _descController.text.trim(),
      ),
    );
  }
}
