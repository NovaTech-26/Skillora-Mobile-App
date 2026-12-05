import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import '../models/skillora_models.dart';

/// Computes updated competency scores from resume text and optional job description text.
Map<String, int> calibrateCompetenciesFromText({
  required RoleTrack role,
  required String resumeText,
  required String jdText,
  required List<String> customSkills,
}) {
  final normalizedResume = '$resumeText ${customSkills.join(' ')}'.toLowerCase();
  final normalizedJd = jdText.toLowerCase();
  final result = <String, int>{};

  for (final comp in role.competencies) {
    final matched = comp.keywords
        .where((kw) => normalizedResume.contains(kw.toLowerCase()))
        .length;
    final jdMatches = comp.keywords
        .where((kw) => normalizedJd.contains(kw.toLowerCase()))
        .length;

    final denominator = math.max(1, math.min(4, comp.keywords.length));
    var calibrated = (35 + (matched / denominator) * 58).round();

    // Surface sharper gap if the JD emphasizes skills absent from the resume.
    if (jdMatches > 0 && matched == 0) {
      calibrated = math.min(calibrated, 42);
    } else if (jdMatches > 0 && matched >= 2) {
      calibrated = math.min(96, calibrated + 6);
    }

    result[comp.id] = calibrated.clamp(25, 97);
  }
  return result;
}

/// Evaluates a written interview answer against the prompt's rubric keywords and structural depth.
EvaluatedPractice evaluateInterviewAnswer({
  required RoleId roleId,
  required InterviewPrompt prompt,
  required String rawAnswer,
  String evaluatedAt = 'Just now',
}) {
  final answer = rawAnswer.trim();
  final lower = answer.toLowerCase();
  final words = answer.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
  final wordCount = words.length;

  final covered = <String>[];
  final missed = <String>[];

  for (var i = 0; i < prompt.expectedConcepts.length; i++) {
    final concept = prompt.expectedConcepts[i];
    final kwGroup =
        i < prompt.conceptKeywords.length ? prompt.conceptKeywords[i] : <String>[];
    final hasHit = kwGroup.any((kw) => lower.contains(kw.toLowerCase()));
    if (hasHit) {
      covered.add(concept);
    } else {
      missed.add(concept);
    }
  }

  final conceptScore =
      (covered.length / math.max(1, prompt.expectedConcepts.length)) * 70.0;
  final depthScore = math.min(20.0, (wordCount / 120.0) * 20.0);
  final hasStructure = RegExp(
    r'\d\.|first|second|finally|trade-?off|for example',
    caseSensitive: false,
  ).hasMatch(answer);
  final structureBonus = hasStructure ? 10.0 : 4.0;
  final score = (conceptScore + depthScore + structureBonus).round().clamp(18, 98);

  String summary;
  if (covered.length == prompt.expectedConcepts.length && wordCount >= 80) {
    summary =
        'Strong structured coverage across all core rubric expectations with clear technical depth.';
  } else if (covered.isNotEmpty) {
    final firstMissed = missed.isNotEmpty ? ' Missed: ${missed.first}.' : '';
    summary =
        'Addressed ${covered.length} of ${prompt.expectedConcepts.length} core concepts.$firstMissed';
  } else {
    summary =
        'Response is too brief or misses expected technical mechanisms. Review the core concepts checklist and expand with concrete implementation steps.';
  }

  return EvaluatedPractice(
    id: 'eval-${DateTime.now().microsecondsSinceEpoch}',
    roleId: roleId,
    promptId: prompt.id,
    promptNumber: prompt.numberLabel,
    question: prompt.question,
    answerText: answer,
    score: score,
    coveredConcepts: covered,
    missedConcepts: missed,
    feedbackSummary: summary,
    evaluatedAt: evaluatedAt,
  );
}

/// Best-effort client-side file text extraction for .txt, .md, .csv, .json, .pdf, and .docx.
String extractTextFromResumeBytes(String fileName, Uint8List bytes) {
  final lower = fileName.toLowerCase();
  final decoded = utf8.decode(bytes, allowMalformed: true);
  if (lower.endsWith('.txt') ||
      lower.endsWith('.md') ||
      lower.endsWith('.csv') ||
      lower.endsWith('.json')) {
    return decoded;
  }

  final matches = RegExp(r'[A-Za-z0-9+#./\-(),:; ]{4,}').allMatches(decoded);
  final noise = RegExp(
    r'^(obj|endobj|stream|endstream|xref|trailer|xml|rels)$',
    caseSensitive: false,
  );
  final cleaned = matches
      .map((m) => m.group(0) ?? '')
      .where((chunk) => !noise.hasMatch(chunk.trim()))
      .join(' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();

  if (cleaned.length > 40) {
    return cleaned.length > 8000 ? cleaned.substring(0, 8000) : cleaned;
  }
  return 'Uploaded file: $fileName. Paste full resume bullets below for deeper keyword matching.';
}

/// Generates a Markdown checklist export of the active role roadmap.
String buildRoadmapChecklistMarkdown(
  RoleTrack role,
  Map<String, bool> completedMap,
) {
  final completedCount =
      role.deliverables.where((d) => completedMap[d.id] == true).length;
  final now = DateTime.now();
  final dateStr =
      '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

  final lines = <String>[
    '# Skillora Verified Progress Checklist — ${role.name}',
    'Generated: $dateStr',
    'Progress: $completedCount of ${role.deliverables.length} deliverables completed',
    '',
  ];

  for (final lvl in const [1, 2, 3]) {
    final lvlTitle = lvl == 1
        ? 'Level 01 — Core Basics'
        : lvl == 2
            ? 'Level 02 — Production Patterns'
            : 'Level 03 — Architecture';
    lines.add('## $lvlTitle');
    for (final d in role.deliverables.where((item) => item.level == lvl)) {
      final done = completedMap[d.id] == true ? 'x' : ' ';
      lines.add('- [$done] **${d.title}** (+${d.xp} XP) — ${d.description}');
      for (final item in d.checklist) {
        lines.add('  - [$done] $item');
      }
    }
    lines.add('');
  }

  return lines.join('\n');
}
