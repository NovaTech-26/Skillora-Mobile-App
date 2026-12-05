enum RoleId {
  frontendDeveloper,
  backendDeveloper,
  fullStackDeveloper,
  softwareEngineer,
  uiUxDesigner,
  dataAnalyst,
  dataScientist,
  productDesigner,
}

extension RoleIdExt on RoleId {
  String get idString {
    switch (this) {
      case RoleId.frontendDeveloper:
        return 'frontend-developer';
      case RoleId.backendDeveloper:
        return 'backend-developer';
      case RoleId.fullStackDeveloper:
        return 'full-stack-developer';
      case RoleId.softwareEngineer:
        return 'software-engineer';
      case RoleId.uiUxDesigner:
        return 'ui-ux-designer';
      case RoleId.dataAnalyst:
        return 'data-analyst';
      case RoleId.dataScientist:
        return 'data-scientist';
      case RoleId.productDesigner:
        return 'product-designer';
    }
  }

  static RoleId fromIdString(String? value) {
    for (final id in RoleId.values) {
      if (id.idString == value || id.name == value) {
        return id;
      }
    }
    return RoleId.frontendDeveloper;
  }
}

enum AppRoute { landing, discover, audit, roadmap, interview }

enum CompetencyStatus { matched, partial, missing }

CompetencyStatus getCompetencyStatus(int current, int target) {
  if (current >= target - 7) return CompetencyStatus.matched;
  if (current >= target - 25) return CompetencyStatus.partial;
  return CompetencyStatus.missing;
}

class Competency {
  final String id;
  final String name;
  final String category;
  final int currentScore;
  final int targetScore;
  final String summary;
  final List<String> keywords;

  const Competency({
    required this.id,
    required this.name,
    required this.category,
    required this.currentScore,
    required this.targetScore,
    required this.summary,
    required this.keywords,
  });

  CompetencyStatus get status => getCompetencyStatus(currentScore, targetScore);

  Competency copyWith({int? currentScore}) {
    return Competency(
      id: id,
      name: name,
      category: category,
      currentScore: currentScore ?? this.currentScore,
      targetScore: targetScore,
      summary: summary,
      keywords: keywords,
    );
  }
}

class RoadmapDeliverable {
  final String id;
  final int level;
  final String title;
  final String description;
  final String estimateLabel;
  final int xp;
  final String? prLabel;
  final String deliverableSummary;
  final List<String> checklist;

  const RoadmapDeliverable({
    required this.id,
    required this.level,
    required this.title,
    required this.description,
    required this.estimateLabel,
    required this.xp,
    this.prLabel,
    required this.deliverableSummary,
    required this.checklist,
  });
}

class InterviewPrompt {
  final String id;
  final String numberLabel;
  final String frequencyLabel;
  final String category;
  final String question;
  final List<String> expectedConcepts;
  final List<List<String>> conceptKeywords;
  final String sampleStructure;

  const InterviewPrompt({
    required this.id,
    required this.numberLabel,
    required this.frequencyLabel,
    required this.category,
    required this.question,
    required this.expectedConcepts,
    required this.conceptKeywords,
    required this.sampleStructure,
  });
}

class RoleTrack {
  final RoleId id;
  final String name;
  final String shortLabel;
  final String benchmarkSummary;
  final String jobCountLabel;
  final String weeklyInsight;
  final List<Competency> competencies;
  final List<RoadmapDeliverable> deliverables;
  final List<InterviewPrompt> prompts;
  final String sampleResumeText;
  final String sampleJobDescription;

  const RoleTrack({
    required this.id,
    required this.name,
    required this.shortLabel,
    required this.benchmarkSummary,
    required this.jobCountLabel,
    required this.weeklyInsight,
    required this.competencies,
    required this.deliverables,
    required this.prompts,
    required this.sampleResumeText,
    required this.sampleJobDescription,
  });
}

class EvaluatedPractice {
  final String id;
  final RoleId roleId;
  final String promptId;
  final String promptNumber;
  final String question;
  final String answerText;
  final int score;
  final List<String> coveredConcepts;
  final List<String> missedConcepts;
  final String feedbackSummary;
  final String evaluatedAt;

  const EvaluatedPractice({
    required this.id,
    required this.roleId,
    required this.promptId,
    required this.promptNumber,
    required this.question,
    required this.answerText,
    required this.score,
    required this.coveredConcepts,
    required this.missedConcepts,
    required this.feedbackSummary,
    required this.evaluatedAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'roleId': roleId.idString,
        'promptId': promptId,
        'promptNumber': promptNumber,
        'question': question,
        'answerText': answerText,
        'score': score,
        'coveredConcepts': coveredConcepts,
        'missedConcepts': missedConcepts,
        'feedbackSummary': feedbackSummary,
        'evaluatedAt': evaluatedAt,
      };

  factory EvaluatedPractice.fromJson(Map<String, dynamic> json) {
    return EvaluatedPractice(
      id: json['id'] as String? ?? '',
      roleId: RoleIdExt.fromIdString(json['roleId'] as String?),
      promptId: json['promptId'] as String? ?? '',
      promptNumber: json['promptNumber'] as String? ?? '',
      question: json['question'] as String? ?? '',
      answerText: json['answerText'] as String? ?? '',
      score: (json['score'] as num?)?.toInt() ?? 0,
      coveredConcepts: List<String>.from(json['coveredConcepts'] as List? ?? const []),
      missedConcepts: List<String>.from(json['missedConcepts'] as List? ?? const []),
      feedbackSummary: json['feedbackSummary'] as String? ?? '',
      evaluatedAt: json['evaluatedAt'] as String? ?? 'Just now',
    );
  }
}

class UserProfile {
  final String fullName;
  final String college;
  final String degree;
  final String branch;
  final String graduationYear;
  final String experienceLevel;
  final List<String> customSkills;
  final String? profilePictureUrl;
  final bool signedIn;

  const UserProfile({
    required this.fullName,
    this.college = '',
    required this.degree,
    this.branch = '',
    required this.graduationYear,
    required this.experienceLevel,
    required this.customSkills,
    this.profilePictureUrl,
    required this.signedIn,
  });

  UserProfile copyWith({
    String? fullName,
    String? college,
    String? degree,
    String? branch,
    String? graduationYear,
    String? experienceLevel,
    List<String>? customSkills,
    String? profilePictureUrl,
    bool clearProfilePicture = false,
    bool? signedIn,
  }) {
    return UserProfile(
      fullName: fullName ?? this.fullName,
      college: college ?? this.college,
      degree: degree ?? this.degree,
      branch: branch ?? this.branch,
      graduationYear: graduationYear ?? this.graduationYear,
      experienceLevel: experienceLevel ?? this.experienceLevel,
      customSkills: customSkills ?? this.customSkills,
      profilePictureUrl: clearProfilePicture
          ? null
          : (profilePictureUrl ?? this.profilePictureUrl),
      signedIn: signedIn ?? this.signedIn,
    );
  }

  Map<String, dynamic> toJson() => {
        'fullName': fullName,
        'college': college,
        'degree': degree,
        'branch': branch,
        'graduationYear': graduationYear,
        'experienceLevel': experienceLevel,
        'customSkills': customSkills,
        'profilePictureUrl': profilePictureUrl,
        'signedIn': signedIn,
      };

  factory UserProfile.fromJson(Map<String, dynamic> json, UserProfile fallback) {
    return UserProfile(
      fullName: json['fullName'] as String? ?? fallback.fullName,
      college: json['college'] as String? ?? fallback.college,
      degree: json['degree'] as String? ?? fallback.degree,
      branch: json['branch'] as String? ?? fallback.branch,
      graduationYear: json['graduationYear'] as String? ?? fallback.graduationYear,
      experienceLevel: json['experienceLevel'] as String? ?? fallback.experienceLevel,
      customSkills: json['customSkills'] is List
          ? List<String>.from(json['customSkills'] as List)
          : fallback.customSkills,
      profilePictureUrl:
          json['profilePictureUrl'] as String? ?? fallback.profilePictureUrl,
      signedIn: json['signedIn'] as bool? ?? fallback.signedIn,
    );
  }
}

class ActivityNotification {
  final String id;
  final String title;
  final String detail;
  final String timestamp;
  final bool read;

  const ActivityNotification({
    required this.id,
    required this.title,
    required this.detail,
    required this.timestamp,
    this.read = false,
  });

  ActivityNotification copyWith({bool? read}) {
    return ActivityNotification(
      id: id,
      title: title,
      detail: detail,
      timestamp: timestamp,
      read: read ?? this.read,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'detail': detail,
        'timestamp': timestamp,
        'read': read,
      };

  factory ActivityNotification.fromJson(Map<String, dynamic> json) {
    return ActivityNotification(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      detail: json['detail'] as String? ?? '',
      timestamp: json['timestamp'] as String? ?? '',
      read: json['read'] as bool? ?? false,
    );
  }
}

class SkilloraState {
  final RoleId activeRoleId;
  final UserProfile profile;
  final Map<RoleId, String> resumeTextByRole;
  final Map<RoleId, String> resumeFileNameByRole;
  final Map<RoleId, String> jdTextByRole;
  final Map<RoleId, Map<String, int>> competencyOverrides;
  final Map<String, bool> completedDeliverables;
  final Map<String, String> interviewDrafts;
  final Map<String, bool> savedPromptIds;
  final List<EvaluatedPractice> evaluations;
  final List<ActivityNotification> notifications;

  const SkilloraState({
    required this.activeRoleId,
    required this.profile,
    required this.resumeTextByRole,
    required this.resumeFileNameByRole,
    required this.jdTextByRole,
    required this.competencyOverrides,
    required this.completedDeliverables,
    required this.interviewDrafts,
    required this.savedPromptIds,
    required this.evaluations,
    required this.notifications,
  });

  SkilloraState copyWith({
    RoleId? activeRoleId,
    UserProfile? profile,
    Map<RoleId, String>? resumeTextByRole,
    Map<RoleId, String>? resumeFileNameByRole,
    Map<RoleId, String>? jdTextByRole,
    Map<RoleId, Map<String, int>>? competencyOverrides,
    Map<String, bool>? completedDeliverables,
    Map<String, String>? interviewDrafts,
    Map<String, bool>? savedPromptIds,
    List<EvaluatedPractice>? evaluations,
    List<ActivityNotification>? notifications,
  }) {
    return SkilloraState(
      activeRoleId: activeRoleId ?? this.activeRoleId,
      profile: profile ?? this.profile,
      resumeTextByRole: resumeTextByRole ?? this.resumeTextByRole,
      resumeFileNameByRole: resumeFileNameByRole ?? this.resumeFileNameByRole,
      jdTextByRole: jdTextByRole ?? this.jdTextByRole,
      competencyOverrides: competencyOverrides ?? this.competencyOverrides,
      completedDeliverables: completedDeliverables ?? this.completedDeliverables,
      interviewDrafts: interviewDrafts ?? this.interviewDrafts,
      savedPromptIds: savedPromptIds ?? this.savedPromptIds,
      evaluations: evaluations ?? this.evaluations,
      notifications: notifications ?? this.notifications,
    );
  }

  Map<String, dynamic> toJson() => {
        'activeRoleId': activeRoleId.idString,
        'profile': profile.toJson(),
        'resumeTextByRole': resumeTextByRole.map((k, v) => MapEntry(k.idString, v)),
        'resumeFileNameByRole':
            resumeFileNameByRole.map((k, v) => MapEntry(k.idString, v)),
        'jdTextByRole': jdTextByRole.map((k, v) => MapEntry(k.idString, v)),
        'competencyOverrides': competencyOverrides.map(
          (k, v) => MapEntry(k.idString, v),
        ),
        'completedDeliverables': completedDeliverables,
        'interviewDrafts': interviewDrafts,
        'savedPromptIds': savedPromptIds,
        'evaluations': evaluations.map((e) => e.toJson()).toList(),
        'notifications': notifications.map((n) => n.toJson()).toList(),
      };

  factory SkilloraState.fromJson(
    Map<String, dynamic> json,
    SkilloraState fallback,
  ) {
    final resumeText = <RoleId, String>{};
    if (json['resumeTextByRole'] is Map) {
      (json['resumeTextByRole'] as Map).forEach((k, v) {
        if (v is String) resumeText[RoleIdExt.fromIdString(k.toString())] = v;
      });
    }

    final resumeFiles = <RoleId, String>{};
    if (json['resumeFileNameByRole'] is Map) {
      (json['resumeFileNameByRole'] as Map).forEach((k, v) {
        if (v is String) resumeFiles[RoleIdExt.fromIdString(k.toString())] = v;
      });
    }

    final jdText = <RoleId, String>{};
    if (json['jdTextByRole'] is Map) {
      (json['jdTextByRole'] as Map).forEach((k, v) {
        if (v is String) jdText[RoleIdExt.fromIdString(k.toString())] = v;
      });
    }

    final overrides = <RoleId, Map<String, int>>{};
    if (json['competencyOverrides'] is Map) {
      (json['competencyOverrides'] as Map).forEach((k, v) {
        if (v is Map) {
          final inner = <String, int>{};
          v.forEach((ck, cv) {
            if (cv is num) inner[ck.toString()] = cv.toInt();
          });
          overrides[RoleIdExt.fromIdString(k.toString())] = inner;
        }
      });
    }

    final completed = Map<String, bool>.from(fallback.completedDeliverables);
    if (json['completedDeliverables'] is Map) {
      completed.clear();
      (json['completedDeliverables'] as Map).forEach((k, v) {
        completed[k.toString()] = v == true;
      });
    }

    final drafts = <String, String>{};
    if (json['interviewDrafts'] is Map) {
      (json['interviewDrafts'] as Map).forEach((k, v) {
        if (v is String) drafts[k.toString()] = v;
      });
    }

    final savedPrompts = Map<String, bool>.from(fallback.savedPromptIds);
    if (json['savedPromptIds'] is Map) {
      savedPrompts.clear();
      (json['savedPromptIds'] as Map).forEach((k, v) {
        savedPrompts[k.toString()] = v == true;
      });
    }

    final evals = json['evaluations'] is List
        ? (json['evaluations'] as List)
            .whereType<Map>()
            .map((e) => EvaluatedPractice.fromJson(Map<String, dynamic>.from(e)))
            .toList()
        : fallback.evaluations;

    final notifs = json['notifications'] is List
        ? (json['notifications'] as List)
            .whereType<Map>()
            .map((n) => ActivityNotification.fromJson(Map<String, dynamic>.from(n)))
            .toList()
        : fallback.notifications;

    return SkilloraState(
      activeRoleId: RoleIdExt.fromIdString(json['activeRoleId'] as String?),
      profile: json['profile'] is Map
          ? UserProfile.fromJson(
              Map<String, dynamic>.from(json['profile'] as Map),
              fallback.profile,
            )
          : fallback.profile,
      resumeTextByRole: resumeText,
      resumeFileNameByRole: resumeFiles,
      jdTextByRole: jdText,
      competencyOverrides: overrides,
      completedDeliverables: completed,
      interviewDrafts: drafts,
      savedPromptIds: savedPrompts,
      evaluations: evals,
      notifications: notifs,
    );
  }
}

class RoleMetrics {
  final List<Competency> competencies;
  final int readinessScore;
  final int targetScore;
  final int matchedCount;
  final int partialCount;
  final int missingCount;
  final int totalDeliverables;
  final int completedCount;
  final int roadmapPct;
  final int xpEarned;
  final int masteredCount;
  final List<EvaluatedPractice> roleEvaluations;

  const RoleMetrics({
    required this.competencies,
    required this.readinessScore,
    required this.targetScore,
    required this.matchedCount,
    required this.partialCount,
    required this.missingCount,
    required this.totalDeliverables,
    required this.completedCount,
    required this.roadmapPct,
    required this.xpEarned,
    required this.masteredCount,
    required this.roleEvaluations,
  });
}
