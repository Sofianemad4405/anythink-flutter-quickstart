import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'anythink.dart';
import 'screens/auth_screen.dart';
import 'screens/notes_screen.dart';
import 'theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
    ),
  );
  runApp(const NotesApp());
}

class NotesApp extends StatelessWidget {
  const NotesApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Pocket Notes',
    theme: buildAppTheme(),
    home: const Notebook(),
  );
}

class Notebook extends StatefulWidget {
  const Notebook({super.key});

  @override
  State<Notebook> createState() => _NotebookState();
}

class _NotebookState extends State<Notebook> {
  static const _envApiUrl = String.fromEnvironment(
    'ANYTHINK_API_URL',
    defaultValue: Anythink.defaultApiUrl,
  );
  static const _envProjectId = String.fromEnvironment('ANYTHINK_PROJECT_ID');

  final client = http.Client();
  final storage = const FlutterSecureStorage();
  final project = TextEditingController(text: _envProjectId);
  final apiUrl = TextEditingController(text: _envApiUrl);
  final first = TextEditingController();
  final last = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();

  Anythink? api;
  UserProfile? profile;
  List<NoteItem> notes = const [];
  bool restoring = true;
  bool busy = false;
  bool registering = false;
  String? message;
  bool messageIsSuccess = false;

  bool get signedIn => api?.signedIn == true;

  @override
  void initState() {
    super.initState();
    _restoreSession();
  }

  Future<void> _restoreSession() async {
    try {
      if (project.text.trim().isEmpty) {
        project.text = await storage.read(key: 'project') ?? '';
      }
      if (_envApiUrl == Anythink.defaultApiUrl) {
        final savedUrl = await storage.read(key: 'apiUrl');
        if (savedUrl != null && savedUrl.trim().isNotEmpty) {
          apiUrl.text = savedUrl;
        }
      }
      final id = int.tryParse(project.text.trim());
      final resolvedUrl = _resolvedApiUrl;
      if (id == null || resolvedUrl == null) return;
      final token = await storage.read(key: sessionKey(id, resolvedUrl));
      if (token == null) return;
      api = connect(id, resolvedUrl);
      await api!.restore(token);
      await _loadWorkspace();
    } on ApiError catch (error) {
      message = error.toString();
      messageIsSuccess = false;
    } catch (_) {
      message =
          'Could not restore your session. Check your connection and try signing in.';
      messageIsSuccess = false;
    } finally {
      if (mounted) {
        if (!signedIn) {
          notes = const [];
          profile = null;
        }
        setState(() => restoring = false);
      }
    }
  }

  String? get _resolvedApiUrl {
    final parsed = Anythink.tryParseApiUrl(apiUrl.text);
    if (parsed == null) return null;
    return Anythink.normalizeApiUrl(apiUrl.text);
  }

  String sessionKey(int id, String endpoint) =>
      endpoint == Anythink.defaultApiUrl
      ? 'refresh.$id'
      : 'refresh.${Uri.parse(endpoint).origin}.$id';

  Anythink connect(int id, String endpoint) => Anythink(
    id,
    client,
    (token) => storage.write(key: sessionKey(id, endpoint), value: token),
    apiUrl: endpoint,
  );

  @override
  void dispose() {
    client.close();
    for (final field in [project, apiUrl, first, last, email, password]) {
      field.dispose();
    }
    super.dispose();
  }

  Future<bool> _run(Future<void> Function() action) async {
    if (busy) return false;
    setState(() {
      busy = true;
      message = null;
      messageIsSuccess = false;
    });
    var ok = true;
    try {
      await action();
    } on ApiError catch (error) {
      ok = false;
      message = error.toString();
      messageIsSuccess = false;
    } catch (_) {
      ok = false;
      message =
          'Could not complete the request. Check your connection and project setup.';
      messageIsSuccess = false;
    } finally {
      if (mounted) {
        if (!signedIn) {
          notes = const [];
          profile = null;
        }
        setState(() => busy = false);
      }
    }
    return ok;
  }

  Future<void> _loadWorkspace() async {
    final results = await Future.wait<Object?>([api!.notes(), api!.me()]);
    notes = results[0] as List<NoteItem>;
    final fetchedProfile = results[1] as UserProfile?;
    if (fetchedProfile != null) {
      profile = fetchedProfile;
    } else if (profile == null && email.text.trim().isNotEmpty) {
      profile = UserProfile(
        firstName: first.text.trim().isEmpty ? null : first.text.trim(),
        lastName: last.text.trim().isEmpty ? null : last.text.trim(),
        email: email.text.trim(),
      );
    }
  }

  Future<void> _authenticate() async {
    final id = int.tryParse(project.text.trim());
    final endpoint = _resolvedApiUrl;
    if (id == null || id < 1) {
      message = 'Enter a valid numeric Project ID.';
      return;
    }
    if (endpoint == null) {
      message = 'Enter a valid API URL starting with https://.';
      return;
    }
    if (email.text.trim().isEmpty ||
        password.text.isEmpty ||
        (registering &&
            (first.text.trim().isEmpty || last.text.trim().isEmpty))) {
      message = 'Fill in all required fields to continue.';
      return;
    }

    api = connect(id, endpoint);
    if (registering) {
      await api!.register(
        first.text.trim(),
        last.text.trim(),
        email.text.trim(),
        password.text,
      );
      await storage.write(key: 'project', value: id.toString());
      await storage.write(key: 'apiUrl', value: endpoint);
      registering = false;
      message =
          'Account created! Confirm your email if required, then sign in.';
      messageIsSuccess = true;
      return;
    }

    await storage.write(key: 'project', value: id.toString());
    await storage.write(key: 'apiUrl', value: endpoint);
    await api!.signIn(email.text.trim(), password.text);
    password.clear();
    await _loadWorkspace();
  }

  Future<bool> _addNote(String content) async {
    return _run(() async {
      await api!.add(content);
      notes = await api!.notes();
    });
  }

  Future<bool> _rotateSession() async {
    return _run(() async {
      await api!.rotateSession();
    });
  }

  Future<void> _signOut() async {
    await _run(() async {
      await api!.signOut();
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 280),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      child: restoring
          ? const _RestoringSplash(key: ValueKey('restoring'))
          : signedIn
          ? NotesScreen(
              key: const ValueKey('notes'),
              projectId: api!.project,
              apiUrl: api!.apiUrl,
              profile: profile,
              notes: notes,
              busy: busy,
              rotationCount: api!.rotationCount,
              lastRotatedAt: api!.lastRotatedAt,
              message: message,
              onRefresh: () => _run(_loadWorkspace),
              onAddNote: _addNote,
              onRotateSession: _rotateSession,
              onSignOut: _signOut,
              onDismissMessage: () => setState(() => message = null),
            )
          : AuthScreen(
              key: const ValueKey('auth'),
              projectController: project,
              apiUrlController: apiUrl,
              firstController: first,
              lastController: last,
              emailController: email,
              passwordController: password,
              registering: registering,
              busy: busy,
              message: message,
              messageIsSuccess: messageIsSuccess,
              onModeChanged: (next) => setState(() {
                registering = next;
                message = null;
                messageIsSuccess = false;
              }),
              onSubmit: () => _run(_authenticate),
            ),
    );
  }
}

class _RestoringSplash extends StatelessWidget {
  const _RestoringSplash({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            BrandMark(size: 56),
            SizedBox(height: 16),
            Text(
              'Pocket Notes',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.4,
                color: AppPalette.ink,
              ),
            ),
            SizedBox(height: 14),
            SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2.3,
                color: AppPalette.brand,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
