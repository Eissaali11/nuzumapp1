import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:provider/provider.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/widgets/app_bottom_nav.dart';
import '../../../state/app_state.dart';

class AccountSettingsScreen extends StatefulWidget {
  const AccountSettingsScreen({
    super.key,
    required this.userName,
    required this.employeeBadge,
    this.userRole,
    required this.onLogout,
  });

  final String userName;
  final String employeeBadge;
  final String? userRole;
  final Future<void> Function() onLogout;

  static String _initials(String name) {
    final cleaned = name.trim();
    if (cleaned.isEmpty) return '—';
    final parts = cleaned
        .split(RegExp(r'\s+'))
        .where((e) => e.isNotEmpty)
        .toList();
    if (parts.length == 1) return parts.first.substring(0, 1);
    return '${parts.first.substring(0, 1)}.${parts[1].substring(0, 1)}';
  }

  @override
  State<AccountSettingsScreen> createState() => _AccountSettingsScreenState();
}

class _AccountSettingsScreenState extends State<AccountSettingsScreen> {
  // Documents expiry dates
  DateTime _iqamaExpiry = DateTime(2025, 6, 12);
  DateTime _licenseExpiry = DateTime(2026, 2, 20);
  DateTime _passportExpiry = DateTime(2028, 11, 5);

  // Personal data controllers
  final _absherPhoneCtrl = TextEditingController(text: '059 123 4567');
  DateTime? _birthDate = DateTime(1990, 5, 15);
  final _workPhoneCtrl = TextEditingController(text: '054 987 6543');

  // Residence controllers
  final _mapLinkCtrl = TextEditingController(
    text: 'https://maps.google.com/?q=24.7136,46.6753',
  );
  final _residenceNotesCtrl = TextEditingController();

  // Image picker
  final _picker = ImagePicker();
  String? _identityImagePath;
  String? _licenseImagePath;
  String? _passportImagePath;
  String? _personalImagePath;
  final List<String> _housingImagePaths = [];
  bool _isSaving = false;

  // Track which fields the user actually modified
  bool _licenseExpiryChanged = false;
  bool _iqamaExpiryChanged = false;

  @override
  void dispose() {
    _absherPhoneCtrl.dispose();
    _workPhoneCtrl.dispose();
    _mapLinkCtrl.dispose();
    _residenceNotesCtrl.dispose();
    super.dispose();
  }

  String _formatDate(DateTime d) => DateFormat('yyyy/MM/dd').format(d);

  Future<void> _pickDate(
    BuildContext context,
    DateTime initial,
    void Function(DateTime) onPicked,
  ) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: DateTime(2040),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(
            primary: Color(0xFF1A6B5C),
            onPrimary: Colors.white,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) onPicked(picked);
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _pickDocumentImage(String docType) async {
    final image = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (image == null) return;
    setState(() {
      switch (docType) {
        case 'identity':
          _identityImagePath = image.path;
        case 'license':
          _licenseImagePath = image.path;
        case 'passport':
          _passportImagePath = image.path;
        case 'personal':
          _personalImagePath = image.path;
      }
    });
  }

  String? _getDocImagePath(String docType) {
    switch (docType) {
      case 'identity':
        return _identityImagePath;
      case 'license':
        return _licenseImagePath;
      case 'passport':
        return _passportImagePath;
      case 'personal':
        return _personalImagePath;
      default:
        return null;
    }
  }

  Future<void> _pickHousingImage() async {
    final image = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (image == null) return;
    setState(() => _housingImagePaths.add(image.path));
  }

  Future<void> _saveProfile() async {
    setState(() => _isSaving = true);
    try {
      final appState = context.read<AppState>();
      final result = await appState.updateAccountProfile(
        residenceDetails: _residenceNotesCtrl.text.isNotEmpty
            ? _residenceNotesCtrl.text
            : null,
        residenceLocationUrl: _mapLinkCtrl.text.isNotEmpty
            ? _mapLinkCtrl.text
            : null,
        licenseExpiryDate: _licenseExpiryChanged ? _licenseExpiry : null,
        residenceExpiryDate: _iqamaExpiryChanged ? _iqamaExpiry : null,
        identityImagePath: _identityImagePath,
        licenseImagePath: _licenseImagePath,
        passportImagePath: _passportImagePath,
        personalImagePath: _personalImagePath,
        housingImagePaths: _housingImagePaths,
      );
      if (!mounted) return;
      if (result != null) {
        _showSnack(context.l10n.settingsSaveSuccess);
      } else {
        final errorMsg = appState.error ?? context.l10n.settingsSaveError;
        _showSnack(errorMsg);
      }
    } catch (e) {
      if (mounted) {
        final msg = e
            .toString()
            .replaceFirst('ApiException(', '')
            .replaceFirst(RegExp(r'\)$'), '');
        _showSnack(msg.isNotEmpty ? msg : context.l10n.settingsSaveError);
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const primary = Color(0xFF1A6B5C);
    const primaryLight = Color(0xFF2D8A78);
    final topPadding = MediaQuery.paddingOf(context).top;
    final bottomPadding = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8F7),
      bottomNavigationBar: AppBottomNav(
        selectedIndex: 4,
        onTabTap: (index) {
          if (index == 4) return;
          Navigator.of(context).popUntil((route) => route.isFirst);
        },
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ─── Header ───────────────────────────────────────────────────────
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                  colors: [primary, primaryLight],
                ),
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(40),
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x26000000),
                    blurRadius: 18,
                    offset: Offset(0, 8),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  Padding(
                    padding: EdgeInsets.only(
                      top: topPadding + 36,
                      bottom: 32,
                      left: 16,
                      right: 16,
                    ),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Avatar with camera overlay
                          SizedBox(
                            width: 100,
                            height: 104,
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                Container(
                                  width: 96,
                                  height: 96,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.white.withValues(alpha: 0.2),
                                    border: Border.all(
                                      color: Colors.white.withValues(
                                        alpha: 0.3,
                                      ),
                                      width: 4,
                                    ),
                                  ),
                                  child: ClipOval(child: _buildAvatarContent()),
                                ),
                                Positioned(
                                  bottom: 0,
                                  right: 0,
                                  child: GestureDetector(
                                    onTap: () => _pickDocumentImage('personal'),
                                    child: Container(
                                      padding: const EdgeInsets.all(6),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: const Color(0xFFE2E8F0),
                                        ),
                                        boxShadow: const [
                                          BoxShadow(
                                            color: Color(0x26000000),
                                            blurRadius: 4,
                                          ),
                                        ],
                                      ),
                                      child: const Icon(
                                        Icons.photo_camera,
                                        size: 16,
                                        color: primary,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          // Name
                          Text(
                            widget.userName,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          // Role
                          if ((widget.userRole ?? '').isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              widget.userRole!,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.8),
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                          const SizedBox(height: 10),
                          // Performance badge
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.2),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  context.l10n.settingsAnnualPerformance,
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.9),
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                ...List.generate(5, (i) {
                                  final filled = i < 4;
                                  return Icon(
                                    filled ? Icons.star : Icons.star_border,
                                    size: 14,
                                    color: filled
                                        ? const Color(0xFFFACC15)
                                        : Colors.white.withValues(alpha: 0.3),
                                  );
                                }),
                                const SizedBox(width: 6),
                                const Text(
                                  '4.2 / 5',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),
                          // Employee ID badge
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.2),
                              ),
                            ),
                            child: Text(
                              widget.employeeBadge,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.2,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Back button (top-start)
                  Positioned(
                    left: 8,
                    top: topPadding + 4,
                    child: IconButton(
                      icon: const Icon(
                        Icons.arrow_back_ios_new,
                        color: Colors.white70,
                      ),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                ],
              ),
            ),

            // ─── Content ──────────────────────────────────────────────────────
            Padding(
              padding: EdgeInsets.fromLTRB(16, 16, 16, bottomPadding + 96),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Documents
                  _buildDocumentsCard(context, primary),
                  const SizedBox(height: 12),
                  // Personal data
                  _buildPersonalDataCard(context, primary),
                  const SizedBox(height: 12),
                  // Residence
                  _buildResidenceCard(context, primary),
                  const SizedBox(height: 12),
                  // Employment info
                  _buildEmploymentCard(context, primary),
                  const SizedBox(height: 16),
                  // Save button
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: _isSaving ? null : _saveProfile,
                      icon: _isSaving
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.save_outlined),
                      label: Text(
                        _isSaving
                            ? context.l10n.settingsSaving
                            : context.l10n.settingsSaveChanges,
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        textStyle: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Actions
                  _buildActionsCard(context, primary),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Documents card ──────────────────────────────────────────────────────────
  Widget _buildDocumentsCard(BuildContext context, Color primary) {
    final l10n = context.l10n;
    return _SectionCard(
      icon: Icons.file_present_outlined,
      title: l10n.settingsOfficialDocs,
      child: Column(
        children: [
          _documentRow(
            context,
            label: l10n.settingsIdentityDoc,
            docType: 'identity',
            expiry: _iqamaExpiry,
            onDateChanged: (d) => setState(() {
              _iqamaExpiry = d;
              _iqamaExpiryChanged = true;
            }),
          ),
          const SizedBox(height: 10),
          _documentRow(
            context,
            label: l10n.settingsLicenseDoc,
            docType: 'license',
            expiry: _licenseExpiry,
            onDateChanged: (d) => setState(() {
              _licenseExpiry = d;
              _licenseExpiryChanged = true;
            }),
          ),
          const SizedBox(height: 10),
          _documentRow(
            context,
            label: l10n.settingsPassportDoc,
            docType: 'passport',
            expiry: _passportExpiry,
            onDateChanged: (d) => setState(() {
              _passportExpiry = d;
            }),
          ),
        ],
      ),
    );
  }

  Widget _documentRow(
    BuildContext context, {
    required String label,
    required String docType,
    required DateTime expiry,
    required void Function(DateTime) onDateChanged,
  }) {
    const primary = Color(0xFF1A6B5C);
    final pickedPath = _getDocImagePath(docType);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF0F172A),
                ),
              ),
              GestureDetector(
                onTap: () => _pickDocumentImage(docType),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      pickedPath != null ? Icons.check_circle : Icons.upload,
                      size: 16,
                      color: pickedPath != null ? Colors.green : primary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      pickedPath != null
                          ? context.l10n.settingsFileSelected
                          : context.l10n.settingsUploadFile,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: pickedPath != null ? Colors.green : primary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.l10n.settingsExpiryLabel,
                style: const TextStyle(fontSize: 10, color: Color(0xFF64748B)),
              ),
              const SizedBox(height: 4),
              GestureDetector(
                onTap: () => _pickDate(context, expiry, onDateChanged),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          _formatDate(expiry),
                          style: const TextStyle(
                            fontSize: 13,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.calendar_today_outlined,
                        size: 16,
                        color: Color(0xFF94A3B8),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Personal data card ──────────────────────────────────────────────────────
  Widget _buildPersonalDataCard(BuildContext context, Color primary) {
    final l10n = context.l10n;
    return _SectionCard(
      icon: Icons.person_outline,
      title: l10n.settingsPersonalData,
      child: Column(
        children: [
          _labeledField(
            label: l10n.settingsAbsherPhone,
            child: _textField(
              controller: _absherPhoneCtrl,
              textDirection: TextDirection.ltr,
              keyboardType: TextInputType.phone,
            ),
          ),
          const SizedBox(height: 12),
          _labeledField(
            label: l10n.settingsBirthDate,
            child: GestureDetector(
              onTap: () => _pickDate(
                context,
                _birthDate ?? DateTime(1990),
                (d) => setState(() => _birthDate = d),
              ),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 11,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _birthDate != null ? _formatDate(_birthDate!) : '—',
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.calendar_today_outlined,
                      size: 16,
                      color: Color(0xFF94A3B8),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          _labeledField(
            label: l10n.settingsWorkPhone,
            child: _textField(
              controller: _workPhoneCtrl,
              textDirection: TextDirection.ltr,
              keyboardType: TextInputType.phone,
            ),
          ),
        ],
      ),
    );
  }

  // ── Residence card ──────────────────────────────────────────────────────────
  Widget _buildResidenceCard(BuildContext context, Color primary) {
    final l10n = context.l10n;
    return _SectionCard(
      icon: Icons.home_outlined,
      title: l10n.settingsResidenceTitle,
      child: Column(
        children: [
          _labeledField(
            label: l10n.settingsMapLink,
            child: Row(
              children: [
                Expanded(
                  child: _textField(
                    controller: _mapLinkCtrl,
                    textDirection: TextDirection.ltr,
                    keyboardType: TextInputType.url,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A6B5C).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: const Color(0xFF1A6B5C).withValues(alpha: 0.2),
                    ),
                  ),
                  child: const Icon(
                    Icons.location_on_outlined,
                    color: Color(0xFF1A6B5C),
                    size: 20,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _labeledField(
            label: l10n.settingsHousingPhoto,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      if (_housingImagePaths.isEmpty)
                        Container(
                          width: 76,
                          height: 76,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: const Color(0xFFCBD5E1),
                              style: BorderStyle.solid,
                              width: 1.5,
                            ),
                          ),
                          child: const Center(
                            child: Icon(
                              Icons.image_outlined,
                              color: Color(0xFFCBD5E1),
                              size: 32,
                            ),
                          ),
                        )
                      else
                        ...List.generate(
                          _housingImagePaths.length,
                          (i) => Padding(
                            padding: const EdgeInsets.only(left: 8),
                            child: Stack(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: kIsWeb
                                      ? Image.network(
                                          _housingImagePaths[i],
                                          width: 76,
                                          height: 76,
                                          fit: BoxFit.cover,
                                          errorBuilder:
                                              (context, error, stackTrace) =>
                                                  _brokenImagePlaceholder(),
                                        )
                                      : Image.file(
                                          File(_housingImagePaths[i]),
                                          width: 76,
                                          height: 76,
                                          fit: BoxFit.cover,
                                          errorBuilder:
                                              (context, error, stackTrace) =>
                                                  _brokenImagePlaceholder(),
                                        ),
                                ),
                                Positioned(
                                  top: 2,
                                  right: 2,
                                  child: GestureDetector(
                                    onTap: () => setState(
                                      () => _housingImagePaths.removeAt(i),
                                    ),
                                    child: Container(
                                      padding: const EdgeInsets.all(2),
                                      decoration: const BoxDecoration(
                                        color: Colors.red,
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.close,
                                        size: 14,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      const SizedBox(width: 12),
                      OutlinedButton.icon(
                        onPressed: _pickHousingImage,
                        icon: const Icon(Icons.add_a_photo_outlined, size: 16),
                        label: Text(l10n.settingsAddPhoto),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF1A6B5C),
                          side: const BorderSide(
                            color: Color(0xFF1A6B5C),
                            width: 1,
                          ),
                          textStyle: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          backgroundColor: const Color(
                            0xFF1A6B5C,
                          ).withValues(alpha: 0.06),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _labeledField(
            label: l10n.settingsResidenceNotes,
            child: TextField(
              controller: _residenceNotesCtrl,
              maxLines: 3,
              textDirection: TextDirection.rtl,
              style: const TextStyle(fontSize: 13),
              decoration: InputDecoration(
                hintText: l10n.settingsResidenceHint,
                hintStyle: const TextStyle(
                  color: Color(0xFF94A3B8),
                  fontSize: 13,
                ),
                filled: true,
                fillColor: const Color(0xFFF8FAFC),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(
                    color: Color(0xFF1A6B5C),
                    width: 1.5,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Employment info card ────────────────────────────────────────────────────
  Widget _buildEmploymentCard(BuildContext context, Color primary) {
    final l10n = context.l10n;
    return _SectionCard(
      icon: Icons.badge_outlined,
      title: l10n.accountWorkDataTitle,
      child: Column(
        children: [
          _InfoRow(label: l10n.accountDeptLabel, value: l10n.accountDeptValue),
          _InfoRow(
            label: l10n.accountHireDateLabel,
            value: l10n.accountHireDateValue,
          ),
          _InfoRow(
            label: l10n.accountContractLabel,
            value: l10n.accountContractValue,
          ),
          _InfoRow(
            label: l10n.accountEntityLabel,
            value: l10n.accountEntityValue,
          ),
        ],
      ),
    );
  }

  // ── Actions card ────────────────────────────────────────────────────────────
  Widget _buildActionsCard(BuildContext context, Color primary) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 6,
            offset: Offset(0, 3),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          _ActionRow(
            icon: Icons.notifications_outlined,
            label: context.l10n.notificationsTitle,
            onTap: () => _showSnack(context.l10n.comingSoonShort),
          ),
          _ActionRow(
            icon: Icons.account_balance_wallet_outlined,
            label: context.l10n.accountFinancialStatement,
            onTap: () => _showSnack(context.l10n.comingSoonShort),
          ),
          _ActionRow(
            icon: Icons.lock_reset,
            label: context.l10n.accountChangePassword,
            onTap: () => _showSnack(context.l10n.comingSoonShort),
          ),
          _ActionRow(
            icon: Icons.support_agent_outlined,
            label: context.l10n.accountSupport,
            onTap: () => _showSnack(context.l10n.comingSoonShort),
          ),
          InkWell(
            onTap: () async => await widget.onLogout(),
            child: Container(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(Icons.logout_rounded, color: Colors.red.shade600),
                      const SizedBox(width: 10),
                      Text(
                        context.l10n.logout,
                        style: TextStyle(
                          color: Colors.red.shade600,
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                  Opacity(
                    opacity: 0.5,
                    child: Icon(Icons.chevron_left, color: Colors.red.shade600),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Helpers ─────────────────────────────────────────────────────────────────

  Widget _buildAvatarContent() {
    // 1. Locally-picked personal image
    if (_personalImagePath != null && _personalImagePath!.isNotEmpty) {
      if (kIsWeb) {
        return Image.network(
          _personalImagePath!,
          width: 96,
          height: 96,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => _avatarInitials(),
        );
      } else {
        return Image.file(
          File(_personalImagePath!),
          width: 96,
          height: 96,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => _avatarInitials(),
        );
      }
    }
    // 2. Server-returned personal image URL
    final serverUrl = context.read<AppState>().accountProfile?.personalImageUrl;
    if (serverUrl != null && serverUrl.isNotEmpty) {
      return Image.network(
        serverUrl,
        width: 96,
        height: 96,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => _avatarInitials(),
      );
    }
    // 3. Fallback: initials
    return _avatarInitials();
  }

  Widget _avatarInitials() {
    return Center(
      child: Text(
        AccountSettingsScreen._initials(widget.userName),
        style: const TextStyle(
          fontSize: 30,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _brokenImagePlaceholder() {
    return Container(
      width: 76,
      height: 76,
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Icon(Icons.broken_image_outlined, color: Color(0xFF94A3B8)),
    );
  }

  Widget _labeledField({required String label, required Widget child}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 13, color: Color(0xFF64748B)),
        ),
        const SizedBox(height: 6),
        child,
      ],
    );
  }

  Widget _textField({
    required TextEditingController controller,
    TextDirection textDirection = TextDirection.rtl,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      textDirection: textDirection,
      keyboardType: keyboardType,
      style: const TextStyle(fontSize: 13),
      decoration: InputDecoration(
        filled: true,
        fillColor: const Color(0xFFF8FAFC),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 11,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFF1A6B5C), width: 1.5),
        ),
      ),
    );
  }
}

// ── Shared Widgets ─────────────────────────────────────────────────────────────

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.icon,
    required this.title,
    required this.child,
  });

  final IconData icon;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 6,
            offset: Offset(0, 3),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(icon, color: const Color(0xFF1A6B5C)),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                  color: Color(0xFF0F172A),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Divider(height: 1, thickness: 1, color: Color(0xFFF1F5F9)),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF64748B),
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                color: Color(0xFF0F172A),
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: Color(0xFFF1F5F9))),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(icon, color: const Color(0xFF1A6B5C)),
                const SizedBox(width: 10),
                Text(
                  label,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0F172A),
                    fontSize: 15,
                  ),
                ),
              ],
            ),
            const Icon(Icons.chevron_left, color: Color(0xFF94A3B8)),
          ],
        ),
      ),
    );
  }
}
