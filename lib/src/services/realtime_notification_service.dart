import '../localization/l10n.dart';
import 'package:logging/logging.dart';
import '../config/feature_flags.dart';
import 'local_notification_service.dart';
import 'websocket_service.dart';

/// Service pour gérer les notifications en temps réel via WebSocket
class RealtimeNotificationService {
  static final RealtimeNotificationService _instance =
      RealtimeNotificationService._internal();
  final _logger = Logger('RealtimeNotificationService');
  final _webSocketService = WebSocketService();
  final _localNotificationService = LocalNotificationService();
  bool _isInitialized = false;

  factory RealtimeNotificationService() {
    return _instance;
  }

  RealtimeNotificationService._internal();

  /// Initialiser le service de notifications en temps réel
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      // Se connecter au WebSocket
      await _webSocketService.connect();

      // S'abonner aux événements de notifications
      _setupEventListeners();

      _isInitialized = true;
      _logger.info('RealtimeNotificationService initialized');
    } catch (e) {
      _logger.severe('Error initializing RealtimeNotificationService: $e');
    }
  }

  /// Configurer les écouteurs d'événements
  void _setupEventListeners() {
    // Événement créé
    _webSocketService.on('event.created', (event, data) {
      _handleEventCreated(data);
    });

    // Versement créé
    _webSocketService.on('deposit.created', (event, data) {
      _handleDepositCreated(data);
    });

    // Versement validé
    _webSocketService.on('deposit.validated', (event, data) {
      _handleDepositValidated(data);
    });

    if (kLoansEnabled) {
      // Demande de prêt créée
      _webSocketService.on('loan.created', (event, data) {
        _handleLoanCreated(data);
      });

      // Prêt approuvé
      _webSocketService.on('loan.approved', (event, data) {
        _handleLoanApproved(data);
      });

      // Prêt rejeté
      _webSocketService.on('loan.rejected', (event, data) {
        _handleLoanRejected(data);
      });
    }

    // Membre ajouté
    _webSocketService.on('member.added', (event, data) {
      _handleMemberAdded(data);
    });

    // Rapport créé
    _webSocketService.on('rapport.created', (event, data) {
      _handleRapportCreated(data);
    });

    // Sanction créée
    _webSocketService.on('sanction.created', (event, data) {
      _handleSanctionCreated(data);
    });

    // Part ajoutée
    _webSocketService.on('part.added', (event, data) {
      _handlePartAdded(data);
    });

    // Rappel : versements manquants (fin de mois)
    _webSocketService.on('reminder.missing_deposits', (event, data) {
      _handleMissingDepositsReminder(data);
    });
  }

  /// Gérer la création d'un événement
  void _handleEventCreated(Map<String, dynamic> data) {
    try {
      final title = data['title'] as String? ?? l10n.newEvent;
      final tontineName = data['tontineName'] as String? ?? '';

      _localNotificationService.showNotification(
        title: l10n.newEvent,
        body: '$title${tontineName.isNotEmpty ? ' - $tontineName' : ''}',
        payload: '/event',
      );
      _logger.info('Notification sent for event created: $title');
    } catch (e) {
      _logger.severe('Error handling event created: $e');
    }
  }

  /// Gérer la création d'un versement
  void _handleDepositCreated(Map<String, dynamic> data) {
    try {
      final amount = data['amount'] as num? ?? 0;
      final currency = data['currency'] as String? ?? '';
      final memberName = data['memberName'] as String? ?? l10n.aMember;
      final tontineName = data['tontineName'] as String?;

      final body = l10n.madeAPaymentOf(memberName, amount, currency);
      final summary = tontineName != null ? l10n.tontine(tontineName) : null;

      _localNotificationService.showBigTextNotification(
        title: l10n.newPayment,
        body: body,
        summary: summary,
        payload: '/cashflow',
      );
      _logger.info('Notification sent for deposit created');
    } catch (e) {
      _logger.severe('Error handling deposit created: $e');
    }
  }

  /// Gérer la validation d'un versement
  void _handleDepositValidated(Map<String, dynamic> data) {
    try {
      final amount = data['amount'] as num? ?? 0;
      final currency = data['currency'] as String? ?? '';

      _localNotificationService.showNotification(
        title: l10n.yourPaymentIsApproved,
        body: l10n.yourPaymentOfHasBeenApproved(amount, currency),
        payload: '/cashflow',
      );
      _logger.info('Notification sent for deposit validated');
    } catch (e) {
      _logger.severe('Error handling deposit validated: $e');
    }
  }

  /// Gérer la création d'une demande de prêt
  void _handleLoanCreated(Map<String, dynamic> data) {
    try {
      final amount = data['amount'] as num? ?? 0;
      final currency = data['currency'] as String? ?? '';
      final memberName = data['memberName'] as String? ?? l10n.aMember;
      final tontineName = data['tontineName'] as String?;

      final body = l10n.requestedALoanOf(memberName, amount, currency);
      final summary = tontineName != null ? l10n.tontine(tontineName) : null;

      _localNotificationService.showBigTextNotification(
        title: l10n.newLoanRequest,
        body: body,
        summary: summary,
        payload: '/loan',
      );
      _logger.info('Notification sent for loan created');
    } catch (e) {
      _logger.severe('Error handling loan created: $e');
    }
  }

  /// Gérer l'approbation d'un prêt
  void _handleLoanApproved(Map<String, dynamic> data) {
    try {
      final amount = data['amount'] as num? ?? 0;
      final currency = data['currency'] as String? ?? '';

      _localNotificationService.showNotification(
        title: l10n.yourLoanIsApproved,
        body: l10n.yourLoanRequestOfHasBeenApproved(amount, currency),
        payload: '/loan',
      );
      _logger.info('Notification sent for loan approved');
    } catch (e) {
      _logger.severe('Error handling loan approved: $e');
    }
  }

  /// Gérer le rejet d'un prêt
  void _handleLoanRejected(Map<String, dynamic> data) {
    try {
      final amount = data['amount'] as num? ?? 0;
      final currency = data['currency'] as String? ?? '';
      final reason = data['reason'] as String?;

      _localNotificationService.showNotification(
        title: l10n.loanRejected,
        body:
            l10n.yourLoanRequestOfHasBeenRejected(amount, currency, reason != null ? ': $reason' : ''),
        payload: '/loan',
      );
      _logger.info('Notification sent for loan rejected');
    } catch (e) {
      _logger.severe('Error handling loan rejected: $e');
    }
  }

  /// Gérer l'ajout d'un membre
  void _handleMemberAdded(Map<String, dynamic> data) {
    try {
      final memberName = data['memberName'] as String? ?? l10n.aNewMember;
      final tontineName = data['tontineName'] as String? ?? '';

      _localNotificationService.showNotification(
        title: l10n.newMember,
        body:
            l10n.joined(memberName, tontineName.isNotEmpty ? ' $tontineName' : l10n.theTontine),
        payload: '/member',
      );
      _logger.info('Notification sent for member added');
    } catch (e) {
      _logger.severe('Error handling member added: $e');
    }
  }

  /// Gérer la création d'un rapport
  void _handleRapportCreated(Map<String, dynamic> data) {
    try {
      final title = data['title'] as String? ?? l10n.newReport;

      _localNotificationService.showNotification(
        title: l10n.newReport,
        body: l10n.aNewReportHasBeenCreated2(title),
        payload: '/rapport',
      );
      _logger.info('Notification sent for rapport created');
    } catch (e) {
      _logger.severe('Error handling rapport created: $e');
    }
  }

  /// Gérer la création d'une sanction
  void _handleSanctionCreated(Map<String, dynamic> data) {
    try {
      final memberName = data['memberName'] as String? ?? l10n.aMember;
      final reason = data['reason'] as String? ?? '';

      _localNotificationService.showNotification(
        title: l10n.newPenalty,
        body:
            l10n.aPenaltyHasBeenGivenTo(memberName, reason.isNotEmpty ? ': $reason' : ''),
        payload: '/tontine',
      );
      _logger.info('Notification sent for sanction created');
    } catch (e) {
      _logger.severe('Error handling sanction created: $e');
    }
  }

  /// Gérer l'ajout d'une part
  void _handlePartAdded(Map<String, dynamic> data) {
    try {
      final memberName = data['memberName'] as String? ?? l10n.aMember;
      final order = data['order'] as int?;

      _localNotificationService.showNotification(
        title: l10n.shareAdded,
        body:
            l10n.aShareHasBeenAssignedTo(order != null ? l10n.order2(order) : '', memberName),
        payload: '/tontine',
      );
      _logger.info('Notification sent for part added');
    } catch (e) {
      _logger.severe('Error handling part added: $e');
    }
  }

  /// Gérer le rappel de versements manquants (fin de mois)
  void _handleMissingDepositsReminder(Map<String, dynamic> data) {
    try {
      final tontineName = data['tontineName'] as String? ?? '';
      final beneficiaryName = data['beneficiaryName'] as String? ?? '';
      final missingCount = data['missingCount'] as int?;
      final message = data['message'] as String?;

      final title = l10n.paymentReminder;
      final body = message ??
          [
            if (tontineName.isNotEmpty) l10n.tontine(tontineName),
            if (beneficiaryName.isNotEmpty)
              l10n.beneficiary2(beneficiaryName),
            if (missingCount != null) l10n.membersLate(missingCount),
            l10n.pleaseBringYourPaymentUpToDate,
          ].join('\n');

      _localNotificationService.showBigTextNotification(
        title: title,
        body: body,
        summary: tontineName.isNotEmpty ? tontineName : null,
        payload: '/cashflow',
      );
      _logger.info('Notification sent for missing deposits reminder');
    } catch (e) {
      _logger.severe('Error handling missing deposits reminder: $e');
    }
  }

  /// Déconnecter le service
  void disconnect() {
    _webSocketService.disconnect();
    _isInitialized = false;
    _logger.info('RealtimeNotificationService disconnected');
  }
}
