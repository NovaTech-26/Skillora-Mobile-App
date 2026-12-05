import 'package:flutter/material.dart';

import '../data/roles_data.dart';
import '../models/skillora_models.dart';
import '../theme/skillora_theme.dart';
import '../widgets/brand_widgets.dart';

class LandingScreen extends StatefulWidget {
  final SkilloraState state;
  final bool isDark;
  final VoidCallback onToggleTheme;
  final ValueChanged<RoleId> onSelectRole;
  final void Function(AppRoute route, {RoleId? roleId}) onNavigateWorkspace;
  final VoidCallback onOpenProfileModal;
  final VoidCallback? onSignIn;
  final VoidCallback? onSignUp;

  const LandingScreen({
    super.key,
    required this.state,
    required this.isDark,
    required this.onToggleTheme,
    required this.onSelectRole,
    required this.onNavigateWorkspace,
    required this.onOpenProfileModal,
    this.onSignIn,
    this.onSignUp,
  });

  @override
  State<LandingScreen> createState() => _LandingScreenState();
}

class _LandingScreenState extends State<LandingScreen>
    with SingleTickerProviderStateMixin {
  final ScrollController _scrollCtrl = ScrollController();
  final GlobalKey _featuresKey = GlobalKey();
  final GlobalKey _howItWorksKey = GlobalKey();
  final GlobalKey _rolesKey = GlobalKey();
  final GlobalKey _benefitsKey = GlobalKey();
  late final AnimationController _marqueeCtrl;

  @override
  void initState() {
    super.initState();
    _marqueeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 26),
    )..repeat();
  }

  @override
  void dispose() {
    _marqueeCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _scrollToSection(GlobalKey key) {
    final targetContext = key.currentContext;
    if (targetContext == null) return;
    Scrollable.ensureVisible(
      targetContext,
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.skillora;
    final activeRole = getRoleById(widget.state.activeRoleId);
    final metrics = computeRoleMetrics(activeRole, widget.state);
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width >= 960;
    final isTablet = width >= 640;

    return Scaffold(
      backgroundColor: p.surface,
      body: Column(
        children: [
          // 3-Zone Top Bar
          Container(
            decoration: BoxDecoration(
              color: p.surface.withValues(alpha: 0.94),
              border: Border(bottom: BorderSide(color: p.outline)),
            ),
            child: SafeArea(
              bottom: false,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1240),
                  child: SizedBox(
                    height: 64,
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: isTablet ? 24 : 16),
                      child: Row(
                        children: [
                          InkWell(
                            onTap: () => _scrollCtrl.animateTo(
                              0,
                              duration: const Duration(milliseconds: 350),
                              curve: Curves.easeOut,
                            ),
                            borderRadius: BorderRadius.circular(8),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const BrandMark(size: 30),
                                const SizedBox(width: 8),
                                Text('Skillora', style: displayStyle(context, size: 18)),
                              ],
                            ),
                          ),
                          if (isDesktop) ...[
                            const Spacer(),
                            _NavTextButton(
                              label: 'Features',
                              onTap: () => _scrollToSection(_featuresKey),
                            ),
                            const SizedBox(width: 24),
                            _NavTextButton(
                              label: 'How It Works',
                              onTap: () => _scrollToSection(_howItWorksKey),
                            ),
                            const SizedBox(width: 24),
                            _NavTextButton(
                              label: 'Target Roles',
                              onTap: () => _scrollToSection(_rolesKey),
                            ),
                            const SizedBox(width: 24),
                            _NavTextButton(
                              label: 'Benefits',
                              onTap: () => _scrollToSection(_benefitsKey),
                            ),
                          ],
                          const SizedBox(width: 8),
                          Expanded(
                            child: Align(
                              alignment: Alignment.centerRight,
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      tooltip: widget.isDark
                                          ? 'Switch to light mode'
                                          : 'Switch to dark mode',
                                      onPressed: widget.onToggleTheme,
                                      icon: Icon(
                                        widget.isDark
                                            ? Icons.light_mode_outlined
                                            : Icons.dark_mode_outlined,
                                        size: 20,
                                        color: p.secondary,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    if (!widget.state.profile.signedIn) ...[
                                      OutlinedButton(
                                        style: OutlinedButton.styleFrom(
                                          side: BorderSide(
                                            color: SkilloraColors.amberPrimary
                                                .withValues(alpha: 0.65),
                                          ),
                                          padding: EdgeInsets.symmetric(
                                            horizontal: isTablet ? 14 : 10,
                                            vertical: 9,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                        ),
                                        onPressed: widget.onSignIn ??
                                            widget.onOpenProfileModal,
                                        child: Text(
                                          'Sign In',
                                          style: TextStyle(
                                            fontFamily: 'Plus Jakarta Sans',
                                            fontWeight: FontWeight.w700,
                                            fontSize: isTablet ? 13 : 12,
                                            color: p.onSurface,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      FilledButton(
                                        style: FilledButton.styleFrom(
                                          backgroundColor: SkilloraColors.amberPrimary,
                                          foregroundColor: SkilloraColors.onAmber,
                                          padding: EdgeInsets.symmetric(
                                            horizontal: isTablet ? 16 : 12,
                                            vertical: 10,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                        ),
                                        onPressed: widget.onSignUp ??
                                            widget.onOpenProfileModal,
                                        child: Text(
                                          'Sign Up',
                                          style: TextStyle(
                                            fontFamily: 'Plus Jakarta Sans',
                                            fontWeight: FontWeight.w700,
                                            fontSize: isTablet ? 13 : 12,
                                          ),
                                        ),
                                      ),
                                    ] else
                                      FilledButton(
                                        style: FilledButton.styleFrom(
                                          backgroundColor: SkilloraColors.amberPrimary,
                                          foregroundColor: SkilloraColors.onAmber,
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 16,
                                            vertical: 10,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                        ),
                                        onPressed: () => widget
                                            .onNavigateWorkspace(AppRoute.discover),
                                        child: const Text(
                                          'Dashboard',
                                          style: TextStyle(
                                            fontFamily: 'Plus Jakarta Sans',
                                            fontWeight: FontWeight.w700,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ),
                                  ],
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
              controller: _scrollCtrl,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Hero Split Section
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1240),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: isTablet ? 24 : 16,
                          vertical: isDesktop ? 56 : 28,
                        ),
                        child: isDesktop
                            ? Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Expanded(
                                    child: _HeroCopyColumn(
                                      state: widget.state,
                                      onGetStarted: () => widget
                                          .onNavigateWorkspace(AppRoute.discover),
                                      onExploreAudit: () => widget
                                          .onNavigateWorkspace(AppRoute.audit),
                                      onOpenProfile: widget.onOpenProfileModal,
                                      onSignIn: widget.onSignIn ??
                                          widget.onOpenProfileModal,
                                      onSignUp: widget.onSignUp ??
                                          widget.onOpenProfileModal,
                                    ),
                                  ),
                                  const SizedBox(width: 48),
                                  Expanded(
                                    child: _HeroVisualSnapshot(
                                      role: activeRole,
                                      readinessScore: metrics.readinessScore,
                                    ),
                                  ),
                                ],
                              )
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _HeroCopyColumn(
                                    state: widget.state,
                                    onGetStarted: () => widget
                                        .onNavigateWorkspace(AppRoute.discover),
                                    onExploreAudit: () => widget
                                        .onNavigateWorkspace(AppRoute.audit),
                                    onOpenProfile: widget.onOpenProfileModal,
                                    onSignIn: widget.onSignIn ??
                                        widget.onOpenProfileModal,
                                    onSignUp: widget.onSignUp ??
                                        widget.onOpenProfileModal,
                                  ),
                                  const SizedBox(height: 28),
                                  _HeroVisualSnapshot(
                                    role: activeRole,
                                    readinessScore: metrics.readinessScore,
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ),

                  // Horizontal Role Ticker Strip
                  Container(
                    height: 54,
                    decoration: BoxDecoration(
                      color: p.surfaceLow.withValues(alpha: 0.85),
                      border: Border.symmetric(
                        horizontal: BorderSide(
                          color: SkilloraColors.amberPrimary.withValues(alpha: 0.25),
                        ),
                      ),
                    ),
                    child: ClipRect(
                      child: AnimatedBuilder(
                        animation: _marqueeCtrl,
                        builder: (context, _) {
                          return LayoutBuilder(
                            builder: (context, constraints) {
                              return SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                physics: const NeverScrollableScrollPhysics(),
                                child: FractionalTranslation(
                                  translation: Offset(-0.5 * _marqueeCtrl.value, 0),
                                  child: Row(
                                    children: [
                                      for (var dup = 0; dup < 2; dup++)
                                        for (final role in kRoleTracks) ...[
                                          InkWell(
                                            onTap: () => widget.onSelectRole(role.id),
                                            child: Padding(
                                              padding: const EdgeInsets.symmetric(
                                                horizontal: 18,
                                                vertical: 12,
                                              ),
                                              child: Text(
                                                role.name,
                                                style: displayStyle(
                                                  context,
                                                  size: 14,
                                                  weight: FontWeight.w600,
                                                  color: role.id ==
                                                          widget.state.activeRoleId
                                                      ? p.primary
                                                      : p.onSurfaceVariant,
                                                ),
                                              ),
                                            ),
                                          ),
                                          const Text(
                                            '◆',
                                            style: TextStyle(
                                              color: SkilloraColors.amberPrimary,
                                              fontSize: 11,
                                            ),
                                          ),
                                        ],
                                    ],
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ),

                  // Core Platform Capabilities
                  Container(
                    key: _featuresKey,
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1240),
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: isTablet ? 24 : 16,
                            vertical: isDesktop ? 64 : 40,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Core Platform Capabilities',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: p.primary,
                                ),
                              ),
                              const SizedBox(height: 10),
                              ConstrainedBox(
                                constraints: const BoxConstraints(maxWidth: 720),
                                child: Text(
                                  'Every stage from resume upload to interview fluency in one workflow.',
                                  style: displayStyle(
                                    context,
                                    size: isTablet ? 34 : 26,
                                    weight: FontWeight.w800,
                                    height: 1.15,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 28),
                              _CapabilitiesGrid(
                                isDesktop: isDesktop,
                                onNavigateWorkspace: widget.onNavigateWorkspace,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                  // How Skillora Works
                  Container(
                    key: _howItWorksKey,
                    decoration: BoxDecoration(
                      color: p.surfaceLow.withValues(alpha: 0.45),
                      border: Border(top: BorderSide(color: p.outline)),
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1240),
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: isTablet ? 24 : 16,
                            vertical: isDesktop ? 64 : 40,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'How Skillora Works',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: p.primary,
                                ),
                              ),
                              const SizedBox(height: 10),
                              ConstrainedBox(
                                constraints: const BoxConstraints(maxWidth: 720),
                                child: Text(
                                  'Four connected steps from profile setup to interview confidence.',
                                  style: displayStyle(
                                    context,
                                    size: isTablet ? 34 : 26,
                                    weight: FontWeight.w800,
                                    height: 1.15,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 32),
                              _HowItWorksSteps(
                                isDesktop: isDesktop,
                                isTablet: isTablet,
                                onOpenProfile: widget.onOpenProfileModal,
                                onNavigateWorkspace: widget.onNavigateWorkspace,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Role-Specific Benchmarks
                  Container(
                    key: _rolesKey,
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1240),
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: isTablet ? 24 : 16,
                            vertical: isDesktop ? 64 : 40,
                          ),
                          child: _RoleBenchmarksSection(
                            isDesktop: isDesktop,
                            isTablet: isTablet,
                            activeRole: activeRole,
                            onSelectRole: widget.onSelectRole,
                            onPrepareRole: (id) => widget.onNavigateWorkspace(
                              AppRoute.audit,
                              roleId: id,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Why Students Choose Skillora + Studio Card
                  Container(
                    key: _benefitsKey,
                    decoration: BoxDecoration(
                      color: p.surfaceLow.withValues(alpha: 0.45),
                      border: Border(top: BorderSide(color: p.outline)),
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1240),
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: isTablet ? 24 : 16,
                            vertical: isDesktop ? 64 : 40,
                          ),
                          child: _BenefitsAndStudioSection(
                            isDesktop: isDesktop,
                            onGetStarted: () =>
                                widget.onNavigateWorkspace(AppRoute.discover),
                            onOpenProfile: widget.onOpenProfileModal,
                            onSignIn:
                                widget.onSignIn ?? widget.onOpenProfileModal,
                            onSignUp:
                                widget.onSignUp ?? widget.onOpenProfileModal,
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Footer
                  Container(
                    decoration: BoxDecoration(
                      color: p.surface,
                      border: Border(top: BorderSide(color: p.outline)),
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1240),
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: isTablet ? 24 : 16,
                            vertical: 32,
                          ),
                          child: Wrap(
                            spacing: 24,
                            runSpacing: 16,
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const BrandMark(size: 26),
                                      const SizedBox(width: 8),
                                      Text(
                                        'Skillora',
                                        style: displayStyle(context, size: 15),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    '© 2026 Skillora. Interactive Flutter career readiness workspace.',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: p.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                              Wrap(
                                spacing: 18,
                                runSpacing: 8,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  _FooterLink(
                                    label: 'Features',
                                    onTap: () => _scrollToSection(_featuresKey),
                                  ),
                                  _FooterLink(
                                    label: 'How It Works',
                                    onTap: () => _scrollToSection(_howItWorksKey),
                                  ),
                                  _FooterLink(
                                    label: 'Target Roles',
                                    onTap: () => _scrollToSection(_rolesKey),
                                  ),
                                  InkWell(
                                    onTap: widget.onToggleTheme,
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          widget.isDark
                                              ? Icons.light_mode_outlined
                                              : Icons.dark_mode_outlined,
                                          size: 14,
                                          color: p.onSurfaceVariant,
                                        ),
                                        const SizedBox(width: 5),
                                        Text(
                                          widget.isDark ? 'Light Mode' : 'Dark Mode',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: p.onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  _FooterLink(
                                    label: 'Sign In',
                                    onTap: widget.onSignIn ??
                                        widget.onOpenProfileModal,
                                  ),
                                  _FooterLink(
                                    label: 'Sign Up',
                                    onTap: widget.onSignUp ??
                                        widget.onOpenProfileModal,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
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

class _NavTextButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _NavTextButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final p = context.skillora;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: p.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

class _FooterLink extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _FooterLink({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          color: context.skillora.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _HeroCopyColumn extends StatelessWidget {
  final SkilloraState state;
  final VoidCallback onGetStarted;
  final VoidCallback onExploreAudit;
  final VoidCallback onOpenProfile;
  final VoidCallback onSignIn;
  final VoidCallback onSignUp;

  const _HeroCopyColumn({
    required this.state,
    required this.onGetStarted,
    required this.onExploreAudit,
    required this.onOpenProfile,
    required this.onSignIn,
    required this.onSignUp,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.skillora;
    final wide = MediaQuery.sizeOf(context).width >= 640;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Career Readiness & Skill Gap Platform',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: p.primary,
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'Know exactly where you stand before you apply.',
          style: displayStyle(
            context,
            size: wide ? 48 : 34,
            weight: FontWeight.w800,
            height: 1.08,
            letterSpacing: -0.8,
          ),
        ),
        const SizedBox(height: 18),
        Text(
          'Skillora compares your resume and profile against target job descriptions, highlights missing skills, builds a step-by-step learning roadmap, and prepares you with role-specific interview practice.',
          style: TextStyle(
            fontSize: wide ? 17 : 15,
            height: 1.55,
            color: p.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 26),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (!state.profile.signedIn) ...[
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: SkilloraColors.amberPrimary,
                  foregroundColor: SkilloraColors.onAmber,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: onSignUp,
                icon: const Icon(Icons.person_add_alt_1, size: 18),
                label: const Text(
                  'SIGN UP',
                  style: TextStyle(
                    fontFamily: 'Plus Jakarta Sans',
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.4,
                  ),
                ),
              ),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  side: BorderSide(
                    color: SkilloraColors.amberPrimary.withValues(alpha: 0.75),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: onSignIn,
                icon: Icon(Icons.login, size: 18, color: p.primary),
                label: Text(
                  'Sign In',
                  style: displayStyle(context, size: 14, weight: FontWeight.w700),
                ),
              ),
              TextButton(
                onPressed: onGetStarted,
                child: Text(
                  'Get Started',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: p.onSurfaceVariant,
                  ),
                ),
              ),
            ] else ...[
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: SkilloraColors.amberPrimary,
                  foregroundColor: SkilloraColors.onAmber,
                  padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: onGetStarted,
                icon: const Icon(Icons.bolt, size: 18),
                label: const Text(
                  'GET STARTED',
                  style: TextStyle(
                    fontFamily: 'Plus Jakarta Sans',
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.4,
                  ),
                ),
              ),
              InkWell(
                onTap: onExploreAudit,
                borderRadius: BorderRadius.circular(30),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(18, 9, 9, 9),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(
                      color: SkilloraColors.amberPrimary.withValues(alpha: 0.75),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Explore',
                        style: displayStyle(context, size: 14, weight: FontWeight.w600),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        width: 26,
                        height: 26,
                        decoration: const BoxDecoration(
                          color: SkilloraColors.amberPrimary,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.north_east,
                          size: 14,
                          color: SkilloraColors.onAmber,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 20),
        Text(
          '8 Technical & Design Roles  ·  PDF & DOCX Resume Support',
          style: TextStyle(fontSize: 13, color: p.onSurfaceVariant),
        ),
        const SizedBox(height: 6),
        InkWell(
          onTap: state.profile.signedIn ? onOpenProfile : onSignIn,
          child: Text(
            state.profile.signedIn
                ? 'Signed in as ${state.profile.fullName} — Edit Profile'
                : 'Already have an account? Sign in',
            style: TextStyle(
              fontSize: 13,
              color: p.onSurfaceVariant,
              decoration: TextDecoration.underline,
            ),
          ),
        ),
      ],
    );
  }
}

class _HeroVisualSnapshot extends StatelessWidget {
  final RoleTrack role;
  final int readinessScore;

  const _HeroVisualSnapshot({
    required this.role,
    required this.readinessScore,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.skillora;
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Container(
        height: 390,
        decoration: BoxDecoration(
          color: p.surfaceContainer,
          border: Border.all(color: p.outline),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            const SafeAssetImage(
              assetPath: 'src/assets/images/hero_workspace_desk_1795884594299.jpg',
              fallbackTitle: 'Sample Readiness Workspace',
            ),
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    Color(0xEB000000),
                    Color(0x73000000),
                    Color(0x26000000),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 24,
              right: 24,
              bottom: 24,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Sample Readiness Snapshot',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: SkilloraColors.amberSoft,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${role.name} · Structured Gap Audit',
                    style: const TextStyle(
                      fontFamily: 'Plus Jakarta Sans',
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.only(top: 14),
                    decoration: const BoxDecoration(
                      border: Border(top: BorderSide(color: Color(0x26FFFFFF))),
                    ),
                    child: Row(
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Readiness',
                              style: TextStyle(fontSize: 12, color: Color(0xFFD4D4D4)),
                            ),
                            Text(
                              '$readinessScore%',
                              style: const TextStyle(
                                fontFamily: 'JetBrains Mono',
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                                color: SkilloraColors.amberPrimary,
                              ),
                            ),
                          ],
                        ),
                        Container(
                          margin: const EdgeInsets.symmetric(horizontal: 24),
                          width: 1,
                          height: 36,
                          color: const Color(0x26FFFFFF),
                        ),
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Milestones',
                              style: TextStyle(fontSize: 12, color: Color(0xFFD4D4D4)),
                            ),
                            Text(
                              '3 Stages',
                              style: TextStyle(
                                fontFamily: 'Plus Jakarta Sans',
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ],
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

class _CapabilitiesGrid extends StatelessWidget {
  final bool isDesktop;
  final void Function(AppRoute route, {RoleId? roleId}) onNavigateWorkspace;

  const _CapabilitiesGrid({
    required this.isDesktop,
    required this.onNavigateWorkspace,
  });

  @override
  Widget build(BuildContext context) {
    final c1 = _CapabilityCard(
      icon: Icons.description_outlined,
      tag: 'PDF · DOCX · JD Matching',
      title: 'Resume & Job Description Readiness Audit',
      desc:
          'Upload your resume, paste any target job posting, and pick your target role. Skillora breaks down overall readiness alongside resume-to-role alignment, separating matched skills, partial matches, and high-priority missing gaps.',
      footerLeft: 'Skill Readiness · Resume Readiness · Profile Completeness',
      ctaLabel: 'Try analysis flow →',
      onTap: () => onNavigateWorkspace(AppRoute.audit),
    );
    final c2 = _CapabilityCard(
      icon: Icons.bar_chart_rounded,
      title: 'Clear Skill Gap Analysis',
      desc:
          'Inspect proficiency benchmarks by skill category so students and first-time applicants know which fundamentals matter most before submitting applications.',
      footerLeft: 'Matched · Partial · Missing status labels',
      ctaLabel: 'Open audit →',
      onTap: () => onNavigateWorkspace(AppRoute.audit),
    );
    final c3 = _CapabilityCard(
      icon: Icons.menu_book_outlined,
      title: 'Interactive Learning Roadmap',
      desc:
          'Turn missing and partially matched skills into ordered Beginner, Intermediate, and Advanced milestones with concrete project deliverables and progress saving.',
      footerLeft: 'Local progress persistence across sessions',
      ctaLabel: 'Open roadmap →',
      onTap: () => onNavigateWorkspace(AppRoute.roadmap),
    );
    final c4 = _CapabilityCard(
      icon: Icons.chat_bubble_outline,
      tag: '40 Curated Role Prompts',
      title: 'Role-Focused Interview Practice',
      desc:
          'Practice structured written answers for your chosen target role with retained drafts across questions, instant local rubric feedback on key technical concepts, and clean retry sessions.',
      footerLeft: 'Local rubric scoring across 8 role tracks',
      ctaLabel: 'Preview interview practice →',
      onTap: () => onNavigateWorkspace(AppRoute.interview),
    );

    if (!isDesktop) {
      return Column(
        children: [
          c1,
          const SizedBox(height: 16),
          c2,
          const SizedBox(height: 16),
          c3,
          const SizedBox(height: 16),
          c4,
        ],
      );
    }

    return Column(
      children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(flex: 7, child: c1),
              const SizedBox(width: 20),
              Expanded(flex: 5, child: c2),
            ],
          ),
        ),
        const SizedBox(height: 20),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(flex: 5, child: c3),
              const SizedBox(width: 20),
              Expanded(flex: 7, child: c4),
            ],
          ),
        ),
      ],
    );
  }
}

class _CapabilityCard extends StatelessWidget {
  final IconData icon;
  final String? tag;
  final String title;
  final String desc;
  final String footerLeft;
  final String ctaLabel;
  final VoidCallback onTap;

  const _CapabilityCard({
    required this.icon,
    this.tag,
    required this.title,
    required this.desc,
    required this.footerLeft,
    required this.ctaLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.skillora;
    return SkilloraCard(
      padding: const EdgeInsets.all(24),
      borderRadius: 16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(icon, size: 22, color: p.primary),
                  if (tag != null)
                    Text(tag!, style: monoStyle(context, size: 11)),
                ],
              ),
              const SizedBox(height: 18),
              Text(title, style: displayStyle(context, size: 19)),
              const SizedBox(height: 10),
              Text(
                desc,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.55,
                  color: p.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Container(
            padding: const EdgeInsets.only(top: 16),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: p.outline)),
            ),
            child: Wrap(
              spacing: 12,
              runSpacing: 6,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  footerLeft,
                  style: TextStyle(fontSize: 12, color: p.onSurfaceVariant),
                ),
                InkWell(
                  onTap: onTap,
                  child: Text(
                    ctaLabel,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: p.primary,
                    ),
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

class _HowItWorksSteps extends StatelessWidget {
  final bool isDesktop;
  final bool isTablet;
  final VoidCallback onOpenProfile;
  final void Function(AppRoute route, {RoleId? roleId}) onNavigateWorkspace;

  const _HowItWorksSteps({
    required this.isDesktop,
    required this.isTablet,
    required this.onOpenProfile,
    required this.onNavigateWorkspace,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.skillora;
    final steps = [
      (
        num: '01.',
        title: 'Build Your Profile',
        desc:
            'Add your degree, graduation year, current technical skills, experience level, and target career role.',
        onTap: onOpenProfile,
      ),
      (
        num: '02.',
        title: 'Upload & Compare',
        desc:
            'Attach your PDF or DOCX resume and paste a real job description to evaluate role alignment.',
        onTap: () => onNavigateWorkspace(AppRoute.audit),
      ),
      (
        num: '03.',
        title: 'Audit Skill Gaps',
        desc:
            'Inspect your readiness score, matched strengths, partial matches, and missing competencies.',
        onTap: () => onNavigateWorkspace(AppRoute.audit),
      ),
      (
        num: '04.',
        title: 'Execute & Rehearse',
        desc:
            'Check off ordered roadmap deliverables and practice role-based technical interview prompts.',
        onTap: () => onNavigateWorkspace(AppRoute.interview),
      ),
    ];

    final crossCount = isDesktop ? 4 : (isTablet ? 2 : 1);
    return LayoutBuilder(
      builder: (context, constraints) {
        final spacing = 22.0;
        final itemWidth =
            (constraints.maxWidth - (crossCount - 1) * spacing) / crossCount;
        return Wrap(
          spacing: spacing,
          runSpacing: 22,
          children: steps
              .map(
                (s) => SizedBox(
                  width: itemWidth,
                  child: InkWell(
                    onTap: s.onTap,
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.only(top: 16),
                      decoration: BoxDecoration(
                        border: Border(
                          top: BorderSide(
                            color: SkilloraColors.amberPrimary.withValues(alpha: 0.4),
                          ),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.num,
                            style: monoStyle(
                              context,
                              size: 12,
                              weight: FontWeight.w700,
                              color: p.primary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(s.title, style: displayStyle(context, size: 17)),
                          const SizedBox(height: 6),
                          Text(
                            s.desc,
                            style: TextStyle(
                              fontSize: 13.5,
                              height: 1.5,
                              color: p.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              )
              .toList(),
        );
      },
    );
  }
}

class _RoleBenchmarksSection extends StatelessWidget {
  final bool isDesktop;
  final bool isTablet;
  final RoleTrack activeRole;
  final ValueChanged<RoleId> onSelectRole;
  final ValueChanged<RoleId> onPrepareRole;

  const _RoleBenchmarksSection({
    required this.isDesktop,
    required this.isTablet,
    required this.activeRole,
    required this.onSelectRole,
    required this.onPrepareRole,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.skillora;

    final leftSelector = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Role-Specific Benchmarks',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: p.primary,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'Tailored to the exact role you are preparing for.',
          style: displayStyle(
            context,
            size: isTablet ? 34 : 26,
            weight: FontWeight.w800,
            height: 1.15,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Select any of the eight supported career tracks to inspect the core skills Skillora benchmarks across analysis, roadmaps, and interview sessions.',
          style: TextStyle(
            fontSize: 14.5,
            height: 1.55,
            color: p.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 22),
        LayoutBuilder(
          builder: (context, constraints) {
            final cols = isTablet ? 2 : 1;
            const gap = 10.0;
            final w = (constraints.maxWidth - (cols - 1) * gap) / cols;
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: kRoleTracks.map((role) {
                final selected = role.id == activeRole.id;
                return SizedBox(
                  width: w,
                  child: InkWell(
                    onTap: () => onSelectRole(role.id),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 13,
                      ),
                      decoration: BoxDecoration(
                        color: selected
                            ? SkilloraColors.amberPrimary
                            : p.surfaceContainer,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: selected ? SkilloraColors.amberPrimary : p.outline,
                        ),
                      ),
                      child: Text(
                        role.name,
                        style: displayStyle(
                          context,
                          size: 14,
                          weight: FontWeight.w600,
                          color: selected ? SkilloraColors.onAmber : p.onSurface,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );

    final rightDetail = SkilloraCard(
      padding: EdgeInsets.all(isTablet ? 26 : 18),
      borderRadius: 16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Selected Track',
                      style: TextStyle(fontSize: 12, color: p.onSurfaceVariant),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      activeRole.name,
                      style: displayStyle(context, size: 22, weight: FontWeight.w800),
                    ),
                  ],
                ),
              ),
              Icon(Icons.track_changes_outlined, size: 24, color: p.primary),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            activeRole.benchmarkSummary,
            style: TextStyle(
              fontSize: 14,
              height: 1.55,
              color: p.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Benchmarked Competencies (${activeRole.competencies.length})',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: p.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              border: Border.symmetric(
                horizontal: BorderSide(color: p.outline),
              ),
            ),
            child: Column(
              children: [
                for (var i = 0; i < activeRole.competencies.take(5).length; i++)
                  Builder(
                    builder: (context) {
                      final comp = activeRole.competencies[i];
                      return Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          border: i > 0
                              ? Border(top: BorderSide(color: p.outline))
                              : null,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: RichText(
                                overflow: TextOverflow.ellipsis,
                                text: TextSpan(
                                  children: [
                                    TextSpan(
                                      text: comp.name,
                                      style: displayStyle(context, size: 14),
                                    ),
                                    TextSpan(
                                      text: '  · ${comp.category}',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: p.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Target ${comp.targetScore}%',
                              style: monoStyle(
                                context,
                                size: 12,
                                color: p.primary,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'Includes ${activeRole.prompts.length} role-specific interview prompts',
                style: TextStyle(fontSize: 12, color: p.onSurfaceVariant),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: SkilloraColors.amberPrimary,
                  foregroundColor: SkilloraColors.onAmber,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: () => onPrepareRole(activeRole.id),
                child: Text(
                  'Prepare for ${activeRole.name} →',
                  style: const TextStyle(
                    fontFamily: 'Plus Jakarta Sans',
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );

    if (!isDesktop) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          leftSelector,
          const SizedBox(height: 24),
          rightDetail,
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: 5, child: leftSelector),
        const SizedBox(width: 36),
        Expanded(flex: 7, child: rightDetail),
      ],
    );
  }
}

class _BenefitsAndStudioSection extends StatelessWidget {
  final bool isDesktop;
  final VoidCallback onGetStarted;
  final VoidCallback onOpenProfile;
  final VoidCallback onSignIn;
  final VoidCallback onSignUp;

  const _BenefitsAndStudioSection({
    required this.isDesktop,
    required this.onGetStarted,
    required this.onOpenProfile,
    required this.onSignIn,
    required this.onSignUp,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.skillora;
    final bullets = [
      'Honest readiness breakdown across skills, resume keywords, and profile completeness.',
      'Zero generic fluff — every roadmap step links to a concrete portfolio deliverable.',
      'Persistent progress so you can track completed modules and interview answers over time.',
      'Built with clean Dark and Light modes designed for long study sessions.',
    ];

    final left = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Why Students Choose Skillora',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: p.primary,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'Replace guesswork with structured, measurable preparation.',
          style: displayStyle(
            context,
            size: isDesktop ? 34 : 26,
            weight: FontWeight.w800,
            height: 1.15,
          ),
        ),
        const SizedBox(height: 22),
        for (final item in bullets)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.check_circle_outline, size: 19, color: p.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    item,
                    style: TextStyle(
                      fontSize: 14.5,
                      height: 1.5,
                      color: p.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );

    final right = Container(
      decoration: BoxDecoration(
        color: p.surfaceContainer,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: SkilloraColors.amberPrimary, width: 2),
        boxShadow: const [
          BoxShadow(
            color: SkilloraColors.amberPrimary,
            offset: Offset(8, 8),
            blurRadius: 0,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              color: SkilloraColors.amberPrimary,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Skillora Readiness Studio',
                    style: TextStyle(
                      fontFamily: 'Plus Jakarta Sans',
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      color: SkilloraColors.onAmber,
                    ),
                  ),
                  Text(
                    '8 Roles · Local Demo',
                    style: TextStyle(
                      fontFamily: 'JetBrains Mono',
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                      color: SkilloraColors.onAmber,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Ready to benchmark your career profile?',
                    style: displayStyle(context, size: 21),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Create a local demo account or step directly into the Skillora workspace to upload a resume, analyze a job description, and generate your roadmap.',
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.5,
                      color: p.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(
                      border: Border.symmetric(
                        horizontal: BorderSide(color: p.outline),
                      ),
                    ),
                    child: const Row(
                      children: [
                        Expanded(
                          child: _StudioNum(value: '8', label: 'Target Roles'),
                        ),
                        Expanded(
                          child: _StudioNum(value: '40', label: 'Practice Prompts'),
                        ),
                        Expanded(
                          child: _StudioNum(value: '3', label: 'Readiness Pillars'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  Wrap(
                    spacing: 12,
                    runSpacing: 10,
                    children: [
                      FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: SkilloraColors.amberPrimary,
                          foregroundColor: SkilloraColors.onAmber,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: onSignUp,
                        icon: const Icon(Icons.person_add_alt_1, size: 17),
                        label: const Text(
                          'SIGN UP',
                          style: TextStyle(
                            fontFamily: 'Plus Jakarta Sans',
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(
                            color: SkilloraColors.amberPrimary.withValues(alpha: 0.6),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: onSignIn,
                        child: Text(
                          'Sign In',
                          style: displayStyle(context, size: 13),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    if (!isDesktop) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          left,
          const SizedBox(height: 28),
          Padding(
            padding: const EdgeInsets.only(right: 8, bottom: 8),
            child: right,
          ),
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(child: left),
        const SizedBox(width: 42),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(right: 8, bottom: 8),
            child: right,
          ),
        ),
      ],
    );
  }
}

class _StudioNum extends StatelessWidget {
  final String value;
  final String label;

  const _StudioNum({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    final p = context.skillora;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: displayStyle(
            context,
            size: 24,
            weight: FontWeight.w800,
            color: p.primary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(fontSize: 12, color: p.onSurfaceVariant),
        ),
      ],
    );
  }
}
