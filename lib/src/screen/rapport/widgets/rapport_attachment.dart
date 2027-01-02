import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:logging/logging.dart';
import 'package:open_file/open_file.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../localization/l10n.dart';
import '../../../providers/tontine_provider.dart';
import '../../../theme/app_theme.dart';

/// Télécharge la pièce jointe d'un rapport, puis laisse choisir : l'ouvrir,
/// l'enregistrer hors de l'application ou la partager.
Future<void> showRapportAttachment(BuildContext context, int rapportId) {
  final tontines = context.read<TontineProvider>();
  final tontineId = tontines.currentTontine!.id;
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (_) => _AttachmentSheet(
      download: () => tontines.downloadRapportAttachment(tontineId, rapportId),
    ),
  );
}

class _AttachmentSheet extends StatefulWidget {
  final Future<File> Function() download;
  const _AttachmentSheet({required this.download});

  @override
  State<_AttachmentSheet> createState() => _AttachmentSheetState();
}

class _AttachmentSheetState extends State<_AttachmentSheet> {
  static final _logger = Logger('RapportAttachment');

  File? _file;
  bool _failed = false;
  bool _busy = false;

  /// Issue de la dernière action, affichée dans la feuille : un message en bas
  /// de l'écran serait caché derrière elle.
  ({String text, bool error})? _message;

  @override
  void initState() {
    super.initState();
    _download();
  }

  Future<void> _download() async {
    try {
      final file = await widget.download();
      if (mounted) setState(() => _file = file);
    } catch (e) {
      _logger.severe('Error downloading attachment: $e');
      if (mounted) setState(() => _failed = true);
    }
  }

  /// [action] renvoie le message à afficher, ou `null` s'il n'y a rien à dire.
  Future<void> _run(
      Future<({String text, bool error})?> Function() action) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _message = null;
    });
    ({String text, bool error})? message;
    try {
      message = await action();
    } catch (e) {
      _logger.severe('Error using attachment: $e');
      message = (text: l10n.somethingWentWrongPleaseTryAgain, error: true);
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _message = message;
    });
  }

  String _name(File file) => file.uri.pathSegments.last;

  Future<void> _open(File file) => _run(() async {
        final result = await OpenFile.open(file.path);
        return result.type == ResultType.done
            ? null
            : (text: l10n.noAppToOpenTheFile, error: true);
      });

  Future<void> _save(File file) => _run(() async {
        final name = _name(file);
        final saved = await FilePicker.saveFile(
          fileName: name,
          bytes: await file.readAsBytes(),
          mimeType: name.toLowerCase().endsWith('.pdf')
              ? 'application/pdf'
              : 'application/octet-stream',
        );
        // `null` : la personne a annulé.
        return saved == null ? null : (text: l10n.fileSaved, error: false);
      });

  Future<void> _share(File file) => _run(() async {
        final box = context.findRenderObject() as RenderBox?;
        await SharePlus.instance.share(ShareParams(
          files: [XFile(file.path)],
          // Obligatoire sur iPad.
          sharePositionOrigin:
              box == null ? null : box.localToGlobal(Offset.zero) & box.size,
        ));
        return null;
      });

  @override
  Widget build(BuildContext context) {
    final file = _file;
    final message = _message;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (file != null) ...[
              Text(
                _name(file),
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              _action(Icons.open_in_new, l10n.openTheFile, () => _open(file)),
              _action(
                  Icons.save_alt, l10n.saveOnThePhone, () => _save(file)),
              _action(Icons.share, l10n.shareTheFile, () => _share(file)),
              if (message != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Semantics(
                    liveRegion: true,
                    child: Text(
                      message.text,
                      style: TextStyle(
                        color:
                            message.error ? AppColors.error : AppColors.success,
                      ),
                    ),
                  ),
                ),
            ] else if (_failed) ...[
              Text(
                l10n.downloadFailedTryAgain,
                style: const TextStyle(color: AppColors.error),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () {
                  setState(() => _failed = false);
                  _download();
                },
                child: Text(l10n.tryAgain),
              ),
            ] else
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 32),
                child: Center(child: CircularProgressIndicator()),
              ),
          ],
        ),
      ),
    );
  }

  Widget _action(IconData icon, String label, VoidCallback onTap) => ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Icon(icon, color: AppColors.primary),
        title: Text(label),
        enabled: !_busy,
        onTap: onTap,
      );
}
