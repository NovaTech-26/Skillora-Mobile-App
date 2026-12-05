import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/roles_data.dart';
import '../models/skillora_models.dart';
import '../theme/skillora_theme.dart';
import '../utils/analyzer.dart';
import '../utils/web_platform.dart';
import '../services/skillora_api_service.dart';
import 'package:file_picker/file_picker.dart';

Future<void> showProfileModal({
  required BuildContext context,
  required UserProfile profile,
  required RoleId activeRoleId,
  required bool isDark,
  required VoidCallback onToggleTheme,
  required void Function(UserProfile profile, RoleId roleId) onSaveProfile,
  required VoidCallback onResetDemo,
  Future<void> Function()? onOpenAuth,
  Future<void> Function()? onSignOut,
}) {
  return showDialog<void>(
    context: context,
    builder: (ctx) => _ProfileModalDialog(
      profile: profile,
      activeRoleId: activeRoleId,
      isDark: isDark,
      onToggleTheme: onToggleTheme,
      onSaveProfile: onSaveProfile,
      onResetDemo: onResetDemo,
      onOpenAuth: onOpenAuth,
      onSignOut: onSignOut,
    ),
  );
}

class _ProfileModalDialog extends StatefulWidget {
  final UserProfile profile;
  final RoleId activeRoleId;
  final bool isDark;
  final VoidCallback onToggleTheme;
  final void Function(UserProfile profile, RoleId roleId) onSaveProfile;
  final VoidCallback onResetDemo;
  final Future<void> Function()? onOpenAuth;
  final Future<void> Function()? onSignOut;

  const _ProfileModalDialog({
    required this.profile,
    required this.activeRoleId,
    required this.isDark,
    required this.onToggleTheme,
    required this.onSaveProfile,
    required this.onResetDemo,
    this.onOpenAuth,
    this.onSignOut,
  });

  @override
  State<_ProfileModalDialog> createState() => _ProfileModalDialogState();
}

class _ProfileModalDialogState extends State<_ProfileModalDialog> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _collegeCtrl;
  late final TextEditingController _degreeCtrl;
  late final TextEditingController _branchCtrl;
  late final TextEditingController _yearCtrl;
  late final TextEditingController _skillsCtrl;
  late RoleId _roleId;
  late String _experienceLevel;
  late bool _isDarkLocal;
  String? _profilePictureUrl;
  bool _uploadingPhoto = false;
  bool _savingProfile = false;
  bool _hasValidSession = false;
  String? _inlineStatus;
  bool _inlineIsError = false;

  static const _experienceOptions = [
    'Student / Intern',
    'Junior (0-2 yrs)',
    'Mid-Level (2-5 yrs)',
  ];

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.profile.fullName);
    _collegeCtrl = TextEditingController(text: widget.profile.college);
    _degreeCtrl = TextEditingController(text: widget.profile.degree);
    _branchCtrl = TextEditingController(text: widget.profile.branch);
    _yearCtrl = TextEditingController(text: widget.profile.graduationYear);
    _skillsCtrl =
        TextEditingController(text: widget.profile.customSkills.join(', '));
    _roleId = widget.activeRoleId;
    _experienceLevel = _experienceOptions.contains(widget.profile.experienceLevel)
        ? widget.profile.experienceLevel
        : _experienceOptions.first;
    _isDarkLocal = widget.isDark;
    _profilePictureUrl = widget.profile.profilePictureUrl;
    _hasValidSession = widget.profile.signedIn;
    unawaited(_checkSession());
  }

  Future<void> _checkSession() async {
    final s = await SkilloraApiService().session();
    final valid = (s['token']?.isNotEmpty ?? false) &&
        (s['userId']?.isNotEmpty ?? false);
    if (mounted) {
      setState(() => _hasValidSession = valid);
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _collegeCtrl.dispose();
    _degreeCtrl.dispose();
    _branchCtrl.dispose();
    _yearCtrl.dispose();
    _skillsCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleChangePhoto() async {
    final api = SkilloraApiService();
    final s = await api.session();
    if (!mounted) return;
    final hasSession = (s['userId']?.isNotEmpty ?? false) &&
        (s['token']?.isNotEmpty ?? false);
    if (!hasSession) {
      setState(() {
        _hasValidSession = false;
        _inlineStatus = 'Please sign in first to change your profile picture.';
        _inlineIsError = true;
      });
      return;
    }

    PickedResumeFile? picked;
    try {
      picked = await pickProfileImageFile();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _inlineStatus = 'Could not open gallery: $e';
        _inlineIsError = true;
      });
      return;
    }
    if (!mounted || picked == null) return;

    setState(() {
      _uploadingPhoto = true;
      _inlineStatus = null;
    });
    try {
      final updated = await api.uploadProfilePicture(
        fileName: picked.name,
        bytes: picked.bytes,
      );
      final resolvedUrl =
          api.resolveMediaUrl(updated['profile_picture']?.toString());
      if (!mounted) return;
      setState(() {
        _profilePictureUrl = resolvedUrl;
        _hasValidSession = true;
        _inlineStatus = 'Profile picture updated.';
        _inlineIsError = false;
      });
      widget.onSaveProfile(
        widget.profile.copyWith(
          profilePictureUrl: resolvedUrl,
          signedIn: true,
        ),
        _roleId,
      );
    } catch (e) {
      if (!mounted) return;
      final message = e.toString().replaceFirst('Exception: ', '');
      setState(() {
        _inlineStatus = 'Photo upload failed: $message';
        _inlineIsError = true;
      });
    } finally {
      if (mounted) setState(() => _uploadingPhoto = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.skillora;
    return Dialog(
      backgroundColor: p.surfaceContainer,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: p.outline),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 12, 14),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Local Demo Profile & Preferences',
                          style: displayStyle(context, size: 17),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          kIsWeb
                              ? 'Saved locally in your browser across sessions'
                              : 'Active across your Skillora session',
                          style: TextStyle(fontSize: 12, color: p.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(Icons.close, color: p.secondary),
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: p.outline),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: SkilloraColors.amberPrimary.withValues(alpha: 0.6),
                              width: 1.5,
                            ),
                          ),
                          child: ClipOval(
                            child: (_profilePictureUrl != null &&
                                    _profilePictureUrl!.isNotEmpty)
                                ? Image.network(
                                    _profilePictureUrl!,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, _, _) => CircleAvatar(
                                      backgroundColor: SkilloraColors.amberPrimary,
                                      child: Text(
                                        _nameCtrl.text.trim().isNotEmpty
                                            ? _nameCtrl.text.trim()[0].toUpperCase()
                                            : 'S',
                                        style: const TextStyle(
                                          color: SkilloraColors.onAmber,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                  )
                                : CircleAvatar(
                                    backgroundColor: SkilloraColors.amberPrimary,
                                    child: Text(
                                      _nameCtrl.text.trim().isNotEmpty
                                          ? _nameCtrl.text.trim()[0].toUpperCase()
                                          : 'S',
                                      style: const TextStyle(
                                        color: SkilloraColors.onAmber,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              OutlinedButton.icon(
                                onPressed: _uploadingPhoto ? null : _handleChangePhoto,
                                icon: _uploadingPhoto
                                    ? const SizedBox(
                                        width: 14,
                                        height: 14,
                                        child: CircularProgressIndicator(strokeWidth: 2),
                                      )
                                    : const Icon(Icons.photo_library_outlined, size: 16),
                                label: Text(_uploadingPhoto ? 'Uploading...' : 'Change Photo'),
                              ),
                              if (!_hasValidSession && widget.onOpenAuth != null)
                                Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: TextButton(
                                    onPressed: () async {
                                      Navigator.pop(context);
                                      await widget.onOpenAuth?.call();
                                    },
                                    child: const Text('Sign in to sync profile'),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (_inlineStatus != null) ...[
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: (_inlineIsError ? p.error : SkilloraColors.amberPrimary)
                              .withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          _inlineStatus!,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: _inlineIsError ? p.error : p.primary,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 14),
                    TextField(
                      controller: _nameCtrl,
                      decoration: const InputDecoration(labelText: 'Full Name'),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _collegeCtrl,
                            decoration: const InputDecoration(labelText: 'College / University'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: _branchCtrl,
                            decoration: const InputDecoration(labelText: 'Branch / Track'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<RoleId>(
                      initialValue: _roleId,
                      decoration: const InputDecoration(labelText: 'Target Role'),
                      items: kRoleTracks
                          .map((r) => DropdownMenuItem(value: r.id, child: Text(r.name)))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _roleId = v);
                      },
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: TextField(
                            controller: _degreeCtrl,
                            decoration: const InputDecoration(labelText: 'Degree / Major'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: _yearCtrl,
                            decoration: const InputDecoration(labelText: 'Grad Year'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: _experienceLevel,
                      decoration: const InputDecoration(labelText: 'Experience Level'),
                      items: _experienceOptions
                          .map((lvl) => DropdownMenuItem(value: lvl, child: Text(lvl)))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _experienceLevel = v);
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _skillsCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Current Technical Skills (comma-separated)',
                      ),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: p.surfaceLow,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: p.outline),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Appearance Theme',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: p.onSurface,
                                  ),
                                ),
                                Text(
                                  _isDarkLocal ? 'Currently using Dark Mode' : 'Currently using Light Mode',
                                  style: TextStyle(fontSize: 12, color: p.onSurfaceVariant),
                                ),
                              ],
                            ),
                          ),
                          OutlinedButton.icon(
                            onPressed: () {
                              setState(() => _isDarkLocal = !_isDarkLocal);
                              widget.onToggleTheme();
                            },
                            icon: Icon(
                              _isDarkLocal ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                              size: 16,
                            ),
                            label: Text(_isDarkLocal ? 'Light' : 'Dark'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      runSpacing: 10,
                      spacing: 10,
                      children: [
                        TextButton.icon(
                          onPressed: () {
                            Navigator.pop(context);
                            widget.onResetDemo();
                          },
                          icon: Icon(Icons.restart_alt, size: 16, color: p.error),
                          label: Text(
                            'Reset Demo Progress',
                            style: TextStyle(fontSize: 12, color: p.error),
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (_hasValidSession && widget.onSignOut != null)
                              TextButton(
                                onPressed: () async {
                                  Navigator.pop(context);
                                  await widget.onSignOut?.call();
                                },
                                child: Text('Sign Out', style: TextStyle(color: p.error)),
                              ),
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Cancel'),
                            ),
                            const SizedBox(width: 8),
                            FilledButton(
                              style: FilledButton.styleFrom(
                                backgroundColor: SkilloraColors.amberPrimary,
                                foregroundColor: SkilloraColors.onAmber,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 18,
                                  vertical: 12,
                                ),
                              ),
                              onPressed: _savingProfile
                                  ? null
                                  : () async {
                                      final api = SkilloraApiService();
                                      final s = await api.session();
                                      if (!context.mounted) return;
                                      final hasSession =
                                          (s['userId']?.isNotEmpty ?? false) &&
                                              (s['token']?.isNotEmpty ?? false);
                                      if (!hasSession) {
                                        setState(() {
                                          _hasValidSession = false;
                                          _inlineStatus =
                                              'Please sign in to save your profile.';
                                          _inlineIsError = true;
                                        });
                                        return;
                                      }

                                      final parsedSkills = _skillsCtrl.text
                                          .split(',')
                                          .map((item) => item.trim())
                                          .where((item) => item.isNotEmpty)
                                          .toList();

                                      final yearText = _yearCtrl.text.trim();
                                      final parsedYear =
                                          yearText.isEmpty ? null : int.tryParse(yearText);
                                      if (yearText.isNotEmpty &&
                                          (parsedYear == null ||
                                              parsedYear < 1950 ||
                                              parsedYear > 2100)) {
                                        setState(() {
                                          _inlineStatus =
                                              'Enter a valid graduation year (1950-2100).';
                                          _inlineIsError = true;
                                        });
                                        return;
                                      }

                                      setState(() {
                                        _savingProfile = true;
                                        _inlineStatus = null;
                                      });
                                      try {
                                        final trimmedName = _nameCtrl.text.trim();
                                        final updated = await api.updateProfile(
                                          fullName:
                                              trimmedName.isEmpty ? null : trimmedName,
                                          college: _collegeCtrl.text.trim(),
                                          degree: _degreeCtrl.text.trim(),
                                          branch: _branchCtrl.text.trim(),
                                          graduationYear: parsedYear,
                                          skills: parsedSkills.join(', '),
                                        );

                                        final resolvedPic = api.resolveMediaUrl(
                                          updated['profile_picture']?.toString(),
                                        );

                                        widget.onSaveProfile(
                                          UserProfile(
                                            fullName: updated['full_name']?.toString() ??
                                                (trimmedName.isEmpty
                                                    ? widget.profile.fullName
                                                    : trimmedName),
                                            college: updated['college']?.toString() ??
                                                _collegeCtrl.text.trim(),
                                            degree: updated['degree']?.toString() ??
                                                _degreeCtrl.text.trim(),
                                            branch: updated['branch']?.toString() ??
                                                _branchCtrl.text.trim(),
                                            graduationYear:
                                                updated['graduation_year']?.toString() ??
                                                    yearText,
                                            experienceLevel: _experienceLevel,
                                            customSkills: parsedSkills,
                                            profilePictureUrl:
                                                resolvedPic ?? _profilePictureUrl,
                                            signedIn: true,
                                          ),
                                          _roleId,
                                        );
                                        if (context.mounted) Navigator.pop(context);
                                      } catch (e) {
                                        if (mounted) {
                                          final msg = e
                                              .toString()
                                              .replaceFirst('Exception: ', '');
                                          setState(() {
                                            _inlineStatus =
                                                'Failed to save profile: $msg';
                                            _inlineIsError = true;
                                          });
                                        }
                                      } finally {
                                        if (mounted) setState(() => _savingProfile = false);
                                      }
                                    },
                              child: _savingProfile
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(strokeWidth: 2),
                                    )
                                  : const Text(
                                      'Save Profile',
                                      style: TextStyle(fontWeight: FontWeight.w700),
                                    ),
                            ),
                          ],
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
    );
  }
}

Future<void> showCalibrationModal({
  required BuildContext context,
  required bool startOnJd,
  required SkilloraState state,
  required void Function(String resumeText, String fileName, String jdText)
      onApplyCalibration,
}) {
  return showDialog<void>(
    context: context,
    builder: (ctx) => _CalibrationModalDialog(
      startOnJd: startOnJd,
      state: state,
      onApplyCalibration: onApplyCalibration,
    ),
  );
}

class _CalibrationModalDialog extends StatefulWidget {
  final bool startOnJd;
  final SkilloraState state;
  final void Function(String resumeText, String fileName, String jdText)
      onApplyCalibration;

  const _CalibrationModalDialog({
    required this.startOnJd,
    required this.state,
    required this.onApplyCalibration,
  });

  @override
  State<_CalibrationModalDialog> createState() => _CalibrationModalDialogState();
}

class _CalibrationModalDialogState extends State<_CalibrationModalDialog> {
  late int _tab;
  late String _fileName;
  late final TextEditingController _resumeCtrl;
  late final TextEditingController _jdCtrl;
  String? _uploadHint;
  bool _uploading = false;

  @override
  void initState() {
    super.initState();
    final role = getRoleById(widget.state.activeRoleId);
    _tab = widget.startOnJd ? 1 : 0;
    _fileName = widget.state.resumeFileNameByRole[role.id] ?? '';
    _resumeCtrl = TextEditingController(
      text: widget.state.resumeTextByRole[role.id] ?? '',
    );
    _jdCtrl = TextEditingController(
      text: widget.state.jdTextByRole[role.id] ?? '',
    );
  }

  @override
  void dispose() {
    _resumeCtrl.dispose();
    _jdCtrl.dispose();
    super.dispose();
  }

  Future<void> _handlePickFile() async {
    PickedResumeFile? picked;
    try {
      picked = await pickResumeFile();
    } catch (e) {
      if (!mounted) return;
      final msg = 'Could not open file picker: $e';
      setState(() => _uploadHint = msg);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
      return;
    }
    if (!mounted) return;
    if (picked == null) {
      setState(() {
        _uploadHint = kIsWeb
            ? 'No file selected. Paste bullets below or load a sample resume.'
            : 'No file selected. Choose a PDF or DOCX file from storage.';
      });
      return;
    }

    final ext = picked.name.contains('.')
        ? picked.name.split('.').last.toLowerCase()
        : '';
    if (!['pdf', 'docx'].contains(ext)) {
      const msg = 'Only PDF and DOCX files are accepted.';
      setState(() => _uploadHint = msg);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(msg)));
      return;
    }

    final extracted = extractTextFromResumeBytes(picked.name, picked.bytes);
    var hint = 'Loaded ${picked.name}';
    setState(() => _uploading = true);
    try {
      final uploaded = await SkilloraApiService().uploadResume(PlatformFile(
        name: picked.name,
        size: picked.bytes.length,
        bytes: picked.bytes,
      ));
      hint = 'Uploaded ${uploaded['file_name'] ?? picked.name}';
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(hint)));
      }
    } catch (e) {
      final message = e.toString().replaceFirst('Exception: ', '');
      if (!message.toLowerCase().contains('sign in')) {
        hint = 'Loaded locally. Upload failed: $message';
      } else {
        hint = 'Loaded locally. Sign in to upload it to your account.';
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(hint)));
      }
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
    if (!mounted) return;
    setState(() {
      _fileName = picked!.name;
      _resumeCtrl.text = extracted;
      _uploadHint = hint;
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = context.skillora;
    final role = getRoleById(widget.state.activeRoleId);

    return Dialog(
      backgroundColor: p.surfaceContainer,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: p.outline),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 12, 14),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Resume & JD Calibration — ${role.shortLabel}',
                          style: displayStyle(context, size: 17),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Extract technical skills and recalculate benchmark fit locally',
                          style: TextStyle(fontSize: 12, color: p.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(Icons.close, color: p.secondary),
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: p.outline),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: p.surfaceLow,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: p.outline),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: _TabPill(
                              label: '1. Resume Input',
                              active: _tab == 0,
                              onTap: () => setState(() => _tab = 0),
                            ),
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: _TabPill(
                              label: '2. Target Job Description',
                              active: _tab == 1,
                              onTap: () => setState(() => _tab = 1),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    if (_tab == 0) ...[
                      Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          OutlinedButton.icon(
                            onPressed: _uploading ? null : _handlePickFile,
                            icon: _uploading
                                ? const SizedBox(
                                    width: 14,
                                    height: 14,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  )
                                : Icon(Icons.upload_file, size: 16, color: p.primary),
                            label: Text(
                              _uploading
                                  ? 'Uploading...'
                                  : (_fileName.isNotEmpty
                                      ? 'Uploaded: $_fileName'
                                      : 'Upload PDF / DOCX Resume'),
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              setState(() {
                                _fileName = 'sample-${role.id.idString}-resume.txt';
                                _resumeCtrl.text = role.sampleResumeText;
                                _uploadHint = null;
                              });
                            },
                            child: Text(
                              'Load Sample ${role.shortLabel} Resume',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: p.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (_uploadHint != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          _uploadHint!,
                          style: TextStyle(fontSize: 12, color: p.primary),
                        ),
                      ],
                      const SizedBox(height: 10),
                      TextField(
                        controller: _resumeCtrl,
                        maxLines: 7,
                        decoration: const InputDecoration(
                          hintText:
                              'Paste your resume bullets, skills, and project stack...',
                        ),
                      ),
                    ] else ...[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Paste target role requirements',
                            style: TextStyle(fontSize: 12, color: p.onSurfaceVariant),
                          ),
                          TextButton(
                            onPressed: () {
                              setState(() {
                                _jdCtrl.text = role.sampleJobDescription;
                              });
                            },
                            child: Text(
                              'Load Sample ${role.shortLabel} JD',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: p.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _jdCtrl,
                        maxLines: 7,
                        decoration: const InputDecoration(
                          hintText:
                              'Paste job posting responsibilities & required skills...',
                        ),
                      ),
                    ],
                    const SizedBox(height: 18),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Cancel'),
                        ),
                        const SizedBox(width: 8),
                        FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: SkilloraColors.amberPrimary,
                            foregroundColor: SkilloraColors.onAmber,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 12,
                            ),
                          ),
                          onPressed: () {
                            final resumeText = _resumeCtrl.text.trim().isEmpty
                                ? role.sampleResumeText
                                : _resumeCtrl.text;
                            final fileName = _fileName.trim().isEmpty
                                ? 'pasted-resume.txt'
                                : _fileName;
                            final jdText = _jdCtrl.text.trim().isEmpty
                                ? role.sampleJobDescription
                                : _jdCtrl.text;
                            widget.onApplyCalibration(resumeText, fileName, jdText);
                            Navigator.pop(context);
                          },
                          child: const Text(
                            'Run Gap Calibration',
                            style: TextStyle(fontWeight: FontWeight.w700),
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
    );
  }
}

class _TabPill extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _TabPill({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.skillora;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 8),
        decoration: BoxDecoration(
          color: active ? SkilloraColors.amberPrimary : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'Plus Jakarta Sans',
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: active ? SkilloraColors.onAmber : p.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

Future<void> showDeliverableModal({
  required BuildContext context,
  required RoadmapDeliverable deliverable,
  required bool completed,
  required VoidCallback onToggleComplete,
}) {
  final p = context.skillora;
  return showDialog<void>(
    context: context,
    builder: (ctx) => Dialog(
      backgroundColor: p.surfaceContainer,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: p.outline),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 12, 14),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'LEVEL 0${deliverable.level} DELIVERABLE · +${deliverable.xp} XP',
                          style: monoStyle(ctx, size: 11, color: p.primary),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          deliverable.title,
                          style: displayStyle(ctx, size: 17),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(ctx),
                    icon: Icon(Icons.close, color: p.secondary),
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: p.outline),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      deliverable.deliverableSummary,
                      style: TextStyle(
                        fontSize: 14,
                        color: p.onSurfaceVariant,
                        height: 1.5,
                      ),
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
                          Text(
                            'PR VERIFICATION CHECKLIST',
                            style: monoStyle(ctx, size: 11, color: p.primary),
                          ),
                          const SizedBox(height: 10),
                          for (final item in deliverable.checklist)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(Icons.check, size: 16, color: p.primary),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      item,
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: p.onSurface,
                                        height: 1.4,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: const Text('Close'),
                        ),
                        const SizedBox(width: 8),
                        FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: SkilloraColors.amberPrimary,
                            foregroundColor: SkilloraColors.onAmber,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 12,
                            ),
                          ),
                          onPressed: () {
                            onToggleComplete();
                            Navigator.pop(ctx);
                          },
                          child: Text(
                            completed
                                ? 'Mark as In Progress'
                                : 'Complete (+${deliverable.xp} XP)',
                            style: const TextStyle(fontWeight: FontWeight.w700),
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
    ),
  );
}

Future<void> showBreakdownModal({
  required BuildContext context,
  required EvaluatedPractice evaluation,
}) {
  final p = context.skillora;
  return showDialog<void>(
    context: context,
    builder: (ctx) => Dialog(
      backgroundColor: p.surfaceContainer,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: p.outline),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 12, 14),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${evaluation.promptNumber} · Score ${evaluation.score}%',
                          style: monoStyle(ctx, size: 12, color: p.primary),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          evaluation.question,
                          style: displayStyle(ctx, size: 16),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(ctx),
                    icon: Icon(Icons.close, color: p.secondary),
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: p.outline),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: p.surfaceLow,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: p.outline),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Your Submitted Draft',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                              color: p.onSurface,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            evaluation.answerText,
                            style: TextStyle(
                              fontSize: 13,
                              color: p.onSurfaceVariant,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'COVERED CONCEPTS (${evaluation.coveredConcepts.length})',
                      style: monoStyle(ctx, size: 11, color: p.emerald),
                    ),
                    const SizedBox(height: 8),
                    if (evaluation.coveredConcepts.isEmpty)
                      Text(
                        'None detected in this attempt.',
                        style: TextStyle(fontSize: 13, color: p.onSurfaceVariant),
                      )
                    else
                      for (final c in evaluation.coveredConcepts)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(Icons.check_circle_outline, size: 16, color: p.emerald),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  c,
                                  style: TextStyle(fontSize: 13, color: p.onSurface),
                                ),
                              ),
                            ],
                          ),
                        ),
                    if (evaluation.missedConcepts.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Text(
                        'CONCEPTS TO STRENGTHEN (${evaluation.missedConcepts.length})',
                        style: monoStyle(ctx, size: 11, color: p.error),
                      ),
                      const SizedBox(height: 8),
                      for (final m in evaluation.missedConcepts)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '!',
                                style: monoStyle(
                                  ctx,
                                  size: 13,
                                  weight: FontWeight.w800,
                                  color: p.error,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  m,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: p.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

Future<void> showMockSessionModal({
  required BuildContext context,
  required RoleTrack role,
  required ValueChanged<EvaluatedPractice> onSubmitEvaluation,
}) {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => _MockSessionDialog(
      role: role,
      onSubmitEvaluation: onSubmitEvaluation,
    ),
  );
}

class _MockSessionDialog extends StatefulWidget {
  final RoleTrack role;
  final ValueChanged<EvaluatedPractice> onSubmitEvaluation;

  const _MockSessionDialog({
    required this.role,
    required this.onSubmitEvaluation,
  });

  @override
  State<_MockSessionDialog> createState() => _MockSessionDialogState();
}

class _MockSessionDialogState extends State<_MockSessionDialog> {
  int _secondsLeft = 15 * 60;
  int _stepIdx = 0;
  bool _finished = false;
  Timer? _timer;
  late final List<InterviewPrompt> _prompts;
  final Map<String, TextEditingController> _controllers = {};

  @override
  void initState() {
    super.initState();
    _prompts = widget.role.prompts.take(3).toList();
    for (final p in _prompts) {
      _controllers[p.id] = TextEditingController();
    }
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || _finished) return;
      if (_secondsLeft > 0) {
        setState(() => _secondsLeft--);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _finishSession() {
    for (final p in _prompts) {
      final text = _controllers[p.id]?.text.trim() ?? '';
      if (text.length > 10) {
        widget.onSubmitEvaluation(
          evaluateInterviewAnswer(
            roleId: widget.role.id,
            prompt: p,
            rawAnswer: text,
            evaluatedAt: 'Mock Session',
          ),
        );
      }
    }
    setState(() => _finished = true);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.skillora;
    final current = _prompts[_stepIdx];
    final mins = (_secondsLeft ~/ 60).toString().padLeft(2, '0');
    final secs = (_secondsLeft % 60).toString().padLeft(2, '0');

    return Dialog(
      backgroundColor: p.surfaceContainer,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: p.outline),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 12, 14),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${widget.role.shortLabel.toUpperCase()} RAPID ASSESSMENT',
                          style: monoStyle(context, size: 11, color: p.primary),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '15-Minute Mock Session',
                          style: displayStyle(context, size: 17),
                        ),
                      ],
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.schedule, size: 16, color: p.primary),
                      const SizedBox(width: 5),
                      Text(
                        '$mins:$secs',
                        style: monoStyle(
                          context,
                          size: 14,
                          weight: FontWeight.w700,
                          color: p.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 6),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(Icons.close, color: p.secondary),
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: p.outline),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: _finished
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Mock Session Evaluated',
                            style: displayStyle(context, size: 18),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Your submitted responses have been scored against the ${widget.role.name} local rubric and added to Recent Practice & Rubrics.',
                            style: TextStyle(
                              fontSize: 14,
                              color: p.onSurfaceVariant,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 18),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton(
                              style: FilledButton.styleFrom(
                                backgroundColor: SkilloraColors.amberPrimary,
                                foregroundColor: SkilloraColors.onAmber,
                                padding: const EdgeInsets.symmetric(vertical: 14),
                              ),
                              onPressed: () => Navigator.pop(context),
                              child: const Text(
                                'Return to Interview Studio',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                            ),
                          ),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Question ${_stepIdx + 1} of ${_prompts.length}',
                                style: monoStyle(context, size: 12),
                              ),
                              Text(
                                current.category,
                                style: monoStyle(context, size: 12, color: p.primary),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            current.question,
                            style: displayStyle(context, size: 16, height: 1.35),
                          ),
                          const SizedBox(height: 14),
                          TextField(
                            controller: _controllers[current.id],
                            maxLines: 6,
                            decoration: const InputDecoration(
                              hintText: 'Write a concise, structured technical response...',
                            ),
                          ),
                          const SizedBox(height: 18),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              OutlinedButton(
                                onPressed: _stepIdx == 0
                                    ? null
                                    : () => setState(() => _stepIdx--),
                                child: const Text('Previous'),
                              ),
                              if (_stepIdx < _prompts.length - 1)
                                FilledButton(
                                  style: FilledButton.styleFrom(
                                    backgroundColor: SkilloraColors.amberPrimary,
                                    foregroundColor: SkilloraColors.onAmber,
                                  ),
                                  onPressed: () => setState(() => _stepIdx++),
                                  child: const Text(
                                    'Next Prompt',
                                    style: TextStyle(fontWeight: FontWeight.w700),
                                  ),
                                )
                              else
                                FilledButton(
                                  style: FilledButton.styleFrom(
                                    backgroundColor: SkilloraColors.amberPrimary,
                                    foregroundColor: SkilloraColors.onAmber,
                                  ),
                                  onPressed: _finishSession,
                                  child: const Text(
                                    'Score & Finish',
                                    style: TextStyle(fontWeight: FontWeight.w700),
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
    );
  }
}

Future<void> showChecklistExportModal({
  required BuildContext context,
  required RoleTrack role,
  required String markdown,
  required void Function(String title, String desc) onShowToast,
}) {
  final p = context.skillora;
  return showDialog<void>(
    context: context,
    builder: (ctx) => Dialog(
      backgroundColor: p.surfaceContainer,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: p.outline),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560, maxHeight: 540),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 12, 14),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'VERIFIED PROGRESS CHECKLIST',
                          style: monoStyle(ctx, size: 11, color: p.primary),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${role.shortLabel} Markdown Export',
                          style: displayStyle(ctx, size: 17),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(ctx),
                    icon: Icon(Icons.close, color: p.secondary),
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: p.outline),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: p.surfaceLow,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: p.outline),
                  ),
                  child: SelectableText(
                    markdown,
                    style: monoStyle(ctx, size: 12, color: p.onSurface),
                  ),
                ),
              ),
            ),
            Divider(height: 1, color: p.outline),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Close'),
                  ),
                  const SizedBox(width: 8),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: SkilloraColors.amberPrimary,
                      foregroundColor: SkilloraColors.onAmber,
                    ),
                    onPressed: () async {
                      await Clipboard.setData(ClipboardData(text: markdown));
                      if (ctx.mounted) Navigator.pop(ctx);
                      onShowToast(
                        'Checklist Copied',
                        'Copied ${role.shortLabel} Markdown checklist to clipboard.',
                      );
                    },
                    icon: const Icon(Icons.copy, size: 16),
                    label: const Text(
                      'Copy Markdown',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
