import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app_config.dart';
import '../../l10n/app_localizations.dart';
import '../theme/rod_colors.dart';
import 'glass.dart';

class _Badge extends StatelessWidget {
  const _Badge({required this.icon, required this.color});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => Glass(
    radius: 36,
    child: SizedBox.square(
      dimension: 72,
      child: Icon(icon, size: 32, color: color),
    ),
  );
}

/// Shown when a list has no tasks.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.title,
    required this.body,
    this.icon = Icons.inbox_outlined,
  });

  final String title;
  final String body;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final c = context.rod;
    return Padding(
      padding: const EdgeInsets.all(RodSpace.xxxl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _Badge(icon: icon, color: c.accent),
          const SizedBox(height: RodSpace.md),
          Text(
            title,
            style: context.text.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: RodSpace.md),
          Text(
            body,
            style: context.text.bodyMedium!.copyWith(color: c.textSecondary),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

/// Full-screen error when the task storage cannot be opened.
class StorageErrorView extends StatelessWidget {
  const StorageErrorView({
    super.key,
    required this.error,
    required this.onRetry,
  });

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final c = context.rod;
    final l = AppLocalizations.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(RodSpace.xxxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _Badge(icon: Icons.warning_amber_rounded, color: c.danger),
            const SizedBox(height: 14),
            Text(
              l.loadErrorTitle,
              style: context.text.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 14),
            Text(
              l.loadErrorBody(context.config.name),
              style: context.text.bodyMedium!.copyWith(color: c.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: FilledButton(onPressed: onRetry, child: Text(l.tryAgain)),
            ),
            TextButton(
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: '$error'));
                if (!context.mounted) return;
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(SnackBar(content: Text(l.errorCopied)));
              },
              child: Text(l.copyErrorDetails),
            ),
          ],
        ),
      ),
    );
  }
}
