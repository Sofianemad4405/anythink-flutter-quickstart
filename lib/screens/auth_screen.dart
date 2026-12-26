import 'package:flutter/material.dart';
import '../anythink.dart';
import '../theme.dart';

class BrandMark extends StatelessWidget {
  final double size;
  const BrandMark({super.key, this.size = 44});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppPalette.brand, AppPalette.brandDeep],
        ),
        borderRadius: BorderRadius.circular(size * 0.29),
        boxShadow: [
          BoxShadow(
            color: AppPalette.brand.withValues(alpha: 0.24),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Icon(
        Icons.bookmarks_rounded,
        color: Colors.white,
        size: size * 0.5,
      ),
    );
  }
}

class AuthScreen extends StatefulWidget {
  final TextEditingController projectController;
  final TextEditingController apiUrlController;
  final TextEditingController firstController;
  final TextEditingController lastController;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final bool registering;
  final bool busy;
  final String? message;
  final bool messageIsSuccess;
  final ValueChanged<bool> onModeChanged;
  final VoidCallback onSubmit;

  const AuthScreen({
    super.key,
    required this.projectController,
    required this.apiUrlController,
    required this.firstController,
    required this.lastController,
    required this.emailController,
    required this.passwordController,
    required this.registering,
    required this.busy,
    required this.message,
    required this.messageIsSuccess,
    required this.onModeChanged,
    required this.onSubmit,
  });

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _obscurePassword = true;
  late bool _showServerSettings;

  @override
  void initState() {
    super.initState();
    _showServerSettings = widget.projectController.text.trim().isEmpty;
  }

  String get _serverSummary {
    final id = widget.projectController.text.trim();
    final parsed = Anythink.tryParseApiUrl(widget.apiUrlController.text);
    final host =
        parsed?.host ?? Anythink.defaultApiUrl.replaceFirst('https://', '');
    if (id.isEmpty) return 'Configure project · $host';
    return 'Project #$id · $host';
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const BrandMark(size: 46),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Pocket Notes',
                              style: TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.4,
                                color: AppPalette.ink,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Row(
                              children: [
                                Container(
                                  width: 7,
                                  height: 7,
                                  decoration: const BoxDecoration(
                                    color: AppPalette.brand,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                const Flexible(
                                  child: Text(
                                    'Anythink Cloud · Flutter Quickstart',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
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
                    ],
                  ),
                  const SizedBox(height: 28),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    child: Align(
                      key: ValueKey(widget.registering),
                      alignment: Alignment.centerLeft,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.registering
                                ? 'Create your notebook'
                                : 'Welcome back',
                            style: textTheme.headlineLarge,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            widget.registering
                                ? 'Register an app account backed by rotating JWTs and server Row-Level Security.'
                                : 'Sign in to access your private notes isolated by Anythink Row-Level Security.',
                            style: textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppPalette.surface,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: AppPalette.border),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.035),
                          blurRadius: 24,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _ModeToggle(
                          registering: widget.registering,
                          busy: widget.busy,
                          onChanged: widget.onModeChanged,
                        ),
                        const SizedBox(height: 16),
                        _ServerBar(
                          summary: _serverSummary,
                          expanded: _showServerSettings,
                          onToggle: () => setState(
                            () => _showServerSettings = !_showServerSettings,
                          ),
                        ),
                        AnimatedSize(
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.easeOutCubic,
                          child: _showServerSettings
                              ? Padding(
                                  padding: const EdgeInsets.only(top: 12),
                                  child: Column(
                                    children: [
                                      TextField(
                                        controller: widget.projectController,
                                        enabled: !widget.busy,
                                        keyboardType: TextInputType.number,
                                        textInputAction: TextInputAction.next,
                                        onChanged: (_) => setState(() {}),
                                        decoration: const InputDecoration(
                                          labelText: 'Project ID',
                                          hintText: 'e.g. 12345678',
                                          prefixIcon: Icon(
                                            Icons.tag_rounded,
                                            size: 20,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      TextField(
                                        controller: widget.apiUrlController,
                                        enabled: !widget.busy,
                                        keyboardType: TextInputType.url,
                                        autocorrect: false,
                                        textInputAction: TextInputAction.next,
                                        onChanged: (_) => setState(() {}),
                                        decoration: const InputDecoration(
                                          labelText: 'API URL',
                                          hintText:
                                              'https://api.uk01-lon.anythink.cloud',
                                          prefixIcon: Icon(
                                            Icons.dns_outlined,
                                            size: 20,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              : const SizedBox.shrink(),
                        ),
                        const SizedBox(height: 14),
                        AnimatedSize(
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.easeOutCubic,
                          child: widget.registering
                              ? Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: TextField(
                                          controller: widget.firstController,
                                          enabled: !widget.busy,
                                          textCapitalization:
                                              TextCapitalization.words,
                                          textInputAction: TextInputAction.next,
                                          decoration: const InputDecoration(
                                            labelText: 'First name',
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: TextField(
                                          controller: widget.lastController,
                                          enabled: !widget.busy,
                                          textCapitalization:
                                              TextCapitalization.words,
                                          textInputAction: TextInputAction.next,
                                          decoration: const InputDecoration(
                                            labelText: 'Last name',
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              : const SizedBox.shrink(),
                        ),
                        TextField(
                          controller: widget.emailController,
                          enabled: !widget.busy,
                          keyboardType: TextInputType.emailAddress,
                          autocorrect: false,
                          textInputAction: TextInputAction.next,
                          autofillHints: const [AutofillHints.email],
                          decoration: const InputDecoration(
                            labelText: 'Email address',
                            prefixIcon: Icon(
                              Icons.mail_outline_rounded,
                              size: 20,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: widget.passwordController,
                          enabled: !widget.busy,
                          obscureText: _obscurePassword,
                          autocorrect: false,
                          textInputAction: TextInputAction.done,
                          autofillHints: widget.registering
                              ? const [AutofillHints.newPassword]
                              : const [AutofillHints.password],
                          onSubmitted: (_) {
                            if (!widget.busy) widget.onSubmit();
                          },
                          decoration: InputDecoration(
                            labelText: 'Password',
                            prefixIcon: const Icon(
                              Icons.lock_outline_rounded,
                              size: 20,
                            ),
                            suffixIcon: IconButton(
                              tooltip: _obscurePassword
                                  ? 'Show password'
                                  : 'Hide password',
                              onPressed: () => setState(
                                () => _obscurePassword = !_obscurePassword,
                              ),
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                                size: 20,
                              ),
                            ),
                          ),
                        ),
                        if (widget.message != null) ...[
                          const SizedBox(height: 14),
                          _FeedbackBanner(
                            message: widget.message!,
                            success: widget.messageIsSuccess,
                          ),
                        ],
                        const SizedBox(height: 18),
                        FilledButton(
                          onPressed: widget.busy ? null : widget.onSubmit,
                          child: widget.busy
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.3,
                                    color: Colors.white,
                                  ),
                                )
                              : Text(
                                  widget.registering
                                      ? 'Create account'
                                      : 'Sign in',
                                ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _TrustBadge(
                        icon: Icons.autorenew_rounded,
                        label: 'Rotating JWT',
                      ),
                      _TrustBadge(
                        icon: Icons.verified_user_outlined,
                        label: 'Encrypted storage',
                      ),
                      _TrustBadge(
                        icon: Icons.shield_outlined,
                        label: 'Server RLS',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ModeToggle extends StatelessWidget {
  final bool registering;
  final bool busy;
  final ValueChanged<bool> onChanged;

  const _ModeToggle({
    required this.registering,
    required this.busy,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppPalette.surfaceSubtle,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          _Segment(
            label: 'Sign in',
            selected: !registering,
            onTap: busy || !registering ? null : () => onChanged(false),
          ),
          _Segment(
            label: 'Create account',
            selected: registering,
            onTap: busy || registering ? null : () => onChanged(true),
          ),
        ],
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback? onTap;

  const _Segment({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? AppPalette.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
              color: selected ? AppPalette.ink : AppPalette.inkMuted,
            ),
          ),
        ),
      ),
    );
  }
}

class _ServerBar extends StatelessWidget {
  final String summary;
  final bool expanded;
  final VoidCallback onToggle;

  const _ServerBar({
    required this.summary,
    required this.expanded,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onToggle,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: AppPalette.brandSoft,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppPalette.brandBorder),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.cloud_done_outlined,
              size: 17,
              color: AppPalette.brand,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                summary,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: AppPalette.brandDeep,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              expanded ? 'Hide' : 'Edit',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppPalette.brand,
              ),
            ),
            const SizedBox(width: 2),
            Icon(
              expanded
                  ? Icons.keyboard_arrow_up_rounded
                  : Icons.keyboard_arrow_down_rounded,
              size: 18,
              color: AppPalette.brand,
            ),
          ],
        ),
      ),
    );
  }
}

class _FeedbackBanner extends StatelessWidget {
  final String message;
  final bool success;

  const _FeedbackBanner({required this.message, required this.success});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: success ? AppPalette.successSoft : AppPalette.dangerSoft,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: success ? AppPalette.successBorder : AppPalette.dangerBorder,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            success
                ? Icons.check_circle_outline_rounded
                : Icons.error_outline_rounded,
            size: 18,
            color: success ? AppPalette.success : AppPalette.danger,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                fontSize: 13.5,
                height: 1.4,
                fontWeight: FontWeight.w500,
                color: success ? AppPalette.success : AppPalette.danger,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TrustBadge extends StatelessWidget {
  final IconData icon;
  final String label;

  const _TrustBadge({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppPalette.surface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppPalette.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppPalette.brand),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppPalette.inkMuted,
            ),
          ),
        ],
      ),
    );
  }
}
