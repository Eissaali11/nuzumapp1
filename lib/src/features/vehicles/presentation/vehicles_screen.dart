import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/localization/app_locale_mode.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/widgets/app_bottom_nav.dart';
import '../../account/presentation/account_screen.dart';
import '../../notifications/presentation/notifications_screen.dart';
import '../../requests/presentation/requests_screen.dart';
import '../models/vehicles_overview.dart';
import 'vehicle_details_screen.dart';

class VehiclesScreen extends StatefulWidget {
  const VehiclesScreen({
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
  State<VehiclesScreen> createState() => _VehiclesScreenState();
}

class _VehiclesScreenState extends State<VehiclesScreen> {
  VehiclesOverview? _overview;
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _overview = widget.initialOverview;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _load(force: _overview == null);
    });
  }

  Future<void> _load({bool force = false}) async {
    if (_loading) return;

    setState(() {
      _loading = true;
      if (force) {
        _error = null;
      }
    });

    try {
      final next = await widget.onLoadVehicles(force: force);
      if (!mounted) return;
      setState(() {
        _overview = next;
        _error = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'تعذر تحميل بيانات المركبات حالياً.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final current = _overview?.currentVehicle;
    final vehicles = _overview?.assignedVehicles ?? const <AssignedVehicle>[];
    final operations = _overview?.operations ?? const <VehicleOperation>[];

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8F7),
      body: RefreshIndicator(
        onRefresh: () => _load(force: true),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverAppBar(
              pinned: true,
              elevation: 0,
              backgroundColor: const Color(0xFFF6F8F7).withValues(alpha: 0.94),
              surfaceTintColor: Colors.transparent,
              titleSpacing: 16,
              title: Row(
                children: [
                  const Icon(
                    Icons.directions_car_filled_rounded,
                    color: Color(0xFF1A6B5C),
                    size: 30,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    l10n.vehicles,
                    style: const TextStyle(
                      color: Color(0xFF1A6B5C),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              actions: [
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 12),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: const Color(0x1F1A6B5C),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: IconButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const NotificationsScreen(),
                          ),
                        );
                      },
                      icon: const Icon(
                        Icons.notifications_outlined,
                        color: Color(0xFF1A6B5C),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_error != null)
                      _ErrorBanner(
                        message: _error!,
                        onRetry: () => _load(force: true),
                      ),
                    _VehicleHero(
                      vehicle: current,
                      latestOperation: _findLatestForVehicle(
                        operations,
                        current?.id,
                      ),
                      totalVehicles: vehicles.length,
                      maintenanceCars: _overview?.maintenanceCars ?? 0,
                      onInfoTap: () {
                        if (current != null) {
                          _openDetails(current, vehicles.indexOf(current));
                        }
                      },
                    ),
                    const SizedBox(height: 14),
                    _QuickActionsGrid(),
                    const SizedBox(height: 20),
                    _SectionHeader(
                      title: l10n.vehiclesMyAssigned,
                      actionLabel: l10n.viewAll,
                    ),
                    const SizedBox(height: 10),
                    if (vehicles.isEmpty)
                      _EmptyBox(message: l10n.vehiclesNoAssigned)
                    else
                      ...List.generate(vehicles.length, (index) {
                        final vehicle = vehicles[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _AssignedVehicleCard(
                            vehicle: vehicle,
                            imageUrl: _vehicleImageUrl(index),
                            onTap: () => _openDetails(vehicle, index),
                          ),
                        );
                      }),
                    const SizedBox(height: 8),
                    _SectionHeader(title: l10n.vehiclesRecentOps),
                    const SizedBox(height: 10),
                    if (operations.isEmpty)
                      _EmptyBox(message: l10n.vehiclesNoOps)
                    else
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        child: Column(
                          children: operations
                              .take(6)
                              .map(
                                (item) => _OperationListItem(operation: item),
                              )
                              .toList(growable: false),
                        ),
                      ),
                    const SizedBox(height: 90),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: AppBottomNav(
        selectedIndex: 3,
        onTabTap: (index) {
          if (index == 3) return;
          if (index == 0) {
            Navigator.of(context).pop();
            return;
          }
          if (index == 2) {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => RequestsScreen(
                  userName: widget.userName,
                  employeeBadge: widget.employeeBadge,
                  userRole: widget.userRole,
                  localeMode: widget.localeMode,
                  onLocaleModeChanged: widget.onLocaleModeChanged,
                  onLogout: widget.onLogout,
                  onLoadVehicles: widget.onLoadVehicles,
                  initialOverview: _overview,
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
                '${l10n.bottomNavVehicles} - ${l10n.comingSoonShort}',
              ),
            ),
          );
        },
      ),
    );
  }

  VehicleOperation? _findLatestForVehicle(
    List<VehicleOperation> operations,
    String? vehicleId,
  ) {
    if (vehicleId == null || vehicleId.trim().isEmpty) return null;

    for (final item in operations) {
      if (item.carId == vehicleId) {
        return item;
      }
    }
    return null;
  }

  void _openDetails(AssignedVehicle vehicle, int index) {
    final allOperations = _overview?.operations ?? const <VehicleOperation>[];
    final vehicleOperations =
        _overview?.operationsForVehicle(vehicle.id) ??
        const <VehicleOperation>[];
    final operations = vehicleOperations.isNotEmpty
        ? vehicleOperations
        : allOperations;

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => VehicleDetailsScreen(
          vehicle: vehicle,
          operations: operations,
          imageUrl: _vehicleImageUrl(index),
        ),
      ),
    );
  }
}

class _VehicleHero extends StatelessWidget {
  const _VehicleHero({
    required this.vehicle,
    required this.latestOperation,
    required this.totalVehicles,
    required this.maintenanceCars,
    required this.onInfoTap,
  });

  final AssignedVehicle? vehicle;
  final VehicleOperation? latestOperation;
  final int totalVehicles;
  final int maintenanceCars;
  final VoidCallback onInfoTap;

  @override
  Widget build(BuildContext context) {
    if (vehicle == null) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          context.l10n.vehicleNoCurrentVehicle,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      );
    }

    final status = _statusStyle(vehicle!.status, context.l10n);

    return Container(
      height: 260,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A000000),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.network(
              _vehicleImageUrl(0),
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return const ColoredBox(
                  color: Color(0xFFD2DAD7),
                  child: Center(
                    child: Icon(
                      Icons.directions_car_filled_rounded,
                      size: 80,
                      color: Color(0xFF627774),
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
                  colors: [Color(0xD9000000), Color(0x2D000000)],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: status.background,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          status.label,
                          style: TextStyle(
                            color: status.foreground,
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: onInfoTap,
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.white.withValues(alpha: 0.22),
                          foregroundColor: Colors.white,
                        ),
                        icon: const Icon(Icons.info_outline),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Text(
                    vehicle!.displayName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _PlateBadge(plate: vehicle!.plateDisplay),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      border: Border(
                        top: BorderSide(
                          color: Colors.white.withValues(alpha: 0.25),
                        ),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: _HeroInfo(
                            label: context.l10n.vehicleLastTrip,
                            value: _formatDate(
                              latestOperation?.date,
                              context.l10n,
                            ),
                          ),
                        ),
                        Expanded(
                          child: _HeroInfo(
                            label: context.l10n.vehicleCountLabel,
                            value: '$totalVehicles',
                            withBorders: true,
                          ),
                        ),
                        Expanded(
                          child: _HeroInfo(
                            label: context.l10n.vehicleMaintenanceLabel,
                            value: '$maintenanceCars',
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

class _HeroInfo extends StatelessWidget {
  const _HeroInfo({
    required this.label,
    required this.value,
    this.withBorders = false,
  });

  final String label;
  final String value;
  final bool withBorders;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: withBorders
          ? BoxDecoration(
              border: Border(
                right: BorderSide(color: Colors.white.withValues(alpha: 0.2)),
                left: BorderSide(color: Colors.white.withValues(alpha: 0.2)),
              ),
            )
          : null,
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.68),
              fontWeight: FontWeight.w600,
              fontSize: 10,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _PlateBadge extends StatelessWidget {
  const _PlateBadge({required this.plate});

  final String plate;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: const Color(0xFF101918), width: 1.5),
        ),
        child: Text(
          plate,
          style: const TextStyle(
            color: Color(0xFF101918),
            fontWeight: FontWeight.w800,
            fontSize: 12,
          ),
        ),
      ),
    );
  }
}

class _QuickActionsGrid extends StatelessWidget {
  const _QuickActionsGrid();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      children: [
        Expanded(
          child: _QuickActionItem(
            icon: Icons.build,
            bg: const Color(0x1F1A6B5C),
            color: const Color(0xFF1A6B5C),
            label: l10n.vehicleActionInspect,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _QuickActionItem(
            icon: Icons.opacity,
            bg: const Color(0x1F1A6B5C),
            color: const Color(0xFF1A6B5C),
            label: l10n.vehicleActionWash,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _QuickActionItem(
            icon: Icons.warning_amber_rounded,
            bg: const Color(0x1FFFCDD2),
            color: const Color(0xFFB71C1C),
            label: l10n.vehicleActionFault,
          ),
        ),
      ],
    );
  }
}

class _QuickActionItem extends StatelessWidget {
  const _QuickActionItem({
    required this.icon,
    required this.bg,
    required this.color,
    required this.label,
  });

  final IconData icon;
  final Color bg;
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$label - ${context.l10n.comingSoonShort}')),
        );
      },
      child: Ink(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0x141A6B5C)),
        ),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        child: Column(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
              child: Icon(icon, color: color),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, this.actionLabel});

  final String title;
  final String? actionLabel;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 18,
              color: Color(0xFF111827),
            ),
          ),
        ),
        if (actionLabel != null)
          Text(
            actionLabel!,
            style: const TextStyle(
              color: Color(0xFF1A6B5C),
              fontWeight: FontWeight.w700,
            ),
          ),
      ],
    );
  }
}

class _AssignedVehicleCard extends StatelessWidget {
  const _AssignedVehicleCard({
    required this.vehicle,
    required this.imageUrl,
    required this.onTap,
  });

  final AssignedVehicle vehicle;
  final String imageUrl;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final status = _statusStyle(vehicle.status, context.l10n);

    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Ink(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0x141A6B5C)),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.network(
                imageUrl,
                width: 64,
                height: 64,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: 64,
                    height: 64,
                    color: const Color(0xFFE6ECEA),
                    child: const Icon(
                      Icons.directions_car,
                      color: Color(0xFF60716D),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    vehicle.displayName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    vehicle.plateDisplay,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF64748B),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
              decoration: BoxDecoration(
                color: status.background,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                status.label,
                style: TextStyle(
                  color: status.foreground,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OperationListItem extends StatelessWidget {
  const _OperationListItem({required this.operation});

  final VehicleOperation operation;

  @override
  Widget build(BuildContext context) {
    final style = _operationStyle(operation.type, context.l10n);

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0x0F1A6B5C))),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: style.iconBackground,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(style.icon, color: style.iconColor),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  style.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Text(
                      _formatDate(operation.date, context.l10n),
                      style: const TextStyle(
                        color: Color(0xFF64748B),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if ((operation.carPlateNumber ?? '').isNotEmpty) ...[
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          operation.carPlateNumber!,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFF1A6B5C),
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          if ((operation.pdfUrl ?? '').isNotEmpty)
            _OperationPdfAction(url: operation.pdfUrl!)
          else
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0x160EA54B),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                context.l10n.vehicleOpCompleted,
                style: const TextStyle(
                  color: Color(0xFF0E9F4B),
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _OperationPdfAction extends StatelessWidget {
  const _OperationPdfAction({required this.url});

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
    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: () => _open(context),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: const Color(0x14BA1A1A),
          borderRadius: BorderRadius.circular(999),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.picture_as_pdf, size: 12, color: Color(0xFFBA1A1A)),
            SizedBox(width: 4),
            Text(
              'PDF',
              style: TextStyle(
                color: Color(0xFFBA1A1A),
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyBox extends StatelessWidget {
  const _EmptyBox({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        message,
        style: const TextStyle(
          color: Color(0xFF64748B),
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFFFE2E2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFCA5A5)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: Color(0xFFB91C1C)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: Color(0xFF991B1B),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          TextButton(
            onPressed: onRetry,
            child: Text(context.l10n.vehicleRetry),
          ),
        ],
      ),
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
        background: const Color(0x1F10B981),
        foreground: const Color(0xFF047857),
      );
    case 'in_workshop':
      return _StatusStyle(
        label: l10n.vehicleStatusInWorkshop,
        background: const Color(0x1FFF9800),
        foreground: const Color(0xFFB45309),
      );
    case 'out_of_service':
      return _StatusStyle(
        label: l10n.vehicleStatusOutOfService,
        background: const Color(0x1FEF4444),
        foreground: const Color(0xFFB91C1C),
      );
    case 'in_project':
      return _StatusStyle(
        label: l10n.vehicleStatusInProject,
        background: const Color(0x1F22C55E),
        foreground: const Color(0xFF15803D),
      );
    default:
      return _StatusStyle(
        label: l10n.vehicleStatusActive,
        background: const Color(0x1F22C55E),
        foreground: const Color(0xFF15803D),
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
        iconColor: const Color(0xFF7C3AED),
        iconBackground: const Color(0x147C3AED),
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
        iconColor: const Color(0xFF1A6B5C),
        iconBackground: const Color(0x141A6B5C),
      );
  }
}

String _vehicleImageUrl(int index) {
  const images = [
    'https://lh3.googleusercontent.com/aida-public/AB6AXuD0dYo2opl4OyvpuR83q1pWCd5Mgf0663xNFfPmlhQH7fw2ro7YpWnSybQZuSzvF4mNN_U-d25YuHHczxfgqBuZgb3veA11oL0pBPeAXVJDG6jQx72YEq49Oki7RwMe3y4yKHN4gJQ5N5YdAJhcCPzTPFvCRwTMZvyhEK7x7hwnCjrpm80V7-1NkqrXDJa9h8oW6af6u4woRaifTh69sqvd2xX-hfSsd6_mfDuJ3ilMgnBGYfYQCl4C5N-7WbJckGX_lsXL6nDN7Mw3',
    'https://lh3.googleusercontent.com/aida-public/AB6AXuCVdYYgQid4gQYd9Pf7xcFuD7lho3BfGm1voUrYD9p8OSEGrcH9luCYJGwuHKa7PYJVHJueEFhv9NdIueflN9LEP_DL7_F78xtxrq6B1z0jtmxkm0e_vpyMLnWvKj61EtwdJVZY8s4hTRvA4dqbUa815eU8mYgVn9KA_hDbfZ9N7UqfgWlmjKKMum4bbuvGsSez0p6BxpKAamFxigbz3nkU6iVClIgXsmbf6P8HjrAeRnBBMK2j_ddzKz2Vpj3q9iUlfUMFSSS5YBA',
    'https://lh3.googleusercontent.com/aida-public/AB6AXuA5rYuKfsSbMdeaQEmsuhq_8dzxFCRKd0j8Dn_cEa117cS2IEahctbgDOIEYOodx4_rtVantu8rynCUGYEm5I7qCFjAnx0elxRf2LHVffpFQPJAiUl4PqYtcjpJFO5LUAOD75Hy6eRxX-ka3y8Igzja8iao-Hh0_k8NYA9PYKHWldr0CFEZv3ATxEWbph5VBNBx_nWQw1X2WocVVxjAI59zWGwiUAOSFiPq2XFQXPC3e_Ji5T3h0d81On2acUFTTEJpw3pKJZvgd-v6',
  ];

  return images[index % images.length];
}

String _formatDate(DateTime? date, AppLocalizations l10n) {
  if (date == null) return l10n.vehicleDateUnavailable;
  return DateFormat('dd MMM yyyy', 'ar').format(date.toLocal());
}
