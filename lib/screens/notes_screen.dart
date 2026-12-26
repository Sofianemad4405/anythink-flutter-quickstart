import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../anythink.dart';
import '../theme.dart';
import 'auth_screen.dart';

class NotesScreen extends StatefulWidget {
  final int projectId;
  final String apiUrl;
  final UserProfile? profile;
  final List<NoteItem> notes;
  final bool busy;
  final int rotationCount;
  final DateTime? lastRotatedAt;
  final String? message;
  final Future<void> Function() onRefresh;
  final Future<bool> Function(String content) onAddNote;
  final Future<bool> Function() onRotateSession;
  final Future<void> Function() onSignOut;
  final VoidCallback onDismissMessage;

  const NotesScreen({
    super.key,
    required this.projectId,
    required this.apiUrl,
    required this.profile,
    required this.notes,
    required this.busy,
    required this.rotationCount,
    required this.lastRotatedAt,
    required this.message,
    required this.onRefresh,
    required this.onAddNote,
    required this.onRotateSession,
    required this.onSignOut,
    required this.onDismissMessage,
  });

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  final _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<NoteItem> get _filteredNotes {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return widget.notes;
    return widget.notes
        .where((note) => note.content.toLowerCase().contains(q))
        .toList();
  }

  String get _hostLabel =>
      Anythink.tryParseApiUrl(widget.apiUrl)?.host ?? widget.apiUrl;

  Future<void> _openComposer() async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _NoteComposerSheet(onSave: widget.onAddNote),
    );
    if (saved == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Note saved securely with Row-Level Security.'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _openSessionSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _SessionSheet(
        projectId: widget.projectId,
        hostLabel: _hostLabel,
        profile: widget.profile,
        initialRotations: widget.rotationCount,
        initialLastRotated: widget.lastRotatedAt,
        onRotateSession: widget.onRotateSession,
        onSignOut: widget.onSignOut,
      ),
    );
  }

  Future<void> _copyNote(String content) async {
    await Clipboard.setData(ClipboardData(text: content));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Note copied to clipboard.'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredNotes;
    final profile = widget.profile;

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: widget.busy ? null : _openComposer,
        backgroundColor: AppPalette.brand,
        foregroundColor: Colors.white,
        elevation: 3,
        icon: const Icon(Icons.edit_note_rounded),
        label: const Text(
          'New note',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
                  child: Row(
                    children: [
                      const BrandMark(size: 40),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Pocket Notes',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.4,
                                color: AppPalette.ink,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Row(
                              children: [
                                const Icon(
                                  Icons.lock_rounded,
                                  size: 12,
                                  color: AppPalette.brand,
                                ),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    'Project #${widget.projectId} · RLS Private',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: AppPalette.inkMuted,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      _AccountChip(
                        initials: profile?.initials ?? 'U',
                        label: profile?.firstLabel ?? 'Session',
                        onTap: _openSessionSheet,
                      ),
                    ],
                  ),
                ),
                if (widget.busy)
                  const LinearProgressIndicator(
                    minHeight: 2.5,
                    color: AppPalette.brand,
                    backgroundColor: AppPalette.brandSoft,
                  )
                else
                  const SizedBox(height: 2.5),
                if (widget.message != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: AppPalette.dangerSoft,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppPalette.dangerBorder),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.error_outline_rounded,
                            size: 18,
                            color: AppPalette.danger,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              widget.message!,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: AppPalette.danger,
                              ),
                            ),
                          ),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            iconSize: 18,
                            onPressed: widget.onDismissMessage,
                            icon: const Icon(
                              Icons.close_rounded,
                              color: AppPalette.danger,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                Expanded(
                  child: RefreshIndicator(
                    color: AppPalette.brand,
                    onRefresh: widget.onRefresh,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(20, 14, 20, 100),
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'My notes',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.headlineSmall,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    widget.notes.length == 1
                                        ? '1 private note synced with Anythink'
                                        : '${widget.notes.length} private notes synced with Anythink',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: AppPalette.inkMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton.filledTonal(
                              tooltip: 'Refresh',
                              style: IconButton.styleFrom(
                                backgroundColor: AppPalette.surface,
                                foregroundColor: AppPalette.ink,
                                side: const BorderSide(
                                  color: AppPalette.border,
                                ),
                              ),
                              onPressed: widget.busy ? null : widget.onRefresh,
                              icon: const Icon(Icons.refresh_rounded, size: 20),
                            ),
                          ],
                        ),
                        if (widget.notes.isNotEmpty) ...[
                          const SizedBox(height: 14),
                          TextField(
                            controller: _search,
                            onChanged: (value) =>
                                setState(() => _query = value),
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: AppPalette.surface,
                              hintText: 'Search your private notes…',
                              prefixIcon: const Icon(
                                Icons.search_rounded,
                                size: 20,
                              ),
                              suffixIcon: _query.isNotEmpty
                                  ? IconButton(
                                      tooltip: 'Clear search',
                                      onPressed: () {
                                        _search.clear();
                                        setState(() => _query = '');
                                      },
                                      icon: const Icon(
                                        Icons.close_rounded,
                                        size: 18,
                                      ),
                                    )
                                  : null,
                            ),
                          ),
                        ],
                        const SizedBox(height: 16),
                        if (widget.notes.isEmpty)
                          _EmptyNotebookCard(
                            onCreateTap: widget.busy ? null : _openComposer,
                          )
                        else if (filtered.isEmpty)
                          Container(
                            padding: const EdgeInsets.all(28),
                            decoration: BoxDecoration(
                              color: AppPalette.surface,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: AppPalette.border),
                            ),
                            child: Column(
                              children: [
                                const Icon(
                                  Icons.search_off_rounded,
                                  size: 36,
                                  color: AppPalette.inkFaint,
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  'No notes matching "$_query"',
                                  style: Theme.of(
                                    context,
                                  ).textTheme.titleMedium,
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  'Try another keyword or clear your filter.',
                                  style: TextStyle(color: AppPalette.inkMuted),
                                ),
                              ],
                            ),
                          )
                        else
                          for (final note in filtered)
                            _NoteCard(
                              note: note,
                              onCopy: () => _copyNote(note.content),
                            ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AccountChip extends StatelessWidget {
  final String initials;
  final String label;
  final VoidCallback onTap;

  const _AccountChip({
    required this.initials,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppPalette.surface,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.fromLTRB(5, 5, 12, 5),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: AppPalette.border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor: AppPalette.brandSoft,
                foregroundColor: AppPalette.brandDeep,
                child: Text(
                  initials,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 7),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 96),
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppPalette.ink,
                  ),
                ),
              ),
              const SizedBox(width: 2),
              const Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 16,
                color: AppPalette.inkMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NoteCard extends StatelessWidget {
  final NoteItem note;
  final VoidCallback onCopy;

  const _NoteCard({required this.note, required this.onCopy});

  String _formatDate(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inSeconds < 45) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24 && dt.day == now.day) return '${diff.inHours}h ago';
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '${months[dt.month - 1]} ${dt.day} · $hh:$mm';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppPalette.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppPalette.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 14, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 3.5,
                  height: 22,
                  margin: const EdgeInsets.only(top: 2, right: 12),
                  decoration: BoxDecoration(
                    color: AppPalette.brand,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
                Expanded(
                  child: SelectableText(
                    note.content,
                    style: const TextStyle(
                      fontSize: 16,
                      height: 1.5,
                      color: AppPalette.ink,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const SizedBox(width: 15),
                if (note.createdAt != null) ...[
                  Icon(
                    Icons.schedule_rounded,
                    size: 13.5,
                    color: AppPalette.inkFaint,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    _formatDate(note.createdAt!),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppPalette.inkFaint,
                    ),
                  ),
                ],
                if (note.id != null) ...[
                  if (note.createdAt != null) const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppPalette.surfaceSubtle,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '#${note.id}',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppPalette.inkMuted,
                      ),
                    ),
                  ),
                ],
                const Spacer(),
                IconButton(
                  tooltip: 'Copy note',
                  visualDensity: VisualDensity.compact,
                  onPressed: onCopy,
                  icon: const Icon(
                    Icons.copy_rounded,
                    size: 17,
                    color: AppPalette.inkMuted,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyNotebookCard extends StatelessWidget {
  final VoidCallback? onCreateTap;

  const _EmptyNotebookCard({required this.onCreateTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 34),
      decoration: BoxDecoration(
        color: AppPalette.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppPalette.border),
      ),
      child: Column(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: AppPalette.brandSoft,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppPalette.brandBorder),
            ),
            child: const Icon(
              Icons.shield_outlined,
              size: 28,
              color: AppPalette.brand,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Your private notebook is empty',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 6),
          const Text(
            'Every note you save is protected by Anythink Row-Level Security — other users on this project cannot read your notes.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13.5,
              height: 1.5,
              color: AppPalette.inkMuted,
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: onCreateTap,
            icon: const Icon(Icons.add_rounded, size: 20),
            label: const Text('Write your first note'),
          ),
        ],
      ),
    );
  }
}

class _NoteComposerSheet extends StatefulWidget {
  final Future<bool> Function(String content) onSave;

  const _NoteComposerSheet({required this.onSave});

  @override
  State<_NoteComposerSheet> createState() => _NoteComposerSheetState();
}

class _NoteComposerSheetState extends State<_NoteComposerSheet> {
  final _draft = TextEditingController();
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _draft.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final text = _draft.text.trim();
    if (text.isEmpty) {
      setState(() => _error = 'Write something before saving.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    final ok = await widget.onSave(text);
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop(true);
    } else {
      setState(() {
        _saving = false;
        _error = 'Could not save note. Check your connection and try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final count = _draft.text.characters.length;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 12, 20, bottomInset + 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppPalette.borderStrong,
                borderRadius: BorderRadius.circular(99),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Text(
                'New private note',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: AppPalette.brandSoft,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.lock_rounded, size: 12, color: AppPalette.brand),
                    SizedBox(width: 4),
                    Text(
                      'RLS Private',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: AppPalette.brandDeep,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _draft,
            enabled: !_saving,
            autofocus: true,
            minLines: 4,
            maxLines: 6,
            maxLength: 240,
            onChanged: (_) => setState(() => _error = null),
            decoration: const InputDecoration(
              hintText: 'Write a quick note…',
              counterText: '',
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              if (_error != null)
                Expanded(
                  child: Text(
                    _error!,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: AppPalette.danger,
                    ),
                  ),
                )
              else
                const Spacer(),
              Text(
                '$count / 240',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: count >= 220 ? AppPalette.amber : AppPalette.inkFaint,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: _saving ? null : _submit,
            icon: _saving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.check_rounded, size: 20),
            label: Text(_saving ? 'Saving…' : 'Save note'),
          ),
        ],
      ),
    );
  }
}

class _SessionSheet extends StatefulWidget {
  final int projectId;
  final String hostLabel;
  final UserProfile? profile;
  final int initialRotations;
  final DateTime? initialLastRotated;
  final Future<bool> Function() onRotateSession;
  final Future<void> Function() onSignOut;

  const _SessionSheet({
    required this.projectId,
    required this.hostLabel,
    required this.profile,
    required this.initialRotations,
    required this.initialLastRotated,
    required this.onRotateSession,
    required this.onSignOut,
  });

  @override
  State<_SessionSheet> createState() => _SessionSheetState();
}

class _SessionSheetState extends State<_SessionSheet> {
  late int _rotations;
  DateTime? _lastRotated;
  bool _rotating = false;
  bool _signingOut = false;
  String? _statusMessage;
  bool _statusSuccess = true;

  @override
  void initState() {
    super.initState();
    _rotations = widget.initialRotations;
    _lastRotated = widget.initialLastRotated;
  }

  Future<void> _rotate() async {
    setState(() {
      _rotating = true;
      _statusMessage = null;
    });
    final ok = await widget.onRotateSession();
    if (!mounted) return;
    setState(() {
      _rotating = false;
      if (ok) {
        _rotations++;
        _lastRotated = DateTime.now();
        _statusSuccess = true;
        _statusMessage =
            'JWT session rotated. Previous refresh token is now revoked.';
      } else {
        _statusSuccess = false;
        _statusMessage = 'Could not rotate session. Please sign in again.';
      }
    });
  }

  Future<void> _signOut() async {
    setState(() => _signingOut = true);
    Navigator.of(context).pop();
    await widget.onSignOut();
  }

  String _formatTime(DateTime dt) {
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    final ss = dt.second.toString().padLeft(2, '0');
    return '$hh:$mm:$ss';
  }

  @override
  Widget build(BuildContext context) {
    final profile = widget.profile;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppPalette.borderStrong,
                borderRadius: BorderRadius.circular(99),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: AppPalette.brandSoft,
                foregroundColor: AppPalette.brandDeep,
                child: Text(
                  profile?.initials ?? 'U',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      profile?.displayName ?? 'Signed-in User',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    if (profile?.email != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        profile!.email!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppPalette.inkMuted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (profile?.roleName != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AppPalette.brandSoft,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    profile!.roleName!,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: AppPalette.brandDeep,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppPalette.canvas,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppPalette.border),
            ),
            child: Column(
              children: [
                _InfoRow(label: 'Project ID', value: '#${widget.projectId}'),
                const Divider(height: 18),
                _InfoRow(label: 'API Endpoint', value: widget.hostLabel),
                const Divider(height: 18),
                _InfoRow(
                  label: 'JWT Rotation',
                  value: _rotations == 0
                      ? 'Active (fresh login)'
                      : _lastRotated != null
                      ? 'Rotated $_rotations× · ${_formatTime(_lastRotated!)}'
                      : 'Rotated $_rotations×',
                  highlight: true,
                ),
                const Divider(height: 18),
                const _InfoRow(
                  label: 'Token Storage',
                  value: 'Encrypted (Secure Storage)',
                ),
                const Divider(height: 18),
                const _InfoRow(
                  label: 'Data Isolation',
                  value: 'Server Row-Level Security',
                ),
              ],
            ),
          ),
          if (_statusMessage != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: _statusSuccess
                    ? AppPalette.successSoft
                    : AppPalette.dangerSoft,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _statusSuccess
                      ? AppPalette.successBorder
                      : AppPalette.dangerBorder,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    _statusSuccess
                        ? Icons.verified_rounded
                        : Icons.error_outline_rounded,
                    size: 18,
                    color: _statusSuccess
                        ? AppPalette.success
                        : AppPalette.danger,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _statusMessage!,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: _statusSuccess
                            ? AppPalette.success
                            : AppPalette.danger,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: _rotating || _signingOut ? null : _rotate,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppPalette.brandDeep,
              side: const BorderSide(color: AppPalette.brandBorder),
              backgroundColor: AppPalette.brandSoft.withValues(alpha: 0.55),
            ),
            icon: _rotating
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppPalette.brand,
                    ),
                  )
                : const Icon(Icons.autorenew_rounded, size: 19),
            label: Text(_rotating ? 'Rotating token…' : 'Rotate JWT session'),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: _rotating || _signingOut ? null : _signOut,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppPalette.danger,
              side: const BorderSide(color: AppPalette.dangerBorder),
              backgroundColor: AppPalette.dangerSoft,
            ),
            icon: const Icon(Icons.logout_rounded, size: 19),
            label: const Text('Sign out'),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final bool highlight;

  const _InfoRow({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: AppPalette.inkMuted,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: highlight ? AppPalette.brandDeep : AppPalette.ink,
            ),
          ),
        ),
      ],
    );
  }
}
