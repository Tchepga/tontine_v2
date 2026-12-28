import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../localization/l10n.dart';
import '../providers/notification_provider.dart';
import '../providers/tontine_provider.dart';
import '../screen/notification/notification_view.dart';
import '../theme/app_theme.dart';

/// En-tête commun : titre à gauche et cloche des notifications.
class AppHeader extends StatefulWidget implements PreferredSizeWidget {
  final String title;

  /// Rend le titre cliquable, avec un chevron.
  final VoidCallback? onTitleTap;
  final String? titleTooltip;
  final List<Widget> actions;
  final PreferredSizeWidget? bottom;

  /// À laisser faux sur les onglets du bas.
  final bool showBack;

  const AppHeader({
    super.key,
    required this.title,
    this.onTitleTap,
    this.titleTooltip,
    this.actions = const [],
    this.bottom,
    this.showBack = false,
  });

  static const _height = 64.0;

  @override
  Size get preferredSize =>
      Size.fromHeight(_height + (bottom?.preferredSize.height ?? 0));

  @override
  State<AppHeader> createState() => _AppHeaderState();
}

class _AppHeaderState extends State<AppHeader> {
  int? _checkedTontineId;

  /// Une vérification par tontine et par page : la suite se fait toutes seules
  /// dans [NotificationProvider].
  void _checkNotifications(int? tontineId) {
    if (tontineId == null || tontineId == _checkedTontineId) return;
    _checkedTontineId = tontineId;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<NotificationProvider>().startChecking(tontineId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    _checkNotifications(
        context.select<TontineProvider, int?>((p) => p.currentTontine?.id));

    final title = Text(widget.title, overflow: TextOverflow.ellipsis);
    return AppBar(
      toolbarHeight: AppHeader._height,
      automaticallyImplyLeading: widget.showBack,
      titleSpacing: widget.showBack && Navigator.canPop(context) ? 0 : 20,
      title: widget.onTitleTap == null
          ? title
          : Tooltip(
              message: widget.titleTooltip ?? '',
              child: InkWell(
                onTap: widget.onTitleTap,
                child: SizedBox(
                  height: 48,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(child: title),
                      const SizedBox(width: 6),
                      const Icon(Icons.expand_more, size: 24),
                    ],
                  ),
                ),
              ),
            ),
      actions: [
        ...widget.actions,
        const _Bell(),
        const SizedBox(width: 12),
      ],
      bottom: widget.bottom,
    );
  }
}

class _Bell extends StatelessWidget {
  const _Bell();

  @override
  Widget build(BuildContext context) {
    final unread = context.select<NotificationProvider, int>(
        (p) => p.notifications.where((n) => !n.isRead).length);
    return Stack(
      children: [
        IconButton(
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          iconSize: 26,
          tooltip:
              unread > 0 ? l10n.unreadNotifications(unread) : l10n.notifications,
          icon: const Icon(Icons.notifications_none),
          onPressed: () =>
              Navigator.pushNamed(context, NotificationView.routeName),
        ),
        if (unread > 0)
          Positioned(
            left: 27,
            top: 1,
            child: IgnorePointer(
              child: ExcludeSemantics(
                child: Container(
                  constraints: const BoxConstraints(minWidth: 20),
                  height: 18,
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Text(
                    unread > 99 ? '99+' : '$unread',
                    textScaler: TextScaler.noScaling,
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 12,
                      height: 1,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Solde affiché sous l'en-tête, sur le même fond orange.
class HeaderBalance extends StatelessWidget {
  final String amount;
  final double amountSize;

  /// Petite ligne sous le montant.
  final String? note;
  final Widget? trailing;
  final VoidCallback? onTap;

  const HeaderBalance({
    super.key,
    required this.amount,
    this.amountSize = 36,
    this.note,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final balance = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.cashBalance,
            style: const TextStyle(color: Colors.white, fontSize: 15)),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            amount,
            style: TextStyle(
              color: Colors.white,
              fontSize: amountSize,
              height: 1.15,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        if (note != null)
          Text(note!, style: const TextStyle(color: Colors.white, fontSize: 15)),
      ],
    );
    return Material(
      color: AppColors.primary,
      child: InkWell(
        onTap: onTap,
        child: ContentWidth(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
            // Le bouton passe dessous si la place manque.
            child: LayoutBuilder(
              builder: (context, constraints) {
                final trailing = this.trailing;
                if (trailing == null) return balance;
                final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
                if (constraints.maxWidth / scale < 260) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [balance, const SizedBox(height: 8), trailing],
                  );
                }
                return Row(
                  children: [
                    Expanded(child: balance),
                    const SizedBox(width: 12),
                    trailing,
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// Limite la largeur du contenu sur tablette.
class ContentWidth extends StatelessWidget {
  final Widget child;
  const ContentWidth({super.key, required this.child});

  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.topCenter,
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: SizedBox(width: double.infinity, child: child),
        ),
      );
}
