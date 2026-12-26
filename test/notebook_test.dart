import 'dart:convert';
import 'package:anythink_notes/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  testWidgets('sign in, save a note, rotate session, and clear notes on logout', (
    tester,
  ) async {
    FlutterSecureStorage.setMockInitialValues({});
    final notes = <Map<String, dynamic>>[];
    var nextId = 1;
    var access = 'access-1';

    final client = MockClient((request) async {
      if (request.url.path.endsWith('/token')) {
        return http.Response(
          '{"access_token":"access-1","refresh_token":"refresh-1"}',
          200,
        );
      }
      if (request.url.path.endsWith('/refresh')) {
        access = 'access-2';
        return http.Response(
          '{"access_token":"access-2","refresh_token":"refresh-2"}',
          200,
        );
      }
      if (request.url.path.endsWith('/logout')) {
        return http.Response('', 204);
      }
      if (request.url.path.endsWith('/users/me')) {
        return http.Response(
          '{"first_name":"Sofian","last_name":"Emad","email":"test@example.com","role_name":"Standard User"}',
          200,
        );
      }
      expect(request.url.path, '/org/42/entities/notes/items');
      expect(request.headers['Authorization'], 'Bearer $access');
      if (request.method == 'POST') {
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        notes.add({
          'id': nextId++,
          'content': body['content'],
          'created_at': '2026-12-26T20:00:00Z',
        });
        return http.Response('', 201);
      }
      return http.Response(jsonEncode({'items': notes}), 200);
    });

    await http.runWithClient(() async {
      await tester.pumpWidget(const NotesApp());
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextField, 'Project ID'),
        '42',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Email address'),
        'test@example.com',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Password'),
        'dummy',
      );
      final signInButton = find.widgetWithText(FilledButton, 'Sign in');
      await tester.ensureVisible(signInButton);
      await tester.tap(signInButton);
      await tester.pumpAndSettle();

      expect(find.text('My notes'), findsOneWidget);
      expect(find.text('Sofian'), findsOneWidget);

      await tester.tap(find.text('New note'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextField, 'Write a quick note…'),
        'A new note',
      );
      final saveButton = find.text('Save note');
      await tester.ensureVisible(saveButton);
      await tester.tap(saveButton);
      await tester.pumpAndSettle();

      expect(notes.single['content'], 'A new note');
      expect(find.text('A new note'), findsOneWidget);

      await tester.tap(find.text('Sofian'));
      await tester.pumpAndSettle();
      final rotateButton = find.text('Rotate JWT session');
      await tester.ensureVisible(rotateButton);
      await tester.tap(rotateButton);
      await tester.pumpAndSettle();
      expect(find.textContaining('JWT session rotated'), findsOneWidget);

      final signOutButton = find.text('Sign out');
      await tester.ensureVisible(signOutButton);
      await tester.tap(signOutButton);
      await tester.pumpAndSettle();
      expect(find.text('A new note'), findsNothing);
      expect(find.widgetWithText(FilledButton, 'Sign in'), findsOneWidget);
    }, () => client);
  });
}
