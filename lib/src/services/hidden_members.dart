import 'package:flutter/widgets.dart';
import 'package:get_storage/get_storage.dart';

import '../providers/models/member.dart';
import '../widgets/app_card.dart';

/// Membres dont le compte connecté ne veut plus voir les événements ni les
/// rapports. Le choix reste sur l'appareil, séparé pour chaque compte. Les
/// versements et la caisse ne sont jamais masqués.
class HiddenMembers extends ChangeNotifier {
  HiddenMembers._();

  static final instance = HiddenMembers._();

  String _key(int accountId) => 'hidden_members_$accountId';

  /// Identifiant et nom de chaque membre masqué.
  Map<int, String> of(int? accountId) {
    if (accountId == null) return {};
    final stored = GetStorage().read(_key(accountId));
    if (stored is! Map) return {};
    // Les clés sont du texte : le stockage est en JSON.
    return {
      for (final entry in stored.entries)
        int.parse('${entry.key}'): '${entry.value}',
    };
  }

  bool canHide(int? accountId, Member author) =>
      accountId != null && author.id != null && author.id != accountId;

  List<T> visible<T>(
    int? accountId,
    List<T> contents,
    Member Function(T) authorOf,
  ) {
    final hidden = of(accountId);
    if (hidden.isEmpty) return contents;
    return contents
        .where((content) => !hidden.containsKey(authorOf(content).id))
        .toList();
  }

  Future<void> hide(int accountId, Member author) => _write(accountId, {
    ...of(accountId),
    author.id!: memberName(author),
  });

  Future<void> show(int accountId, int memberId) =>
      _write(accountId, of(accountId)..remove(memberId));

  Future<void> _write(int accountId, Map<int, String> hidden) async {
    final saved = GetStorage().write(_key(accountId), {
      for (final entry in hidden.entries) '${entry.key}': entry.value,
    });
    notifyListeners();
    await saved;
  }
}

/// Redessine l'écran quand la liste des membres masqués change.
mixin HiddenMembersListener<T extends StatefulWidget> on State<T> {
  void _refresh() => setState(() {});

  @override
  void initState() {
    super.initState();
    HiddenMembers.instance.addListener(_refresh);
  }

  @override
  void dispose() {
    HiddenMembers.instance.removeListener(_refresh);
    super.dispose();
  }
}
