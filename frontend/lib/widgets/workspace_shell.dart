import 'package:flutter/material.dart';

import '../models/skillora_models.dart';
import '../theme/skillora_theme.dart';
import 'brand_widgets.dart';

class WorkspaceShell extends StatelessWidget {
  final AppRoute activeRoute;
  final UserProfile profile;
  final List<ActivityNotification> notifications;
  final bool isDark;
  final VoidCallback onToggleTheme;
  final ValueChanged<AppRoute> onNavigate;
  final VoidCallback onOpenProfileModal;
  final VoidCallback onMarkNotificationsRead;
  final Widget child;

  const WorkspaceShell({
    super.key,
    required this.activeRoute,
    required this.profile,
    required this.notifications,
    required this.isDark,
    required this.onToggleTheme,
    required this.onNavigate,
    required this.onOpenProfileModal,
    required this.onMarkNotificationsRead,
    required this.child,
  });

  String get _routeTitle {
    switch (activeRoute) {
      case AppRoute.landing:
        return 'Overview';
      case AppRoute.discover:
        return 'Home Discover';
      case AppRoute.audit:
        return 'Gap Audit';
      case AppRoute.roadmap:
        return 'Career Roadmap';
      case AppRoute.interview:
        return 'Interview Practice';
    }
  }

  int get _mobileTabIndex {
    switch (activeRoute) {
      case AppRoute.discover:
        return 0;
      case AppRoute.audit:
        return 1;
      case AppRoute.roadmap:
        return 2;
      case AppRoute.interview:
        return 3;
      case AppRoute.landing:
        return 0;
    }
  }

  void _showNotificationsDialog(BuildContext context) {
    onMarkNotificationsRead();
    final p = context.skillora;
    showDialog<void>(
      context: context,
      builder: (dCtx) => AlertDialog(
        backgroundColor: p.surfaceContainer,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: p.outline),
        ),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Recent Activity', style: displayStyle(dCtx, size: 17)),
            IconButton(
              onPressed: () => Navigator.pop(dCtx),
              icon: Icon(Icons.close, size: 20, color: p.onSurfaceVariant),
            ),
          ],
        ),
        content: SizedBox(
          width: 340,
          child: notifications.isEmpty
              ? Text(
                  'No recent notifications yet.',
                  style: TextStyle(fontSize: 13, color: p.onSurfaceVariant),
                )
              : ListView.separated(
                  shrinkWrap: true,
                  itemCount: notifications.length,
                  separatorBuilder: (_, _) => Divider(color: p.outline, height: 18),
                  itemBuilder: (_, i) {
                    final n = notifications[i];
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                n.title,
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                  color: p.onSurface,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              n.timestamp,
                              style: TextStyle(
                                fontSize: 11,
                                color: p.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          n.detail,
                          style: TextStyle(
                            fontSize: 12,
                            color: p.onSurfaceVariant,
                            height: 1.4,
                          ),
                        ),
                      ],
                    );
                  },
                ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.skillora;
    final unreadCount = notifications.where((n) => !n.read).length;
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width >= 768;

    const navItems = [
      (route: AppRoute.discover, label: 'Discover', icon: Icons.home_outlined, activeIcon: Icons.home),
      (route: AppRoute.audit, label: 'Audit', icon: Icons.bar_chart_rounded, activeIcon: Icons.bar_chart_rounded),
      (route: AppRoute.roadmap, label: 'Roadmap', icon: Icons.explore_outlined, activeIcon: Icons.explore),
      (route: AppRoute.interview, label: 'Interview', icon: Icons.mic_none_rounded, activeIcon: Icons.mic_rounded),
    ];

    return Scaffold(
      backgroundColor: p.surface,
      body: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              color: p.surface.withValues(alpha: 0.94),
              border: Border(bottom: BorderSide(color: p.outline)),
            ),
            child: SafeArea(
              bottom: false,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1152),
                  child: SizedBox(
                    height: isDesktop ? 64 : 56,
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: isDesktop ? 24 : 16),
                      child: Row(
                        children: [
                          InkWell(
                            onTap: () => onNavigate(AppRoute.landing),
                            borderRadius: BorderRadius.circular(10),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const BrandMark(size: 30),
                                  const SizedBox(width: 10),
                                  Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Skillora',
                                        style: displayStyle(context, size: 16),
                                      ),
                                      if (!isDesktop)
                                        Text(
                                          _routeTitle.toUpperCase(),
                                          style: monoStyle(
                                            context,
                                            size: 10,
                                            letterSpacing: 0.8,
                                            color: p.onSurfaceVariant,
                                          ),
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const Spacer(),
                          if (isDesktop) ...[
                            _TopNavLink(
                              label: 'Overview',
                              active: false,
                              onTap: () => onNavigate(AppRoute.landing),
                            ),
                            const SizedBox(width: 24),
                            for (final item in navItems) ...[
                              _TopNavLink(
                                label: item.label,
                                active: activeRoute == item.route,
                                onTap: () => onNavigate(item.route),
                              ),
                              const SizedBox(width: 24),
                            ],
                            const Spacer(),
                          ],
                          IconButton(
                            tooltip: isDark ? 'Switch to light mode' : 'Switch to dark mode',
                            onPressed: onToggleTheme,
                            icon: Icon(
                              isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                              size: 20,
                              color: p.secondary,
                            ),
                          ),
                          IconButton(
                            tooltip: 'Notifications',
                            onPressed: () => _showNotificationsDialog(context),
                            icon: Badge(
                              isLabelVisible: unreadCount > 0,
                              backgroundColor: SkilloraColors.amberPrimary,
                              smallSize: 8,
                              child: Icon(
                                Icons.notifications_outlined,
                                size: 22,
                                color: p.secondary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          Tooltip(
                            message: 'Open Profile Settings',
                            child: InkWell(
                              onTap: onOpenProfileModal,
                              borderRadius: BorderRadius.circular(20),
                              child: Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: SkilloraColors.amberPrimary.withValues(alpha: 0.45),
                                    width: 1.2,
                                  ),
                                ),
                                child: ClipOval(
                                  child: (profile.profilePictureUrl != null &&
                                          profile.profilePictureUrl!.isNotEmpty)
                                      ? Image.network(
                                          profile.profilePictureUrl!,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, _, _) =>
                                              _FallbackAvatar(fullName: profile.fullName),
                                        )
                                      : Image.asset(
                                          'src/assets/images/avatar_demo_user_1795884595806.jpg',
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, _, _) =>
                                              _FallbackAvatar(fullName: profile.fullName),
                                        ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                isDesktop ? 24 : 16,
                20,
                isDesktop ? 24 : 16,
                isDesktop ? 48 : 28,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1152),
                  child: child,
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: isDesktop
          ? null
          : Container(
              decoration: BoxDecoration(
                color: p.surfaceLowest,
                border: Border(top: BorderSide(color: p.outline)),
              ),
              child: NavigationBar(
                height: 64,
                selectedIndex: _mobileTabIndex,
                backgroundColor: p.surfaceLowest,
                indicatorColor: SkilloraColors.amberPrimary.withValues(alpha: 0.18),
                onDestinationSelected: (idx) => onNavigate(navItems[idx].route),
                destinations: navItems
                    .map(
                      (item) => NavigationDestination(
                        icon: Icon(item.icon, color: p.onSurfaceVariant),
                        selectedIcon: Icon(
                          item.activeIcon,
                          color: SkilloraColors.amberPrimary,
                        ),
                        label: item.label,
                      ),
                    )
                    .toList(),
              ),
            ),
    );
  }
}

class _FallbackAvatar extends StatelessWidget {
  final String fullName;
  const _FallbackAvatar({required this.fullName});

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      backgroundColor: SkilloraColors.amberPrimary,
      child: Text(
        fullName.isNotEmpty ? fullName[0].toUpperCase() : 'J',
        style: const TextStyle(
          color: SkilloraColors.onAmber,
          fontWeight: FontWeight.w800,
          fontSize: 13,
        ),
      ),
    );
  }
}

class _TopNavLink extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _TopNavLink({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.skillora;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
        decoration: BoxDecoration(
          border: active
              ? const Border(
                  bottom: BorderSide(
                    color: SkilloraColors.amberPrimary,
                    width: 2,
                  ),
                )
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: active ? FontWeight.w600 : FontWeight.w500,
            color: active ? p.primary : p.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
