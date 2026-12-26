import 'dart:io';
import 'dart:math';
import 'package:anythink_notes/anythink.dart';
import 'package:http/http.dart' as http;

Future<void> main(List<String> args) async {
  if (args.isEmpty || args.length > 2) {
    stderr.writeln('Usage: dart run tool/live.dart PROJECT_ID [API_URL]');
    exitCode = 64;
    return;
  }
  final project = int.parse(args.first);
  final apiUrl = args.length == 2 ? args[1] : Anythink.defaultApiUrl;
  final client = http.Client();
  final random = Random.secure();
  String nonce() =>
      List.generate(16, (_) => random.nextInt(16).toRadixString(16)).join();
  final run = nonce();
  final sessions = <Anythink>[];
  try {
    for (final name in ['Alice', 'Bob']) {
      String? stored;
      final api = Anythink(project, client, (value) async {
        stored = value;
      }, apiUrl: apiUrl);
      sessions.add(api);
      final email = 'notes-$name-$run@example.com'.toLowerCase();
      final password = 'Qa!7${nonce()}';
      await api.register(name, 'Quickstart', email, password);
      await api.signIn(email, password);
      await api.restore(stored!);
      await api.add('$name $run');
    }
    for (final (index, api) in sessions.indexed) {
      final notes = await api.notes();
      final owner = index == 0 ? 'Alice' : 'Bob';
      if (notes.length != 1 || notes.single.content != '$owner $run') {
        throw StateError(
          'Unexpected visibility for $owner. Check row-level security.',
        );
      }
    }
    stdout.writeln(
      'Both users refreshed their sessions and saw only their own note.',
    );
  } finally {
    try {
      await Future.wait(
        sessions.where((api) => api.signedIn).map((api) => api.signOut()),
      );
    } finally {
      client.close();
    }
  }
}
