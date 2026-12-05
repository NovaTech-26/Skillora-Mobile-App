import 'package:flutter/material.dart';

import '../data/roles_data.dart';
import '../models/skillora_models.dart';
import '../theme/skillora_theme.dart';
import '../widgets/brand_widgets.dart';

class DiscoverScreen extends StatelessWidget {
  final SkilloraState state;
  final ValueChanged<RoleId> onSelectRole;
  final ValueChanged<AppRoute> onNavigate;
  final VoidCallback onOpenProfileModal;
  final VoidCallback? onOpenResumeUpload;
  final VoidCallback? onSignIn;
  final VoidCallback? onSignUp;

  const DiscoverScreen({
    super.key,
    required this.state,
    required this.onSelectRole,
    required this.onNavigate,
    required this.onOpenProfileModal,
    this.onOpenResumeUpload,
    this.onSignIn,
    this.onSignUp,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.skillora;
    final activeRole = getRoleById(state.activeRoleId);
    final metrics = computeRoleMetrics(activeRole, state);
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width >= 960;

    final hasResumeOrJd = (state.resumeTextByRole[activeRole.id] ?? '').isNotEmpty ||
        (state.jdTextByRole[activeRole.id] ?? '').isNotEmpty;
    final hasEvaluations = metrics.roleEvaluations.isNotEmpty;

    final authPromptBanner = state.profile.signedIn
        ? null
        : Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: p.surfaceContainer,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: SkilloraColors.amberPrimary.withValues(alpha: 0.45),
              ),
            ),
            child: Wrap(
              spacing: 12,
              runSpacing: 10,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  'Sign in or create an account to save your profile, photo, and resume.',
                  style: TextStyle(fontSize: 13, color: p.onSurface),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (onSignIn != null)
                      OutlinedButton(
                        onPressed: onSignIn,
                        child: const Text('Sign In'),
                      ),
                    if (onSignIn != null && onSignUp != null)
                      const SizedBox(width: 8),
                    if (onSignUp != null)
                      FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: SkilloraColors.amberPrimary,
                          foregroundColor: SkilloraColors.onAmber,
                        ),
                        onPressed: onSignUp,
                        child: const Text('Sign Up'),
                      ),
                  ],
                ),
              ],
            ),
          );

    final heroCard = SkilloraCard(
      padding: const EdgeInsets.all(20),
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
                  Text(
                    'REAL-TIME BENCHMARK',
                    style: monoStyle(
                      context,
                      size: 11,
                      color: p.primary,
                      letterSpacing: 0.9,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Edit Target Role & Profile',
                    visualDensity: VisualDensity.compact,
                    onPressed: onOpenProfileModal,
                    icon: Icon(Icons.tune, size: 19, color: p.onSurfaceVariant),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Know exactly where you stand before you apply.',
                style: displayStyle(
                  context,
                  size: isDesktop ? 28 : 23,
                  weight: FontWeight.w800,
                  height: 1.18,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Automated skill gap telemetry calibrated against live senior engineer scorecards.',
                style: TextStyle(fontSize: 13.5, color: p.onSurfaceVariant),
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: p.surfaceHigh,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: p.outline),
                ),
                child: Row(
                  children: [
                    ReadinessRing(percent: metrics.readinessScore),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'OVERALL READINESS',
                            style: monoStyle(context, size: 10, letterSpacing: 0.8),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            activeRole.name,
                            style: displayStyle(context, size: 17),
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 3),
                          Row(
                            children: [
                              Icon(Icons.flag_outlined, size: 14, color: p.primary),
                              const SizedBox(width: 5),
                              Expanded(
                                child: Text(
                                  '${metrics.completedCount} of ${metrics.totalDeliverables} Deliverables shipped',
                                  style: TextStyle(fontSize: 12, color: p.primary),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    InkWell(
                      onTap: () => onNavigate(AppRoute.audit),
                      borderRadius: BorderRadius.circular(22),
                      child: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: p.surfaceHighest,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.arrow_forward, size: 18, color: p.onSurface),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.only(top: 16),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: p.outline)),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'DIRECT ACTIONS',
                      style: monoStyle(context, size: 11, letterSpacing: 0.8),
                    ),
                    Text(
                      'Ready to test',
                      style: TextStyle(fontSize: 12, color: p.secondary),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _DirectActionTile(
                        icon: Icons.upload_file,
                        iconBg: SkilloraColors.amberPrimary,
                        iconColor: SkilloraColors.onAmber,
                        title: 'Upload Resume',
                        subtitle: 'PDF / DOCX',
                        onTap: onOpenResumeUpload ?? () => onNavigate(AppRoute.audit),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _DirectActionTile(
                        icon: Icons.play_circle_outline,
                        iconBg: p.surfaceHighest,
                        iconColor: p.tertiary,
                        title: 'Mock Session',
                        subtitle: 'Rubric mock',
                        onTap: () => onNavigate(AppRoute.interview),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _DirectActionTile(
                        icon: Icons.hub_outlined,
                        iconBg: p.surfaceHighest,
                        iconColor: p.secondary,
                        title: 'Role Tracks',
                        subtitle: '8 Available',
                        onTap: () => onNavigate(AppRoute.roadmap),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );

    final studioCard = SkilloraCard(
      padding: const EdgeInsets.all(20),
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
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ECOSYSTEM STUDIO',
                        style: monoStyle(context, size: 11, color: p.primary),
                      ),
                      const SizedBox(height: 2),
                      Text('Skillora Studio', style: displayStyle(context, size: 21)),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: p.surfaceHigh,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(Icons.memory, size: 20, color: p.primary),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Row(
                children: [
                  Expanded(child: _StudioStatBox(value: '8', label: 'Target Roles')),
                  SizedBox(width: 8),
                  Expanded(child: _StudioStatBox(value: '40', label: 'Role Prompts')),
                  SizedBox(width: 8),
                  Expanded(child: _StudioStatBox(value: '3', label: 'Key Pillars')),
                ],
              ),
              const SizedBox(height: 14),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  height: 124,
                  decoration: BoxDecoration(
                    color: p.surfaceLowest,
                    border: Border.all(color: p.outline),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      const SafeAssetImage(
                        assetPath:
                            'src/assets/images/studio_terminal_backdrop_1795884594790.jpg',
                        fallbackTitle: 'Industry Benchmark Synced',
                        opacity: 0.6,
                      ),
                      Container(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                            colors: [Color(0xCC000000), Color(0x22000000)],
                          ),
                        ),
                      ),
                      Positioned(
                        left: 12,
                        right: 12,
                        bottom: 10,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Industry Benchmark Calibrated',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              activeRole.shortLabel,
                              style: const TextStyle(
                                fontFamily: 'JetBrains Mono',
                                fontSize: 12,
                                color: SkilloraColors.amberSoft,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: SkilloraColors.amberPrimary,
                foregroundColor: SkilloraColors.onAmber,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: () => onNavigate(AppRoute.audit),
              icon: const Icon(Icons.bolt, size: 18),
              label: const Text(
                'Get Started Now',
                style: TextStyle(
                  fontFamily: 'Plus Jakarta Sans',
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );

    final steps = [
      (
        num: '01',
        title: 'Build Your Profile',
        desc:
            'Declare your career trajectory, core framework experience, and target tech tier.',
        status: state.profile.signedIn ? 'Completed' : 'Active',
        active: !state.profile.signedIn,
        onTap: onOpenProfileModal,
      ),
      (
        num: '02',
        title: 'Upload & Compare',
        desc:
            'Cross-reference your resume bullets against current tier-1 job specifications.',
        status: hasResumeOrJd ? 'Synced' : 'Active',
        active: !hasResumeOrJd,
        onTap: () => onNavigate(AppRoute.audit),
      ),
      (
        num: '03',
        title: 'Audit Skill Gaps',
        desc:
            'Receive surgical feedback on syntax, system scale, and architectural omissions.',
        status: metrics.missingCount > 0 ? '${metrics.missingCount} Gaps' : 'Reviewed',
        active: false,
        onTap: () => onNavigate(AppRoute.audit),
      ),
      (
        num: '04',
        title: 'Execute & Rehearse',
        desc:
            'Engage with targeted technical mock interviews with instant local rubric scoring.',
        status: hasEvaluations ? '${metrics.masteredCount} Mastered' : 'Ready',
        active: false,
        onTap: () => onNavigate(AppRoute.interview),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ?authPromptBanner,
        if (isDesktop)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: 7, child: heroCard),
                const SizedBox(width: 20),
                Expanded(flex: 5, child: studioCard),
              ],
            ),
          )
        else ...[
          heroCard,
          const SizedBox(height: 16),
          studioCard,
        ],
        const SizedBox(height: 22),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'ACTIVE TARGET TRACK',
              style: monoStyle(context, size: 11, letterSpacing: 0.9),
            ),
            Text(
              'Select to recalibrate',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: p.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 40,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: kRoleTracks.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (_, idx) {
              final role = kRoleTracks[idx];
              final selected = role.id == activeRole.id;
              return InkWell(
                onTap: () => onSelectRole(role.id),
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                  decoration: BoxDecoration(
                    color: selected
                        ? SkilloraColors.amberPrimary
                        : p.surfaceContainer,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: selected ? SkilloraColors.amberPrimary : p.outline,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (selected) ...[
                        const Icon(
                          Icons.check_circle,
                          size: 15,
                          color: SkilloraColors.onAmber,
                        ),
                        const SizedBox(width: 6),
                      ],
                      Text(
                        role.name,
                        style: displayStyle(
                          context,
                          size: 13,
                          weight: selected ? FontWeight.w700 : FontWeight.w600,
                          color: selected
                              ? SkilloraColors.onAmber
                              : p.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 22),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('The Preparation Protocol', style: displayStyle(context, size: 18)),
                  Text(
                    '4 continuous stages to job offer assurance',
                    style: TextStyle(fontSize: 13, color: p.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            Text(
              'Stages 1–4',
              style: monoStyle(context, size: 12, color: p.primary),
            ),
          ],
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final twoCol = constraints.maxWidth >= 680;
            final gap = 12.0;
            final itemW = twoCol
                ? (constraints.maxWidth - gap) / 2
                : constraints.maxWidth;
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: steps
                  .map(
                    (s) => SizedBox(
                      width: itemW,
                      child: InkWell(
                        onTap: s.onTap,
                        borderRadius: BorderRadius.circular(14),
                        child: SkilloraCard(
                          padding: const EdgeInsets.all(15),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 36,
                                height: 36,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: s.active
                                      ? SkilloraColors.amberPrimary
                                      : p.surfaceHighest,
                                  borderRadius: BorderRadius.circular(9),
                                ),
                                child: Text(
                                  s.num,
                                  style: monoStyle(
                                    context,
                                    size: 12,
                                    weight: FontWeight.w700,
                                    color: s.active
                                        ? SkilloraColors.onAmber
                                        : p.primary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            s.title,
                                            style: displayStyle(context, size: 15),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          s.status,
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: p.primary,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      s.desc,
                                      style: TextStyle(
                                        fontSize: 13,
                                        height: 1.45,
                                        color: p.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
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
        ),
        const SizedBox(height: 16),

        SkilloraCard(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: SkilloraColors.amberPrimary.withValues(alpha: 0.15),
                child: Icon(Icons.lightbulb_outline, color: p.primary, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: RichText(
                  text: TextSpan(
                    style: TextStyle(
                      fontSize: 13.5,
                      height: 1.45,
                      color: p.onSurface,
                    ),
                    children: [
                      TextSpan(
                        text: 'Role insight: ',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: p.primary,
                        ),
                      ),
                      TextSpan(text: activeRole.weeklyInsight),
                    ],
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

class _DirectActionTile extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _DirectActionTile({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.skillora;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: p.surfaceLow,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: p.outline),
        ),
        child: Column(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: displayStyle(context, size: 12.5, weight: FontWeight.w600),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: TextStyle(fontSize: 11, color: p.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _StudioStatBox extends StatelessWidget {
  final String value;
  final String label;

  const _StudioStatBox({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    final p = context.skillora;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
      decoration: BoxDecoration(
        color: p.surfaceHigh,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: displayStyle(
              context,
              size: 24,
              weight: FontWeight.w700,
              color: p.primary,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: TextStyle(fontSize: 11, color: p.onSurfaceVariant),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
