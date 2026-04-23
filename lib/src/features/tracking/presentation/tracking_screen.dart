import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/widgets/app_bottom_nav.dart';
import '../../attendance/models/attendance_today_status.dart';
import '../../attendance/presentation/face_scan_screen.dart';
import '../../dashboard/models/employee_tracking_summary.dart';

// ---------------------------------------------------------------------------
// Map mode enum
// ---------------------------------------------------------------------------
enum _MapMode { normal, satellite }

// ---------------------------------------------------------------------------
// TrackingScreen
// ---------------------------------------------------------------------------
class TrackingScreen extends StatefulWidget {
  const TrackingScreen({
    super.key,
    required this.initialTracking,
    required this.initialTodayAttendance,
    required this.onLoadTracking,
    required this.onLoadTodayAttendance,
    required this.onCheckInWithCurrentLocation,
    required this.onCheckOutWithCurrentLocation,
    required this.onSyncCurrentLocation,
  });

  final EmployeeTrackingSummary? initialTracking;
  final AttendanceTodayStatus? initialTodayAttendance;
  final Future<EmployeeTrackingSummary?> Function({
    bool force,
    int hours,
    int limit,
    bool includeHistory,
  })
  onLoadTracking;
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

  @override
  State<TrackingScreen> createState() => _TrackingScreenState();
}

class _TrackingScreenState extends State<TrackingScreen> {
  EmployeeTrackingSummary? _tracking;
  AttendanceTodayStatus? _todayAttendance;
  bool _loading = false;
  bool _actionLoading = false;
  String? _loadError;
  _MapMode _mapMode = _MapMode.normal;
  final MapController _mapController = MapController();

  @override
  void initState() {
    super.initState();
    _tracking = widget.initialTracking;
    _todayAttendance = widget.initialTodayAttendance;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refresh(force: true, syncLocation: true);
    });
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  Future<void> _refresh({bool force = true, bool syncLocation = false}) async {
    if (_loading) return;
    setState(() => _loading = true);

    try {
      if (syncLocation) {
        try {
          await widget.onSyncCurrentLocation();
        } catch (_) {}
      }

      final loaded = await widget.onLoadTracking(
        force: force,
        hours: 24,
        limit: 60,
        includeHistory: true,
      );
      final todayStatus = await widget.onLoadTodayAttendance(force: force);

      if (!mounted) return;
      setState(() {
        _tracking = loaded;
        _todayAttendance = todayStatus;
        _loadError = null;
      });

      final lat = loaded?.latitude;
      final lng = loaded?.longitude;
      if (lat != null && lng != null) {
        try {
          _mapController.move(LatLng(lat, lng), _mapController.camera.zoom);
        } catch (_) {}
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _loadError = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tracking = _tracking;

    return Scaffold(
      backgroundColor: const Color(0xFFF7FAF8),
      appBar: AppBar(
        title: Text(l10n.trackingAttendanceTitle),
        backgroundColor: const Color(0xFF064E3B),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: RefreshIndicator(
        onRefresh: () => _refresh(force: true),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(0, 0, 0, 110),
          children: [
            if (_loadError != null && _loadError!.trim().isNotEmpty)
              Container(
                margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFE2E2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFFCA5A5)),
                ),
                child: Text(
                  _loadError!,
                  style: const TextStyle(
                    color: Color(0xFF991B1B),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            _IntroSection(
              tracking: tracking,
              todayStatus: _todayAttendance,
              loading: _loading || _actionLoading,
              mapMode: _mapMode,
              mapController: _mapController,
              onMapModeChanged: (mode) {
                setState(() {
                  _mapMode = mode;
                });
              },
              onTapMap: () => _openMap(tracking),
              onStartPreparation: () => _startPreparation(context, tracking),
              onRefreshLocation: () =>
                  _refresh(force: true, syncLocation: true),
            ),
          ],
        ),
      ),
      bottomNavigationBar: AppBottomNav(
        selectedIndex: 1,
        onTabTap: (index) {
          if (index == 1) return;
          Navigator.of(context).popUntil((route) => route.isFirst);
        },
      ),
    );
  }

  bool _isInsideWorkZone(EmployeeTrackingSummary? tracking) {
    if (tracking == null || !tracking.hasLocation) return false;
    if ((tracking.geofenceName ?? '').isEmpty) return false;

    final distance = tracking.geofenceDistanceMeters;
    final radius = tracking.geofenceRadiusMeters;

    if (distance == null || radius == null) {
      return true;
    }

    return distance <= radius;
  }

  Future<void> _openMap(EmployeeTrackingSummary? tracking) async {
    final latitude = tracking?.latitude;
    final longitude = tracking?.longitude;
    if (latitude == null || longitude == null) return;

    final encoded = Uri.encodeComponent('$latitude,$longitude');
    final appUri = Uri.parse('geo:$latitude,$longitude?q=$encoded');
    final webUri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=$encoded',
    );

    if (await canLaunchUrl(appUri)) {
      await launchUrl(appUri, mode: LaunchMode.externalApplication);
      return;
    }

    await launchUrl(webUri, mode: LaunchMode.externalApplication);
  }

  Future<void> _startPreparation(
    BuildContext context,
    EmployeeTrackingSummary? tracking,
  ) async {
    if (_actionLoading) return;

    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);

    setState(() {
      _actionLoading = true;
    });

    try {
      if (tracking == null || !tracking.hasLocation) {
        await widget.onSyncCurrentLocation();
        await _refresh(force: true);
      }

      final effectiveTracking = _tracking;
      if (effectiveTracking == null || !effectiveTracking.hasLocation) {
        messenger.showSnackBar(SnackBar(content: Text(l10n.trackingNoData)));
        return;
      }

      if (!_isInsideWorkZone(effectiveTracking)) {
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.trackingOutsideZoneDescription)),
        );
        return;
      }

      final today =
          _todayAttendance ?? await widget.onLoadTodayAttendance(force: true);

      if (today != null && today.hasCheckedIn && today.hasCheckedOut) {
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.trackingAlreadyCheckedOut)),
        );
        return;
      }

      // Open face scan camera
      if (!context.mounted) return;
      final navContext = context;
      final result = await Navigator.of(navContext).push<FaceScanResult>(
        MaterialPageRoute(builder: (_) => const FaceScanScreen()),
      );

      if (result == null || !mounted) return; // user cancelled

      String message;
      if (today == null || !today.hasCheckedIn) {
        message = await widget.onCheckInWithCurrentLocation(
          faceImagePath: result.imagePath,
          confidence: result.confidence,
          livenessScore: result.livenessScore,
        );
      } else {
        message = await widget.onCheckOutWithCurrentLocation(
          faceImagePath: result.imagePath,
          confidence: result.confidence,
          livenessScore: result.livenessScore,
        );
      }

      if (!mounted) return;
      messenger.showSnackBar(SnackBar(content: Text(message)));
      await _refresh(force: true);
    } catch (e) {
      if (!mounted) return;
      messenger.showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) {
        setState(() {
          _actionLoading = false;
        });
      }
    }
  }
}

class _IntroSection extends StatelessWidget {
  const _IntroSection({
    required this.tracking,
    required this.todayStatus,
    required this.loading,
    required this.mapMode,
    required this.mapController,
    required this.onMapModeChanged,
    required this.onTapMap,
    required this.onStartPreparation,
    required this.onRefreshLocation,
  });

  final EmployeeTrackingSummary? tracking;
  final AttendanceTodayStatus? todayStatus;
  final bool loading;
  final _MapMode mapMode;
  final MapController mapController;
  final ValueChanged<_MapMode> onMapModeChanged;
  final VoidCallback onTapMap;
  final VoidCallback onStartPreparation;
  final VoidCallback onRefreshLocation;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final hasLocation = tracking?.hasLocation == true;
    final width = MediaQuery.sizeOf(context).width;
    final compact = width < 380;
    final mapHeight = compact ? 320.0 : 390.0;
    final cardTop = mapHeight - (compact ? 72.0 : 84.0);
    final geofenceName = (tracking?.geofenceName ?? '').trim();
    final worksiteName = geofenceName.isEmpty
        ? l10n.trackingDefaultWorkplace
        : geofenceName;
    final departmentName = (tracking?.departmentName ?? '').trim().isEmpty
        ? '-'
        : tracking!.departmentName!.trim();

    final distanceText = tracking?.geofenceDistanceMeters != null
        ? '${tracking!.geofenceDistanceMeters!.toStringAsFixed(0)}${l10n.trackingMetersSuffix}'
        : '-';

    final etaText = _buildEtaText(l10n, tracking);
    final attendanceDone =
        todayStatus?.hasCheckedIn == true && todayStatus?.hasCheckedOut == true;

    return Stack(
      children: [
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: mapHeight,
          child: Stack(
            fit: StackFit.expand,
            children: [
              _MapBackground(
                tracking: tracking,
                mapMode: mapMode,
                mapController: mapController,
              ),
              Positioned(
                top: compact ? 14 : 20,
                right: compact ? 14 : 20,
                child: _LocationBadge(
                  title: worksiteName,
                  connected: hasLocation,
                ),
              ),
              Positioned(
                top: compact ? 14 : 20,
                left: compact ? 14 : 20,
                child: _MapModeSwitcher(
                  mode: mapMode,
                  onChanged: onMapModeChanged,
                ),
              ),
              Positioned(
                bottom: 100,
                right: compact ? 14 : 20,
                child: Material(
                  color: Colors.white.withValues(alpha: 0.92),
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: onTapMap,
                    child: const Padding(
                      padding: EdgeInsets.all(10),
                      child: Icon(
                        Icons.navigation,
                        color: Color(0xFF005245),
                        size: 22,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: EdgeInsets.only(top: cardTop, left: 16, right: 16),
          child: Container(
            padding: EdgeInsets.fromLTRB(18, compact ? 18 : 22, 18, 18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: const Color(0xFFE5E7EB)),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x14005245),
                  blurRadius: 26,
                  offset: Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              children: [
                Container(
                  width: compact ? 68 : 76,
                  height: compact ? 68 : 76,
                  decoration: BoxDecoration(
                    color: const Color(0xFF8AD5C2).withValues(alpha: 0.35),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.location_on,
                    color: Color(0xFF005245),
                    size: 34,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  l10n.trackingConfirmLocationTitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFF005245),
                    fontSize: compact ? 22 : 25,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _buildStatusDescription(l10n, tracking),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xFF3F4946),
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 14),
                _QuickInfoStrip(
                  recordedAt: tracking?.recordedAt,
                  speedKmh: tracking?.speedKmh,
                  latitude: tracking?.latitude,
                  longitude: tracking?.longitude,
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    SizedBox(
                      width: (width - 16 - 16 - 18 - 18 - 10) / 2,
                      child: _MetricTile(
                        value: _buildAttendanceState(l10n, todayStatus),
                        label: l10n.trackingAttendanceStateLabel,
                        valueColor: const Color(0xFF005245),
                      ),
                    ),
                    SizedBox(
                      width: (width - 16 - 16 - 18 - 18 - 10) / 2,
                      child: _MetricTile(
                        value: departmentName,
                        label: l10n.trackingDepartmentLabel,
                        valueColor: const Color(0xFF1E3A8A),
                      ),
                    ),
                    SizedBox(
                      width: (width - 16 - 16 - 18 - 18 - 10) / 2,
                      child: _MetricTile(
                        value: worksiteName,
                        label: l10n.trackingWorksiteLabel,
                        valueColor: const Color(0xFF7C3AED),
                      ),
                    ),
                    SizedBox(
                      width: (width - 16 - 16 - 18 - 18 - 10) / 2,
                      child: _MetricTile(
                        value: distanceText,
                        label: l10n.trackingDistanceToCenterLabel,
                        valueColor: const Color(0xFF835500),
                      ),
                    ),
                  ],
                ),
                if (tracking?.geofenceDistanceMeters != null &&
                    tracking?.geofenceRadiusMeters != null) ...[
                  const SizedBox(height: 12),
                  _DistanceProgress(
                    distanceMeters: tracking!.geofenceDistanceMeters!,
                    radiusMeters: tracking!.geofenceRadiusMeters!,
                    hintText: l10n.trackingDistanceTrendHint,
                  ),
                ],
                const SizedBox(height: 14),
                _MetricTile(
                  value: etaText,
                  label: l10n.trackingEtaLabel,
                  valueColor: const Color(0xFF005245),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: loading || attendanceDone
                        ? null
                        : onStartPreparation,
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF005245),
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(56),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    icon: loading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Icon(_buildPrimaryActionIcon(todayStatus)),
                    label: Text(_buildPrimaryActionLabel(l10n, todayStatus)),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: loading ? null : onRefreshLocation,
                    icon: loading
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.my_location),
                    label: Text(l10n.trackingConfirmLocationTitle),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                      foregroundColor: const Color(0xFF005245),
                      side: const BorderSide(color: Color(0xFF99B8AF)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  static String _buildStatusDescription(
    AppLocalizations l10n,
    EmployeeTrackingSummary? tracking,
  ) {
    if (tracking == null || !tracking.hasLocation) {
      return l10n.trackingNoData;
    }

    final inside =
        tracking.geofenceInside ??
        ((tracking.geofenceName ?? '').isNotEmpty &&
            ((tracking.geofenceDistanceMeters ?? 0) <=
                (tracking.geofenceRadiusMeters ?? double.infinity)));
    return inside
        ? l10n.trackingInsideZoneDescription
        : l10n.trackingOutsideZoneDescription;
  }

  static String _buildAttendanceState(
    AppLocalizations l10n,
    AttendanceTodayStatus? status,
  ) {
    if (status == null || !status.hasCheckedIn) {
      return l10n.trackingAttendanceNotCheckedIn;
    }
    if (!status.hasCheckedOut) {
      return l10n.trackingAttendanceCheckedIn;
    }
    return l10n.trackingAttendanceCheckedOut;
  }

  static String _buildEtaText(
    AppLocalizations l10n,
    EmployeeTrackingSummary? tracking,
  ) {
    final distance = tracking?.geofenceDistanceMeters;
    final speed = tracking?.speedKmh;

    if (distance == null || speed == null || speed <= 1) {
      return l10n.trackingEtaUnknown;
    }

    final metersPerMinute = speed * 1000 / 60;
    if (metersPerMinute <= 0) {
      return l10n.trackingEtaUnknown;
    }

    final etaMinutes = (distance / metersPerMinute).ceil();
    return '$etaMinutes ${l10n.trackingMinutesSuffix}';
  }

  static String _buildPrimaryActionLabel(
    AppLocalizations l10n,
    AttendanceTodayStatus? status,
  ) {
    if (status == null || !status.hasCheckedIn) {
      return l10n.actionCheckIn;
    }
    if (!status.hasCheckedOut) {
      return l10n.actionCheckOut;
    }
    return l10n.trackingAlreadyCheckedOut;
  }

  static IconData _buildPrimaryActionIcon(AttendanceTodayStatus? status) {
    if (status == null || !status.hasCheckedIn) {
      return Icons.login;
    }
    if (!status.hasCheckedOut) {
      return Icons.logout;
    }
    return Icons.check_circle;
  }
}

class _MapBackground extends StatelessWidget {
  const _MapBackground({
    required this.tracking,
    required this.mapMode,
    required this.mapController,
  });

  final EmployeeTrackingSummary? tracking;
  final _MapMode mapMode;
  final MapController mapController;

  @override
  Widget build(BuildContext context) {
    final latitude = tracking?.latitude;
    final longitude = tracking?.longitude;

    if (latitude == null || longitude == null) {
      return Container(
        color: const Color(0xFFE6E9E7),
        alignment: Alignment.center,
        child: const Icon(Icons.map, size: 60, color: Color(0xFF6F7976)),
      );
    }

    final employeePos = LatLng(latitude, longitude);
    final centerLat = tracking?.geofenceCenterLatitude;
    final centerLng = tracking?.geofenceCenterLongitude;
    final radius = tracking?.geofenceRadiusMeters;

    final tileUrl = mapMode == _MapMode.satellite
        ? 'https://mt1.google.com/vt/lyrs=s&x={x}&y={y}&z={z}'
        : 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';

    return FlutterMap(
      mapController: mapController,
      options: MapOptions(initialCenter: employeePos, initialZoom: 16),
      children: [
        TileLayer(urlTemplate: tileUrl, userAgentPackageName: 'com.nuzum.app'),
        if (centerLat != null && centerLng != null && radius != null)
          CircleLayer(
            circles: [
              CircleMarker(
                point: LatLng(centerLat, centerLng),
                radius: radius,
                useRadiusInMeter: true,
                color: const Color(0xFF005245).withValues(alpha: 0.12),
                borderColor: const Color(0xFF005245).withValues(alpha: 0.5),
                borderStrokeWidth: 2,
              ),
            ],
          ),
        MarkerLayer(
          markers: [
            Marker(
              point: employeePos,
              width: 44,
              height: 44,
              child: const Icon(
                Icons.person_pin_circle,
                color: Color(0xFF005245),
                size: 44,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _MapModeSwitcher extends StatelessWidget {
  const _MapModeSwitcher({required this.mode, required this.onChanged});

  final _MapMode mode;
  final ValueChanged<_MapMode> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _MapModeChip(
            icon: Icons.map,
            label: l10n.trackingMapModeNormal,
            active: mode == _MapMode.normal,
            onTap: () => onChanged(_MapMode.normal),
          ),
          const SizedBox(width: 4),
          _MapModeChip(
            icon: Icons.satellite_alt,
            label: l10n.trackingMapModeSatellite,
            active: mode == _MapMode.satellite,
            onTap: () => onChanged(_MapMode.satellite),
          ),
        ],
      ),
    );
  }
}

class _MapModeChip extends StatelessWidget {
  const _MapModeChip({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: active ? const Color(0xFF005245) : const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 14,
              color: active ? Colors.white : const Color(0xFF334155),
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: active ? Colors.white : const Color(0xFF334155),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DistanceProgress extends StatelessWidget {
  const _DistanceProgress({
    required this.distanceMeters,
    required this.radiusMeters,
    required this.hintText,
  });

  final double distanceMeters;
  final double radiusMeters;
  final String hintText;

  @override
  Widget build(BuildContext context) {
    final safeRadius = radiusMeters <= 0 ? 1 : radiusMeters;
    final ratio = (1 - (distanceMeters / safeRadius)).clamp(0.0, 1.0);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 8,
              backgroundColor: const Color(0xFFE2E8F0),
              color: const Color(0xFF0F766E),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            hintText,
            style: const TextStyle(
              color: Color(0xFF475569),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickInfoStrip extends StatelessWidget {
  const _QuickInfoStrip({
    required this.recordedAt,
    required this.speedKmh,
    required this.latitude,
    required this.longitude,
  });

  final DateTime? recordedAt;
  final double? speedKmh;
  final double? latitude;
  final double? longitude;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lastUpdate = recordedAt == null
        ? '-'
        : '${recordedAt!.hour.toString().padLeft(2, '0')}:${recordedAt!.minute.toString().padLeft(2, '0')}';
    final speed = speedKmh == null
        ? '-'
        : '${speedKmh!.toStringAsFixed(1)} ${l10n.trackingSpeedUnit}';
    final coords = (latitude == null || longitude == null)
        ? '-'
        : '${latitude!.toStringAsFixed(4)}, ${longitude!.toStringAsFixed(4)}';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Expanded(
            child: _InlineInfo(
              label: l10n.trackingLastUpdateLabel,
              value: lastUpdate,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _InlineInfo(label: l10n.trackingSpeedLabel, value: speed),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _InlineInfo(
              label: l10n.trackingCoordinatesLabel,
              value: coords,
            ),
          ),
        ],
      ),
    );
  }
}

class _InlineInfo extends StatelessWidget {
  const _InlineInfo({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 11,
            color: Color(0xFF64748B),
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 12,
            color: Color(0xFF0F172A),
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _LocationBadge extends StatelessWidget {
  const _LocationBadge({required this.title, required this.connected});

  final String title;
  final bool connected;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.65)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: connected
                  ? const Color(0xFF22C55E)
                  : const Color(0xFFEF4444),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            title,
            style: const TextStyle(
              color: Color(0xFF005245),
              fontWeight: FontWeight.w800,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.value,
    required this.label,
    required this.valueColor,
  });

  final String value;
  final String label;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F4F2),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: valueColor,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF3F4946),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
