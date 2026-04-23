import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../state/app_state.dart';
import '../models/vehicles_overview.dart';
import '../../requests/presentation/car_wash_request_screen.dart';
import '../../requests/presentation/maintenance_request_screen.dart';
import '../../requests/presentation/fault_report_screen.dart';
import '../../requests/presentation/accident_report_screen.dart';

class VehicleDetailsScreen extends StatelessWidget {
  const VehicleDetailsScreen({
    super.key,
    required this.vehicle,
    required this.operations,
    required this.imageUrl,
  });

  final AssignedVehicle vehicle;
  final List<VehicleOperation> operations;
  final String imageUrl;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final statusStyle = _statusStyle(vehicle.status, l10n);

    return Scaffold(
      backgroundColor: const Color(0xFFF1F4F2),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF1F4F2),
        foregroundColor: const Color(0xFF005245),
        elevation: 0,
        title: Text(
          l10n.vehicleDetailsTitle,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.more_vert),
            tooltip: l10n.vehicleDetailsMore,
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 18),
          children: [
            _HeroVehicleCard(
              imageUrl: imageUrl,
              statusLabel: statusStyle.label,
              statusColor: statusStyle.background,
              statusTextColor: statusStyle.foreground,
              title: vehicle.displayName,
              subtitle: vehicle.color.isEmpty
                  ? l10n.vehicleDefaultSubtitle
                  : vehicle.color,
              plate: vehicle.plateDisplay,
            ),
            const SizedBox(height: 14),
            _StatsGrid(vehicle: vehicle, operations: operations),
            const SizedBox(height: 18),
            _QuickServicesGrid(vehicle: vehicle),
            const SizedBox(height: 18),
            _OperationsTimeline(operations: operations),
          ],
        ),
      ),
    );
  }
}

class _HeroVehicleCard extends StatelessWidget {
  const _HeroVehicleCard({
    required this.imageUrl,
    required this.statusLabel,
    required this.statusColor,
    required this.statusTextColor,
    required this.title,
    required this.subtitle,
    required this.plate,
  });

  final String imageUrl;
  final String statusLabel;
  final Color statusColor;
  final Color statusTextColor;
  final String title;
  final String subtitle;
  final String plate;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14005245),
            blurRadius: 24,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 220,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return const DecoratedBox(
                        decoration: BoxDecoration(color: Color(0xFFDDE5E2)),
                        child: Center(
                          child: Icon(
                            Icons.directions_car_filled_rounded,
                            size: 72,
                            color: Color(0xFF5B716B),
                          ),
                        ),
                      );
                    },
                  ),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [Color(0xB3000000), Color(0x1A000000)],
                      ),
                    ),
                  ),
                  PositionedDirectional(
                    top: 14,
                    end: 14,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: statusColor,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        statusLabel,
                        style: TextStyle(
                          color: statusTextColor,
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            color: Color(0xFF005245),
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          subtitle,
                          style: const TextStyle(
                            color: Color(0xFF60716D),
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0F3F2),
                      borderRadius: BorderRadius.circular(12),
                      border: const Border(
                        right: BorderSide(color: Color(0xFF005245), width: 3),
                      ),
                    ),
                    child: Column(
                      children: [
                        Text(
                          context.l10n.vehiclePlateLabel,
                          style: const TextStyle(
                            color: Color(0xFF768683),
                            fontWeight: FontWeight.w700,
                            fontSize: 11,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          plate,
                          style: const TextStyle(
                            color: Color(0xFF005245),
                            fontWeight: FontWeight.w900,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatsGrid extends StatelessWidget {
  const _StatsGrid({required this.vehicle, required this.operations});

  final AssignedVehicle vehicle;
  final List<VehicleOperation> operations;

  @override
  Widget build(BuildContext context) {
    final latestOperation = operations.isNotEmpty ? operations.first : null;

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _StatTile(
                icon: Icons.speed,
                iconColor: const Color(0xFF005245),
                iconBackground: const Color(0x14005245),
                title: context.l10n.vehicleOpCount,
                value: '${operations.length}',
                suffix: context.l10n.vehicleOpCountSuffix,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatTile(
                icon: Icons.local_gas_station,
                iconColor: const Color(0xFF835500),
                iconBackground: const Color(0x1AFFAE2C),
                title: context.l10n.vehicleCurrentStatus,
                value: _statusStyle(vehicle.status, context.l10n).label,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            color: const Color(0xFF005245),
            borderRadius: BorderRadius.circular(18),
            boxShadow: const [
              BoxShadow(
                color: Color(0x20005245),
                blurRadius: 16,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.calendar_month, color: Colors.white),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.vehicleLastOpLabel,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.85),
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _formatDate(latestOperation?.date, context.l10n),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  context.l10n.vehicleLiveRecord,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.iconColor,
    required this.iconBackground,
    required this.title,
    required this.value,
    this.suffix,
  });

  final IconData icon;
  final Color iconColor;
  final Color iconBackground;
  final String title;
  final String value;
  final String? suffix;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: iconBackground,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
              color: Color(0xFF6C7C78),
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: value,
                  style: const TextStyle(
                    color: Color(0xFF12211F),
                    fontWeight: FontWeight.w900,
                    fontSize: 20,
                  ),
                ),
                if (suffix != null)
                  TextSpan(
                    text: ' $suffix',
                    style: const TextStyle(
                      color: Color(0xFF6C7C78),
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickServicesGrid extends StatefulWidget {
  const _QuickServicesGrid({required this.vehicle});

  final AssignedVehicle vehicle;

  @override
  State<_QuickServicesGrid> createState() => _QuickServicesGridState();
}

class _QuickServicesGridState extends State<_QuickServicesGrid> {
  Future<void> _handleCarWash() async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (context) => CarWashRequestScreen(vehicle: widget.vehicle),
      ),
    );
    if (result == true && mounted) {
      context.read<AppState>().loadVehiclesOverview(force: true);
    }
  }

  Future<void> _handleMaintenance() async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (context) => MaintenanceRequestScreen(vehicle: widget.vehicle),
      ),
    );
    if (result == true && mounted) {
      context.read<AppState>().loadVehiclesOverview(force: true);
    }
  }

  Future<void> _handleFault() async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (context) => FaultReportScreen(vehicle: widget.vehicle),
      ),
    );
    if (result == true && mounted) {
      context.read<AppState>().loadVehiclesOverview(force: true);
    }
  }

  Future<void> _handleAccident() async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (context) => AccidentReportScreen(vehicle: widget.vehicle),
      ),
    );
    if (result == true && mounted) {
      context.read<AppState>().loadVehiclesOverview(force: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            l10n.vehicleQuickServices,
            style: const TextStyle(
              color: Color(0xFF005245),
              fontWeight: FontWeight.w800,
              fontSize: 18,
            ),
          ),
        ),
        const SizedBox(height: 12),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.4,
          children: [
            _ServiceAction(
              icon: Icons.cleaning_services,
              iconColor: const Color(0xFF2563EB),
              iconBackground: const Color(0x142563EB),
              label: l10n.vehicleServiceWash,
              onTap: _handleCarWash,
            ),
            _ServiceAction(
              icon: Icons.build,
              iconColor: const Color(0xFF005245),
              iconBackground: const Color(0x14005245),
              label: l10n.vehicleServiceMaintenance,
              onTap: _handleMaintenance,
            ),
            _ServiceAction(
              icon: Icons.warning_amber_rounded,
              iconColor: const Color(0xFF835500),
              iconBackground: const Color(0x1AFFAE2C),
              label: l10n.vehicleServiceFault,
              onTap: _handleFault,
            ),
            _ServiceAction(
              icon: Icons.car_crash,
              iconColor: const Color(0xFFBA1A1A),
              iconBackground: const Color(0x1AFFDAD6),
              label: l10n.vehicleServiceAccident,
              onTap: _handleAccident,
            ),
          ],
        ),
      ],
    );
  }
}

class _ServiceAction extends StatelessWidget {
  const _ServiceAction({
    required this.icon,
    required this.iconColor,
    required this.iconBackground,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final Color iconBackground;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final content = Ink(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: iconBackground,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 26),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
          ),
        ],
      ),
    );

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: content,
    );
  }
}

class _OperationsTimeline extends StatelessWidget {
  const _OperationsTimeline({required this.operations});

  final List<VehicleOperation> operations;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.vehicleLastOpsTitle,
            style: const TextStyle(
              color: Color(0xFF111827),
              fontWeight: FontWeight.w800,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 8),
          if (operations.isEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                l10n.vehicleNoOpsDetail,
                style: const TextStyle(
                  color: Color(0xFF64748B),
                  fontWeight: FontWeight.w600,
                ),
              ),
            )
          else
            ...operations
                .take(10)
                .map((item) => _OperationRow(operation: item)),
        ],
      ),
    );
  }
}

class _OperationRow extends StatelessWidget {
  const _OperationRow({required this.operation});

  final VehicleOperation operation;

  @override
  Widget build(BuildContext context) {
    final opStyle = _operationStyle(operation.type, context.l10n);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: opStyle.iconBackground,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(opStyle.icon, color: opStyle.iconColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  opStyle.label,
                  style: const TextStyle(
                    color: Color(0xFF111827),
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _formatDate(operation.date, context.l10n),
                  style: const TextStyle(
                    color: Color(0xFF64748B),
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          if (operation.pdfUrl != null)
            _PdfButton(url: operation.pdfUrl!)
          else
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0x140EA54B),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                context.l10n.vehicleOpCompleted,
                style: const TextStyle(
                  color: Color(0xFF0E9F4B),
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _PdfButton extends StatelessWidget {
  const _PdfButton({required this.url});

  final String url;

  Future<void> _open(BuildContext context) async {
    final uri = Uri.parse(url);
    try {
      final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!opened && context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.l10n.vehiclePdfError)));
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.l10n.vehiclePdfError)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _open(context),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0x14BA1A1A),
          borderRadius: BorderRadius.circular(999),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.picture_as_pdf, size: 14, color: Color(0xFFBA1A1A)),
            SizedBox(width: 4),
            Text(
              'PDF',
              style: TextStyle(
                color: Color(0xFFBA1A1A),
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OperationStyle {
  const _OperationStyle({
    required this.label,
    required this.icon,
    required this.iconColor,
    required this.iconBackground,
  });

  final String label;
  final IconData icon;
  final Color iconColor;
  final Color iconBackground;
}

_OperationStyle _operationStyle(String type, AppLocalizations l10n) {
  switch (type.trim().toLowerCase()) {
    case 'pickup':
      return _OperationStyle(
        label: l10n.vehicleOpPickup,
        icon: Icons.assignment_return,
        iconColor: const Color(0xFF6D28D9),
        iconBackground: const Color(0x146D28D9),
      );
    case 'delivery':
      return _OperationStyle(
        label: l10n.vehicleOpDelivery,
        icon: Icons.local_shipping,
        iconColor: const Color(0xFF2563EB),
        iconBackground: const Color(0x142563EB),
      );
    default:
      return _OperationStyle(
        label: l10n.vehicleOpGeneral,
        icon: Icons.build,
        iconColor: const Color(0xFF005245),
        iconBackground: const Color(0x14005245),
      );
  }
}

class _StatusStyle {
  const _StatusStyle({
    required this.label,
    required this.background,
    required this.foreground,
  });

  final String label;
  final Color background;
  final Color foreground;
}

_StatusStyle _statusStyle(String value, AppLocalizations l10n) {
  final status = value.trim().toLowerCase();
  switch (status) {
    case 'available':
      return _StatusStyle(
        label: l10n.vehicleStatusAvailable,
        background: const Color(0xFFD1FAE5),
        foreground: const Color(0xFF047857),
      );
    case 'in_workshop':
      return _StatusStyle(
        label: l10n.vehicleStatusInWorkshop,
        background: const Color(0xFFFEF3C7),
        foreground: const Color(0xFFB45309),
      );
    case 'out_of_service':
      return _StatusStyle(
        label: l10n.vehicleStatusOutOfService,
        background: const Color(0xFFFEE2E2),
        foreground: const Color(0xFFB91C1C),
      );
    case 'in_project':
      return _StatusStyle(
        label: l10n.vehicleStatusInProject,
        background: const Color(0xFFDBEAFE),
        foreground: const Color(0xFF1D4ED8),
      );
    default:
      return _StatusStyle(
        label: l10n.vehicleStatusActive,
        background: const Color(0x1F22C55E),
        foreground: const Color(0xFF15803D),
      );
  }
}

String _formatDate(DateTime? date, AppLocalizations l10n) {
  if (date == null) return l10n.vehicleDateUnavailable;
  return DateFormat('dd MMM yyyy', 'ar').format(date.toLocal());
}
