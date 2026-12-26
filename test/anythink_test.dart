import 'dart:convert';
import 'package:anythink_notes/anythink.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('an inactive project preserves the stored session', () async {
    final saved = <String?>[];
    final api = Anythink(
      42,
      MockClient(
        (_) async => http.Response('{"error":"Organisation not active"}', 403),
      ),
      (value) async => saved.add(value),
    );
    await expectLater(
      api.restore('stored'),
      throwsA(
        isA<ApiError>().having((error) => error.inactive, 'inactive', true),
      ),
    );
    expect(saved, isEmpty);
  });

  test(
    'concurrent reads rotate the token once and retry both requests',
    () async {
      final saved = <String?>[];
      final client = MockClient((request) async {
        switch (request.url.path) {
          case '/org/42/auth/v1/token':
            return http.Response(
              '{"access_token":"old","refresh_token":"one"}',
              200,
            );
          case '/org/42/auth/v1/refresh':
            expect(jsonDecode(request.body), {'token': 'one'});
            return http.Response(
              '{"access_token":"new","refresh_token":"two"}',
              200,
            );
          case '/org/42/auth/v1/logout':
            expect(jsonDecode(request.body), {'token': 'two'});
            return http.Response('', 204);
          default:
            expect(request.url.path, '/org/42/entities/notes/items');
            if (request.headers['Authorization'] == 'Bearer old') {
              return http.Response('', 401);
            }
            expect(request.headers['Authorization'], 'Bearer new');
            return http.Response.bytes(
              utf8.encode(
                '{"items":[{"id":7,"content":"أهلا","created_at":"2026-12-26T19:42:53Z"}]}',
              ),
              200,
            );
        }
      });
      final api = Anythink(42, client, (value) async => saved.add(value));
      await api.signIn('test@example.com', 'dummy');
      final results = await Future.wait([api.notes(), api.notes()]);
      expect(results.map((list) => list.map((n) => n.content).toList()), [
        ['أهلا'],
        ['أهلا'],
      ]);
      expect(results.first.single.id, 7);
      expect(results.first.single.createdAt, isNotNull);
      expect(api.rotationCount, 1);
      await api.signOut();
      expect(saved, ['one', 'two', null]);
      expect(api.signedIn, isFalse);
    },
  );

  test('rejected refresh clears storage', () async {
    final saved = <String?>[];
    final api = Anythink(
      42,
      MockClient((_) async => http.Response('', 401)),
      (value) async => saved.add(value),
    );
    await expectLater(api.restore('expired'), throwsA(isA<ApiError>()));
    expect(saved, [null]);
  });

  test(
    'custom apiUrl trims trailing slash, requests pageSize, and rotates session',
    () async {
      Uri? notesUri;
      final saved = <String?>[];
      final client = MockClient((request) async {
        switch (request.url.path) {
          case '/org/42/auth/v1/token':
            return http.Response(
              '{"access_token":"tok1","refresh_token":"ref1"}',
              200,
            );
          case '/org/42/auth/v1/refresh':
            expect(jsonDecode(request.body), {'token': 'ref1'});
            return http.Response(
              '{"access_token":"tok2","refresh_token":"ref2"}',
              200,
            );
          case '/org/42/users/me':
            return http.Response(
              '{"first_name":"Sofian","last_name":"Emad","email":"sofian@example.com","role_name":"Standard User"}',
              200,
            );
          default:
            notesUri = request.url;
            return http.Response('{"items":[],"has_next_page":false}', 200);
        }
      });
      final api = Anythink(
        42,
        client,
        (value) async => saved.add(value),
        apiUrl: 'https://api.uk01-lon.anythink.cloud/',
      );
      await api.signIn('test@example.com', 'dummy');
      final profile = await api.me();
      expect(profile?.displayName, 'Sofian Emad');
      expect(profile?.initials, 'SE');
      expect(await api.notes(), isEmpty);
      expect(notesUri?.origin, 'https://api.uk01-lon.anythink.cloud');
      expect(notesUri?.path, '/org/42/entities/notes/items');
      expect(notesUri?.queryParameters['pageSize'], '100');
      await api.rotateSession();
      expect(api.rotationCount, 1);
      expect(saved, ['ref1', 'ref2']);
    },
  );
}
