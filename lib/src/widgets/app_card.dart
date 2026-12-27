import 'package:flutter/material.dart';

import '../localization/l10n.dart';
import '../providers/models/member.dart';
import '../theme/app_theme.dart';

/// Carte blanche, bord fin, sans ombre.
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });

  @override
  Widget build(BuildContext context) => Material(
        color: AppColors.surface,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.border),
        ),
        child: Padding(padding: padding, child: child),
      );
}

class CardTitle extends StatelessWidget {
  final String text;
  const CardTitle(this.text, {super.key});

  @override
  Widget build(BuildContext context) => Semantics(
        header: true,
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      );
}

class StatusPill extends StatelessWidget {
  final String text;
  final Color color;
  final Color background;

  const StatusPill(this.text,
      {super.key, required this.color, required this.background});

  const StatusPill.success(this.text, {super.key})
      : color = AppColors.success,
        background = AppColors.successSoft;
  const StatusPill.warning(this.text, {super.key})
      : color = AppColors.warning,
        background = AppColors.warningSoft;
  const StatusPill.error(this.text, {super.key})
      : color = AppColors.error,
        background = AppColors.errorSoft;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          text,
          style: TextStyle(
              color: color, fontSize: 13, fontWeight: FontWeight.w700),
        ),
      );
}

class InitialsAvatar extends StatelessWidget {
  final String name;
  final bool highlighted;

  const InitialsAvatar(this.name, {super.key, this.highlighted = false});

  @override
  Widget build(BuildContext context) {
    final words = name.split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
    final initials =
        words.take(2).map((w) => w.characters.first.toUpperCase()).join();
    return ExcludeSemantics(
      child: CircleAvatar(
        radius: 20,
        backgroundColor:
            highlighted ? AppColors.primarySoft : AppColors.neutralSoft,
        child: Text(
          initials,
          textScaler: TextScaler.noScaling,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color:
                highlighted ? AppColors.primaryDark : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}

/// Message d'erreur avec « Réessayer ».
class RetryCard extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const RetryCard({super.key, required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) => AppCard(
        child: Column(
          children: [
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: Text(l10n.tryAgain),
            ),
          ],
        ),
      );
}

String memberName(Member member) {
  final name = '${member.firstname ?? ''} ${member.lastname ?? ''}'.trim();
  if (name.isNotEmpty) return name;
  return member.user?.username ?? l10n.member(member.id ?? '?');
}
