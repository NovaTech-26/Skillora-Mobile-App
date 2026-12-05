import 'package:flutter/material.dart';

import '../data/roles_data.dart';
import '../models/skillora_models.dart';
import '../theme/skillora_theme.dart';
import '../widgets/brand_widgets.dart';

class AuditScreen extends StatefulWidget {
  final SkilloraState state;
  final ValueChanged<AppRoute> onNavigate;
  final ValueChanged<bool> onOpenCalibrationModal;
  final void Function(String competencyId, int score) onAdjustCompetencyScore;

  const AuditScreen({
    super.key,
    required this.state,
    required this.onNavigate,
    required this.onOpenCalibrationModal,
    required this.onAdjustCompetencyScore,
  });

  @override
  State<AuditScreen> createState() => _AuditScreenState();
}

class _AuditScreenState extends State<AuditScreen> {
  String _filter = 'all'; // all | matched | partial | missing
  String? _editingCompId;

  @override
  Widget build(BuildContext context) {
    final p = context.skillora;
    final activeRole = getRoleById(widget.state.activeRoleId);
    final metrics = computeRoleMetrics(activeRole, widget.state);
    final isDesktop = MediaQuery.sizeOf(context).width >= 960;

    final visible = switch (_filter) {
      'matched' => metrics.competencies
          .where((c) => c.status == CompetencyStatus.matched)
          .toList(),
      'partial' => metrics.competencies
          .where((c) => c.status == CompetencyStatus.partial)
          .toList(),
      'missing' => metrics.competencies
          .where((c) => c.status == CompetencyStatus.missing)
          .toList(),
      _ => metrics.competencies,
    };

    final uploadedFileName = widget.state.resumeFileNameByRole[activeRole.id];
    final hasCustomJd =
        (widget.state.jdTextByRole[activeRole.id] ?? '').isNotEmpty;

    final benchmarkCard = SkilloraCard(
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
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: p.surfaceHigh,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(Icons.terminal, size: 16, color: p.primary),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'TARGET BENCHMARK',
                        style: monoStyle(context, size: 11, color: p.primary),
                      ),
                    ],
                  ),
                  Text(
                    'Live Audit · ${metrics.competencies.length} Metrics',
                    style: monoStyle(context, size: 11),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                activeRole.name,
                style: displayStyle(
                  context,
                  size: isDesktop ? 28 : 24,
                  weight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                activeRole.benchmarkSummary,
                style: TextStyle(
                  fontSize: 13.5,
                  height: 1.5,
                  color: p.onSurfaceVariant,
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
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(13),
                    decoration: BoxDecoration(
                      color: p.surfaceLow,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: p.outline),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('READINESS FIT', style: monoStyle(context, size: 10)),
                        const SizedBox(height: 4),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              '${metrics.readinessScore}%',
                              style: displayStyle(
                                context,
                                size: 26,
                                weight: FontWeight.w800,
                                color: p.primary,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                '/ ${metrics.targetScore}% target',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: p.onSurfaceVariant,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(13),
                    decoration: BoxDecoration(
                      color: p.surfaceLow,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: p.outline),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('AUDIT STATUS', style: monoStyle(context, size: 10)),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Container(
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                color: SkilloraColors.amberPrimary
                                    .withValues(alpha: 0.2),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.trending_up,
                                size: 14,
                                color: p.primary,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                '${metrics.missingCount + metrics.partialCount} Gaps to Close',
                                style: displayStyle(context, size: 14.5),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    final calibrationCard = SkilloraCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: p.surfaceHigh,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(Icons.tune, size: 20, color: p.primary),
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
                                'Resume & JD Calibration',
                                style: displayStyle(context, size: 16),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Text(
                              (uploadedFileName != null || hasCustomJd)
                                  ? 'CALIBRATED'
                                  : 'SYNC READY',
                              style: monoStyle(context, size: 11, color: p.primary),
                            ),
                          ],
                        ),
                        const SizedBox(height: 5),
                        Text(
                          'Upload resume (PDF/DOCX/TXT) or paste a target Job Description to re-calibrate benchmark scores against real keyword evidence.',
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
              if (uploadedFileName != null || hasCustomJd) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(11),
                  decoration: BoxDecoration(
                    color: p.surfaceHigh,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    children: [
                      if (uploadedFileName != null)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Resume loaded:',
                              style: TextStyle(
                                fontSize: 12,
                                color: p.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                uploadedFileName,
                                style: monoStyle(
                                  context,
                                  size: 12,
                                  color: p.onSurface,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      if (hasCustomJd) ...[
                        if (uploadedFileName != null) const SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Target JD:',
                              style: TextStyle(
                                fontSize: 12,
                                color: p.onSurfaceVariant,
                              ),
                            ),
                            Text(
                              'Matched against role',
                              style: monoStyle(
                                context,
                                size: 12,
                                color: p.primary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: p.surfaceHigh,
                    foregroundColor: p.onSurface,
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: () => widget.onOpenCalibrationModal(false),
                  icon: Icon(Icons.upload_file, size: 16, color: p.primary),
                  label: const Text(
                    'Upload Resume',
                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: p.surfaceHigh,
                    foregroundColor: p.onSurface,
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: () => widget.onOpenCalibrationModal(true),
                  icon: Icon(Icons.content_paste, size: 16, color: p.primary),
                  label: const Text(
                    'Paste Target JD',
                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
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
                Expanded(flex: 7, child: benchmarkCard),
                const SizedBox(width: 20),
                Expanded(flex: 5, child: calibrationCard),
              ],
            ),
          )
        else ...[
          benchmarkCard,
          const SizedBox(height: 16),
          calibrationCard,
        ],
        const SizedBox(height: 24),

        Wrap(
          spacing: 12,
          runSpacing: 12,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Competency Audit', style: displayStyle(context, size: 18)),
                Text(
                  'Tap any skill delta to fine-tune self-assessed proficiency',
                  style: TextStyle(fontSize: 12, color: p.onSurfaceVariant),
                ),
              ],
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _FilterPill(
                    label: 'All (${metrics.competencies.length})',
                    selected: _filter == 'all',
                    onTap: () => setState(() => _filter = 'all'),
                  ),
                  const SizedBox(width: 6),
                  _FilterPill(
                    label: 'Matched (${metrics.matchedCount})',
                    selected: _filter == 'matched',
                    onTap: () => setState(() => _filter = 'matched'),
                  ),
                  const SizedBox(width: 6),
                  _FilterPill(
                    label: 'Partial (${metrics.partialCount})',
                    selected: _filter == 'partial',
                    onTap: () => setState(() => _filter = 'partial'),
                  ),
                  const SizedBox(width: 6),
                  _FilterPill(
                    label: 'Missing (${metrics.missingCount})',
                    selected: _filter == 'missing',
                    onTap: () => setState(() => _filter = 'missing'),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        if (visible.isEmpty)
          SkilloraCard(
            padding: const EdgeInsets.all(28),
            child: Center(
              child: Column(
                children: [
                  Text(
                    'No competencies in this filter',
                    style: displayStyle(context, size: 16),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Switch back to All to inspect every benchmarked skill for ${activeRole.name}.',
                    style: TextStyle(fontSize: 13.5, color: p.onSurfaceVariant),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 14),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: SkilloraColors.amberPrimary,
                      foregroundColor: SkilloraColors.onAmber,
                    ),
                    onPressed: () => setState(() => _filter = 'all'),
                    child: const Text(
                      'Show All Competencies',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
          )
        else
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
                children: visible.map((comp) {
                  final delta = comp.currentScore - comp.targetScore;
                  final isEditing = _editingCompId == comp.id;
                  final isMissing = comp.status == CompetencyStatus.missing;
                  final isMatched = comp.status == CompetencyStatus.matched;

                  final statusLabel = isMissing
                      ? 'High Gap'
                      : isMatched
                          ? (delta >= 0 ? 'Strong Match' : 'Matched')
                          : 'Partial';

                  final accent = isMissing
                      ? p.error
                      : isMatched
                          ? p.primary
                          : p.onSurface;

                  return SizedBox(
                    width: itemW,
                    child: SkilloraCard(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Wrap(
                                      spacing: 6,
                                      crossAxisAlignment:
                                          WrapCrossAlignment.center,
                                      children: [
                                        Text(
                                          comp.name,
                                          style: displayStyle(context, size: 15.5),
                                        ),
                                        Text(
                                          '· $statusLabel',
                                          style: monoStyle(
                                            context,
                                            size: 11,
                                            color: isMissing
                                                ? p.error
                                                : isMatched
                                                    ? p.primary
                                                    : p.onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      comp.category,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: p.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    '${comp.currentScore}%',
                                    style: displayStyle(
                                      context,
                                      size: 16,
                                      color: accent,
                                    ),
                                  ),
                                  Text(
                                    'Target ${comp.targetScore}%',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: p.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: LinearProgressIndicator(
                              minHeight: 7,
                              value: comp.currentScore / 100.0,
                              backgroundColor: p.surfaceLowest,
                              valueColor: AlwaysStoppedAnimation(
                                isMissing ? p.error : SkilloraColors.amberPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.only(top: 10),
                            decoration: BoxDecoration(
                              border: Border(
                                top: BorderSide(
                                  color: p.outline.withValues(alpha: 0.7),
                                ),
                              ),
                            ),
                            child: Row(
                              children: [
                                if (isMissing)
                                  Padding(
                                    padding: const EdgeInsets.only(right: 5),
                                    child: Icon(
                                      Icons.warning_amber_rounded,
                                      size: 14,
                                      color: p.error,
                                    ),
                                  )
                                else if (isMatched && delta >= 0)
                                  Padding(
                                    padding: const EdgeInsets.only(right: 5),
                                    child: Icon(
                                      Icons.check_circle_outline,
                                      size: 14,
                                      color: p.primary,
                                    ),
                                  ),
                                Expanded(
                                  child: Text(
                                    comp.summary,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: isMissing ? p.error : p.onSurfaceVariant,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                InkWell(
                                  onTap: () => setState(() {
                                    _editingCompId = isEditing ? null : comp.id;
                                  }),
                                  child: Text(
                                    delta >= 0
                                        ? '+$delta% Above'
                                        : isMissing
                                            ? '$delta% Missing'
                                            : '$delta% Gap',
                                    style: monoStyle(
                                      context,
                                      size: 11,
                                      color: isMissing ? p.error : p.primary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (isEditing) ...[
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(
                                  child: Slider(
                                    value: comp.currentScore.toDouble(),
                                    min: 10,
                                    max: 100,
                                    activeColor: SkilloraColors.amberPrimary,
                                    onChanged: (v) => widget.onAdjustCompetencyScore(
                                      comp.id,
                                      v.round(),
                                    ),
                                  ),
                                ),
                                TextButton(
                                  onPressed: () =>
                                      setState(() => _editingCompId = null),
                                  child: Text(
                                    'Done',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: p.primary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),
        const SizedBox(height: 22),

        SkilloraCard(
          color: p.surfaceHigh,
          padding: const EdgeInsets.all(20),
          child: Wrap(
            spacing: 16,
            runSpacing: 14,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: SkilloraColors.amberPrimary,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.alt_route,
                      size: 20,
                      color: SkilloraColors.onAmber,
                    ),
                  ),
                  const SizedBox(width: 12),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Target Path Ready',
                          style: displayStyle(context, size: 17),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'Follow ordered milestones and concrete portfolio deliverables targeted at your ${activeRole.name} skill gaps.',
                          style: TextStyle(fontSize: 13, color: p.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: SkilloraColors.amberPrimary,
                  foregroundColor: SkilloraColors.onAmber,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 14,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: () => widget.onNavigate(AppRoute.roadmap),
                icon: const Icon(Icons.arrow_forward, size: 17),
                label: Text(
                  'Prepare for ${activeRole.name}',
                  style: const TextStyle(
                    fontFamily: 'Plus Jakarta Sans',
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

class _FilterPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.skillora;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? SkilloraColors.amberPrimary : p.surfaceContainer,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? SkilloraColors.amberPrimary : p.outline,
          ),
        ),
        child: Text(
          label,
          style: displayStyle(
            context,
            size: 12,
            weight: FontWeight.w600,
            color: selected ? SkilloraColors.onAmber : p.secondary,
          ),
        ),
      ),
    );
  }
}
