import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skillora/services/skillora_api_service.dart';

class _InMemorySessionStorage implements SkilloraSessionStorage {
  final Map<String, String> _values = <String, String>{};

  @override
  Future<void> delete({required String key}) async {
    _values.remove(key);
  }

  @override
  Future<String?> read({required String key}) async => _values[key];

  @override
  Future<void> write({required String key, required String? value}) async {
    if (value == null) {
      _values.remove(key);
    } else {
      _values[key] = value;
    }
  }
}

void main() {
  group('SkilloraApiService client validation & session guards', () {
    test('profile() and updateProfile() require a stored session', () async {
      final storage = _InMemorySessionStorage();
      final api = SkilloraApiService(storage: storage);

      await expectLater(api.profile(), throwsException);
      await expectLater(api.updateProfile(degree: 'B.Tech'), throwsException);
    });

    test('uploadResume() validates file bytes, extension, size, and session', () async {
      final storage = _InMemorySessionStorage();
      final api = SkilloraApiService(storage: storage);

      await expectLater(
        api.uploadResume(PlatformFile(name: 'empty.pdf', size: 0)),
        throwsException,
      );

      await expectLater(
        api.uploadResume(
          PlatformFile(
            name: 'notes.txt',
            size: 4,
            bytes: Uint8List.fromList([1, 2, 3, 4]),
          ),
        ),
        throwsException,
      );

      await expectLater(
        api.uploadResume(
          PlatformFile(
            name: 'huge.pdf',
            size: 11 * 1024 * 1024,
            bytes: Uint8List.fromList([0x25, 0x50, 0x44, 0x46, 0x2d]),
          ),
        ),
        throwsException,
      );

      // Valid PDF bytes without stored JWT must fail before network request
      await expectLater(
        api.uploadResume(
          PlatformFile(
            name: 'resume.pdf',
            size: 5,
            bytes: Uint8List.fromList([0x25, 0x50, 0x44, 0x46, 0x2d]),
          ),
        ),
        throwsException,
      );
    });
  });

  final liveApiUrl = Platform.environment['SKILLORA_TEST_API_URL'];
  group(
    'SkilloraApiService live backend integration',
    skip: liveApiUrl == null || liveApiUrl.isEmpty
        ? 'Set SKILLORA_TEST_API_URL to run against a live Skillora FastAPI instance'
        : false,
    () {
      setUpAll(() {
        HttpOverrides.global = null;
      });

      test('register -> login -> session -> profile -> updateProfile -> uploadResume -> signOut', () async {
        final storage = _InMemorySessionStorage();
        final api = SkilloraApiService(
          storage: storage,
          baseUrl: liveApiUrl,
        );

        final uniqueEmail =
            'flutter.e2e.${DateTime.now().microsecondsSinceEpoch}@example.com';
        const testPassword = 'TestPassword123!';
        const testName = 'Flutter E2E Student';

        // 1. Register (internally calls login with userId & fullName)
        await api.register(
          name: testName,
          email: uniqueEmail,
          password: testPassword,
        );

        final regSession = await api.session();
        expect(regSession['token'], isNotNull);
        expect(regSession['token'], isNotEmpty);
        expect(regSession['userId'], isNotNull);
        expect(regSession['name'], testName);
        expect(regSession['email'], uniqueEmail);

        // 2. Sign out and test standalone login(email, password)
        await api.signOut();
        final cleared = await api.session();
        expect(cleared['token'], isNull);
        expect(cleared['userId'], isNull);

        await api.login(email: uniqueEmail, password: testPassword);
        final loginSession = await api.session();
        expect(loginSession['token'], isNotNull);
        expect(loginSession['userId'], regSession['userId']);
        expect(loginSession['name'], testName);
        expect(loginSession['email'], uniqueEmail);

        // 3. Fetch profile with Bearer JWT + stored user_id
        final fetchedProfile = await api.profile();
        expect(fetchedProfile['user_id'].toString(), loginSession['userId']);

        // 4. Update profile with Bearer JWT + stored user_id (including fullName, college, branch)
        final updatedProfile = await api.updateProfile(
          fullName: 'Flutter Updated Student',
          college: 'NIT',
          degree: 'B.Tech',
          branch: 'CSE',
          graduationYear: 2027,
          skills: 'Flutter, Dart, FastAPI',
        );
        expect(updatedProfile['full_name'], 'Flutter Updated Student');
        expect(updatedProfile['college'], 'NIT');
        expect(updatedProfile['degree'], 'B.Tech');
        expect(updatedProfile['branch'], 'CSE');
        expect(updatedProfile['graduation_year'], 2027);
        expect(updatedProfile['skills'], 'Flutter, Dart, FastAPI');

        // 4b. Upload profile picture (PNG) via multipart field "file" with Bearer JWT
        final pngBytes = Uint8List.fromList([
          0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A,
          0x00, 0x00, 0x00, 0x0D, 0x49, 0x48, 0x44, 0x52,
        ]);
        final picUpdated = await api.uploadProfilePicture(
          fileName: 'avatar.png',
          bytes: pngBytes,
        );
        final resolvedPicUrl =
            api.resolveMediaUrl(picUpdated['profile_picture']?.toString());
        expect(resolvedPicUrl, isNotNull);
        expect(resolvedPicUrl, startsWith('$liveApiUrl/api/profile/'));

        // Verify persisted profile includes updated fields & profile_picture on fresh GET
        final persistedProfile = await api.profile();
        expect(persistedProfile['full_name'], 'Flutter Updated Student');
        expect(persistedProfile['college'], 'NIT');
        expect(persistedProfile['profile_picture'], picUpdated['profile_picture']);

        // 5. Upload PDF resume via multipart field "file" with Bearer JWT
        final pdfBytes = Uint8List.fromList(
          '%PDF-1.4\n1 0 obj\n<< /Type /Catalog >>\nendobj\n%%EOF'.codeUnits,
        );
        final uploaded = await api.uploadResume(
          PlatformFile(
            name: 'flutter_e2e_resume.pdf',
            size: pdfBytes.length,
            bytes: pdfBytes,
          ),
        );
        expect(uploaded['resume_id'], isNotNull);
        expect(uploaded['file_name'], 'flutter_e2e_resume.pdf');
        expect(uploaded['file_type'], 'pdf');
        expect(uploaded['user_id'].toString(), loginSession['userId']);
      });
    },
  );
}
