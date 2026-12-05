import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/roles_data.dart';
import '../models/skillora_models.dart';
import '../theme/skillora_theme.dart';
import '../utils/analyzer.dart';
import '../widgets/brand_widgets.dart';

class InterviewScreen extends StatefulWidget {
  final SkilloraState state;
  final void Function(String promptId, String text) onSaveDraft;
  final ValueChanged<String> onToggleSavePrompt;
  final ValueChanged<EvaluatedPractice> onSubmitEvaluation;
  final ValueChanged<EvaluatedPractice> onOpenBreakdownModal;
  final VoidCallback onOpenMockSessionModal;
  final void Function(String title, String desc) onShowToast;

  const InterviewScreen({
    super.key,
    required this.state,
    required this.onSaveDraft,
    required this.onToggleSavePrompt,
    required this.onSubmitEvaluation,
    required this.onOpenBreakdownModal,
    required this.onOpenMockSessionModal,
    required this.onShowToast,
  });

  @override
  State<InterviewScreen> createState() => _InterviewScreenState();
}

class _InterviewScreenState extends State<InterviewScreen> {
  String _selectedCategory = 'All Prompts';
  late String _selectedPromptId;
  bool _workspaceOpen = false;
  late final TextEditingController _draftCtrl;

  @override
  void initState() {
    super.initState();
    final role = getRoleById(widget.state.activeRoleId);
    _selectedPromptId = role.prompts.last.id;
    _draftCtrl = TextEditingController(
      text: widget.state.interviewDrafts[_selectedPromptId] ?? '',
    );
  }

  @override
  void didUpdateWidget(covariant InterviewScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state.activeRoleId != widget.state.activeRoleId) {
      final role = getRoleById(widget.state.activeRoleId);
      _selectedCategory = 'All Prompts';
      _selectedPromptId = role.prompts.last.id;
      _draftCtrl.text = widget.state.interviewDrafts[_selectedPromptId] ?? '';
      _workspaceOpen = false;
    }
  }

  @override
  void dispose() {
    _draftCtrl.dispose();
    super.dispose();
  }

  void _selectPrompt(String promptId) {
    setState(() {
      _selectedPromptId = promptId;
      _draftCtrl.text = widget.state.interviewDrafts[promptId] ?? '';
    });
  }

  void _handleRunRubric(RoleTrack activeRole, InterviewPrompt activePrompt) {
    final text = _draftCtrl.text.trim();
    final words = text.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;
    if (words < 10) {
      widget.onShowToast(
        'Draft Too Short',
        'Write at least 10 words covering the technical approach before evaluating.',
      );
      return;
    }
    final evaluation = evaluateInterviewAnswer(
      roleId: activeRole.id,
      prompt: activePrompt,
      rawAnswer: _draftCtrl.text,
    );
    widget.onSubmitEvaluation(evaluation);
    widget.onShowToast(
      'Rubric Scored: ${evaluation.score}%',
      'Covered ${evaluation.coveredConcepts.length} of ${activePrompt.expectedConcepts.length} core concepts.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.skillora;
    final activeRole = getRoleById(widget.state.activeRoleId);
    final metrics = computeRoleMetrics(activeRole, widget.state);
    final isDesktop = MediaQuery.sizeOf(context).width >= 960;

    final categories = [
      'All Prompts',
      ...activeRole.prompts.map((pr) => pr.category).toSet(),
    ];

    final filtered = _selectedCategory == 'All Prompts'
        ? activeRole.prompts
        : activeRole.prompts
            .where((pr) => pr.category == _selectedCategory)
            .toList();

    final activePrompt = filtered.firstWhere(
      (pr) => pr.id == _selectedPromptId,
      orElse: () => filtered.first,
    );

    if (activePrompt.id != _selectedPromptId) {
      _selectedPromptId = activePrompt.id;
      _draftCtrl.text = widget.state.interviewDrafts[activePrompt.id] ?? '';
    }

    final wordCount = _draftCtrl.text
        .trim()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .length;
    final isSaved = widget.state.savedPromptIds[activePrompt.id] == true;
    final masteredPct =
        ((metrics.masteredCount / math.max(1, activeRole.prompts.length)) * 100)
            .round();

    final promptStudioColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Prompt Quick Switcher
        SizedBox(
          height: 36,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: filtered.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (_, idx) {
              final item = filtered[idx];
              final selected = item.id == activePrompt.id;
              return InkWell(
                onTap: () => _selectPrompt(item.id),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(
                    color: selected ? p.surfaceHigh : p.surfaceContainer,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: selected ? SkilloraColors.amberPrimary : p.outline,
                    ),
                  ),
                  child: Text(
                    item.numberLabel,
                    style: monoStyle(
                      context,
                      size: 12,
                      color: selected ? p.primary : p.onSurfaceVariant,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 14),

        // Featured Prompt Card
        SkilloraCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: RichText(
                      overflow: TextOverflow.ellipsis,
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: activePrompt.numberLabel.toUpperCase(),
                            style: monoStyle(
                              context,
                              size: 12,
                              weight: FontWeight.w700,
                              color: p.primary,
                            ),
                          ),
                          TextSpan(
                            text: ' · ${activePrompt.frequencyLabel}',
                            style: monoStyle(context, size: 12),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Ready to Rehearse',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: p.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                activePrompt.category,
                style: monoStyle(context, size: 12),
              ),
              const SizedBox(height: 6),
              Text(
                activePrompt.question,
                style: displayStyle(context, size: 19, height: 1.32),
              ),
              const SizedBox(height: 16),

              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: p.surfaceLow,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: p.outline),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.fact_check_outlined, size: 16, color: p.primary),
                        const SizedBox(width: 6),
                        Text(
                          'CORE CONCEPTS EXPECTED',
                          style: monoStyle(context, size: 11, color: p.primary),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    for (final c in activePrompt.expectedConcepts)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 7),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.check, size: 16, color: p.primary),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                c,
                                style: TextStyle(
                                  fontSize: 13,
                                  height: 1.4,
                                  color: p.secondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  SizedBox(
                    width: isDesktop ? null : double.infinity,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: SkilloraColors.amberPrimary,
                        foregroundColor: SkilloraColors.onAmber,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 13,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () =>
                          setState(() => _workspaceOpen = !_workspaceOpen),
                      icon: const Icon(Icons.edit_note, size: 18),
                      label: Text(
                        _workspaceOpen
                            ? 'Hide Answer Studio'
                            : 'Write Answer / Rehearse',
                        style: const TextStyle(
                          fontFamily: 'Plus Jakarta Sans',
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: isDesktop ? null : double.infinity,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: p.surfaceHigh,
                        foregroundColor: p.onSurface,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 13,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () {
                        widget.onToggleSavePrompt(activePrompt.id);
                        widget.onShowToast(
                          isSaved ? 'Bookmark Removed' : 'Draft Bookmarked',
                          '${activePrompt.numberLabel} ${isSaved ? 'removed from' : 'saved to'} your rehearsal list.',
                        );
                      },
                      icon: Icon(
                        isSaved ? Icons.bookmark : Icons.bookmark_border,
                        size: 17,
                        color: isSaved ? p.primary : p.onSurface,
                      ),
                      label: Text(
                        isSaved ? 'Saved' : 'Save Draft',
                        style: const TextStyle(
                          fontFamily: 'Plus Jakarta Sans',
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              if (_workspaceOpen) ...[
                const SizedBox(height: 16),
                Divider(height: 1, color: p.outline),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'DRAFT STUDIO (AUTOSAVED)',
                      style: monoStyle(context, size: 11, color: p.secondary),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextButton(
                          onPressed: () {
                            setState(() {
                              _draftCtrl.text = activePrompt.sampleStructure;
                            });
                            widget.onSaveDraft(
                              activePrompt.id,
                              activePrompt.sampleStructure,
                            );
                          },
                          child: Text(
                            'Insert Outline',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: p.primary,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Close Draft Studio',
                          visualDensity: VisualDensity.compact,
                          onPressed: () => setState(() => _workspaceOpen = false),
                          icon: Icon(Icons.close, size: 17, color: p.secondary),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _draftCtrl,
                  maxLines: 6,
                  onChanged: (val) {
                    setState(() {});
                    widget.onSaveDraft(activePrompt.id, val);
                  },
                  decoration: InputDecoration(
                    hintText: 'Structure:\n${activePrompt.sampleStructure}',
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      'Word count: $wordCount · Min 120 recommended',
                      style: monoStyle(context, size: 12, color: p.secondary),
                    ),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: SkilloraColors.amberPrimary,
                        foregroundColor: SkilloraColors.onAmber,
                      ),
                      onPressed: () => _handleRunRubric(activeRole, activePrompt),
                      child: const Text(
                        'Run Local Rubric',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );

    final evaluationsColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(Icons.history, size: 17, color: p.primary),
                const SizedBox(width: 7),
                Text(
                  'Recent Practice & Rubrics',
                  style: displayStyle(context, size: 16.5),
                ),
              ],
            ),
            Text(
              '${metrics.roleEvaluations.length} Evaluated',
              style: monoStyle(context, size: 11, color: p.secondary),
            ),
          ],
        ),
        const SizedBox(height: 12),

        if (metrics.roleEvaluations.isEmpty)
          SkilloraCard(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Text(
                  'No evaluated answers for ${activeRole.name} yet',
                  style: displayStyle(context, size: 14.5),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                Text(
                  'Open the Draft Studio and run your first local rubric evaluation.',
                  style: TextStyle(fontSize: 12.5, color: p.onSurfaceVariant),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          )
        else
          for (final ev in metrics.roleEvaluations.take(3))
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Builder(
                builder: (context) {
                  final strong = ev.score >= 75;
                  return SkilloraCard(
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
                                  Text(
                                    ev.promptNumber.toUpperCase(),
                                    style: monoStyle(
                                      context,
                                      size: 11,
                                      weight: FontWeight.w700,
                                      color: p.primary,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    ev.question,
                                    style: displayStyle(context, size: 15),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  strong
                                      ? Icons.check_circle_outline
                                      : Icons.warning_amber_rounded,
                                  size: 15,
                                  color: strong ? p.emerald : p.primary,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${strong ? 'Strong' : 'Review'} (${ev.score}%)',
                                  style: monoStyle(
                                    context,
                                    size: 11.5,
                                    color: strong ? p.emerald : p.primary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: p.surfaceHigh,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Rubric Breakdown',
                                style: displayStyle(context, size: 12.5),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                ev.feedbackSummary,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  height: 1.45,
                                  color: p.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Evaluated ${ev.evaluatedAt}',
                              style: TextStyle(fontSize: 12, color: p.secondary),
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                InkWell(
                                  onTap: () {
                                    setState(() {
                                      _selectedCategory = 'All Prompts';
                                      _selectedPromptId = ev.promptId;
                                      _draftCtrl.text =
                                          widget.state.interviewDrafts[ev.promptId] ??
                                              '';
                                      _workspaceOpen = true;
                                    });
                                  },
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.refresh,
                                        size: 13,
                                        color: p.onSurfaceVariant,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        'Retry',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: p.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 14),
                                InkWell(
                                  onTap: () => widget.onOpenBreakdownModal(ev),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        'Full Breakdown',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: p.primary,
                                        ),
                                      ),
                                      Icon(
                                        Icons.chevron_right,
                                        size: 15,
                                        color: p.primary,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

        const SizedBox(height: 8),
        SkilloraCard(
          color: p.surfaceLow,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: SkilloraColors.amberPrimary.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Icon(Icons.timer_outlined, size: 22, color: p.primary),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'RAPID ASSESSMENT',
                          style: monoStyle(context, size: 11, color: p.primary),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '15-Minute Mock Session',
                          style: displayStyle(context, size: 17),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Simulate a timed ${activeRole.shortLabel} interview cycle with 3 rubric-graded prompts.',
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
                  onPressed: widget.onOpenMockSessionModal,
                  icon: const Icon(Icons.play_arrow, size: 19),
                  label: const Text(
                    'Start 15-Minute Mock Session',
                    style: TextStyle(
                      fontFamily: 'Plus Jakarta Sans',
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header + Stats row
        if (isDesktop)
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                flex: 7,
                child: _HeaderTitleBlock(roleName: activeRole.name),
              ),
              const SizedBox(width: 20),
              Expanded(
                flex: 5,
                child: _InterviewStatsRow(
                  promptsCount: activeRole.prompts.length,
                  shortLabel: activeRole.shortLabel,
                  masteredCount: metrics.masteredCount,
                  masteredPct: masteredPct,
                ),
              ),
            ],
          )
        else ...[
          _HeaderTitleBlock(roleName: activeRole.name),
          const SizedBox(height: 14),
          _InterviewStatsRow(
            promptsCount: activeRole.prompts.length,
            shortLabel: activeRole.shortLabel,
            masteredCount: metrics.masteredCount,
            masteredPct: masteredPct,
          ),
        ],
        const SizedBox(height: 18),

        // Category Filter Buttons
        SizedBox(
          height: 36,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: categories.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (_, idx) {
              final cat = categories[idx];
              final active = _selectedCategory == cat;
              return InkWell(
                onTap: () => setState(() => _selectedCategory = cat),
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                  decoration: BoxDecoration(
                    color: active ? SkilloraColors.amberPrimary : p.surfaceContainer,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: active ? SkilloraColors.amberPrimary : p.outline,
                    ),
                  ),
                  child: Text(
                    cat,
                    style: displayStyle(
                      context,
                      size: 12,
                      weight: FontWeight.w600,
                      color: active ? SkilloraColors.onAmber : p.secondary,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 18),

        if (isDesktop)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 7, child: promptStudioColumn),
              const SizedBox(width: 22),
              Expanded(flex: 5, child: evaluationsColumn),
            ],
          )
        else ...[
          promptStudioColumn,
          const SizedBox(height: 22),
          evaluationsColumn,
        ],
      ],
    );
  }
}

class _HeaderTitleBlock extends StatelessWidget {
  final String roleName;

  const _HeaderTitleBlock({required this.roleName});

  @override
  Widget build(BuildContext context) {
    final p = context.skillora;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.terminal, size: 17, color: p.primary),
            const SizedBox(width: 6),
            Text(
              'TECHNICAL STUDIO',
              style: monoStyle(context, size: 11.5, color: p.primary),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          '$roleName Studio',
          style: displayStyle(context, size: 26, weight: FontWeight.w800),
        ),
        const SizedBox(height: 4),
        Text(
          'Practice structured written answers for your target role with instant local rubric evaluations and retained drafts.',
          style: TextStyle(fontSize: 13.5, color: p.onSurfaceVariant),
        ),
      ],
    );
  }
}

class _InterviewStatsRow extends StatelessWidget {
  final int promptsCount;
  final String shortLabel;
  final int masteredCount;
  final int masteredPct;

  const _InterviewStatsRow({
    required this.promptsCount,
    required this.shortLabel,
    required this.masteredCount,
    required this.masteredPct,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.skillora;
    return Row(
      children: [
        Expanded(
          child: SkilloraCard(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('TARGET POOL', style: monoStyle(context, size: 10.5)),
                const SizedBox(height: 4),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      '40',
                      style: displayStyle(
                        context,
                        size: 26,
                        weight: FontWeight.w800,
                        color: p.primary,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Prompts',
                      style: TextStyle(fontSize: 12, color: p.secondary),
                    ),
                  ],
                ),
                Text(
                  '$promptsCount in $shortLabel',
                  style: TextStyle(fontSize: 11.5, color: p.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: SkilloraCard(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('MASTERED', style: monoStyle(context, size: 10.5)),
                const SizedBox(height: 4),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      '$masteredCount',
                      style: displayStyle(context, size: 26, weight: FontWeight.w800),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '/ $promptsCount',
                      style: TextStyle(fontSize: 12, color: p.secondary),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    minHeight: 6,
                    value: math.max(0.12, masteredPct / 100.0),
                    backgroundColor: p.surfaceHigh,
                    valueColor: const AlwaysStoppedAnimation(
                      SkilloraColors.amberPrimary,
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
}
