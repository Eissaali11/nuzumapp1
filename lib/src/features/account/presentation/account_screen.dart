import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/localization/app_locale_mode.dart';
import '../../../core/widgets/app_bottom_nav.dart';
import '../../notifications/presentation/notifications_screen.dart';
import '../../../state/app_state.dart';
import 'account_settings_screen.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({
    super.key,
    required this.userName,
    required this.employeeBadge,
    this.userRole,
    required this.onLogout,
    required this.localeMode,
    required this.onLocaleModeChanged,
  });

  final String userName;
  final String employeeBadge;
  final String? userRole;
  final Future<void> Function() onLogout;

  // موجودة في AppState وباقي الصفحات حتى لو لم نستخدمها هنا الآن.
  final AppLocaleMode localeMode;
  final Future<void> Function(AppLocaleMode mode) onLocaleModeChanged;

  static String _initials(String name) {
    final cleaned = name.trim();
    if (cleaned.isEmpty) return '—';
    final parts = cleaned
        .split(RegExp(r'\s+'))
        .where((e) => e.isNotEmpty)
        .toList();
    if (parts.length == 1) return parts.first.substring(0, 1);
    final first = parts.first.substring(0, 1);
    final second = parts[1].substring(0, 1);
    return '$first.$second';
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
            // ── Header ────────────────────────────────────────────────────────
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
                  // Avatar + employee info (centered).
                  Padding(
                    padding: EdgeInsets.only(
                      top: topPadding + 36,
                      bottom: 36,
                      left: 16,
                      right: 16,
                    ),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Avatar circle
                          Container(
                            width: 96,
                            height: 96,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withValues(alpha: 0.2),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.3),
                                width: 4,
                              ),
                            ),
                            child: ClipOval(
                              child: Builder(
                                builder: (ctx) {
                                  final url = ctx
                                      .watch<AppState>()
                                      .accountProfile
                                      ?.personalImageUrl;
                                  if (url != null && url.isNotEmpty) {
                                    return Image.network(
                                      url,
                                      width: 96,
                                      height: 96,
                                      fit: BoxFit.cover,
                                      errorBuilder:
                                          (context, error, stackTrace) =>
                                              Center(
                                                child: Text(
                                                  _initials(userName),
                                                  style: const TextStyle(
                                                    fontSize: 30,
                                                    fontWeight: FontWeight.w700,
                                                    color: Colors.white,
                                                  ),
                                                ),
                                              ),
                                    );
                                  }
                                  return Center(
                                    child: Text(
                                      _initials(userName),
                                      style: const TextStyle(
                                        fontSize: 30,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          // Name
                          Text(
                            userName,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          // Role (optional)
                          if ((userRole ?? '').isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              userRole!,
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
                          const SizedBox(height: 12),
                          // Employee ID badge
                          _EmployeeBadge(badge: employeeBadge),
                        ],
                      ),
                    ),
                  ),
                  // Settings icon (top-start corner).
                  Positioned(
                    left: 8,
                    top: topPadding + 4,
                    child: IconButton(
                      icon: const Icon(Icons.settings, color: Colors.white70),
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => AccountSettingsScreen(
                            userName: userName,
                            employeeBadge: employeeBadge,
                            userRole: userRole,
                            onLogout: onLogout,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // ── Content cards ─────────────────────────────────────────────────
            Padding(
              padding: EdgeInsets.fromLTRB(16, 16, 16, bottomPadding + 96),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _SectionCard(
                    icon: Icons.badge_outlined,
                    title: context.l10n.accountWorkDataTitle,
                    child: Column(
                      children: [
                        _InfoRow(
                          label: context.l10n.accountDeptLabel,
                          value: context.l10n.accountDeptValue,
                        ),
                        _InfoRow(
                          label: context.l10n.accountHireDateLabel,
                          value: context.l10n.accountHireDateValue,
                        ),
                        _InfoRow(
                          label: context.l10n.accountContractLabel,
                          value: context.l10n.accountContractValue,
                        ),
                        _InfoRow(
                          label: context.l10n.accountEntityLabel,
                          value: context.l10n.accountEntityValue,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  _SectionCard(
                    icon: Icons.contact_phone_outlined,
                    title: context.l10n.accountContactTitle,
                    child: Column(
                      children: [
                        _InfoRow(
                          label: context.l10n.accountPhoneLabel,
                          value: '059 XXX 4532',
                        ),
                        _InfoRow(
                          label: context.l10n.accountEmailLabel,
                          value: 'm.al*****@nuzum.sa',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  _ActionsCard(onLogout: onLogout),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmployeeBadge extends StatelessWidget {
  const _EmployeeBadge({required this.badge});
  final String badge;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
          ),
          child: Text(
            badge,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.2,
            ),
          ),
        ),
      ),
    );
  }
}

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
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 6,
            offset: Offset(0, 3),
          ),
        ],
        border: Border.all(color: const Color(0xFFE2E8F0)),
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

class _ActionsCard extends StatelessWidget {
  const _ActionsCard({required this.onLogout});
  final Future<void> Function() onLogout;

  @override
  Widget build(BuildContext context) {
    const primary = Color(0xFF1A6B5C);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          _ActionRow(
            icon: Icons.notifications_outlined,
            iconColor: primary,
            label: context.l10n.notificationsTitle,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const NotificationsScreen()),
              );
            },
          ),
          _ActionRow(
            icon: Icons.account_balance_wallet,
            iconColor: primary,
            label: context.l10n.accountFinancialStatement,
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(context.l10n.comingSoonShort)),
              );
            },
          ),
          _ActionRow(
            icon: Icons.lock_reset,
            iconColor: primary,
            label: context.l10n.accountChangePassword,
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(context.l10n.comingSoonShort)),
              );
            },
          ),
          _ActionRow(
            icon: Icons.support_agent,
            iconColor: primary,
            label: context.l10n.accountSupport,
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(context.l10n.comingSoonShort)),
              );
            },
          ),
          InkWell(
            onTap: () async {
              await onLogout();
            },
            child: Container(
              padding: const EdgeInsets.all(16),
              color: Colors.white,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(Icons.logout_rounded, color: Colors.red.shade600),
                      const SizedBox(width: 10),
                      Text(
                        context.l10n.logout,
                        style: const TextStyle(
                          color: Color(0xFFDC2626),
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const Opacity(
                    opacity: 0.5,
                    child: Icon(Icons.chevron_left, color: Colors.black),
                  ),
                ],
              ),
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
    required this.iconColor,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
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
                Icon(icon, color: iconColor),
                const SizedBox(width: 10),
                Text(
                  label,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0F172A),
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
