import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/router/route_names.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../shared/extensions/context_extensions.dart';

/// Account roles supported across Santa dashboards.
enum ProfileRole {
  renter('Ada Okafor', 'Renter account'),
  landlord('Chinedu Eze', 'Landlord account'),
  agent('Sam Adeyemi', 'Agent account'),
  admin('Santa Operations', 'Admin account');

  const ProfileRole(this.defaultName, this.accountLabel);

  final String defaultName;
  final String accountLabel;
}

/// Profile page showing account summary, dashboard switcher, settings options, and sign-out action.
class ProfilePage extends StatelessWidget {
  const ProfilePage({
    this.role = ProfileRole.renter,
    this.fullName,
    this.accountType,
    this.versionLabel = 'Santa preview · Version 1.0',
    this.onBack,
    this.onSwitchDashboard,
    this.onPersonalDetailsTap,
    this.onSecurityTap,
    this.onHelpSupportTap,
    this.onLogOut,
    super.key,
  });

  final ProfileRole role;
  final String? fullName;
  final String? accountType;
  final String versionLabel;
  final VoidCallback? onBack;
  final ValueChanged<ProfileRole>? onSwitchDashboard;
  final VoidCallback? onPersonalDetailsTap;
  final VoidCallback? onSecurityTap;
  final VoidCallback? onHelpSupportTap;
  final VoidCallback? onLogOut;

  void _showComingSoon(BuildContext context, String section) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('$section coming soon.')),
      );
  }

  void _handleSwitchDashboard(BuildContext context, ProfileRole targetRole) {
    if (onSwitchDashboard != null) {
      onSwitchDashboard!(targetRole);
      return;
    }

    if (targetRole == ProfileRole.agent) {
      context.go(RoutePaths.agent);
      return;
    }

    if (targetRole == ProfileRole.renter) {
      context.go(RoutePaths.home);
      return;
    }

    _showComingSoon(context, 'Property manager dashboard');
  }

  void _handleLogOut(BuildContext context) {
    if (onLogOut != null) {
      onLogOut!();
      return;
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Logged out.')),
      );
    context.go(RoutePaths.onboarding);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.theme.brightness == Brightness.dark;
    final colorScheme = context.colorScheme;
    final cardColor = isDark ? AppColors.darkCard : AppColors.lightCard;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final resolvedName = fullName ?? role.defaultName;
    final resolvedAccountType = accountType ?? role.accountLabel;

    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          _ProfileTopBar(
            showBack: onBack != null,
            onBack: onBack,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                20,
                AppSpacing.md,
                20,
                AppSpacing.lg,
              ),
              child: Column(
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: AppColors.greenBackground.withValues(alpha: 0.16),
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.person_outline_rounded,
                      size: 36,
                      color: AppColors.greenBackground,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    resolvedName,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.4,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    resolvedAccountType,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 20),
                  _SwitchDashboardDropdown(
                    currentRole: role,
                    cardColor: cardColor,
                    borderColor: borderColor,
                    onSelectRole: (targetRole) =>
                        _handleSwitchDashboard(context, targetRole),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: borderColor),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.04),
                          blurRadius: 14,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Material(
                        color: Colors.transparent,
                        child: Column(
                          children: [
                            _ProfileMenuTile(
                              icon: Icons.person_outline_rounded,
                              title: 'Personal details',
                              subtitle: 'Name, phone and email',
                              onTap:
                                  onPersonalDetailsTap ??
                                  () => _showComingSoon(
                                    context,
                                    'Personal details',
                                  ),
                            ),
                            Divider(height: 1, color: borderColor),
                            _ProfileMenuTile(
                              icon: Icons.lock_outline_rounded,
                              title: 'Security',
                              subtitle: 'Transaction PIN and devices',
                              onTap:
                                  onSecurityTap ??
                                  () => _showComingSoon(context, 'Security'),
                            ),
                            Divider(height: 1, color: borderColor),
                            _ProfileMenuTile(
                              icon: Icons.help_outline_rounded,
                              title: 'Help & support',
                              subtitle: 'FAQs and contact',
                              onTap:
                                  onHelpSupportTap ??
                                  () => _showComingSoon(
                                    context,
                                    'Help & support',
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: OutlinedButton.icon(
                      onPressed: () => _handleLogOut(context),
                      icon: const Icon(Icons.logout_rounded, size: 18),
                      label: const Text('Log out'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.error,
                        side: BorderSide(
                          color: AppColors.error.withValues(alpha: 0.30),
                        ),
                        overlayColor: AppColors.error.withValues(alpha: 0.08),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusMd,
                          ),
                        ),
                        textStyle: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    versionLabel,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      color: colorScheme.onSurfaceVariant,
                    ),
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

class _SwitchDashboardDropdown extends StatelessWidget {
  const _SwitchDashboardDropdown({
    required this.currentRole,
    required this.cardColor,
    required this.borderColor,
    required this.onSelectRole,
  });

  final ProfileRole currentRole;
  final Color cardColor;
  final Color borderColor;
  final ValueChanged<ProfileRole> onSelectRole;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;

    return MenuAnchor(
      alignmentOffset: const Offset(0, 6),
      style: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(cardColor),
        surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
        elevation: const WidgetStatePropertyAll(6),
        minimumSize: const WidgetStatePropertyAll(Size(288, 0)),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            side: BorderSide(color: borderColor),
          ),
        ),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(vertical: AppSpacing.xs),
        ),
      ),
      menuChildren: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 6, 14, 8),
          child: Text(
            'Choose a dashboard',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        Divider(height: 1, color: borderColor),
        if (currentRole != ProfileRole.renter)
          MenuItemButton(
            leadingIcon: const Icon(Icons.home_outlined, size: 18),
            onPressed: () => onSelectRole(ProfileRole.renter),
            child: const Text('Renter dashboard'),
          ),
        MenuItemButton(
          leadingIcon: const Icon(Icons.business_center_outlined, size: 18),
          onPressed: () => onSelectRole(ProfileRole.agent),
          child: const Text('Agent dashboard'),
        ),
        MenuItemButton(
          leadingIcon: const Icon(Icons.apartment_rounded, size: 18),
          onPressed: () => onSelectRole(ProfileRole.landlord),
          child: const Text('Property manager dashboard'),
        ),
      ],
      builder: (context, controller, child) {
        return SizedBox(
          width: double.infinity,
          height: 48,
          child: OutlinedButton(
            onPressed: () {
              if (controller.isOpen) {
                controller.close();
              } else {
                controller.open();
              }
            },
            style: OutlinedButton.styleFrom(
              backgroundColor: cardColor,
              foregroundColor: colorScheme.onSurface,
              side: BorderSide(color: borderColor),
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.dashboard_outlined,
                      size: 18,
                      color: AppColors.greenBackground,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Text(
                      'Switch dashboard',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: colorScheme.onSurface,
                      ),
                    ),
                  ],
                ),
                Icon(
                  controller.isOpen
                      ? Icons.keyboard_arrow_up_rounded
                      : Icons.keyboard_arrow_down_rounded,
                  size: 20,
                  color: colorScheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ProfileTopBar extends StatelessWidget {
  const _ProfileTopBar({
    required this.showBack,
    required this.onBack,
  });

  final bool showBack;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;

    return SizedBox(
      height: 56,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (showBack)
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  tooltip: 'Back',
                  onPressed: onBack,
                  icon: const Icon(Icons.arrow_back_rounded),
                ),
              ),
            Text(
              'Profile',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: colorScheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileMenuTile extends StatelessWidget {
  const _ProfileMenuTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Icon(
              icon,
              size: 20,
              color: AppColors.greenBackground,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}
