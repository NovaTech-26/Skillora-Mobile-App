import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';

import 'data/roles_data.dart';
import 'models/skillora_models.dart';
import 'screens/audit_screen.dart';
import 'screens/discover_screen.dart';
import 'screens/interview_screen.dart';
import 'screens/landing_screen.dart';
import 'screens/roadmap_screen.dart';
import 'theme/skillora_theme.dart';
import 'utils/analyzer.dart';
import 'utils/web_platform.dart';
import 'widgets/skillora_modals.dart';
import 'widgets/auth_dialog.dart';
import 'services/skillora_api_service.dart';
import 'widgets/workspace_shell.dart';

const _kStorageKey = 'skillora_state_v1';
const _kThemeKey = 'skillora_theme';

class SkilloraApp extends StatefulWidget {
  final AppRoute initialRoute;

  const SkilloraApp({super.key, this.initialRoute = AppRoute.landing});

  @override
  State<SkilloraApp> createState() => _SkilloraAppState();
}

class _SkilloraAppState extends State<SkilloraApp> {
  late SkilloraState _state;
  late AppRoute _route;
  bool _isDark = true;
  ({String title, String desc})? _toast;
  Timer? _toastTimer;

  @override
  void initState() {
    super.initState();
    _route = widget.initialRoute;
    _state = _loadInitialState();
    final savedTheme = loadStoredValue(_kThemeKey);
    _isDark = savedTheme != 'light';
    unawaited(_restoreSession());
  }

  Future<void> _restoreSession() async {
    await initPersistentStorage();
    if (!mounted) return;
    final restored = _loadInitialState();
    final savedTheme = loadStoredValue(_kThemeKey);
    setState(() {
      _state = restored;
      _isDark = savedTheme != 'light';
    });

    final api = SkilloraApiService();
    try {
      final s = await api.session();
      final token = s['token'];
      final id = s['userId'];
      if (token == null || token.isEmpty || id == null || id.isEmpty) {
        if (_state.profile.signedIn) {
          _updateState(
            _state.copyWith(
              profile: _state.profile.copyWith(signedIn: false),
            ),
          );
        }
        return;
      }

      await api.currentUser();
      final remote = await api.profile();
      if (!mounted) return;
      final profile = _profileFromRemote(
        remote,
        fallbackName: s['name'] ?? _state.profile.fullName,
        api: api,
      );
      _updateState(_state.copyWith(profile: profile));
      if (_route == AppRoute.landing) {
        setState(() => _route = AppRoute.discover);
      }
    } catch (e) {
      final msg = e.toString().toLowerCase();
      if (msg.contains('401') ||
          msg.contains('validate credentials') ||
          msg.contains('user not found') ||
          msg.contains('sign in')) {
        await api.signOut();
        if (mounted && _state.profile.signedIn) {
          _updateState(
            _state.copyWith(
              profile: _state.profile.copyWith(signedIn: false),
            ),
          );
        }
      }
    }
  }

  @override
  void dispose() {
    _toastTimer?.cancel();
    super.dispose();
  }

  SkilloraState _loadInitialState() {
    final fallback = initialSkilloraState();
    final raw = loadStoredValue(_kStorageKey);
    if (raw == null || raw.isEmpty) return fallback;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return SkilloraState.fromJson(decoded, fallback);
      }
      if (decoded is Map) {
        return SkilloraState.fromJson(
          Map<String, dynamic>.from(decoded),
          fallback,
        );
      }
    } catch (_) {
      // Ignore corrupted local cache and fall back to default state.
    }
    return fallback;
  }

  void _updateState(SkilloraState nextState) {
    setState(() => _state = nextState);
    try {
      saveStoredValue(_kStorageKey, jsonEncode(nextState.toJson()));
    } catch (_) {
      // Ignore persistence errors.
    }
  }

  void _showToast(String title, String desc) {
    _toastTimer?.cancel();
    setState(() => _toast = (title: title, desc: desc));
    _toastTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) setState(() => _toast = null);
    });
  }

  void _toggleTheme() {
    final next = !_isDark;
    setState(() => _isDark = next);
    saveStoredValue(_kThemeKey, next ? 'dark' : 'light');
  }

  void _selectRole(RoleId roleId) {
    _updateState(_state.copyWith(activeRoleId: roleId));
  }

  void _navigateWorkspace(AppRoute nextRoute, {RoleId? roleId}) {
    if (roleId != null) {
      _updateState(_state.copyWith(activeRoleId: roleId));
    }
    setState(() => _route = nextRoute);
  }

  UserProfile _profileFromRemote(
    Map<String, dynamic> remote, {
    required String fallbackName,
    required SkilloraApiService api,
  }) {
    final skills = (remote['skills'] as String? ?? '')
        .split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
    final remoteName = remote['full_name']?.toString();
    return _state.profile.copyWith(
      fullName: (remoteName != null && remoteName.isNotEmpty)
          ? remoteName
          : fallbackName,
      college: remote['college'] as String? ?? '',
      degree: remote['degree'] as String? ?? '',
      branch: remote['branch'] as String? ?? '',
      graduationYear: remote['graduation_year']?.toString() ?? '',
      customSkills: skills,
      profilePictureUrl:
          api.resolveMediaUrl(remote['profile_picture']?.toString()),
      clearProfilePicture: remote['profile_picture'] == null,
      signedIn: true,
    );
  }

  void _saveProfile(UserProfile profile, RoleId roleId) {
    final role = getRoleById(roleId);
    final nextNotifs = [
      ActivityNotification(
        id: 'notif-${DateTime.now().millisecondsSinceEpoch}',
        title: 'Profile Updated',
        detail: '${profile.fullName} · ${role.name}',
        timestamp: 'Just now',
      ),
      ..._state.notifications.take(5),
    ];
    _updateState(
      _state.copyWith(
        activeRoleId: roleId,
        profile: profile,
        notifications: nextNotifs,
      ),
    );
    _showToast('Profile Saved', 'Active track calibrated for ${role.name}.');
  }

  Future<void> _openAccount(
    BuildContext dialogContext, {
    bool initialSignUp = false,
  }) async {
    final name = await showSkilloraAuthDialog(
      dialogContext,
      initialSignUp: initialSignUp,
    );
    if (!mounted || name == null) return;

    final api = SkilloraApiService();
    try {
      final s = await api.session();
      final id = s['userId'];
      final token = s['token'];

      if (id == null || id.isEmpty || token == null || token.isEmpty) {
        _showToast('Sign In Required', 'Could not retrieve user session.');
        return;
      }

      final remote = await api.profile();
      if (!mounted) return;
      final profile = _profileFromRemote(
        remote,
        fallbackName: s['name'] ?? name,
        api: api,
      );

      _updateState(_state.copyWith(profile: profile));
      setState(() => _route = AppRoute.discover);
      _showToast('Connected', 'Welcome, ${profile.fullName}.');
    } catch (e) {
      if (!mounted) return;
      final s = await api.session();
      final hasToken = (s['token']?.isNotEmpty ?? false) &&
          (s['userId']?.isNotEmpty ?? false);
      if (hasToken) {
        _updateState(
          _state.copyWith(
            profile: _state.profile.copyWith(fullName: name, signedIn: true),
          ),
        );
        setState(() => _route = AppRoute.discover);
        _showToast('Signed In', 'Could not sync remote profile: $e');
      } else {
        _showToast('Sign In Failed', 'Session was not established: $e');
      }
    }
  }

  Future<void> _signOutAccount() async {
    await SkilloraApiService().signOut();
    if (!mounted) return;
    _updateState(initialSkilloraState());
    setState(() => _route = AppRoute.landing);
    _showToast('Signed Out', 'You have been signed out of Skillora.');
  }

  void _resetDemo() {
    _updateState(initialSkilloraState());
    _showToast(
      'Demo Workspace Reset',
      'Restored initial Skillora benchmark state.',
    );
  }

  void _applyCalibration(String resumeText, String fileName, String jdText) {
    final role = getRoleById(_state.activeRoleId);
    final calibrated = calibrateCompetenciesFromText(
      role: role,
      resumeText: resumeText,
      jdText: jdText,
      customSkills: _state.profile.customSkills,
    );

    final nextResume = Map<RoleId, String>.from(_state.resumeTextByRole)
      ..[role.id] = resumeText;
    final nextFiles = Map<RoleId, String>.from(_state.resumeFileNameByRole)
      ..[role.id] = fileName;
    final nextJd = Map<RoleId, String>.from(_state.jdTextByRole)
      ..[role.id] = jdText;
    final nextOverrides =
        Map<RoleId, Map<String, int>>.from(_state.competencyOverrides)
          ..[role.id] = calibrated;
    final nextNotifs = [
      ActivityNotification(
        id: 'notif-${DateTime.now().millisecondsSinceEpoch}',
        title: 'Gap Audit Recalibrated',
        detail: 'Parsed $fileName against ${role.name} benchmark.',
        timestamp: 'Just now',
      ),
      ..._state.notifications.take(5),
    ];

    _updateState(
      _state.copyWith(
        resumeTextByRole: nextResume,
        resumeFileNameByRole: nextFiles,
        jdTextByRole: nextJd,
        competencyOverrides: nextOverrides,
        notifications: nextNotifs,
      ),
    );
    _showToast(
      'Audit Recalibrated',
      'Updated ${role.competencies.length} competency scores.',
    );
  }

  void _adjustCompetencyScore(String competencyId, int score) {
    final nextOverrides =
        Map<RoleId, Map<String, int>>.from(_state.competencyOverrides);
    final roleMap =
        Map<String, int>.from(nextOverrides[_state.activeRoleId] ?? const {});
    roleMap[competencyId] = score;
    nextOverrides[_state.activeRoleId] = roleMap;
    _updateState(_state.copyWith(competencyOverrides: nextOverrides));
  }

  void _toggleDeliverable(String deliverableId, int xp, String title) {
    final nextDone = !(_state.completedDeliverables[deliverableId] == true);
    final nextCompleted = Map<String, bool>.from(_state.completedDeliverables)
      ..[deliverableId] = nextDone;
    _updateState(_state.copyWith(completedDeliverables: nextCompleted));
    if (nextDone) {
      _showToast('Milestone Advanced', '+$xp XP added for "$title".');
    }
  }

  void _saveDraft(String promptId, String text) {
    final nextDrafts = Map<String, String>.from(_state.interviewDrafts)
      ..[promptId] = text;
    _updateState(_state.copyWith(interviewDrafts: nextDrafts));
  }

  void _toggleSavePrompt(String promptId) {
    final nextSaved = Map<String, bool>.from(_state.savedPromptIds)
      ..[promptId] = !(_state.savedPromptIds[promptId] == true);
    _updateState(_state.copyWith(savedPromptIds: nextSaved));
  }

  void _submitEvaluation(EvaluatedPractice evaluation) {
    final role = getRoleById(evaluation.roleId);
    final nextNotifs = [
      ActivityNotification(
        id: 'notif-${DateTime.now().millisecondsSinceEpoch}',
        title: 'Rubric Scored: ${evaluation.score}%',
        detail:
            '${evaluation.promptNumber} evaluated for ${role.shortLabel}.',
        timestamp: 'Just now',
      ),
      ..._state.notifications.take(5),
    ];
    _updateState(
      _state.copyWith(
        evaluations: [evaluation, ..._state.evaluations],
        notifications: nextNotifs,
      ),
    );
  }

  void _markNotificationsRead() {
    _updateState(
      _state.copyWith(
        notifications:
            _state.notifications.map((n) => n.copyWith(read: true)).toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Skillora',
      debugShowCheckedModeBanner: false,
      theme: buildSkilloraTheme(_isDark),
      home: Builder(
        builder: (innerContext) {
          final p = innerContext.skillora;
          final isDesktop = MediaQuery.sizeOf(innerContext).width >= 768;

          Widget page;
          if (_route == AppRoute.landing) {
            page = LandingScreen(
              state: _state,
              isDark: _isDark,
              onToggleTheme: _toggleTheme,
              onSelectRole: _selectRole,
              onNavigateWorkspace: (r, {roleId}) =>
                  _navigateWorkspace(r, roleId: roleId),
              onSignIn: () => _openAccount(innerContext, initialSignUp: false),
              onSignUp: () => _openAccount(innerContext, initialSignUp: true),
              onOpenProfileModal: () {
                if (_state.profile.signedIn) {
                  showProfileModal(
                    context: innerContext,
                    profile: _state.profile,
                    activeRoleId: _state.activeRoleId,
                    isDark: _isDark,
                    onToggleTheme: _toggleTheme,
                    onSaveProfile: _saveProfile,
                    onResetDemo: _resetDemo,
                    onOpenAuth: () =>
                        _openAccount(innerContext, initialSignUp: false),
                    onSignOut: _signOutAccount,
                  );
                } else {
                  _openAccount(innerContext, initialSignUp: false);
                }
              },
            );
          } else {
            Widget content;
            switch (_route) {
              case AppRoute.discover:
                content = DiscoverScreen(
                  state: _state,
                  onSelectRole: _selectRole,
                  onNavigate: (r) => _navigateWorkspace(r),
                  onOpenResumeUpload: () => showCalibrationModal(
                    context: innerContext,
                    startOnJd: false,
                    state: _state,
                    onApplyCalibration: _applyCalibration,
                  ),
                  onSignIn: () =>
                      _openAccount(innerContext, initialSignUp: false),
                  onSignUp: () =>
                      _openAccount(innerContext, initialSignUp: true),
                  onOpenProfileModal: () => showProfileModal(
                    context: innerContext,
                    profile: _state.profile,
                    activeRoleId: _state.activeRoleId,
                    isDark: _isDark,
                    onToggleTheme: _toggleTheme,
                    onSaveProfile: _saveProfile,
                    onResetDemo: _resetDemo,
                    onOpenAuth: () =>
                        _openAccount(innerContext, initialSignUp: false),
                    onSignOut: _signOutAccount,
                  ),
                );
              case AppRoute.audit:
                content = AuditScreen(
                  state: _state,
                  onNavigate: (r) => _navigateWorkspace(r),
                  onOpenCalibrationModal: (startOnJd) => showCalibrationModal(
                    context: innerContext,
                    startOnJd: startOnJd,
                    state: _state,
                    onApplyCalibration: _applyCalibration,
                  ),
                  onAdjustCompetencyScore: _adjustCompetencyScore,
                );
              case AppRoute.roadmap:
                content = RoadmapScreen(
                  state: _state,
                  onToggleDeliverable: _toggleDeliverable,
                  onOpenDeliverableModal: (deliv) => showDeliverableModal(
                    context: innerContext,
                    deliverable: deliv,
                    completed: _state.completedDeliverables[deliv.id] == true,
                    onToggleComplete: () =>
                        _toggleDeliverable(deliv.id, deliv.xp, deliv.title),
                  ),
                  onShowToast: _showToast,
                );
              case AppRoute.interview:
                content = InterviewScreen(
                  state: _state,
                  onSaveDraft: _saveDraft,
                  onToggleSavePrompt: _toggleSavePrompt,
                  onSubmitEvaluation: _submitEvaluation,
                  onOpenBreakdownModal: (ev) => showBreakdownModal(
                    context: innerContext,
                    evaluation: ev,
                  ),
                  onOpenMockSessionModal: () => showMockSessionModal(
                    context: innerContext,
                    role: getRoleById(_state.activeRoleId),
                    onSubmitEvaluation: _submitEvaluation,
                  ),
                  onShowToast: _showToast,
                );
              case AppRoute.landing:
                content = const SizedBox.shrink();
            }

            page = WorkspaceShell(
              activeRoute: _route,
              profile: _state.profile,
              notifications: _state.notifications,
              isDark: _isDark,
              onToggleTheme: _toggleTheme,
              onNavigate: (r) => _navigateWorkspace(r),
              onOpenProfileModal: () => showProfileModal(
                context: innerContext,
                profile: _state.profile,
                activeRoleId: _state.activeRoleId,
                isDark: _isDark,
                onToggleTheme: _toggleTheme,
                onSaveProfile: _saveProfile,
                onResetDemo: _resetDemo,
                onOpenAuth: () =>
                    _openAccount(innerContext, initialSignUp: false),
                onSignOut: _signOutAccount,
              ),
              onMarkNotificationsRead: _markNotificationsRead,
              child: content,
            );
          }

          return Stack(
            children: [
              page,
              if (_toast != null)
                Positioned(
                  bottom: isDesktop ? 24 : 80,
                  right: 16,
                  left: isDesktop ? null : 16,
                  child: Material(
                    color: Colors.transparent,
                    child: Container(
                      width: isDesktop ? 360 : null,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: p.surfaceContainer,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: SkilloraColors.amberPrimary
                              .withValues(alpha: 0.45),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.35),
                            blurRadius: 18,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: SkilloraColors.amberPrimary
                                  .withValues(alpha: 0.2),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.check_circle_outline,
                              size: 17,
                              color: p.primary,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  _toast!.title,
                                  style: displayStyle(innerContext, size: 13),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  _toast!.desc,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: p.onSurfaceVariant,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
