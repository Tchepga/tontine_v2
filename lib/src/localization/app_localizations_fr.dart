// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Thoua';

  @override
  String get newEvent => 'Nouvel événement';

  @override
  String aNewEventHasBeenCreated(Object title) {
    return 'Un nouvel événement \"$title\" a été créé';
  }

  @override
  String get eventUpdated => 'Événement mis à jour';

  @override
  String theEventHasBeenUpdated(Object title) {
    return 'L\'événement \"$title\" a été mis à jour';
  }

  @override
  String get eventDeleted => 'Événement supprimé';

  @override
  String theEventHasBeenDeleted(Object eventId) {
    return 'L\'événement \"$eventId\" a été supprimé';
  }

  @override
  String member(Object memberId) {
    return 'Membre #$memberId';
  }

  @override
  String get contribution => 'Cotisation';

  @override
  String get repayment => 'Remboursement';

  @override
  String get penalty => 'Sanction';

  @override
  String get other => 'Autre';

  @override
  String get fund => 'Fonds';

  @override
  String get meeting => 'Réunion';

  @override
  String get birthday => 'Anniversaire';

  @override
  String get wedding => 'Mariage';

  @override
  String get party => 'Fête';

  @override
  String get conference => 'Conférence';

  @override
  String get workshop => 'Atelier';

  @override
  String get seminar => 'Séminaire';

  @override
  String get funeral => 'Funéraille';

  @override
  String get illness => 'Maladie';

  @override
  String get birth => 'Naissance';

  @override
  String get daily => 'Journalier';

  @override
  String get weekly => 'Hebdo';

  @override
  String get monthly => 'Mensuel';

  @override
  String get president => 'Président';

  @override
  String get vicePresident => 'Vice-président';

  @override
  String get treasurer => 'Trésorier';

  @override
  String get manager => 'Gestionnaire';

  @override
  String get secretary => 'Secrétaire';

  @override
  String get member2 => 'Membre';

  @override
  String get allRightsFullManagement => 'Tous les droits - Gestion complète';

  @override
  String get extendedRightsExceptActionsReservedForThe =>
      'Droits étendus (hors actions réservées au président)';

  @override
  String get treasuryManagement => 'Gestion de la trésorerie';

  @override
  String get loanApproval => 'Validation des prêts';

  @override
  String get committeeAndPenaltyManagement =>
      'Gestion du bureau et des sanctions';

  @override
  String get reportManagement => 'Gestion des rapports';

  @override
  String get viewAndRequestLoans => 'Consultation et demande de prêts';

  @override
  String get viewOnly => 'Consultation';

  @override
  String get pending => 'En attente';

  @override
  String get approved => 'Validé';

  @override
  String get rejected => 'Rejeté';

  @override
  String get paid => 'Payé';

  @override
  String get cancelled => 'Annulé';

  @override
  String get approved2 => 'Approuvé';

  @override
  String get shareSystem => 'Système de part';

  @override
  String get auctionSystem => 'Système d\'enchère';

  @override
  String get membersReceiveTheirShareInASet =>
      'Les membres reçoivent leur part selon un ordre prédéfini';

  @override
  String get membersBidToGetTheAvailableFunds =>
      'Les membres enchérissent pour obtenir les fonds disponibles';

  @override
  String get active => 'Active';

  @override
  String get closed => 'Clôturée';

  @override
  String get rotating => 'Rotative';

  @override
  String get cumulative => 'Cumulative';

  @override
  String get deposit => 'Dépôt';

  @override
  String get report => 'Rapport';

  @override
  String get loan => 'Prêt';

  @override
  String get event => 'Événement';

  @override
  String get reminder => 'Rappel';

  @override
  String get financialPenalty => 'Sanction financière';

  @override
  String get suspension => 'Suspension';

  @override
  String get warning => 'Avertissement';

  @override
  String get exclusion => 'Exclusion';

  @override
  String get notProvided => 'non renseigné';

  @override
  String get reportCreated => 'Rapport créé';

  @override
  String get aNewReportHasBeenCreated => 'Un nouveau rapport a été créé';

  @override
  String get penaltyCreated => 'Sanction créée';

  @override
  String get aNewPenaltyHasBeenCreated => 'Une nouvelle sanction a été créée';

  @override
  String get payoutRecorded => 'Distribution enregistrée';

  @override
  String get thePotPayoutHasBeenRecorded =>
      'La distribution du pot a été enregistrée';

  @override
  String get forgottenPassword => 'Mot de passe oublié';

  @override
  String get enterYourEmailAddressToReceiveA =>
      'Entrez votre adresse email pour recevoir un lien de réinitialisation';

  @override
  String get email => 'Email';

  @override
  String get emailIsRequired => 'L\'email est requis';

  @override
  String get pleaseEnterAValidEmail => 'Veuillez entrer un email valide';

  @override
  String get yourEmailExampleCom => 'votre.email@exemple.com';

  @override
  String get sending => 'Envoi en cours...';

  @override
  String get sendTheResetLink => 'Envoyer le lien de réinitialisation';

  @override
  String get backToSignIn => 'Retour à la connexion';

  @override
  String error(Object error) {
    return 'Erreur: $error';
  }

  @override
  String get france => 'France';

  @override
  String get belgium => 'Belgique';

  @override
  String get switzerland => 'Suisse';

  @override
  String get canada => 'Canada';

  @override
  String get unitedStates => 'États-Unis';

  @override
  String get unitedKingdom => 'Royaume-Uni';

  @override
  String get germany => 'Allemagne';

  @override
  String get spain => 'Espagne';

  @override
  String get italy => 'Italie';

  @override
  String get portugal => 'Portugal';

  @override
  String get netherlands => 'Pays-Bas';

  @override
  String get senegal => 'Sénégal';

  @override
  String get ivoryCoast => 'Côte d\'Ivoire';

  @override
  String get cameroon => 'Cameroun';

  @override
  String get madagascar => 'Madagascar';

  @override
  String get mali => 'Mali';

  @override
  String get burkinaFaso => 'Burkina Faso';

  @override
  String get benin => 'Bénin';

  @override
  String get togo => 'Togo';

  @override
  String get guinea => 'Guinée';

  @override
  String get niger => 'Niger';

  @override
  String get chad => 'Tchad';

  @override
  String get centralAfricanRepublic => 'République centrafricaine';

  @override
  String get congo => 'Congo';

  @override
  String get drCongo => 'RD Congo';

  @override
  String get gabon => 'Gabon';

  @override
  String get mauritania => 'Mauritanie';

  @override
  String get algeria => 'Algérie';

  @override
  String get morocco => 'Maroc';

  @override
  String get tunisia => 'Tunisie';

  @override
  String get egypt => 'Égypte';

  @override
  String get ethiopia => 'Éthiopie';

  @override
  String get kenya => 'Kenya';

  @override
  String get nigeria => 'Nigeria';

  @override
  String get southAfrica => 'Afrique du Sud';

  @override
  String get ghana => 'Ghana';

  @override
  String get angola => 'Angola';

  @override
  String get mozambique => 'Mozambique';

  @override
  String get zimbabwe => 'Zimbabwe';

  @override
  String get tanzania => 'Tanzanie';

  @override
  String get uganda => 'Ouganda';

  @override
  String get rwanda => 'Rwanda';

  @override
  String get burundi => 'Burundi';

  @override
  String get createAnAccount => 'Créer un compte';

  @override
  String get joinOurCommunityOfTontines =>
      'Rejoignez notre communauté de tontines';

  @override
  String get firstName => 'Prénom';

  @override
  String get thisFieldIsRequired => 'Ce champ est requis';

  @override
  String get lastName => 'Nom';

  @override
  String get emailRecommended => 'Email (recommandé)';

  @override
  String get invalidEmail => 'Email invalide';

  @override
  String get ifYourEmailIsValidYouWill =>
      'Si votre email est valide, vous recevrez un message de confirmation avec vos identifiants de connexion.';

  @override
  String get phone => 'Téléphone';

  @override
  String get security => 'Sécurité';

  @override
  String get password => 'Mot de passe';

  @override
  String get atLeast8CharactersRequired => 'Au moins 8 caractères requis';

  @override
  String get thePasswordMustContainAtLeast8 =>
      'Le mot de passe doit contenir\nau moins 8 caractères';

  @override
  String get confirmThePassword => 'Confirmer le mot de passe';

  @override
  String get thePasswordsDoNotMatch => 'Les mots de passe ne correspondent pas';

  @override
  String get signUp => 'S\'inscrire';

  @override
  String get privacyPolicy => 'Politique de confidentialité';

  @override
  String get alreadyHaveAnAccount => 'Déjà un compte ? ';

  @override
  String get signIn => 'Se connecter';

  @override
  String get howToSignIn => 'Comment vous connecter';

  @override
  String get yourUsernameWillBeGeneratedAutomatically =>
      'Votre nom d’utilisateur sera généré automatiquement :';

  @override
  String get formatFirstnameLastnameInLowerCaseWithout =>
      'Format : prénom.nom en minuscules, sans accents ni espaces (ex. Jean Dupont → jean.dupont).';

  @override
  String get toSignInUseThisUsernameAnd =>
      'À la connexion, utilisez ce nom d’utilisateur et le mot de passe choisi ci-dessous.';

  @override
  String get country => 'Pays';

  @override
  String get pleaseSelectACountry => 'Veuillez sélectionner un pays';

  @override
  String get anAccountAlreadyExistsWithTheseDetails =>
      'Un compte existe déjà avec ces informations. Connectez-vous.';

  @override
  String get login => 'Connexion';

  @override
  String get invalidInformationCheckTheFormFields =>
      'Informations invalides. Vérifiez les champs du formulaire.';

  @override
  String get signUpFailed => 'Erreur lors de l\'inscription';

  @override
  String get aConfirmationEmailWithYourSignIn =>
      'Un email de confirmation a été envoyé à votre adresse avec vos identifiants.';

  @override
  String get yourEmailHasBeenSavedIfYou =>
      'Votre email a été enregistré. Si vous ne recevez pas de message, utilisez les identifiants ci-dessous pour vous connecter.';

  @override
  String get writeDownYourUsernameWithoutAnEmail =>
      'Notez bien votre nom d’utilisateur : sans email, nous ne pourrons pas vous le renvoyer.';

  @override
  String get signUpComplete => 'Inscription réussie';

  @override
  String get youCanNowSignInWith =>
      'Vous pouvez maintenant vous connecter avec :';

  @override
  String username(Object username) {
    return 'Nom d’utilisateur : $username';
  }

  @override
  String get passwordTheOneYouHaveJustChosen =>
      'Mot de passe : celui que vous venez de choisir';

  @override
  String get newPassword => 'Nouveau mot de passe';

  @override
  String get enterYourNewPassword => 'Entrez votre nouveau mot de passe';

  @override
  String get theNewPasswordIsRequired => 'Le nouveau mot de passe est requis';

  @override
  String get thePasswordMustContainAtLeast6 =>
      'Le mot de passe doit contenir au moins 6 caractères';

  @override
  String get passwordConfirmationIsRequired =>
      'La confirmation du mot de passe est requise';

  @override
  String get confirmYourNewPassword => 'Confirmez votre nouveau mot de passe';

  @override
  String get resetting => 'Réinitialisation...';

  @override
  String get resetThePassword => 'Réinitialiser le mot de passe';

  @override
  String get resetTokenNotFound => 'Token de réinitialisation non trouvé';

  @override
  String get yourPasswordHasBeenReset =>
      'Votre mot de passe a été réinitialisé avec succès';

  @override
  String get treasury => 'Trésorerie';

  @override
  String get transactions => 'Mouvements';

  @override
  String get seeMore => 'Voir plus';

  @override
  String get unableToLoadThePaymentsCheckYour =>
      'Impossible de charger les versements. Vérifiez votre connexion.';

  @override
  String get tryAgain => 'Réessayer';

  @override
  String get currentBalance => 'Solde actuel';

  @override
  String get availableFunds => 'Trésorerie disponible';

  @override
  String get seeSharesByMember => 'Voir les parts par membre';

  @override
  String get type => 'Type';

  @override
  String get all => 'Tous';

  @override
  String pendingPayments(Object pendingDeposits) {
    return 'Versements en attente ($pendingDeposits)';
  }

  @override
  String get showLess => 'Réduire';

  @override
  String seeOtherPendingPayments(int pendingDeposits) {
    String _temp0 = intl.Intl.pluralLogic(
      pendingDeposits,
      locale: localeName,
      other: 'Voir les $pendingDeposits autres en attente',
      one: 'Voir 1 autre en attente',
    );
    return '$_temp0';
  }

  @override
  String get approve => 'Valider';

  @override
  String get reject => 'Rejeter';

  @override
  String get noTransactionFound => 'Aucun mouvement trouvé';

  @override
  String get changeYourFiltersOrAddANew =>
      'Ajustez vos filtres ou ajoutez un nouveau mouvement';

  @override
  String get paymentApproved => 'Versement validé avec succès';

  @override
  String unableToApproveThePayment(Object error) {
    return 'Erreur lors de la validation: $error';
  }

  @override
  String get paymentRejected => 'Versement rejeté avec succès';

  @override
  String unableToRejectThePayment(Object error) {
    return 'Erreur lors du rejet: $error';
  }

  @override
  String paymentsOpenOnceTheTontineIsFull(Object count, Object max) {
    return 'Les versements s\'ouvrent quand la tontine est complète ($count membres sur $max). Ajoutez des membres ou modifiez le maximum dans les réglages.';
  }

  @override
  String get firstSetThePayoutOrderInThe =>
      'Définissez d\'abord l\'ordre de passage dans les réglages.';

  @override
  String get editTheTransaction => 'Modifier le mouvement';

  @override
  String get newTransaction => 'Nouveau mouvement';

  @override
  String get newPayment => 'Nouveau versement';

  @override
  String get whoIsPaying => 'Qui verse ?';

  @override
  String get me => 'Moi';

  @override
  String get text1Member => '1 membre';

  @override
  String get several => 'Plusieurs';

  @override
  String get searchForAMember => 'Rechercher un membre';

  @override
  String get tickTheMembersWhoPaidTheSame =>
      'Cochez les membres qui ont versé le même montant.';

  @override
  String get beneficiary => 'Bénéficiaire';

  @override
  String get amount => 'Montant';

  @override
  String get amountPaid => 'Montant versé';

  @override
  String get eG10000 => 'Ex. 10000';

  @override
  String lastContribution(Object amount) {
    return 'Dernière cotisation : $amount';
  }

  @override
  String get paymentDate => 'Date du versement';

  @override
  String get transactionType => 'Type de mouvement';

  @override
  String get saveChanges => 'Enregistrer les modifications';

  @override
  String savePayments(int selectedMemberIds) {
    String _temp0 = intl.Intl.pluralLogic(
      selectedMemberIds,
      locale: localeName,
      other: 'Enregistrer $selectedMemberIds versements',
      one: 'Enregistrer 1 versement',
    );
    return '$_temp0';
  }

  @override
  String get saveThePayment => 'Enregistrer le versement';

  @override
  String get cancel => 'Annuler';

  @override
  String get invalidAmount => 'Montant invalide';

  @override
  String get selectAMember => 'Sélectionnez un membre';

  @override
  String get selectAtLeastOneMember => 'Sélectionnez au moins un membre';

  @override
  String get transactionUpdated => 'Mouvement modifié avec succès';

  @override
  String paymentsSaved(int memberIds) {
    String _temp0 = intl.Intl.pluralLogic(
      memberIds,
      locale: localeName,
      other: '$memberIds versements contributions',
      one: '1 versement enregistré',
    );
    return '$_temp0';
  }

  @override
  String get paymentSaved => 'Versement enregistré avec succès';

  @override
  String get contributionOfTheMonth => 'Cotisation du mois';

  @override
  String get alreadyAPaymentThisMonth => 'Déjà un versement ce mois-ci';

  @override
  String get unknown => 'Inconnu';

  @override
  String get date => 'Date';

  @override
  String get currency => 'Devise';

  @override
  String get comment => 'Commentaire';

  @override
  String get category => 'Catégorie';

  @override
  String get approveThePayment => 'Valider le versement';

  @override
  String get edit => 'Modifier';

  @override
  String get deleteLabel => 'Supprimer';

  @override
  String get deleteThisTransaction => 'Supprimer ce mouvement ?';

  @override
  String get thisActionCannotBeUndoneTheTransaction =>
      'Cette action est irréversible. Le mouvement sera définitivement supprimé.';

  @override
  String get transactionDeleted => 'Mouvement supprimé avec succès';

  @override
  String get deletionFailed => 'Erreur lors de la suppression';

  @override
  String get sharesByMember => 'Parts par membre';

  @override
  String get noContributionRecorded => 'Aucune cotisation enregistrée';

  @override
  String pending2(Object amount) {
    return 'En attente $amount';
  }

  @override
  String get contributed => 'Cotisé';

  @override
  String get shareOfThePot => 'Part du pot';

  @override
  String get share => 'Part (%)';

  @override
  String get checkingTheConnection => 'Vérification de la connexion...';

  @override
  String get connectionProblemOrServiceUnavailable =>
      'Problème de connexion ou service indisponible';

  @override
  String get pleaseCheckYourConnectionAndTryAgain =>
      'Veuillez vérifier votre connexion et réessayer plus tard';

  @override
  String get noTontineSelected => 'Aucune tontine sélectionnée';

  @override
  String get dashboard => 'Dashboard';

  @override
  String get payoutOrder => 'Ordre de passage';

  @override
  String get members => 'Membres';

  @override
  String get loans => 'Emprunts';

  @override
  String get events => 'Événements';

  @override
  String get reports => 'Rapports';

  @override
  String get quickAccess => 'Accès rapide';

  @override
  String get calendar => 'Calendrier';

  @override
  String eventsOn(Object date) {
    return 'Événements du $date';
  }

  @override
  String get noEvents => 'Aucun événement';

  @override
  String on(Object date) {
    return 'le $date';
  }

  @override
  String get creating => 'Création...';

  @override
  String get addAnEvent => 'Ajouter un événement';

  @override
  String get notSet => 'Non définie';

  @override
  String get participantsOptional => 'Participants (optionnel)';

  @override
  String get selectTheParticipants => 'Sélectionnez les participants:';

  @override
  String participantsSelected(int selectedParticipants) {
    String _temp0 = intl.Intl.pluralLogic(
      selectedParticipants,
      locale: localeName,
      other: '$selectedParticipants participants sélectionnés',
      one: '1 participant sélectionné',
      zero: 'Aucun participant sélectionné',
    );
    return '$_temp0';
  }

  @override
  String get eventTitle => 'Titre de l\'événement';

  @override
  String get eGMonthlyMeeting => 'Ex: Réunion mensuelle';

  @override
  String get description => 'Description';

  @override
  String get describeTheEvent => 'Décrivez l\'événement...';

  @override
  String get eventType => 'Type d\'événement';

  @override
  String get startDate => 'Date de début';

  @override
  String get endDateOptional => 'Date de fin (optionnel)';

  @override
  String get pleaseFillInAllTheRequiredFields =>
      'Veuillez remplir tous les champs obligatoires';

  @override
  String get anEventWithThisTitleAlreadyExists =>
      'Un événement avec ce titre existe déjà à cette date';

  @override
  String get eventCreated => 'Événement créé avec succès';

  @override
  String get createTheEvent => 'Créer l\'événement';

  @override
  String get endDate => 'Date de fin';

  @override
  String get author => 'Auteur';

  @override
  String participants(Object participants) {
    return 'Participants ($participants)';
  }

  @override
  String get confirmDeletion => 'Confirmer la suppression';

  @override
  String doYouReallyWantToDeleteThe(Object title) {
    return 'Voulez-vous vraiment supprimer l\'événement \"$title\" ?';
  }

  @override
  String get eventDeletedSuccessfully => 'Événement supprimé avec succès';

  @override
  String deletionFailed2(Object error) {
    return 'Erreur lors de la suppression: $error';
  }

  @override
  String get welcomeToTontine => '🎉 Bienvenue dans Tontine';

  @override
  String get aCompleteAppToManageYourTontines =>
      'Une application complète pour gérer vos tontines (épargne solidaire) de manière simple et transparente.';

  @override
  String get easyManagementOfContributions =>
      'Gestion facile des contributions';

  @override
  String get transparentTrackingOfTransactions =>
      'Suivi transparent des transactions';

  @override
  String get fairDistributionOfShares => 'Distribution équitable des parts';

  @override
  String get manageTontines => '💰 Gérer les Tontines';

  @override
  String get createATontineInviteYourFriendsAnd =>
      'Créez une tontine, invitez vos amis et gérez collectivement les cotisations.';

  @override
  String get createANewTontine => 'Créer une nouvelle tontine';

  @override
  String get inviteMembers => 'Inviter des membres';

  @override
  String get setTheContributions => 'Définir les contributions';

  @override
  String get moneyManagement => '💳 Gestion Financière';

  @override
  String get recordYourContributionsAndFollowEveryTransaction =>
      'Enregistrez vos contributions et suivez toutes les transactions en temps réel.';

  @override
  String get recordContributions => 'Enregistrer les contributions';

  @override
  String get viewTheHistory => 'Consulter l\'historique';

  @override
  String get seeYourCurrentBalance => 'Voir votre solde actuel';

  @override
  String get requestALoan => '🏦 Demander un Prêt';

  @override
  String get needALoanAskYourTontineOn =>
      'Besoin d\'un prêt ? Demandez à votre tontine avec des conditions convenues.';

  @override
  String get requestALoan2 => 'Demander un prêt';

  @override
  String get setTheTerms => 'Fixer les conditions';

  @override
  String get manageRepayment => 'Gérer le remboursement';

  @override
  String get reportsAndStatistics => '📊 Rapports et Statistiques';

  @override
  String get viewDetailedReportsAndStatisticsToBetter =>
      'Consultez des rapports détaillés et des statistiques pour mieux comprendre votre tontine.';

  @override
  String get chartsAndStatistics => 'Graphiques et statistiques';

  @override
  String get fullHistory => 'Historique complet';

  @override
  String get downloadableReports => 'Rapports téléchargeables';

  @override
  String get skip => 'Passer';

  @override
  String get previous => 'Précédent';

  @override
  String get getStarted => 'Commencer';

  @override
  String get next => 'Suivant';

  @override
  String step(Object currentIndex, Object features) {
    return 'Étape $currentIndex / $features';
  }

  @override
  String get pleaseEnterYourUsername =>
      'Veuillez saisir votre nom d\'utilisateur';

  @override
  String get pleaseEnterYourPassword => 'Veuillez saisir votre mot de passe';

  @override
  String get youMustChangeYourTemporaryPassword =>
      'Vous devez changer votre mot de passe temporaire';

  @override
  String get wrongUsernameOrPassword =>
      'Nom d\'utilisateur ou mot de passe incorrect';

  @override
  String get signInToYourAccount => 'Connectez-vous à votre compte';

  @override
  String get username2 => 'Nom d\'utilisateur';

  @override
  String get forgottenYourPassword => 'Mot de passe oublié ?';

  @override
  String get noAccountYet => 'Pas encore de compte ? ';

  @override
  String get myAccount => 'Mon compte';

  @override
  String get personalInformation => 'Informations personnelles';

  @override
  String get notProvided2 => 'Non renseigné';

  @override
  String get activeTontine => 'Tontine active';

  @override
  String members2(int members) {
    String _temp0 = intl.Intl.pluralLogic(
      members,
      locale: localeName,
      other: '$members membres',
      one: '1 membre',
      zero: '0 membre',
    );
    return '$_temp0';
  }

  @override
  String get switchTontine => 'Changer de tontine';

  @override
  String get switchTontine2 => 'Changer de tontine ?';

  @override
  String youAreAboutToLeaveAndChoose(Object title) {
    return 'Vous allez quitter « $title » et choisir une autre tontine. Confirmez-vous ?';
  }

  @override
  String get confirm => 'Confirmer';

  @override
  String get changeThePassword => 'Modifier le mot de passe';

  @override
  String get changeThePasswordYouUseToSign =>
      'Changer votre mot de passe de connexion';

  @override
  String get signOut => 'Déconnexion';

  @override
  String get signOut2 => 'Se déconnecter';

  @override
  String get closeYourSessionAndReturnToThe =>
      'Fermer votre session et retourner à l\'écran de connexion';

  @override
  String get editPersonalInformation => 'Éditer les informations personnelles';

  @override
  String get firstNameIsRequired => 'Le prénom est requis';

  @override
  String get lastNameIsRequired => 'Le nom est requis';

  @override
  String get save => 'Sauvegarder';

  @override
  String get informationUpdated => 'Informations mises à jour avec succès';

  @override
  String get updateFailed => 'Erreur lors de la mise à jour';

  @override
  String get changeYourPassword => 'Changer le mot de passe';

  @override
  String get currentPassword => 'Mot de passe actuel';

  @override
  String get enterYourCurrentPassword => 'Entrez votre mot de passe actuel';

  @override
  String get theCurrentPasswordIsRequired =>
      'Le mot de passe actuel est requis';

  @override
  String get confirmTheNewPassword => 'Confirmer le nouveau mot de passe';

  @override
  String get passwordChanged => 'Mot de passe modifié avec succès';

  @override
  String get updating => 'Modification...';

  @override
  String get unableToShareTheMessageHasBeen =>
      'Partage impossible. Le message a été copié dans le presse-papiers.';

  @override
  String unableToShare(Object error) {
    return 'Partage impossible: $error';
  }

  @override
  String get sharingFailedTheMessageHasBeenCopied =>
      'Erreur lors du partage. Le message a été copié dans le presse-papiers.';

  @override
  String sharingFailed(Object error) {
    return 'Erreur lors du partage: $error';
  }

  @override
  String get shareTheInvitationLink => 'Partager le lien d\'invitation';

  @override
  String get committee => 'Bureau';

  @override
  String get tontineCommittee => 'Bureau de la tontine';

  @override
  String get notAssigned => 'Non attribué';

  @override
  String get totalMembers => 'Total membres';

  @override
  String get placesLeft => 'Places restantes';

  @override
  String get noUsername => 'Pas de nom d\'utilisateur';

  @override
  String get noPhoneNumber => 'Pas de numéro de téléphone';

  @override
  String get shareTheInvitation => 'Partager l\'invitation';

  @override
  String get addAMember => 'Ajouter un membre';

  @override
  String get newMember => 'Nouveau membre';

  @override
  String get aNewMemberHasBeenAddedTo =>
      'Un nouveau membre a été ajouté à la tontine';

  @override
  String get memberAdded => 'Membre ajouté avec succès';

  @override
  String get memberAddedButTheirRoleWasNot =>
      'Membre ajouté, mais son rôle n\'a pas été enregistré';

  @override
  String get unableToAddTheMember => 'Erreur lors de l\'ajout du membre';

  @override
  String manageSRoles(Object firstname) {
    return 'Gérer les rôles de $firstname';
  }

  @override
  String heldBy(Object username) {
    return 'Occupé par $username';
  }

  @override
  String get alreadyAssignedTickingItTransfersItTo =>
      'Déjà attribué — le cocher le transfère à ce membre';

  @override
  String get thereMustBeAtLeastOnePresident =>
      'Il doit y avoir au moins un président';

  @override
  String get aMemberMustHaveAtLeastOne =>
      'Un membre doit avoir au moins un rôle';

  @override
  String get rolesUpdated => 'Rôles mis à jour avec succès';

  @override
  String get confirmation => 'Confirmation';

  @override
  String doYouReallyWantToRemove(Object firstname, Object lastname) {
    return 'Voulez-vous vraiment supprimer $firstname $lastname ?';
  }

  @override
  String get memberRemoved => 'Membre supprimé';

  @override
  String get aMemberHasBeenRemovedFromThe =>
      'Un membre a été retiré de la tontine';

  @override
  String get memberRemovedSuccessfully => 'Membre supprimé avec succès';

  @override
  String text1DownloadTheTontineApp(Object downloadLink) {
    return '1. Téléchargez l\'application Tontine : $downloadLink';
  }

  @override
  String get text1DownloadTheTontineApp2 =>
      '1. Téléchargez l\'application Tontine';

  @override
  String invitationToJoinTheTontineHelloYou(
    Object title,
    Object title2,
    Object step1,
    Object title3,
    Object members,
    Object systemType,
  ) {
    return '🏦 *Invitation à rejoindre la tontine \"$title\"*\n\nBonjour ! Vous êtes invité(e) à rejoindre notre tontine \"$title2\".\n\n📱 *Pour vous connecter :*\n$step1\n2. Utilisez les identifiants temporaires communiqués par le président\n3. Changez votre mot de passe dès la première connexion\n\n🔐 *IMPORTANT - Sécurité :*\n⚠️ *Changez votre mot de passe dès votre première connexion !*\n• Allez dans \"Mon compte\" → \"Modifier le mot de passe\"\n• Choisissez un mot de passe fort (8+ caractères, majuscules, chiffres)\n• Ne partagez jamais vos identifiants\n\n💰 *Détails de la tontine :*\n• Nom : $title3\n• Membres actuels : $members\n• Système : $systemType\n\nRejoignez-nous pour participer à cette aventure financière collective ! 🚀\n\n---\n*Message envoyé depuis l\'application Thoua*\n';
  }

  @override
  String get invitationToJoinTheTontine => 'Invitation à rejoindre la tontine';

  @override
  String downloadTheTontineApp(Object downloadLink) {
    return '• Téléchargez l\'application Tontine : $downloadLink';
  }

  @override
  String get downloadTheTontineApp2 => '• Téléchargez l\'application Tontine';

  @override
  String personalInvitationTontineHelloYouAreInvited(
    Object title,
    Object firstname,
    Object lastname,
    Object title2,
    Object username,
    Object downloadLine,
    Object title3,
    Object members,
    Object systemType,
  ) {
    return '🏦 *Invitation personnelle - Tontine \"$title\"*\n\nBonjour $firstname $lastname !\n\nVous êtes invité(e) à rejoindre notre tontine \"$title2\".\n\n📱 *Vos identifiants de connexion :*\n   👤 *Nom d\'utilisateur :* $username\n   🔑 *Mot de passe temporaire :* celui communiqué lors de votre inscription\n   (sinon utilisez « Mot de passe oublié » dans l\'app)\n\n🔐 *IMPORTANT - Sécurité :*\n⚠️ *Changez votre mot de passe dès votre première connexion !*\n$downloadLine\n• Connectez-vous avec les identifiants ci-dessus\n• Allez dans \"Mon compte\" → \"Modifier le mot de passe\"\n• Choisissez un mot de passe fort (8+ caractères, majuscules, chiffres)\n\n💰 *Détails de la tontine :*\n• Nom : $title3\n• Membres actuels : $members\n• Système : $systemType\n\nBienvenue dans notre tontine ! 🚀\n\n---\n*Message envoyé depuis l\'application Thoua*\n';
  }

  @override
  String get chooseHowToShare => 'Choisissez comment partager :';

  @override
  String get whatsapp => 'WhatsApp';

  @override
  String get otherApps => 'Autres applications';

  @override
  String get deleteMyAccount => 'Supprimer mon compte';

  @override
  String get yourAccountHasBeenDeleted => 'Votre compte a été supprimé.';

  @override
  String get enterYourPassword => 'Saisissez votre mot de passe';

  @override
  String get wrongPassword => 'Mot de passe incorrect';

  @override
  String get unableToDeleteTryAgainLater =>
      'Suppression impossible. Réessayez plus tard.';

  @override
  String get deleteMyAccount2 => 'Supprimer mon compte ?';

  @override
  String thisActionIsPermanentYourNameContact(Object contributions) {
    return 'Cette action est définitive. Votre nom, vos coordonnées et votre accès seront effacés.\n\n$contributions resteront dans les comptes de la tontine sous le nom « Ancien membre ».\n\nSi vous êtes le seul président, la présidence passera à un autre membre du bureau, ou à défaut au plus ancien membre.';
  }

  @override
  String get yourContributionsAndLoans => 'Vos cotisations et vos prêts';

  @override
  String get yourContributionsAndTheOtherAmountsAlready =>
      'Vos cotisations et les autres montants déjà enregistrés';

  @override
  String get deleting => 'Suppression…';

  @override
  String get notifications => 'Notifications';

  @override
  String get noNotifications => 'Aucune notification';

  @override
  String get newReport => 'Nouveau rapport';

  @override
  String get title => 'Titre';

  @override
  String get titleIsRequired => 'Le titre est requis';

  @override
  String get content => 'Contenu';

  @override
  String get enterTheReportContent => 'Saisissez le contenu du rapport...';

  @override
  String get reportSaved => 'Rapport créé avec succès';

  @override
  String get unableToCreateTheReport =>
      'Erreur lors de la création du rapport.';

  @override
  String get saveTheReport => 'Enregistrer le rapport';

  @override
  String get attachment => 'Pièce jointe';

  @override
  String get noFileSelected => 'Aucun fichier sélectionné';

  @override
  String get choose => 'Choisir';

  @override
  String get unableToSelectTheFile => 'Erreur lors de la sélection du fichier';

  @override
  String get reportsPenalties => 'Rapports et sanctions';

  @override
  String get penalties => 'Sanctions';

  @override
  String get noReports => 'Aucun rapport';

  @override
  String get thereIsNoMeetingReportYetOnly =>
      'Il n\'y a pas encore de rapport de réunion.\nSeuls les membres du bureau peuvent créer des rapports.';

  @override
  String get createAReport => 'Créer un rapport';

  @override
  String get noPenalties => 'Aucune sanction';

  @override
  String get thereIsNoPenaltyRecordedYetOnly =>
      'Il n\'y a pas encore de sanction enregistrée.\nSeuls les membres du bureau peuvent créer des sanctions.';

  @override
  String get createAPenalty => 'Créer une sanction';

  @override
  String get newPenalty => 'Nouvelle sanction';

  @override
  String get penaltyType => 'Type de sanction';

  @override
  String get descriptionIsRequired => 'La description est requise';

  @override
  String get penaltySaved => 'Sanction créée avec succès';

  @override
  String get creationFailed => 'Erreur lors de la création';

  @override
  String get create => 'Créer';

  @override
  String get download => 'Télécharger';

  @override
  String get deleteThePenalty => 'Supprimer la sanction';

  @override
  String get deletionConfirmation => 'Confirmation de suppression';

  @override
  String get areYouSureYouWantToDelete =>
      'Êtes-vous sûr de vouloir supprimer cette sanction ?';

  @override
  String get penaltyToDelete => 'Sanction à supprimer :';

  @override
  String member3(Object firstname, Object lastname) {
    return '• Membre : $firstname $lastname';
  }

  @override
  String type2(Object getSanctionTypeName) {
    return '• Type : $getSanctionTypeName';
  }

  @override
  String description2(Object description) {
    return '• Description : $description';
  }

  @override
  String date2(Object date) {
    return '• Date : $date';
  }

  @override
  String get deleting2 => 'Suppression en cours...';

  @override
  String get penaltyDeleted => 'Sanction supprimée avec succès';

  @override
  String deletionFailed3(Object error) {
    return 'Erreur lors de la suppression : $error';
  }

  @override
  String get downloadComplete => 'Téléchargement réussi';

  @override
  String get downloadFailed => 'Erreur lors du téléchargement';

  @override
  String get openTheFile => 'Ouvrir';

  @override
  String get saveOnThePhone => 'Enregistrer sur le téléphone';

  @override
  String get shareTheFile => 'Partager';

  @override
  String get fileSaved => 'Fichier enregistré';

  @override
  String get noAppToOpenTheFile =>
      'Aucune application n\'a pu ouvrir ce fichier. Enregistrez-le ou partagez-le.';

  @override
  String get downloadFailedTryAgain =>
      'Téléchargement impossible. Vérifiez votre connexion, puis réessayez.';

  @override
  String get chooseTheLanguage => 'Choisir la langue';

  @override
  String get selectYourPreferredLanguage =>
      'Sélectionnez votre langue préférée';

  @override
  String unableToCreateTheEventHttp(Object statusCode) {
    return 'Échec de la création de l\'événement (HTTP $statusCode)';
  }

  @override
  String get somethingWentWrongPleaseTryAgain =>
      'L\'opération a échoué. Réessayez.';

  @override
  String get invalidToken => 'Token invalide';

  @override
  String unableToUpdateTheProfile(Object statusCode) {
    return 'Erreur lors de la mise à jour du profil ($statusCode)';
  }

  @override
  String unableToDeleteTheAccount(Object statusCode) {
    return 'Erreur lors de la suppression du compte ($statusCode)';
  }

  @override
  String get unableToUpdateTheRoles =>
      'Erreur lors de la mise à jour des rôles';

  @override
  String get unableToChangeThePassword =>
      'Erreur lors du changement de mot de passe';

  @override
  String get ifAnAccountExistsForThisUsername =>
      'Si un compte existe pour cet identifiant, un email de réinitialisation a été envoyé.';

  @override
  String resetRequestFailed(Object errorBody) {
    return 'Erreur lors de la demande de réinitialisation: $errorBody';
  }

  @override
  String resetFailed(Object errorBody) {
    return 'Erreur lors de la réinitialisation: $errorBody';
  }

  @override
  String get unableToCreateTheTontine =>
      'Erreur lors de la création de la tontine.';

  @override
  String get unableToUpdateTheTontine =>
      'Erreur lors de la mise à jour de la tontine.';

  @override
  String get aMember => 'Un membre';

  @override
  String get onlyCommitteeMembersCanDeleteAPenalty =>
      'Seuls les membres du bureau peuvent supprimer une sanction';

  @override
  String unableToLoadThePayments(Object statusCode) {
    return 'Chargement des versements impossible ($statusCode)';
  }

  @override
  String get onlyThePresidentCanChangeMembersRoles =>
      'Seul le président peut modifier les rôles des membres.';

  @override
  String get unableToUpdateTheRoles2 =>
      'Erreur lors de la mise à jour des rôles.';

  @override
  String get onlyThePresidentCanCloseTheTontine =>
      'Seul le président peut clôturer la tontine.';

  @override
  String get unableToCloseTheTontine =>
      'Erreur lors de la clôture de la tontine.';

  @override
  String get unexpectedResponseFormatForTheSummary =>
      'Format de réponse inattendu pour le récapitulatif';

  @override
  String get unableToLoadTheClosingSummary =>
      'Impossible de charger le récapitulatif de clôture.';

  @override
  String get onlyThePresidentCanRestartTheTontine =>
      'Seul le président peut redémarrer la tontine.';

  @override
  String get unableToRestartTheTontine =>
      'Erreur lors du redémarrage de la tontine.';

  @override
  String get searchForAnExistingUser => 'Rechercher un utilisateur existant';

  @override
  String get usersUsername => 'Pseudo d\'utilisateur';

  @override
  String get enterTheUsername => 'Entrez le pseudo d\'utilisateur';

  @override
  String get userNotFound => 'Utilisateur non trouvé';

  @override
  String get password2 => 'Mot de passe*';

  @override
  String get thePasswordMustContainAtLeast82 =>
      'Le mot de passe doit contenir au moins 8 caractères';

  @override
  String get firstName2 => 'Prénom*';

  @override
  String get lastName2 => 'Nom*';

  @override
  String get phone2 => 'Téléphone*';

  @override
  String get addTheMember => 'Ajouter le membre';

  @override
  String get createAndAdd => 'Créer et ajouter';

  @override
  String get rolesOptional => 'Rôles (optionnel)';

  @override
  String get taken => 'Occupé';

  @override
  String defaultLabel(Object value) {
    return 'Par défaut : $value';
  }

  @override
  String get searchForAUserFirst => 'Recherchez d\'abord un utilisateur';

  @override
  String get aUserWithThisNameAlreadyExists =>
      'Un utilisateur avec ce nom existe déjà';

  @override
  String get unableToCheckTheUser =>
      'Erreur lors de la vérification de l\'utilisateur';

  @override
  String get addMembers => 'Ajouter des membres';

  @override
  String membersMissingToCompleteTheTontine(int remainingMembers) {
    String _temp0 = intl.Intl.pluralLogic(
      remainingMembers,
      locale: localeName,
      other: 'Il manque $remainingMembers membres pour compléter la tontine',
      one: 'Il manque 1 membre pour compléter la tontine',
    );
    return '$_temp0';
  }

  @override
  String get currentMembers => 'Membres actuels';

  @override
  String get continueToTheDashboard => 'Continuer vers le tableau de bord';

  @override
  String get closingSummary => 'Récapitulatif de clôture';

  @override
  String get unableToLoadTheSummary => 'Impossible de charger le récapitulatif';

  @override
  String get remainingBalance => 'Reliquat restant';

  @override
  String get noSharesCalculated => 'Aucune part calculée';

  @override
  String get temporarySignInDetails => 'Identifiants temporaires';

  @override
  String get giveTheseDetailsToTheMemberIn =>
      'Communiquez ces identifiants au membre de façon sécurisée. Ils ne seront plus réaffichés.';

  @override
  String user(Object username) {
    return 'Utilisateur : $username';
  }

  @override
  String password3(Object password) {
    return 'Mot de passe : $password';
  }

  @override
  String userPassword(Object username, Object password) {
    return 'Utilisateur : $username\nMot de passe : $password';
  }

  @override
  String get signInDetailsCopied => 'Identifiants copiés';

  @override
  String get copy => 'Copier';

  @override
  String get unableToLoadTheTontines =>
      'Erreur lors du chargement des tontines';

  @override
  String get newTontine => 'Nouvelle tontine';

  @override
  String get generalInformation => 'Informations générales';

  @override
  String get tontineName => 'Nom de la tontine*';

  @override
  String get aTontineWithThisNameAlreadyExists =>
      'Une tontine avec ce nom existe déjà';

  @override
  String get loanSettings => 'Configuration des prêts';

  @override
  String get loanRate => 'Taux de prêt (%)*';

  @override
  String get loanDurationDays => 'Durée de prêt (jours)*';

  @override
  String get minimumLoanAmount => 'Montant minimum de prêt*';

  @override
  String get generalSettings => 'Configuration générale';

  @override
  String get maximumNumberOfMembers => 'Nombre maximum de membres*';

  @override
  String get numberOfPeoplePerPayout => 'Nombre de personnes par mouvement*';

  @override
  String get period => 'Période*';

  @override
  String get tontineType => 'Type de mouvement*';

  @override
  String get currency2 => 'Devise*';

  @override
  String get createTheTontine => 'Créer la tontine';

  @override
  String get pleaseEnterAValidNumber => 'Veuillez entrer un nombre valide';

  @override
  String get pleaseEnterAWholeNumber => 'Veuillez entrer un nombre entier';

  @override
  String get userProfileUnavailableSignInAgainThen =>
      'Profil utilisateur indisponible. Reconnectez-vous puis réessayez.';

  @override
  String get selectATontine => 'Sélectionner une tontine';

  @override
  String get welcome => 'Bienvenue !';

  @override
  String get youDoNotHaveATontineYet =>
      'Vous n\'avez pas encore de tontine. Créez votre première tontine en cliquant sur le bouton + ci-dessous.';

  @override
  String get createATontine => 'Créer une tontine';

  @override
  String balance(Object amount) {
    return 'Solde: $amount';
  }

  @override
  String get readOnly => 'Consultation seule';

  @override
  String get rateRanges => 'Plages de taux';

  @override
  String get noRateRangeSet => 'Aucune plage de taux configurée';

  @override
  String rate(Object rate) {
    return 'Taux: $rate%';
  }

  @override
  String get newRateRange => 'Nouvelle plage de taux';

  @override
  String get minimumAmount => 'Montant minimum';

  @override
  String get maximumAmount => 'Montant maximum';

  @override
  String get rate2 => 'Taux (%)';

  @override
  String get add => 'Ajouter';

  @override
  String get shareOrder => 'Ordre des parts';

  @override
  String get addAShare => 'Ajouter une part';

  @override
  String get selectTheOrder => 'Sélectionnez l\'ordre';

  @override
  String order(Object value) {
    return 'Ordre $value';
  }

  @override
  String get pleaseSelectAnOrder => 'Veuillez sélectionner un ordre';

  @override
  String get pleaseSelectAMember => 'Veuillez sélectionner un membre';

  @override
  String get payoutDate => 'Date de passage';

  @override
  String get selectADate => 'Sélectionner une date';

  @override
  String get pleaseSelectADate => 'Veuillez sélectionner une date';

  @override
  String get shareAddedSuccessfully => 'Part ajoutée avec succès';

  @override
  String get unableToAddTheShare => 'Erreur lors de l\'ajout de la part';

  @override
  String get goBackToYourListOfTontines =>
      'Retournez à la liste de vos tontines pour en ouvrir une autre. Vos données ne sont pas supprimées.';

  @override
  String get chooseAnotherTontine => 'Choisir une autre tontine';

  @override
  String get closeTheTontine => 'Clôturer la tontine';

  @override
  String get closingMakesTheTontineReadOnlyNo =>
      'La clôture fige la tontine en lecture seule : plus de versements, événements ou modifications. Vous pourrez consulter l’historique et redémarrer une nouvelle tontine avec les mêmes membres.';

  @override
  String get closeTheTontine2 => 'Clôturer la tontine ?';

  @override
  String willBecomeReadOnly(Object title) {
    return '« $title » passera en consultation seule.';
  }

  @override
  String get noChangesWillBePossibleTheHistory =>
      '• Aucune modification ne sera possible\n• L’historique reste accessible\n• Vous pourrez redémarrer une nouvelle tontine depuis les paramètres\n• Un rapport de clôture sera créé dans « Rapports »';

  @override
  String get close => 'Clôturer';

  @override
  String get closing => 'Clôture en cours...';

  @override
  String get tontineClosedReadOnly => 'Tontine clôturée — consultation seule';

  @override
  String get tontineClosedReportReady =>
      'Tontine clôturée. Le rapport de clôture est dans « Rapports ».';

  @override
  String get beforeTheStart => 'Avant le départ';

  @override
  String get beforeTheStartExplanation =>
      'Gardez la trace de l’argent rendu avant le début de cette tontine, même à des personnes qui n’en font plus partie. Cela ne change ni le solde ni les parts.';

  @override
  String get totalBeforeWithdrawals => 'Total avant les retraits';

  @override
  String withdrawalOf(Object name) {
    return 'Retrait : $name';
  }

  @override
  String get startingAmount => 'Départ';

  @override
  String get withdrawnBy => 'Retrait de';

  @override
  String get removeThisWithdrawal => 'Enlever ce retrait';

  @override
  String get addAWithdrawal => 'Ajouter un retrait';

  @override
  String get withdrawalsExceedTotal => 'Les retraits dépassent le total.';

  @override
  String get eraseThisHistory => 'Effacer cet historique';

  @override
  String get changesSaved => 'Modifications enregistrées';

  @override
  String get openTheReports => 'Ouvrir les rapports';

  @override
  String get restartTheTontine => 'Redémarrer la tontine';

  @override
  String get createANewTontineFromThisOne =>
      'Créez une nouvelle tontine à partir de celle-ci, avec les mêmes membres. Optionnellement, reportez le reliquat en caisse.';

  @override
  String get restart => 'Redémarrer';

  @override
  String continued(Object title) {
    return '$title (suite)';
  }

  @override
  String get nameOfTheNewTontine => 'Nom de la nouvelle tontine';

  @override
  String get carryOverTheRemainingBalance => 'Reporter le reliquat en caisse';

  @override
  String get theRemainingBalanceWillBeMovedTo =>
      'Le solde restant sera transféré vers la nouvelle tontine';

  @override
  String get creationInProgress => 'Création en cours...';

  @override
  String newTontineCreated(Object title) {
    return 'Nouvelle tontine « $title » créée';
  }

  @override
  String get dangerousActions => 'Actions dangereuses';

  @override
  String get deactivateTheTontine => 'Désactiver la tontine';

  @override
  String get deactivationHidesTheTontine =>
      'La tontine disparaîtra de l\'application pour tous les membres. Rien n\'est effacé : les versements, les rapports et l\'historique sont conservés.';

  @override
  String get deactivationConfirmation => 'Désactiver la tontine ?';

  @override
  String get deactivationCannotBeUndoneInTheApp =>
      'Aucun membre ne pourra plus l\'ouvrir, et vous ne pourrez pas la réactiver vous-même dans l\'application.';

  @override
  String get deactivate => 'Désactiver';

  @override
  String get deactivating => 'Désactivation en cours...';

  @override
  String get tontineDeactivated => 'Tontine désactivée';

  @override
  String get unableToDeactivateTheTontine =>
      'Impossible de désactiver la tontine';

  @override
  String get onlyThePresidentCanDeactivateTheTontine =>
      'Seul le président peut désactiver la tontine';

  @override
  String get tontineSettings => 'Paramètres de la tontine';

  @override
  String get lendingSettings => 'Paramètres des prêts';

  @override
  String get money => 'Monnaie';

  @override
  String get tontineCurrency => 'Monnaie de la tontine: ';

  @override
  String get defaultInterestRate => 'Taux d\'intérêt par défaut (%)';

  @override
  String get pleaseEnterAValidRate => 'Veuillez entrer un taux valide';

  @override
  String get defaultDurationDays => 'Durée par défaut (jours)';

  @override
  String get pleaseEnterAValidDuration => 'Veuillez entrer une durée valide';

  @override
  String get minimumLoanAmount2 => 'Montant minimum de prêt';

  @override
  String get pleaseEnterAValidAmount => 'Veuillez entrer un montant valide';

  @override
  String get frequency => 'Périodicité';

  @override
  String get numberOfPeoplePerPayout2 => 'Nombre de personnes par mouvement';

  @override
  String get maximumNumberOfMembers2 => 'Nombre maximum de membres';

  @override
  String theMaximumCannotBeLowerThanThe(Object currentMemberCount) {
    return 'Le nombre maximum ne peut pas être inférieur au nombre de membres actuels ($currentMemberCount)';
  }

  @override
  String get settingsUpdated => 'Paramètres mis à jour avec succès';

  @override
  String get saveTheSettings => 'Enregistrer les paramètres';

  @override
  String get tontineNotifications => 'Tontine Notifications';

  @override
  String get notificationsAboutTontineEvents =>
      'Notifications pour les événements de la tontine';

  @override
  String madeAPaymentOf(Object memberName, Object amount, Object currency) {
    return '$memberName a effectué un versement de $amount $currency';
  }

  @override
  String tontine(Object tontineName) {
    return 'Tontine: $tontineName';
  }

  @override
  String get yourPaymentIsApproved => 'Versement validé';

  @override
  String yourPaymentOfHasBeenApproved(Object amount, Object currency) {
    return 'Votre versement de $amount $currency a été validé';
  }

  @override
  String requestedALoanOf(Object memberName, Object amount, Object currency) {
    return '$memberName a demandé un prêt de $amount $currency';
  }

  @override
  String get newLoanRequest => 'Nouvelle demande de prêt';

  @override
  String get yourLoanIsApproved => 'Prêt approuvé';

  @override
  String yourLoanRequestOfHasBeenApproved(Object amount, Object currency) {
    return 'Votre demande de prêt de $amount $currency a été approuvée';
  }

  @override
  String get loanRejected => 'Prêt rejeté';

  @override
  String yourLoanRequestOfHasBeenRejected(
    Object amount,
    Object currency,
    Object reason,
  ) {
    return 'Votre demande de prêt de $amount $currency a été rejetée$reason';
  }

  @override
  String get aNewMember => 'Un nouveau membre';

  @override
  String joined(Object memberName, Object tontine) {
    return '$memberName a rejoint$tontine';
  }

  @override
  String get theTontine => ' la tontine';

  @override
  String aNewReportHasBeenCreated2(Object title) {
    return 'Un nouveau rapport \"$title\" a été créé';
  }

  @override
  String aPenaltyHasBeenGivenTo(Object memberName, Object reason) {
    return 'Une sanction a été appliquée à $memberName$reason';
  }

  @override
  String get shareAdded => 'Part ajoutée';

  @override
  String aShareHasBeenAssignedTo(Object value, Object memberName) {
    return 'Une part$value a été assignée à $memberName';
  }

  @override
  String order2(Object value) {
    return ' (ordre $value)';
  }

  @override
  String get paymentReminder => 'Rappel de versement';

  @override
  String beneficiary2(Object beneficiaryName) {
    return 'Bénéficiaire: $beneficiaryName';
  }

  @override
  String membersLate(int missingCount) {
    String _temp0 = intl.Intl.pluralLogic(
      missingCount,
      locale: localeName,
      other: '$missingCount membres en retard',
      one: '1 membre en retard',
    );
    return '$_temp0';
  }

  @override
  String get pleaseBringYourPaymentUpToDate =>
      'Merci de régulariser votre versement.';

  @override
  String get january => 'Janvier';

  @override
  String get february => 'Février';

  @override
  String get march => 'Mars';

  @override
  String get april => 'Avril';

  @override
  String get may => 'Mai';

  @override
  String get june => 'Juin';

  @override
  String get july => 'Juillet';

  @override
  String get august => 'Août';

  @override
  String get september => 'Septembre';

  @override
  String get october => 'Octobre';

  @override
  String get november => 'Novembre';

  @override
  String get december => 'Décembre';

  @override
  String pageAvailableAt(Object privacyPolicy) {
    return 'Page disponible sur $privacyPolicy';
  }

  @override
  String get pleaseEnterAnAmount => 'Veuillez entrer un montant';

  @override
  String get invalidAmountPositiveNumberRequired =>
      'Montant invalide (nombre positif requis)';

  @override
  String get invalidAmountPositiveWholeNumberRequired =>
      'Montant invalide (entier positif requis)';

  @override
  String get transactionsOverTheYear => 'Répartition annuelle des mouvements';

  @override
  String get moneyIn => 'Entrées';

  @override
  String get moneyOut => 'Sorties';

  @override
  String monthlyTarget(Object amount) {
    return 'Objectif mensuel: $amount';
  }

  @override
  String get current => 'Actuel';

  @override
  String get noPayoutOrder => 'Aucun ordre de passage';

  @override
  String get addAShareToSetWhoReceives =>
      'Ajoutez une part pour définir qui reçoit le pot et quand.';

  @override
  String get payoutCalendar => 'Calendrier des passages';

  @override
  String shares(int displayParts) {
    String _temp0 = intl.Intl.pluralLogic(
      displayParts,
      locale: localeName,
      other: '$displayParts parts',
      one: '1 part',
      zero: '0 part',
    );
    return '$_temp0';
  }

  @override
  String get eachLineShowsWhoReceivesThePot =>
      'Chaque ligne indique qui reçoit le pot et à quelle date.';

  @override
  String get dateNotSet => 'Date non définie';

  @override
  String get done => 'Passé';

  @override
  String get signOut3 => 'Se déconnecter ?';

  @override
  String get youWillNeedYourPasswordToCome =>
      'Vous devrez saisir votre mot de passe pour revenir.';

  @override
  String get bank => 'Banque';

  @override
  String get account => 'Compte';

  @override
  String get tontine2 => 'Tontine';

  @override
  String get recentTransactions => 'Mouvements récents';

  @override
  String get shareCalendar => 'Calendrier des parts';

  @override
  String payoutOn(Object date) {
    return 'Passage le $date';
  }

  @override
  String get language => 'Langue';

  @override
  String get usernameExample => 'prenom.nom';

  @override
  String get searchByName => 'Nom';

  @override
  String get home => 'Accueil';

  @override
  String get cashBalance => 'Solde de la caisse';

  @override
  String get detail => 'Détail';

  @override
  String myContributionOfMonth(Object period) {
    return 'Ma cotisation $period';
  }

  @override
  String get myContributionThisWeek => 'Ma cotisation de la semaine';

  @override
  String get myContributionToday => 'Ma cotisation du jour';

  @override
  String groupInMonth(Object month) {
    return 'Le groupe en $month';
  }

  @override
  String get groupThisWeek => 'Le groupe cette semaine';

  @override
  String get groupToday => 'Le groupe aujourd’hui';

  @override
  String get contributionPaid => 'Payée';

  @override
  String get contributionToApprove => 'À valider';

  @override
  String get contributionToPay => 'À payer';

  @override
  String get contributionLate => 'Retard';

  @override
  String get contributionUpToDate => 'À jour';

  @override
  String get includedInYourPayout => 'Comprise dans votre pot';

  @override
  String amountPaidOn(Object amount, Object date) {
    return '$amount versés le $date';
  }

  @override
  String amountAwaitingApproval(Object amount) {
    return '$amount en attente de validation';
  }

  @override
  String amountDueOn(Object amount, Object date) {
    return '$amount attendus le $date';
  }

  @override
  String amountDue(Object amount) {
    return '$amount attendus';
  }

  @override
  String amountLeftOf(Object amount, Object total) {
    return 'Reste $amount sur $total';
  }

  @override
  String dueOnDate(Object date) {
    return 'Attendue le $date';
  }

  @override
  String get noPaymentYet => 'Aucun versement pour l’instant';

  @override
  String fundLeftToPay(Object amount) {
    return 'Fonds : $amount à verser';
  }

  @override
  String get declareMyPayment => 'Déclarer mon versement';

  @override
  String upToDateOutOf(int done, int total) {
    return '$done à jour sur $total';
  }

  @override
  String waitingFor(Object names) {
    return 'En attente : $names';
  }

  @override
  String toApproveList(Object names) {
    return 'À valider : $names';
  }

  @override
  String get youInList => 'vous';

  @override
  String get youAlone => 'Vous';

  @override
  String namesAndOthers(int count, Object names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count autres',
      one: '1 autre',
    );
    return '$names et $_temp0';
  }

  @override
  String get seeAll => 'Voir tout';

  @override
  String receivesThePotOn(Object date) {
    return 'Reçoit le pot le $date';
  }

  @override
  String youReceiveThePotOn(Object date) {
    return 'Vous recevez le pot le $date';
  }

  @override
  String shareThePotOn(Object date) {
    return 'Se partagent le pot le $date';
  }

  @override
  String nextOn(Object date) {
    return 'Suivant, le $date';
  }

  @override
  String get unableToLoadContributions =>
      'Impossible de charger les cotisations. Vérifiez votre connexion.';

  @override
  String get unableToLoadShares =>
      'Impossible de charger les parts. Vérifiez votre connexion.';

  @override
  String get addPayment => 'Versement';

  @override
  String get paymentsPlural => 'Versements';

  @override
  String get repaymentsPlural => 'Remboursements';

  @override
  String get othersPlural => 'Autres';

  @override
  String paymentsToApprove(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count versements à valider',
      one: '1 versement à valider',
    );
    return '$_temp0';
  }

  @override
  String get review => 'Vérifier';

  @override
  String get search => 'Rechercher';

  @override
  String unreadNotifications(int count) {
    return 'Notifications, $count non lues';
  }

  @override
  String get yearTab => 'Année';

  @override
  String includingFund(Object amount) {
    return 'dont $amount de fonds';
  }

  @override
  String contributionAndFund(Object contribution, Object fund) {
    return '$contribution de cotisation + $fund de fonds';
  }

  @override
  String get contributionAndFundTitle => 'Cotisation et fonds';

  @override
  String get contributionPerShare => 'Cotisation par part';

  @override
  String get enableTheFund => 'Activer le fonds';

  @override
  String get theFundIsTakenFromEachPayment =>
      'Il est retiré du versement des membres, une fois par période.';

  @override
  String get fundPerShare => 'Fonds par part';

  @override
  String eachSharePays(Object detail, Object total) {
    return 'Chaque part verse $total : $detail.';
  }

  @override
  String get contributionReminders => 'Rappels de cotisation';

  @override
  String get remindMembersToPay => 'Rappeler aux membres de cotiser';

  @override
  String get reminderExplanation =>
      'Chaque membre est prévenu sur son téléphone avant la date de passage, puis le lendemain s’il manque son versement. Le bénéficiaire du pot n’est pas relancé.';

  @override
  String get firstReminder => 'Premier rappel';

  @override
  String get reminderSameDay => 'Le jour même';

  @override
  String reminderDaysBefore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours avant',
      one: '1 jour avant',
    );
    return '$_temp0';
  }

  @override
  String reminderDueOn(Object date) {
    return 'Votre cotisation est attendue le $date.';
  }

  @override
  String reminderAmountDueOn(Object amount, Object date) {
    return 'Votre cotisation de $amount est attendue le $date.';
  }

  @override
  String reminderLate(Object date) {
    return 'La date du $date est passée. Si ce n’est pas déjà fait, pensez à verser votre cotisation.';
  }

  @override
  String get potHandover => 'Remise du pot';

  @override
  String get recordPotHandover => 'Noter les remises du pot';

  @override
  String get potHandoverExplanation =>
      'Le trésorier note chaque pot remis : son montant est retiré du solde de la caisse et le bénéficiaire peut confirmer l’avoir reçu.';

  @override
  String get recordHandover => 'Noter la remise';

  @override
  String potHandedTo(Object name) {
    return 'Pot remis à $name';
  }

  @override
  String handedOverOn(Object date) {
    return 'Remis le $date';
  }

  @override
  String ownContributionDeducted(Object amount) {
    return 'Sa cotisation non versée ($amount) est déjà déduite.';
  }

  @override
  String balanceAfterHandover(Object amount) {
    return 'Solde de la caisse après la remise : $amount';
  }

  @override
  String get onlyPotsStillInBalance =>
      'Notez seulement un pot qui n’a pas encore été retiré du solde.';

  @override
  String get potExceedsBalance => 'Le pot dépasse le solde de la caisse.';

  @override
  String didYouReceiveThePot(Object amount) {
    return 'Avez-vous reçu le pot de $amount ?';
  }

  @override
  String get confirmReceipt => 'Confirmer la réception';

  @override
  String get receiptConfirmed => 'Réception confirmée';

  @override
  String get awaitingConfirmation => 'À confirmer';

  @override
  String get cancelHandover => 'Annuler la remise';

  @override
  String cancelHandoverQuestion(Object amount, Object name) {
    return 'Annuler la remise de $amount à $name ? Le montant reviendra dans le solde.';
  }

  @override
  String get keep => 'Garder';

  @override
  String get unpaidContribution => 'Cotisation impayée';

  @override
  String get repeatedLateness => 'Retards répétés';

  @override
  String get repeatedAbsences => 'Absences répétées';

  @override
  String get rulesNotFollowed => 'Non-respect des règles';

  @override
  String get reportReason => 'Motif';

  @override
  String get chooseAReason => 'Choisissez un motif';

  @override
  String get reportExplanation => 'Explication';

  @override
  String get explainTheReason => 'Expliquez le motif';

  @override
  String get reportsVisibleToCommitteeOnly =>
      'Visible du bureau de cette tontine seulement. Restez aux faits.';

  @override
  String get memberReportSaved => 'Signalement enregistré';

  @override
  String get reportMember => 'Signaler au bureau';

  @override
  String reportMemberNamed(Object name) {
    return 'Signaler $name au bureau';
  }

  @override
  String get saveReport => 'Enregistrer le signalement';

  @override
  String get memberReports => 'Membres signalés';

  @override
  String get noMemberReports => 'Aucun signalement en cours.';

  @override
  String reportedByOn(Object name, Object date) {
    return 'Signalé par $name, $date';
  }

  @override
  String get removedFromTheTontine => 'Exclu de la tontine';

  @override
  String get withdrawReport => 'Retirer le signalement';

  @override
  String withdrawReportQuestion(Object name) {
    return 'Retirer ce signalement de $name ? Une trace reste conservée.';
  }

  @override
  String get reportAgain => 'Ajouter un signalement';

  @override
  String get reportAsProblematic => 'Signaler ce membre comme problématique';

  @override
  String reportCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count signalements',
      one: '$count signalement',
    );
    return '$_temp0';
  }

  @override
  String get reportsSharedNote =>
      'Le bureau et la personne signalée peuvent lire ce signalement. Après 7 jours et pendant un an, il compte aussi dans l’avertissement montré aux présidents qui veulent l’ajouter à une autre tontine, sans le motif. Restez aux faits, et retirez-le dès que le problème est réglé.';

  @override
  String contestedBy(Object name) {
    return 'Contesté : $name';
  }

  @override
  String get reportMaintained => 'Maintenu par le bureau';

  @override
  String get maintainReport => 'Maintenir le signalement';

  @override
  String memberReportedElsewhere(Object name) {
    return 'Attention au profil de $name';
  }

  @override
  String get warningNotVerified =>
      'Ces informations viennent du bureau d’une ou plusieurs tontines. Thoua ne les a pas vérifiées : parlez-en avec la personne avant de décider.';

  @override
  String get addAnyway => 'Ajouter quand même';

  @override
  String get doNotAdd => 'Ne pas ajouter';

  @override
  String get reportsAboutYou => 'Signalements vous concernant';

  @override
  String get contestationPending =>
      'Contesté : les autres tontines ne sont plus averties en attendant la réponse du bureau.';

  @override
  String reportSharedBetween(Object name, Object date) {
    return 'Compte dans l’avertissement aux autres tontines du $name au $date, sans le motif.';
  }

  @override
  String get contestReport => 'Contester';

  @override
  String get contestationNote =>
      'Le bureau lira votre explication. Vous pouvez contester une seule fois.';

  @override
  String get sendContestation => 'Envoyer';

  @override
  String get excludedElsewhere => 'Exclusion d’une tontine';

  @override
  String get sanctionedElsewhere => 'Sanction dans une tontine';

  @override
  String get savingsChallenge => 'Défi d’épargne';

  @override
  String get savingsChallengeIntro =>
      'Choisissez un montant et un rythme. Chacun met de côté chez soi, coche ses étapes et voit l’avancée de tous.';

  @override
  String get startAChallenge => 'Lancer un défi';

  @override
  String get startTheChallenge => 'Lancer le défi';

  @override
  String get challengeName => 'Nom du défi';

  @override
  String get challengeNameNeeded => 'Donnez un nom au défi';

  @override
  String get everyWeek => 'Chaque semaine';

  @override
  String get everyMonth => 'Chaque mois';

  @override
  String get firstWeekAmount => 'Montant de la première semaine';

  @override
  String get firstMonthAmount => 'Montant du premier mois';

  @override
  String get addedEachWeek => 'À ajouter chaque semaine';

  @override
  String get addedEachMonth => 'À ajouter chaque mois';

  @override
  String get zeroKeepsTheSameAmount => '0 pour garder toujours le même montant';

  @override
  String get numberOfWeeks => 'Nombre de semaines';

  @override
  String get numberOfMonths => 'Nombre de mois';

  @override
  String get between2And52 => 'Entre 2 et 52';

  @override
  String challengePreview(Object last, Object goal) {
    return 'Dernier montant : $last. Objectif de chacun : $goal.';
  }

  @override
  String get savingsStayWithMembers =>
      'L’argent reste chez chacun. Rien n’est ajouté au solde de la tontine.';

  @override
  String youSavedOf(Object saved, Object goal) {
    return 'Vous avez mis de côté $saved sur $goal';
  }

  @override
  String savingsParticipants(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count participants',
      one: '1 participant',
      zero: 'Aucun participant pour l’instant',
    );
    return '$_temp0';
  }

  @override
  String get challengeStopped => 'Arrêté';

  @override
  String get challengeFinished => 'Terminé';

  @override
  String startsOn(Object date) {
    return 'Commence le $date';
  }

  @override
  String weekOf(int step, int count) {
    return 'Semaine $step sur $count';
  }

  @override
  String monthOf(int step, int count) {
    return 'Mois $step sur $count';
  }

  @override
  String weekNumber(int step) {
    return 'Semaine $step';
  }

  @override
  String monthNumber(int step) {
    return 'Mois $step';
  }

  @override
  String fromDate(Object date) {
    return 'à partir du $date';
  }

  @override
  String get noChallengeYet => 'Aucun défi pour l’instant.';

  @override
  String sameEachWeek(Object amount) {
    return '$amount chaque semaine';
  }

  @override
  String sameEachMonth(Object amount) {
    return '$amount chaque mois';
  }

  @override
  String growsEachWeek(Object amount, Object more) {
    return '$amount la première semaine, puis $more de plus chaque semaine';
  }

  @override
  String growsEachMonth(Object amount, Object more) {
    return '$amount le premier mois, puis $more de plus chaque mois';
  }

  @override
  String goalForEach(Object goal) {
    return 'Objectif de chacun : $goal';
  }

  @override
  String get joinTheChallenge => 'Participer';

  @override
  String get joiningShowsYourProgress =>
      'Si vous participez, les membres de la tontine verront les étapes que vous cochez et le total correspondant.';

  @override
  String get leaveTheChallenge => 'Quitter le défi';

  @override
  String get leaveChallengeQuestion =>
      'Quitter le défi ? Vos étapes cochées seront effacées.';

  @override
  String get stopTheChallenge => 'Arrêter le défi';

  @override
  String get stopChallengeQuestion =>
      'Arrêter le défi pour tout le groupe ? L’avancée restera visible, mais plus personne ne pourra cocher.';

  @override
  String get mySavings => 'Mon épargne';

  @override
  String nextAmountOn(Object amount, Object date) {
    return 'Ensuite : $amount le $date';
  }

  @override
  String get everyonesProgress => 'L’avancée de tous';

  @override
  String savedInSteps(Object amount, int done, int count) {
    return '$amount (étapes cochées : $done sur $count)';
  }

  @override
  String get pastChallenges => 'Défis passés';

  @override
  String get savingsChallenges => 'Défis d’épargne';

  @override
  String get enableSavingsChallenges => 'Proposer des défis d’épargne';

  @override
  String get savingsChallengesExplanation =>
      'Le bureau lance un défi, chaque membre choisit d’y participer et coche ce qu’il a mis de côté. Le solde de la tontine ne change pas.';

  @override
  String get reportContent => 'Signaler ce contenu';

  @override
  String get whyReportThisContent => 'Pourquoi signaler ce contenu ?';

  @override
  String get reasonOffensive => 'Contenu offensant';

  @override
  String get reasonHarassment => 'Harcèlement';

  @override
  String get reasonFalse => 'Faux ou trompeur';

  @override
  String get reasonOther => 'Autre';

  @override
  String get reportMailSubject => 'Thoua : signaler un contenu';

  @override
  String reportMailBody(
    Object type,
    Object contentId,
    Object tontineId,
    Object reason,
  ) {
    return 'Type : $type\nContenu n° $contentId\nTontine n° $tontineId\nMotif : $reason\n\nPrécisions (facultatif) :\n';
  }

  @override
  String get hideThisMembersContent => 'Masquer les contenus de ce membre';

  @override
  String hideContentOf(Object name) {
    return 'Masquer les contenus de $name ?';
  }

  @override
  String get hideContentDetails =>
      'Vous ne verrez plus ses événements ni ses rapports sur cet appareil. Les versements et la caisse restent visibles.\n\nPour annuler : Compte, puis Membres masqués.';

  @override
  String get hide => 'Masquer';

  @override
  String contentHidden(Object name) {
    return 'Contenus de $name masqués';
  }

  @override
  String get hiddenMembers => 'Membres masqués';

  @override
  String get noHiddenMembers => 'Vous n\'avez masqué aucun membre.';

  @override
  String get closeWindow => 'Fermer';

  @override
  String get showAgain => 'Afficher';

  @override
  String get helpAndContact => 'Aide et contact';

  @override
  String get helpMailSubject => 'Thoua : aide';

  @override
  String get writeToUs => 'Nous écrire';

  @override
  String noMailAppWriteTo(Object address) {
    return 'Aucune application de messagerie n\'a pu s\'ouvrir. Écrivez-nous à $address.';
  }

  @override
  String get copyTheMessage => 'Copier le message';

  @override
  String get messageCopied => 'Message copié';

  @override
  String get meetingReport => 'Rapport de réunion';

  @override
  String get seriousReportsSharedNote =>
      'Seuls les faits graves comptent dans l’avertissement montré aux présidents d’autres tontines : impayé, non-respect des règles, suspension ou exclusion. Retirez le signalement dès que le problème est réglé.';

  @override
  String get anotherCommitteeMemberMustAnswer =>
      'Un autre membre du bureau doit répondre à cette contestation.';

  @override
  String get askThoua => 'Demander à Thoua de trancher';

  @override
  String get appealNote =>
      'Thoua lira votre explication et décidera. En attendant, les autres tontines ne sont plus averties. Vous pouvez le demander une seule fois.';

  @override
  String get appealPending =>
      'Thoua examine votre demande : les autres tontines ne sont plus averties en attendant.';

  @override
  String get appealRejected => 'Maintenu par Thoua';

  @override
  String get profileNotChecked => 'Profil non vérifié';

  @override
  String get tooManyProfileChecks =>
      'Vous avez vérifié trop de profils en 24 heures. Réessayez demain, ou ajoutez cette personne sans vérification.';
}
