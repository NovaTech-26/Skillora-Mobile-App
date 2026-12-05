import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/roles_data.dart';
import '../models/skillora_models.dart';
import '../theme/skillora_theme.dart';
import '../utils/analyzer.dart';
import '../utils/web_platform.dart';
import '../widgets/brand_widgets.dart';
import '../widgets/skillora_modals.dart';

class RoadmapScreen extends StatefulWidget {
  final SkilloraState state;
  final void Function(String deliverableId, int xp, String title)
      onToggleDeliverable;
  final ValueChanged<RoadmapDeliverable> onOpenDeliverableModal;
  final void Function(String title, String desc) onShowToast;

  const RoadmapScreen({
    super.key,
    required this.state,
    required this.onToggleDeliverable,
    required this.onOpenDeliverableModal,
    required this.onShowToast,
  });

  @override
  State<RoadmapScreen> createState() => _RoadmapScreenState();
}

class _RoadmapScreenState extends State<RoadmapScreen> {
  int _selectedLevel = 2;
  RoleId? _lastRoleId;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncDefaultLevel();
  }

  @override
  void didUpdateWidget(covariant RoadmapScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state.activeRoleId != widget.state.activeRoleId) {
      _syncDefaultLevel();
    }
  }

  void _syncDefaultLevel() {
    if (_lastRoleId == widget.state.activeRoleId) return;
    _lastRoleId = widget.state.activeRoleId;
    final role = getRoleById(widget.state.activeRoleId);
    final lvl1 = role.deliverables.where((d) => d.level == 1).toList();
    final lvl2 = role.deliverables.where((d) => d.level == 2).toList();
    final lvl1Done =
        lvl1.where((d) => widget.state.completedDeliverables[d.id] == true).length;
    final lvl2Done =
        lvl2.where((d) => widget.state.completedDeliverables[d.id] == true).length;
    final lvl1Pct = ((lvl1Done / math.max(1, lvl1.length)) * 100).round();
    final lvl3Unlocked = lvl2Done >= lvl2.length;
    _selectedLevel = lvl1Pct < 100 ? 1 : (!lvl3Unlocked ? 2 : 3);
  }

  void _handleChecklistAction(RoleTrack activeRole) {
    final md = buildRoadmapChecklistMarkdown(
      activeRole,
      widget.state.completedDeliverables,
    );
    final downloaded = downloadTextFile(
      'skillora-${activeRole.id.idString}-checklist.md',
      md,
    );
    if (downloaded) {
      widget.onShowToast(
        'Checklist Generated',
        'Downloaded ${activeRole.shortLabel} verified progress checklist (.md).',
      );
    } else {
      showChecklistExportModal(
        context: context,
        role: activeRole,
        markdown: md,
        onShowToast: widget.onShowToast,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.skillora;
    final activeRole = getRoleById(widget.state.activeRoleId);
    final metrics = computeRoleMetrics(activeRole, widget.state);
    final isDesktop = MediaQuery.sizeOf(context).width >= 960;

    final lvl1 = activeRole.deliverables.where((d) => d.level == 1).toList();
    final lvl2 = activeRole.deliverables.where((d) => d.level == 2).toList();
    final lvl3 = activeRole.deliverables.where((d) => d.level == 3).toList();

    final lvl1Done = lvl1
        .where((d) => widget.state.completedDeliverables[d.id] == true)
        .length;
    final lvl2Done = lvl2
        .where((d) => widget.state.completedDeliverables[d.id] == true)
        .length;
    final lvl3Done = lvl3
        .where((d) => widget.state.completedDeliverables[d.id] == true)
        .length;

    final lvl1Pct = ((lvl1Done / math.max(1, lvl1.length)) * 100).round();
    final lvl2Pct = ((lvl2Done / math.max(1, lvl2.length)) * 100).round();
    final lvl3Unlocked = lvl2Done >= lvl2.length;
    final currentStageNum = lvl1Pct < 100 ? 1 : (!lvl3Unlocked ? 2 : 3);

    final currentDeliverables = activeRole.deliverables
        .where((d) => d.level == _selectedLevel)
        .toList();
    final nextIncomplete = activeRole.deliverables.firstWhere(
      (d) => widget.state.completedDeliverables[d.id] != true,
      orElse: () => activeRole.deliverables.first,
    );

    final levelHeading = _selectedLevel == 1
        ? 'Level 01: Core Basics'
        : _selectedLevel == 2
            ? 'Level 02: Production Patterns'
            : 'Level 03: Architecture & Scale';

    final trackHeroCard = SkilloraCard(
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
                  Row(
                    children: [
                      Icon(Icons.tune, size: 15, color: p.primary),
                      const SizedBox(width: 6),
                      Text(
                        'TARGET TRACK',
                        style: monoStyle(context, size: 11, color: p.primary),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Icon(Icons.verified_outlined, size: 16, color: p.primary),
                      const SizedBox(width: 5),
                      Text(
                        'Production Standard',
                        style: TextStyle(fontSize: 12, color: p.onSurfaceVariant),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                activeRole.name,
                style: displayStyle(
                  context,
                  size: isDesktop ? 28 : 24,
                  weight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                activeRole.jobCountLabel,
                style: TextStyle(fontSize: 13, color: p.onSurfaceVariant),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: p.surfaceLow,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: p.outline),
                ),
                child: Row(
                  children: [
                    ReadinessRing(
                      percent: metrics.roadmapPct,
                      size: 52,
                      strokeWidth: 4,
                      textColor: p.primary,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Stage $currentStageNum of 3 Active',
                            style: displayStyle(context, size: 15),
                          ),
                          const SizedBox(height: 2),
                          RichText(
                            text: TextSpan(
                              style: TextStyle(
                                fontSize: 12,
                                color: p.onSurfaceVariant,
                              ),
                              children: [
                                TextSpan(
                                  text:
                                      '${metrics.completedCount} of ${metrics.totalDeliverables} Deliverables shipped · ',
                                ),
                                TextSpan(
                                  text: '${metrics.xpEarned} XP',
                                  style: TextStyle(
                                    color: p.primary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Sync live audit status',
                      onPressed: () => widget.onShowToast(
                        'Roadmap Synced',
                        'Verified ${metrics.completedCount} of ${metrics.totalDeliverables} deliverables (${metrics.xpEarned} XP).',
                      ),
                      icon: Icon(Icons.sync, size: 19, color: p.secondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.only(top: 14),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: p.outline)),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'MILESTONE TRAJECTORY',
                      style: monoStyle(context, size: 11, letterSpacing: 0.8),
                    ),
                    Text(
                      'Auto-Saved',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: p.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _LevelCardTab(
                        code: 'LVL 01',
                        title: 'Core Basics',
                        statusText: '$lvl1Pct% Done',
                        statusColor: p.tertiary,
                        icon: Icons.check_circle_outline,
                        selected: _selectedLevel == 1,
                        onTap: () => setState(() => _selectedLevel = 1),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _LevelCardTab(
                        code: 'LVL 02',
                        title: 'Production',
                        statusText: '$lvl2Pct% Done',
                        statusColor: p.primary,
                        icon: Icons.play_circle_outline,
                        selected: _selectedLevel == 2,
                        onTap: () => setState(() => _selectedLevel = 2),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _LevelCardTab(
                        code: 'LVL 03',
                        title: 'Architecture',
                        statusText:
                            lvl3Unlocked ? '$lvl3Done/${lvl3.length} Done' : 'Preview',
                        statusColor: p.onSurfaceVariant,
                        icon: lvl3Unlocked
                            ? Icons.check_circle_outline
                            : Icons.lock_outline,
                        selected: _selectedLevel == 3,
                        onTap: () => setState(() => _selectedLevel = 3),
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

    final deliverableFeatureCard = SkilloraCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: SkilloraColors.amberPrimary,
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: const Icon(
                      Icons.folder_copy_outlined,
                      size: 19,
                      color: SkilloraColors.onAmber,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Concrete Portfolio Deliverable',
                          style: displayStyle(context, size: 15, color: p.primary),
                        ),
                        Text(
                          'Recruiter-ready demonstration',
                          style: TextStyle(fontSize: 12, color: p.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  height: 138,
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
                            'src/assets/images/roadmap_sandbox_preview_1795884595669.jpg',
                        fallbackTitle: 'Live Component Sandbox Demo',
                        opacity: 0.85,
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
                      const Positioned(
                        left: 12,
                        right: 12,
                        bottom: 10,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Live Component Sandbox Demo',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: Colors.white,
                              ),
                            ),
                            Icon(
                              Icons.verified,
                              size: 16,
                              color: SkilloraColors.amberPrimary,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Zero generic fluff — every roadmap step links to a concrete portfolio deliverable you can demo directly to tech recruiters.',
                style: TextStyle(
                  fontSize: 13.5,
                  height: 1.45,
                  color: p.onSurface,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.check, size: 16, color: p.tertiary),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Automatic GitHub PR checklist export included',
                      style: TextStyle(fontSize: 12, color: p.onSurfaceVariant),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Column(
            children: [
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: SkilloraColors.amberPrimary,
                    foregroundColor: SkilloraColors.onAmber,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: () => widget.onOpenDeliverableModal(nextIncomplete),
                  icon: const Icon(Icons.rocket_launch_outlined, size: 17),
                  label: const Text(
                    'Start Next Deliverable',
                    style: TextStyle(
                      fontFamily: 'Plus Jakarta Sans',
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: p.surfaceHigh,
                    foregroundColor: p.onSurface,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: () => _handleChecklistAction(activeRole),
                  icon: Icon(Icons.download_outlined, size: 17, color: p.secondary),
                  label: const Text(
                    'Download Verified Progress Checklist',
                    style: TextStyle(
                      fontFamily: 'Plus Jakarta Sans',
                      fontWeight: FontWeight.w600,
                      fontSize: 12.5,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (isDesktop)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: 7, child: trackHeroCard),
                const SizedBox(width: 20),
                Expanded(flex: 5, child: deliverableFeatureCard),
              ],
            ),
          )
        else ...[
          trackHeroCard,
          const SizedBox(height: 16),
          deliverableFeatureCard,
        ],
        const SizedBox(height: 24),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(levelHeading, style: displayStyle(context, size: 18)),
                  if (_selectedLevel == 3 && !lvl3Unlocked)
                    Text(
                      'Complete Level 02 deliverables to unlock full Architecture readiness status.',
                      style: TextStyle(fontSize: 12, color: p.onSurfaceVariant),
                    ),
                ],
              ),
            ),
            Text(
              '${currentDeliverables.length} Items',
              style: monoStyle(context, size: 12),
            ),
          ],
        ),
        const SizedBox(height: 14),

        LayoutBuilder(
          builder: (context, constraints) {
            final cols = constraints.maxWidth >= 960
                ? 3
                : (constraints.maxWidth >= 600 ? 2 : 1);
            const gap = 14.0;
            final itemW = (constraints.maxWidth - (cols - 1) * gap) / cols;

            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (var idx = 0; idx < currentDeliverables.length; idx++)
                  Builder(
                    builder: (context) {
                      final deliv = currentDeliverables[idx];
                      final checked =
                          widget.state.completedDeliverables[deliv.id] == true;
                      final isInProgress = !checked && idx == 0;

                      return SizedBox(
                        width: itemW,
                        child: SkilloraCard(
                          color: checked
                              ? p.surfaceContainer.withValues(alpha: 0.78)
                              : p.surfaceContainer,
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  InkWell(
                                    onTap: () => widget.onToggleDeliverable(
                                      deliv.id,
                                      deliv.xp,
                                      deliv.title,
                                    ),
                                    borderRadius: BorderRadius.circular(6),
                                    child: Container(
                                      width: 24,
                                      height: 24,
                                      margin: const EdgeInsets.only(top: 2),
                                      decoration: BoxDecoration(
                                        color: checked
                                            ? SkilloraColors.amberPrimary
                                            : p.surfaceHigh,
                                        borderRadius: BorderRadius.circular(6),
                                        border: Border.all(
                                          color: checked
                                              ? SkilloraColors.amberPrimary
                                              : p.outline,
                                        ),
                                      ),
                                      child: checked
                                          ? const Icon(
                                              Icons.check,
                                              size: 16,
                                              color: SkilloraColors.onAmber,
                                            )
                                          : null,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: InkWell(
                                      onTap: () =>
                                          widget.onOpenDeliverableModal(deliv),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            deliv.title,
                                            style: displayStyle(
                                              context,
                                              size: 15.5,
                                              color: checked
                                                  ? p.secondary
                                                  : p.onSurface,
                                              height: 1.3,
                                            ).copyWith(
                                              decoration: checked
                                                  ? TextDecoration.lineThrough
                                                  : null,
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            deliv.description,
                                            style: TextStyle(
                                              fontSize: 13,
                                              height: 1.45,
                                              color: p.onSurfaceVariant,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              Container(
                                padding: const EdgeInsets.only(top: 12),
                                decoration: BoxDecoration(
                                  border: Border(
                                    top: BorderSide(
                                      color: p.outline.withValues(alpha: 0.7),
                                    ),
                                  ),
                                ),
                                child: Wrap(
                                  spacing: 8,
                                  runSpacing: 6,
                                  alignment: WrapAlignment.spaceBetween,
                                  crossAxisAlignment:
                                      WrapCrossAlignment.center,
                                  children: [
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          checked
                                              ? Icons.check_circle_outline
                                              : isInProgress
                                                  ? Icons.schedule
                                                  : Icons.play_circle_outline,
                                          size: 14,
                                          color: checked
                                              ? p.tertiary
                                              : isInProgress
                                                  ? p.primary
                                                  : p.onSurfaceVariant,
                                        ),
                                        const SizedBox(width: 5),
                                        Text(
                                          checked
                                              ? 'Completed'
                                              : isInProgress
                                                  ? 'In Progress'
                                                  : 'Up Next',
                                          style: monoStyle(
                                            context,
                                            size: 11,
                                            color: checked
                                                ? p.tertiary
                                                : isInProgress
                                                    ? p.primary
                                                    : p.onSurfaceVariant,
                                          ),
                                        ),
                                        Text(
                                          ' · ${deliv.estimateLabel}',
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            color: p.onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ),
                                    InkWell(
                                      onTap: () =>
                                          widget.onOpenDeliverableModal(deliv),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            deliv.prLabel ?? '+${deliv.xp} XP',
                                            style: monoStyle(
                                              context,
                                              size: 11.5,
                                              color: p.primary,
                                            ),
                                          ),
                                          const SizedBox(width: 4),
                                          Icon(
                                            Icons.open_in_new,
                                            size: 12,
                                            color: p.primary,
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
                    },
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _LevelCardTab extends StatelessWidget {
  final String code;
  final String title;
  final String statusText;
  final Color statusColor;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _LevelCardTab({
    required this.code,
    required this.title,
    required this.statusText,
    required this.statusColor,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.skillora;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(11),
        decoration: BoxDecoration(
          color: selected ? p.surfaceHigh : p.surfaceLow,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? SkilloraColors.amberPrimary : p.outline,
            width: selected ? 1.4 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  code,
                  style: monoStyle(
                    context,
                    size: 11,
                    weight: FontWeight.w700,
                    color: selected ? p.primary : p.onSurfaceVariant,
                  ),
                ),
                Icon(icon, size: 15, color: statusColor),
              ],
            ),
            const SizedBox(height: 5),
            Text(
              title,
              style: displayStyle(context, size: 13),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 3),
            Text(
              statusText,
              style: monoStyle(context, size: 11, color: statusColor),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
