// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Thoua';

  @override
  String get newEvent => 'New event';

  @override
  String aNewEventHasBeenCreated(Object title) {
    return 'A new event \"$title\" has been created';
  }

  @override
  String get eventUpdated => 'Event updated';

  @override
  String theEventHasBeenUpdated(Object title) {
    return 'The event \"$title\" has been updated';
  }

  @override
  String get eventDeleted => 'Event deleted';

  @override
  String theEventHasBeenDeleted(Object eventId) {
    return 'The event \"$eventId\" has been deleted';
  }

  @override
  String member(Object memberId) {
    return 'Member #$memberId';
  }

  @override
  String get contribution => 'Contribution';

  @override
  String get repayment => 'Repayment';

  @override
  String get penalty => 'Penalty';

  @override
  String get other => 'Other';

  @override
  String get fund => 'Fund';

  @override
  String get meeting => 'Meeting';

  @override
  String get birthday => 'Birthday';

  @override
  String get wedding => 'Wedding';

  @override
  String get party => 'Party';

  @override
  String get conference => 'Conference';

  @override
  String get workshop => 'Workshop';

  @override
  String get seminar => 'Seminar';

  @override
  String get funeral => 'Funeral';

  @override
  String get illness => 'Illness';

  @override
  String get birth => 'Birth';

  @override
  String get daily => 'Daily';

  @override
  String get weekly => 'Weekly';

  @override
  String get monthly => 'Monthly';

  @override
  String get president => 'President';

  @override
  String get vicePresident => 'Vice president';

  @override
  String get treasurer => 'Treasurer';

  @override
  String get manager => 'Manager';

  @override
  String get secretary => 'Secretary';

  @override
  String get member2 => 'Member';

  @override
  String get allRightsFullManagement => 'All rights - Full management';

  @override
  String get extendedRightsExceptActionsReservedForThe =>
      'Extended rights (except actions reserved for the president)';

  @override
  String get treasuryManagement => 'Treasury management';

  @override
  String get loanApproval => 'Loan approval';

  @override
  String get committeeAndPenaltyManagement =>
      'Committee and penalty management';

  @override
  String get reportManagement => 'Report management';

  @override
  String get viewAndRequestLoans => 'View and request loans';

  @override
  String get viewOnly => 'View only';

  @override
  String get pending => 'Pending';

  @override
  String get approved => 'Approved';

  @override
  String get rejected => 'Rejected';

  @override
  String get paid => 'Paid';

  @override
  String get cancelled => 'Cancelled';

  @override
  String get approved2 => 'Approved';

  @override
  String get shareSystem => 'Share system';

  @override
  String get auctionSystem => 'Auction system';

  @override
  String get membersReceiveTheirShareInASet =>
      'Members receive their share in a set order';

  @override
  String get membersBidToGetTheAvailableFunds =>
      'Members bid to get the available funds';

  @override
  String get active => 'Active';

  @override
  String get closed => 'Closed';

  @override
  String get rotating => 'Rotating';

  @override
  String get cumulative => 'Cumulative';

  @override
  String get deposit => 'Deposit';

  @override
  String get report => 'Report';

  @override
  String get loan => 'Loan';

  @override
  String get event => 'Event';

  @override
  String get reminder => 'Reminder';

  @override
  String get financialPenalty => 'Financial penalty';

  @override
  String get suspension => 'Suspension';

  @override
  String get warning => 'Warning';

  @override
  String get exclusion => 'Exclusion';

  @override
  String get notProvided => 'not provided';

  @override
  String get reportCreated => 'Report created';

  @override
  String get aNewReportHasBeenCreated => 'A new report has been created';

  @override
  String get penaltyCreated => 'Penalty created';

  @override
  String get aNewPenaltyHasBeenCreated => 'A new penalty has been created';

  @override
  String get payoutRecorded => 'Payout recorded';

  @override
  String get thePotPayoutHasBeenRecorded => 'The pot payout has been recorded';

  @override
  String get forgottenPassword => 'Forgotten password';

  @override
  String get enterYourEmailAddressToReceiveA =>
      'Enter your email address to receive a reset link';

  @override
  String get email => 'Email';

  @override
  String get emailIsRequired => 'Email is required';

  @override
  String get pleaseEnterAValidEmail => 'Please enter a valid email';

  @override
  String get yourEmailExampleCom => 'your.email@example.com';

  @override
  String get sending => 'Sending...';

  @override
  String get sendTheResetLink => 'Send the reset link';

  @override
  String get backToSignIn => 'Back to sign in';

  @override
  String error(Object error) {
    return 'Error: $error';
  }

  @override
  String get france => 'France';

  @override
  String get belgium => 'Belgium';

  @override
  String get switzerland => 'Switzerland';

  @override
  String get canada => 'Canada';

  @override
  String get unitedStates => 'United States';

  @override
  String get unitedKingdom => 'United Kingdom';

  @override
  String get germany => 'Germany';

  @override
  String get spain => 'Spain';

  @override
  String get italy => 'Italy';

  @override
  String get portugal => 'Portugal';

  @override
  String get netherlands => 'Netherlands';

  @override
  String get senegal => 'Senegal';

  @override
  String get ivoryCoast => 'Ivory Coast';

  @override
  String get cameroon => 'Cameroon';

  @override
  String get madagascar => 'Madagascar';

  @override
  String get mali => 'Mali';

  @override
  String get burkinaFaso => 'Burkina Faso';

  @override
  String get benin => 'Benin';

  @override
  String get togo => 'Togo';

  @override
  String get guinea => 'Guinea';

  @override
  String get niger => 'Niger';

  @override
  String get chad => 'Chad';

  @override
  String get centralAfricanRepublic => 'Central African Republic';

  @override
  String get congo => 'Congo';

  @override
  String get drCongo => 'DR Congo';

  @override
  String get gabon => 'Gabon';

  @override
  String get mauritania => 'Mauritania';

  @override
  String get algeria => 'Algeria';

  @override
  String get morocco => 'Morocco';

  @override
  String get tunisia => 'Tunisia';

  @override
  String get egypt => 'Egypt';

  @override
  String get ethiopia => 'Ethiopia';

  @override
  String get kenya => 'Kenya';

  @override
  String get nigeria => 'Nigeria';

  @override
  String get southAfrica => 'South Africa';

  @override
  String get ghana => 'Ghana';

  @override
  String get angola => 'Angola';

  @override
  String get mozambique => 'Mozambique';

  @override
  String get zimbabwe => 'Zimbabwe';

  @override
  String get tanzania => 'Tanzania';

  @override
  String get uganda => 'Uganda';

  @override
  String get rwanda => 'Rwanda';

  @override
  String get burundi => 'Burundi';

  @override
  String get createAnAccount => 'Create an account';

  @override
  String get joinOurCommunityOfTontines => 'Join our community of tontines';

  @override
  String get firstName => 'First name';

  @override
  String get thisFieldIsRequired => 'This field is required';

  @override
  String get lastName => 'Last name';

  @override
  String get emailRecommended => 'Email (recommended)';

  @override
  String get invalidEmail => 'Invalid email';

  @override
  String get ifYourEmailIsValidYouWill =>
      'If your email is valid, you will receive a confirmation message with your sign-in details.';

  @override
  String get phone => 'Phone';

  @override
  String get security => 'Security';

  @override
  String get password => 'Password';

  @override
  String get atLeast8CharactersRequired => 'At least 8 characters required';

  @override
  String get thePasswordMustContainAtLeast8 =>
      'The password must contain\nat least 8 characters';

  @override
  String get confirmThePassword => 'Confirm the password';

  @override
  String get thePasswordsDoNotMatch => 'The passwords do not match';

  @override
  String get signUp => 'Sign up';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get alreadyHaveAnAccount => 'Already have an account? ';

  @override
  String get signIn => 'Sign in';

  @override
  String get howToSignIn => 'How to sign in';

  @override
  String get yourUsernameWillBeGeneratedAutomatically =>
      'Your username will be generated automatically:';

  @override
  String get formatFirstnameLastnameInLowerCaseWithout =>
      'Format: firstname.lastname in lower case, without accents or spaces (e.g. Jean Dupont → jean.dupont).';

  @override
  String get toSignInUseThisUsernameAnd =>
      'To sign in, use this username and the password chosen below.';

  @override
  String get country => 'Country';

  @override
  String get pleaseSelectACountry => 'Please select a country';

  @override
  String get anAccountAlreadyExistsWithTheseDetails =>
      'An account already exists with these details. Please sign in.';

  @override
  String get login => 'Login';

  @override
  String get invalidInformationCheckTheFormFields =>
      'Invalid information. Check the form fields.';

  @override
  String get signUpFailed => 'Sign-up failed';

  @override
  String get aConfirmationEmailWithYourSignIn =>
      'A confirmation email with your sign-in details has been sent to your address.';

  @override
  String get yourEmailHasBeenSavedIfYou =>
      'Your email has been saved. If you do not receive a message, use the details below to sign in.';

  @override
  String get writeDownYourUsernameWithoutAnEmail =>
      'Write down your username: without an email, we will not be able to send it to you again.';

  @override
  String get signUpComplete => 'Sign-up complete';

  @override
  String get youCanNowSignInWith => 'You can now sign in with:';

  @override
  String username(Object username) {
    return 'Username: $username';
  }

  @override
  String get passwordTheOneYouHaveJustChosen =>
      'Password: the one you have just chosen';

  @override
  String get newPassword => 'New password';

  @override
  String get enterYourNewPassword => 'Enter your new password';

  @override
  String get theNewPasswordIsRequired => 'The new password is required';

  @override
  String get thePasswordMustContainAtLeast6 =>
      'The password must contain at least 6 characters';

  @override
  String get passwordConfirmationIsRequired =>
      'Password confirmation is required';

  @override
  String get confirmYourNewPassword => 'Confirm your new password';

  @override
  String get resetting => 'Resetting...';

  @override
  String get resetThePassword => 'Reset the password';

  @override
  String get resetTokenNotFound => 'Reset token not found';

  @override
  String get yourPasswordHasBeenReset => 'Your password has been reset';

  @override
  String get treasury => 'Treasury';

  @override
  String get transactions => 'Transactions';

  @override
  String get seeMore => 'See more';

  @override
  String get unableToLoadThePaymentsCheckYour =>
      'Unable to load the payments. Check your connection.';

  @override
  String get tryAgain => 'Try again';

  @override
  String get currentBalance => 'Current balance';

  @override
  String get availableFunds => 'Available funds';

  @override
  String get seeSharesByMember => 'See shares by member';

  @override
  String get type => 'Type';

  @override
  String get all => 'All';

  @override
  String pendingPayments(Object pendingDeposits) {
    return 'Pending payments ($pendingDeposits)';
  }

  @override
  String get showLess => 'Show less';

  @override
  String seeOtherPendingPayments(int pendingDeposits) {
    String _temp0 = intl.Intl.pluralLogic(
      pendingDeposits,
      locale: localeName,
      other: 'See $pendingDeposits other pending payments',
      one: 'See 1 other pending payment',
    );
    return '$_temp0';
  }

  @override
  String get approve => 'Approve';

  @override
  String get reject => 'Reject';

  @override
  String get noTransactionFound => 'No transaction found';

  @override
  String get changeYourFiltersOrAddANew =>
      'Change your filters or add a new transaction';

  @override
  String get paymentApproved => 'Payment approved';

  @override
  String unableToApproveThePayment(Object error) {
    return 'Unable to approve the payment: $error';
  }

  @override
  String get paymentRejected => 'Payment rejected';

  @override
  String unableToRejectThePayment(Object error) {
    return 'Unable to reject the payment: $error';
  }

  @override
  String paymentsOpenOnceTheTontineIsFull(Object count, Object max) {
    return 'Payments open once the tontine is full ($count of $max members). Add members or change the maximum in the settings.';
  }

  @override
  String get firstSetThePayoutOrderInThe =>
      'First set the payout order in the settings.';

  @override
  String get editTheTransaction => 'Edit the transaction';

  @override
  String get newTransaction => 'New transaction';

  @override
  String get newPayment => 'New payment';

  @override
  String get whoIsPaying => 'Who is paying?';

  @override
  String get me => 'Me';

  @override
  String get text1Member => '1 member';

  @override
  String get several => 'Several';

  @override
  String get searchForAMember => 'Search for a member';

  @override
  String get tickTheMembersWhoPaidTheSame =>
      'Tick the members who paid the same amount.';

  @override
  String get beneficiary => 'Beneficiary';

  @override
  String get amount => 'Amount';

  @override
  String get amountPaid => 'Amount paid';

  @override
  String get eG10000 => 'E.g. 10000';

  @override
  String lastContribution(Object amount) {
    return 'Last contribution: $amount';
  }

  @override
  String get paymentDate => 'Payment date';

  @override
  String get transactionType => 'Transaction type';

  @override
  String get saveChanges => 'Save changes';

  @override
  String savePayments(int selectedMemberIds) {
    String _temp0 = intl.Intl.pluralLogic(
      selectedMemberIds,
      locale: localeName,
      other: 'Save $selectedMemberIds payments',
      one: 'Save 1 payment',
    );
    return '$_temp0';
  }

  @override
  String get saveThePayment => 'Save the payment';

  @override
  String get cancel => 'Cancel';

  @override
  String get invalidAmount => 'Invalid amount';

  @override
  String get selectAMember => 'Select a member';

  @override
  String get selectAtLeastOneMember => 'Select at least one member';

  @override
  String get transactionUpdated => 'Transaction updated';

  @override
  String paymentsSaved(int memberIds) {
    String _temp0 = intl.Intl.pluralLogic(
      memberIds,
      locale: localeName,
      other: '$memberIds payments saved',
      one: '1 payment saved',
    );
    return '$_temp0';
  }

  @override
  String get paymentSaved => 'Payment saved';

  @override
  String get contributionOfTheMonth => 'Contribution of the month';

  @override
  String get alreadyAPaymentThisMonth => 'Already a payment this month';

  @override
  String get unknown => 'Unknown';

  @override
  String get date => 'Date';

  @override
  String get currency => 'Currency';

  @override
  String get comment => 'Comment';

  @override
  String get category => 'Category';

  @override
  String get approveThePayment => 'Approve the payment';

  @override
  String get edit => 'Edit';

  @override
  String get deleteLabel => 'Delete';

  @override
  String get deleteThisTransaction => 'Delete this transaction?';

  @override
  String get thisActionCannotBeUndoneTheTransaction =>
      'This action cannot be undone. The transaction will be permanently deleted.';

  @override
  String get transactionDeleted => 'Transaction deleted';

  @override
  String get deletionFailed => 'Deletion failed';

  @override
  String get sharesByMember => 'Shares by member';

  @override
  String get noContributionRecorded => 'No contribution recorded';

  @override
  String pending2(Object amount) {
    return 'Pending $amount';
  }

  @override
  String get contributed => 'Contributed';

  @override
  String get shareOfThePot => 'Share of the pot';

  @override
  String get share => 'Share (%)';

  @override
  String get checkingTheConnection => 'Checking the connection...';

  @override
  String get connectionProblemOrServiceUnavailable =>
      'Connection problem or service unavailable';

  @override
  String get pleaseCheckYourConnectionAndTryAgain =>
      'Please check your connection and try again later';

  @override
  String get noTontineSelected => 'No tontine selected';

  @override
  String get dashboard => 'Dashboard';

  @override
  String get payoutOrder => 'Payout order';

  @override
  String get members => 'Members';

  @override
  String get loans => 'Loans';

  @override
  String get events => 'Events';

  @override
  String get reports => 'Reports';

  @override
  String get quickAccess => 'Quick access';

  @override
  String get calendar => 'Calendar';

  @override
  String eventsOn(Object date) {
    return 'Events on $date';
  }

  @override
  String get noEvents => 'No events';

  @override
  String on(Object date) {
    return 'on $date';
  }

  @override
  String get creating => 'Creating...';

  @override
  String get addAnEvent => 'Add an event';

  @override
  String get notSet => 'Not set';

  @override
  String get participantsOptional => 'Participants (optional)';

  @override
  String get selectTheParticipants => 'Select the participants:';

  @override
  String participantsSelected(int selectedParticipants) {
    String _temp0 = intl.Intl.pluralLogic(
      selectedParticipants,
      locale: localeName,
      other: '$selectedParticipants participants selected',
      one: '1 participant selected',
      zero: 'No participant selected',
    );
    return '$_temp0';
  }

  @override
  String get eventTitle => 'Event title';

  @override
  String get eGMonthlyMeeting => 'E.g. Monthly meeting';

  @override
  String get description => 'Description';

  @override
  String get describeTheEvent => 'Describe the event...';

  @override
  String get eventType => 'Event type';

  @override
  String get startDate => 'Start date';

  @override
  String get endDateOptional => 'End date (optional)';

  @override
  String get pleaseFillInAllTheRequiredFields =>
      'Please fill in all the required fields';

  @override
  String get anEventWithThisTitleAlreadyExists =>
      'An event with this title already exists on this date';

  @override
  String get eventCreated => 'Event created';

  @override
  String get createTheEvent => 'Create the event';

  @override
  String get endDate => 'End date';

  @override
  String get author => 'Author';

  @override
  String participants(Object participants) {
    return 'Participants ($participants)';
  }

  @override
  String get confirmDeletion => 'Confirm deletion';

  @override
  String doYouReallyWantToDeleteThe(Object title) {
    return 'Do you really want to delete the event \"$title\"?';
  }

  @override
  String get eventDeletedSuccessfully => 'Event deleted successfully';

  @override
  String deletionFailed2(Object error) {
    return 'Deletion failed: $error';
  }

  @override
  String get welcomeToTontine => '🎉 Welcome to Tontine';

  @override
  String get aCompleteAppToManageYourTontines =>
      'A complete app to manage your tontines (group savings) in a simple and transparent way.';

  @override
  String get easyManagementOfContributions =>
      'Easy management of contributions';

  @override
  String get transparentTrackingOfTransactions =>
      'Transparent tracking of transactions';

  @override
  String get fairDistributionOfShares => 'Fair distribution of shares';

  @override
  String get manageTontines => '💰 Manage tontines';

  @override
  String get createATontineInviteYourFriendsAnd =>
      'Create a tontine, invite your friends and manage contributions together.';

  @override
  String get createANewTontine => 'Create a new tontine';

  @override
  String get inviteMembers => 'Invite members';

  @override
  String get setTheContributions => 'Set the contributions';

  @override
  String get moneyManagement => '💳 Money management';

  @override
  String get recordYourContributionsAndFollowEveryTransaction =>
      'Record your contributions and follow every transaction in real time.';

  @override
  String get recordContributions => 'Record contributions';

  @override
  String get viewTheHistory => 'View the history';

  @override
  String get seeYourCurrentBalance => 'See your current balance';

  @override
  String get requestALoan => '🏦 Request a loan';

  @override
  String get needALoanAskYourTontineOn =>
      'Need a loan? Ask your tontine, on agreed terms.';

  @override
  String get requestALoan2 => 'Request a loan';

  @override
  String get setTheTerms => 'Set the terms';

  @override
  String get manageRepayment => 'Manage repayment';

  @override
  String get reportsAndStatistics => '📊 Reports and statistics';

  @override
  String get viewDetailedReportsAndStatisticsToBetter =>
      'View detailed reports and statistics to better understand your tontine.';

  @override
  String get chartsAndStatistics => 'Charts and statistics';

  @override
  String get fullHistory => 'Full history';

  @override
  String get downloadableReports => 'Downloadable reports';

  @override
  String get skip => 'Skip';

  @override
  String get previous => 'Previous';

  @override
  String get getStarted => 'Get started';

  @override
  String get next => 'Next';

  @override
  String step(Object currentIndex, Object features) {
    return 'Step $currentIndex / $features';
  }

  @override
  String get pleaseEnterYourUsername => 'Please enter your username';

  @override
  String get pleaseEnterYourPassword => 'Please enter your password';

  @override
  String get youMustChangeYourTemporaryPassword =>
      'You must change your temporary password';

  @override
  String get wrongUsernameOrPassword => 'Wrong username or password';

  @override
  String get signInToYourAccount => 'Sign in to your account';

  @override
  String get username2 => 'Username';

  @override
  String get forgottenYourPassword => 'Forgotten your password?';

  @override
  String get noAccountYet => 'No account yet? ';

  @override
  String get myAccount => 'My account';

  @override
  String get personalInformation => 'Personal information';

  @override
  String get notProvided2 => 'Not provided';

  @override
  String get activeTontine => 'Active tontine';

  @override
  String members2(int members) {
    String _temp0 = intl.Intl.pluralLogic(
      members,
      locale: localeName,
      other: '$members members',
      one: '1 member',
    );
    return '$_temp0';
  }

  @override
  String get switchTontine => 'Switch tontine';

  @override
  String get switchTontine2 => 'Switch tontine?';

  @override
  String youAreAboutToLeaveAndChoose(Object title) {
    return 'You are about to leave \"$title\" and choose another tontine. Do you confirm?';
  }

  @override
  String get confirm => 'Confirm';

  @override
  String get changeThePassword => 'Change the password';

  @override
  String get changeThePasswordYouUseToSign =>
      'Change the password you use to sign in';

  @override
  String get signOut => 'Sign out';

  @override
  String get signOut2 => 'Sign out';

  @override
  String get closeYourSessionAndReturnToThe =>
      'Close your session and return to the sign-in screen';

  @override
  String get editPersonalInformation => 'Edit personal information';

  @override
  String get firstNameIsRequired => 'First name is required';

  @override
  String get lastNameIsRequired => 'Last name is required';

  @override
  String get save => 'Save';

  @override
  String get informationUpdated => 'Information updated';

  @override
  String get updateFailed => 'Update failed';

  @override
  String get changeYourPassword => 'Change your password';

  @override
  String get currentPassword => 'Current password';

  @override
  String get enterYourCurrentPassword => 'Enter your current password';

  @override
  String get theCurrentPasswordIsRequired => 'The current password is required';

  @override
  String get confirmTheNewPassword => 'Confirm the new password';

  @override
  String get passwordChanged => 'Password changed';

  @override
  String get updating => 'Updating...';

  @override
  String get unableToShareTheMessageHasBeen =>
      'Unable to share. The message has been copied to the clipboard.';

  @override
  String unableToShare(Object error) {
    return 'Unable to share: $error';
  }

  @override
  String get sharingFailedTheMessageHasBeenCopied =>
      'Sharing failed. The message has been copied to the clipboard.';

  @override
  String sharingFailed(Object error) {
    return 'Sharing failed: $error';
  }

  @override
  String get shareTheInvitationLink => 'Share the invitation link';

  @override
  String get committee => 'Committee';

  @override
  String get tontineCommittee => 'Tontine committee';

  @override
  String get notAssigned => 'Not assigned';

  @override
  String get totalMembers => 'Total members';

  @override
  String get placesLeft => 'Places left';

  @override
  String get noUsername => 'No username';

  @override
  String get noPhoneNumber => 'No phone number';

  @override
  String get shareTheInvitation => 'Share the invitation';

  @override
  String get addAMember => 'Add a member';

  @override
  String get newMember => 'New member';

  @override
  String get aNewMemberHasBeenAddedTo =>
      'A new member has been added to the tontine';

  @override
  String get memberAdded => 'Member added';

  @override
  String get memberAddedButTheirRoleWasNot =>
      'Member added, but their role was not saved';

  @override
  String get unableToAddTheMember => 'Unable to add the member';

  @override
  String manageSRoles(Object firstname) {
    return 'Manage $firstname\'s roles';
  }

  @override
  String heldBy(Object username) {
    return 'Held by $username';
  }

  @override
  String get alreadyAssignedTickingItTransfersItTo =>
      'Already assigned — ticking it transfers it to this member';

  @override
  String get thereMustBeAtLeastOnePresident =>
      'There must be at least one president';

  @override
  String get aMemberMustHaveAtLeastOne =>
      'A member must have at least one role';

  @override
  String get rolesUpdated => 'Roles updated';

  @override
  String get confirmation => 'Confirmation';

  @override
  String doYouReallyWantToRemove(Object firstname, Object lastname) {
    return 'Do you really want to remove $firstname $lastname?';
  }

  @override
  String get memberRemoved => 'Member removed';

  @override
  String get aMemberHasBeenRemovedFromThe =>
      'A member has been removed from the tontine';

  @override
  String get memberRemovedSuccessfully => 'Member removed successfully';

  @override
  String text1DownloadTheTontineApp(Object downloadLink) {
    return '1. Download the Tontine app: $downloadLink';
  }

  @override
  String get text1DownloadTheTontineApp2 => '1. Download the Tontine app';

  @override
  String invitationToJoinTheTontineHelloYou(
    Object title,
    Object title2,
    Object step1,
    Object title3,
    Object members,
    Object systemType,
  ) {
    return '🏦 *Invitation to join the tontine \"$title\"*\n\nHello! You are invited to join our tontine \"$title2\".\n\n📱 *To sign in:*\n$step1\n2. Use the temporary details given to you by the president\n3. Change your password the first time you sign in\n\n🔐 *IMPORTANT - Security:*\n⚠️ *Change your password the first time you sign in!*\n• Go to \"My account\" → \"Change the password\"\n• Choose a strong password (8+ characters, capital letters, numbers)\n• Never share your sign-in details\n\n💰 *About the tontine:*\n• Name: $title3\n• Current members: $members\n• System: $systemType\n\nJoin us in this shared savings adventure! 🚀\n\n---\n*Message sent from the Thoua app*\n';
  }

  @override
  String get invitationToJoinTheTontine => 'Invitation to join the tontine';

  @override
  String downloadTheTontineApp(Object downloadLink) {
    return '• Download the Tontine app: $downloadLink';
  }

  @override
  String get downloadTheTontineApp2 => '• Download the Tontine app';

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
    return '🏦 *Personal invitation - Tontine \"$title\"*\n\nHello $firstname $lastname!\n\nYou are invited to join our tontine \"$title2\".\n\n📱 *Your sign-in details:*\n   👤 *Username:* $username\n   🔑 *Temporary password:* the one given to you when you were added\n   (otherwise use \"Forgotten your password?\" in the app)\n\n🔐 *IMPORTANT - Security:*\n⚠️ *Change your password the first time you sign in!*\n$downloadLine\n• Sign in with the details above\n• Go to \"My account\" → \"Change the password\"\n• Choose a strong password (8+ characters, capital letters, numbers)\n\n💰 *About the tontine:*\n• Name: $title3\n• Current members: $members\n• System: $systemType\n\nWelcome to our tontine! 🚀\n\n---\n*Message sent from the Thoua app*\n';
  }

  @override
  String get chooseHowToShare => 'Choose how to share:';

  @override
  String get whatsapp => 'WhatsApp';

  @override
  String get otherApps => 'Other apps';

  @override
  String get deleteMyAccount => 'Delete my account';

  @override
  String get yourAccountHasBeenDeleted => 'Your account has been deleted.';

  @override
  String get enterYourPassword => 'Enter your password';

  @override
  String get wrongPassword => 'Wrong password';

  @override
  String get unableToDeleteTryAgainLater =>
      'Unable to delete. Try again later.';

  @override
  String get deleteMyAccount2 => 'Delete my account?';

  @override
  String thisActionIsPermanentYourNameContact(Object contributions) {
    return 'This action is permanent. Your name, contact details and access will be erased.\n\n$contributions will stay in the tontine accounts under the name \"Former member\".\n\nIf you are the only president, the presidency will pass to another committee member or, failing that, to the longest-standing member.';
  }

  @override
  String get yourContributionsAndLoans => 'Your contributions and loans';

  @override
  String get yourContributionsAndTheOtherAmountsAlready =>
      'Your contributions and the other amounts already recorded';

  @override
  String get deleting => 'Deleting…';

  @override
  String get notifications => 'Notifications';

  @override
  String get noNotifications => 'No notifications';

  @override
  String get newReport => 'New report';

  @override
  String get title => 'Title';

  @override
  String get titleIsRequired => 'Title is required';

  @override
  String get content => 'Content';

  @override
  String get enterTheReportContent => 'Enter the report content...';

  @override
  String get reportSaved => 'Report saved';

  @override
  String get unableToCreateTheReport => 'Unable to create the report.';

  @override
  String get saveTheReport => 'Save the report';

  @override
  String get attachment => 'Attachment';

  @override
  String get noFileSelected => 'No file selected';

  @override
  String get choose => 'Choose';

  @override
  String get unableToSelectTheFile => 'Unable to select the file';

  @override
  String get reportsPenalties => 'Reports and penalties';

  @override
  String get penalties => 'Penalties';

  @override
  String get noReports => 'No reports';

  @override
  String get thereIsNoMeetingReportYetOnly =>
      'There is no meeting report yet.\nOnly committee members can create reports.';

  @override
  String get createAReport => 'Create a report';

  @override
  String get noPenalties => 'No penalties';

  @override
  String get thereIsNoPenaltyRecordedYetOnly =>
      'There is no penalty recorded yet.\nOnly committee members can create penalties.';

  @override
  String get createAPenalty => 'Create a penalty';

  @override
  String get newPenalty => 'New penalty';

  @override
  String get penaltyType => 'Penalty type';

  @override
  String get descriptionIsRequired => 'Description is required';

  @override
  String get penaltySaved => 'Penalty saved';

  @override
  String get creationFailed => 'Creation failed';

  @override
  String get create => 'Create';

  @override
  String get download => 'Download';

  @override
  String get deleteThePenalty => 'Delete the penalty';

  @override
  String get deletionConfirmation => 'Deletion confirmation';

  @override
  String get areYouSureYouWantToDelete =>
      'Are you sure you want to delete this penalty?';

  @override
  String get penaltyToDelete => 'Penalty to delete:';

  @override
  String member3(Object firstname, Object lastname) {
    return '• Member: $firstname $lastname';
  }

  @override
  String type2(Object getSanctionTypeName) {
    return '• Type: $getSanctionTypeName';
  }

  @override
  String description2(Object description) {
    return '• Description: $description';
  }

  @override
  String date2(Object date) {
    return '• Date: $date';
  }

  @override
  String get deleting2 => 'Deleting...';

  @override
  String get penaltyDeleted => 'Penalty deleted';

  @override
  String deletionFailed3(Object error) {
    return 'Deletion failed: $error';
  }

  @override
  String get downloadComplete => 'Download complete';

  @override
  String get downloadFailed => 'Download failed';

  @override
  String get openTheFile => 'Open';

  @override
  String get saveOnThePhone => 'Save on the phone';

  @override
  String get shareTheFile => 'Share';

  @override
  String get fileSaved => 'File saved';

  @override
  String get noAppToOpenTheFile =>
      'No app could open this file. Save it or share it.';

  @override
  String get downloadFailedTryAgain =>
      'Download failed. Check your connection, then try again.';

  @override
  String get chooseTheLanguage => 'Choose the language';

  @override
  String get selectYourPreferredLanguage => 'Select your preferred language';

  @override
  String unableToCreateTheEventHttp(Object statusCode) {
    return 'Unable to create the event (HTTP $statusCode)';
  }

  @override
  String get somethingWentWrongPleaseTryAgain =>
      'Something went wrong. Please try again.';

  @override
  String get invalidToken => 'Invalid token';

  @override
  String unableToUpdateTheProfile(Object statusCode) {
    return 'Unable to update the profile ($statusCode)';
  }

  @override
  String unableToDeleteTheAccount(Object statusCode) {
    return 'Unable to delete the account ($statusCode)';
  }

  @override
  String get unableToUpdateTheRoles => 'Unable to update the roles';

  @override
  String get unableToChangeThePassword => 'Unable to change the password';

  @override
  String get ifAnAccountExistsForThisUsername =>
      'If an account exists for this username, a reset email has been sent.';

  @override
  String resetRequestFailed(Object errorBody) {
    return 'Reset request failed: $errorBody';
  }

  @override
  String resetFailed(Object errorBody) {
    return 'Reset failed: $errorBody';
  }

  @override
  String get unableToCreateTheTontine => 'Unable to create the tontine.';

  @override
  String get unableToUpdateTheTontine => 'Unable to update the tontine.';

  @override
  String get aMember => 'A member';

  @override
  String get onlyCommitteeMembersCanDeleteAPenalty =>
      'Only committee members can delete a penalty';

  @override
  String unableToLoadThePayments(Object statusCode) {
    return 'Unable to load the payments ($statusCode)';
  }

  @override
  String get onlyThePresidentCanChangeMembersRoles =>
      'Only the president can change members\' roles.';

  @override
  String get unableToUpdateTheRoles2 => 'Unable to update the roles.';

  @override
  String get onlyThePresidentCanCloseTheTontine =>
      'Only the president can close the tontine.';

  @override
  String get unableToCloseTheTontine => 'Unable to close the tontine.';

  @override
  String get unexpectedResponseFormatForTheSummary =>
      'Unexpected response format for the summary';

  @override
  String get unableToLoadTheClosingSummary =>
      'Unable to load the closing summary.';

  @override
  String get onlyThePresidentCanRestartTheTontine =>
      'Only the president can restart the tontine.';

  @override
  String get unableToRestartTheTontine => 'Unable to restart the tontine.';

  @override
  String get searchForAnExistingUser => 'Search for an existing user';

  @override
  String get usersUsername => 'User\'s username';

  @override
  String get enterTheUsername => 'Enter the username';

  @override
  String get userNotFound => 'User not found';

  @override
  String get password2 => 'Password*';

  @override
  String get thePasswordMustContainAtLeast82 =>
      'The password must contain at least 8 characters';

  @override
  String get firstName2 => 'First name*';

  @override
  String get lastName2 => 'Last name*';

  @override
  String get phone2 => 'Phone*';

  @override
  String get addTheMember => 'Add the member';

  @override
  String get createAndAdd => 'Create and add';

  @override
  String get rolesOptional => 'Roles (optional)';

  @override
  String get taken => 'Taken';

  @override
  String defaultLabel(Object value) {
    return 'Default: $value';
  }

  @override
  String get searchForAUserFirst => 'Search for a user first';

  @override
  String get aUserWithThisNameAlreadyExists =>
      'A user with this name already exists';

  @override
  String get unableToCheckTheUser => 'Unable to check the user';

  @override
  String get addMembers => 'Add members';

  @override
  String membersMissingToCompleteTheTontine(int remainingMembers) {
    String _temp0 = intl.Intl.pluralLogic(
      remainingMembers,
      locale: localeName,
      other: '$remainingMembers members missing to complete the tontine',
      one: '1 member missing to complete the tontine',
    );
    return '$_temp0';
  }

  @override
  String get currentMembers => 'Current members';

  @override
  String get continueToTheDashboard => 'Continue to the dashboard';

  @override
  String get closingSummary => 'Closing summary';

  @override
  String get unableToLoadTheSummary => 'Unable to load the summary';

  @override
  String get remainingBalance => 'Remaining balance';

  @override
  String get noSharesCalculated => 'No shares calculated';

  @override
  String get temporarySignInDetails => 'Temporary sign-in details';

  @override
  String get giveTheseDetailsToTheMemberIn =>
      'Give these details to the member in a secure way. They will not be shown again.';

  @override
  String user(Object username) {
    return 'User: $username';
  }

  @override
  String password3(Object password) {
    return 'Password: $password';
  }

  @override
  String userPassword(Object username, Object password) {
    return 'User: $username\nPassword: $password';
  }

  @override
  String get signInDetailsCopied => 'Sign-in details copied';

  @override
  String get copy => 'Copy';

  @override
  String get unableToLoadTheTontines => 'Unable to load the tontines';

  @override
  String get newTontine => 'New tontine';

  @override
  String get generalInformation => 'General information';

  @override
  String get tontineName => 'Tontine name*';

  @override
  String get aTontineWithThisNameAlreadyExists =>
      'A tontine with this name already exists';

  @override
  String get loanSettings => 'Loan settings';

  @override
  String get loanRate => 'Loan rate (%)*';

  @override
  String get loanDurationDays => 'Loan duration (days)*';

  @override
  String get minimumLoanAmount => 'Minimum loan amount*';

  @override
  String get generalSettings => 'General settings';

  @override
  String get maximumNumberOfMembers => 'Maximum number of members*';

  @override
  String get numberOfPeoplePerPayout => 'Number of people per payout*';

  @override
  String get period => 'Period*';

  @override
  String get tontineType => 'Tontine type*';

  @override
  String get currency2 => 'Currency*';

  @override
  String get createTheTontine => 'Create the tontine';

  @override
  String get pleaseEnterAValidNumber => 'Please enter a valid number';

  @override
  String get pleaseEnterAWholeNumber => 'Please enter a whole number';

  @override
  String get userProfileUnavailableSignInAgainThen =>
      'User profile unavailable. Sign in again, then retry.';

  @override
  String get selectATontine => 'Select a tontine';

  @override
  String get welcome => 'Welcome!';

  @override
  String get youDoNotHaveATontineYet =>
      'You do not have a tontine yet. Create your first one with the + button below.';

  @override
  String get createATontine => 'Create a tontine';

  @override
  String balance(Object amount) {
    return 'Balance: $amount';
  }

  @override
  String get readOnly => 'Read only';

  @override
  String get rateRanges => 'Rate ranges';

  @override
  String get noRateRangeSet => 'No rate range set';

  @override
  String rate(Object rate) {
    return 'Rate: $rate%';
  }

  @override
  String get newRateRange => 'New rate range';

  @override
  String get minimumAmount => 'Minimum amount';

  @override
  String get maximumAmount => 'Maximum amount';

  @override
  String get rate2 => 'Rate (%)';

  @override
  String get add => 'Add';

  @override
  String get shareOrder => 'Share order';

  @override
  String get addAShare => 'Add a share';

  @override
  String get selectTheOrder => 'Select the order';

  @override
  String order(Object value) {
    return 'Order $value';
  }

  @override
  String get pleaseSelectAnOrder => 'Please select an order';

  @override
  String get pleaseSelectAMember => 'Please select a member';

  @override
  String get payoutDate => 'Payout date';

  @override
  String get selectADate => 'Select a date';

  @override
  String get pleaseSelectADate => 'Please select a date';

  @override
  String get shareAddedSuccessfully => 'Share added successfully';

  @override
  String get unableToAddTheShare => 'Unable to add the share';

  @override
  String get goBackToYourListOfTontines =>
      'Go back to your list of tontines to open another one. Your data is not deleted.';

  @override
  String get chooseAnotherTontine => 'Choose another tontine';

  @override
  String get closeTheTontine => 'Close the tontine';

  @override
  String get closingMakesTheTontineReadOnlyNo =>
      'Closing makes the tontine read only: no more payments, events or changes. You can still view the history and restart a new tontine with the same members.';

  @override
  String get closeTheTontine2 => 'Close the tontine?';

  @override
  String willBecomeReadOnly(Object title) {
    return '\"$title\" will become read only.';
  }

  @override
  String get noChangesWillBePossibleTheHistory =>
      '• No changes will be possible\n• The history stays available\n• You can restart a new tontine from the settings\n• A closing report will be created in \"Reports\"';

  @override
  String get close => 'Close';

  @override
  String get closing => 'Closing...';

  @override
  String get tontineClosedReadOnly => 'Tontine closed — read only';

  @override
  String get tontineClosedReportReady =>
      'Tontine closed. The closing report is in \"Reports\".';

  @override
  String get beforeTheStart => 'Before the start';

  @override
  String get beforeTheStartExplanation =>
      'Keep a record of the money returned before this tontine started, even to people who have left. It changes neither the balance nor the shares.';

  @override
  String get totalBeforeWithdrawals => 'Total before withdrawals';

  @override
  String withdrawalOf(Object name) {
    return 'Withdrawal: $name';
  }

  @override
  String get startingAmount => 'Starting amount';

  @override
  String get withdrawnBy => 'Withdrawn by';

  @override
  String get removeThisWithdrawal => 'Remove this withdrawal';

  @override
  String get addAWithdrawal => 'Add a withdrawal';

  @override
  String get withdrawalsExceedTotal => 'Withdrawals exceed the total.';

  @override
  String get eraseThisHistory => 'Erase this history';

  @override
  String get changesSaved => 'Changes saved';

  @override
  String get openTheReports => 'Open the reports';

  @override
  String get restartTheTontine => 'Restart the tontine';

  @override
  String get createANewTontineFromThisOne =>
      'Create a new tontine from this one, with the same members. You can also carry over the remaining balance.';

  @override
  String get restart => 'Restart';

  @override
  String continued(Object title) {
    return '$title (continued)';
  }

  @override
  String get nameOfTheNewTontine => 'Name of the new tontine';

  @override
  String get carryOverTheRemainingBalance => 'Carry over the remaining balance';

  @override
  String get theRemainingBalanceWillBeMovedTo =>
      'The remaining balance will be moved to the new tontine';

  @override
  String get creationInProgress => 'Creation in progress...';

  @override
  String newTontineCreated(Object title) {
    return 'New tontine \"$title\" created';
  }

  @override
  String get dangerousActions => 'Dangerous actions';

  @override
  String get deactivateTheTontine => 'Deactivate the tontine';

  @override
  String get deactivationHidesTheTontine =>
      'The tontine will disappear from the app for all members. Nothing is erased: the payments, reports and history are kept.';

  @override
  String get deactivationConfirmation => 'Deactivate the tontine?';

  @override
  String get deactivationCannotBeUndoneInTheApp =>
      'No member will be able to open it, and you cannot reactivate it yourself in the app.';

  @override
  String get deactivate => 'Deactivate';

  @override
  String get deactivating => 'Deactivating...';

  @override
  String get tontineDeactivated => 'Tontine deactivated';

  @override
  String get unableToDeactivateTheTontine => 'Unable to deactivate the tontine';

  @override
  String get onlyThePresidentCanDeactivateTheTontine =>
      'Only the president can deactivate the tontine';

  @override
  String get tontineSettings => 'Tontine settings';

  @override
  String get lendingSettings => 'Lending settings';

  @override
  String get money => 'Money';

  @override
  String get tontineCurrency => 'Tontine currency: ';

  @override
  String get defaultInterestRate => 'Default interest rate (%)';

  @override
  String get pleaseEnterAValidRate => 'Please enter a valid rate';

  @override
  String get defaultDurationDays => 'Default duration (days)';

  @override
  String get pleaseEnterAValidDuration => 'Please enter a valid duration';

  @override
  String get minimumLoanAmount2 => 'Minimum loan amount';

  @override
  String get pleaseEnterAValidAmount => 'Please enter a valid amount';

  @override
  String get frequency => 'Frequency';

  @override
  String get numberOfPeoplePerPayout2 => 'Number of people per payout';

  @override
  String get maximumNumberOfMembers2 => 'Maximum number of members';

  @override
  String theMaximumCannotBeLowerThanThe(Object currentMemberCount) {
    return 'The maximum cannot be lower than the current number of members ($currentMemberCount)';
  }

  @override
  String get settingsUpdated => 'Settings updated';

  @override
  String get saveTheSettings => 'Save the settings';

  @override
  String get tontineNotifications => 'Tontine notifications';

  @override
  String get notificationsAboutTontineEvents =>
      'Notifications about tontine events';

  @override
  String madeAPaymentOf(Object memberName, Object amount, Object currency) {
    return '$memberName made a payment of $amount $currency';
  }

  @override
  String tontine(Object tontineName) {
    return 'Tontine: $tontineName';
  }

  @override
  String get yourPaymentIsApproved => 'Your payment is approved';

  @override
  String yourPaymentOfHasBeenApproved(Object amount, Object currency) {
    return 'Your payment of $amount $currency has been approved';
  }

  @override
  String requestedALoanOf(Object memberName, Object amount, Object currency) {
    return '$memberName requested a loan of $amount $currency';
  }

  @override
  String get newLoanRequest => 'New loan request';

  @override
  String get yourLoanIsApproved => 'Your loan is approved';

  @override
  String yourLoanRequestOfHasBeenApproved(Object amount, Object currency) {
    return 'Your loan request of $amount $currency has been approved';
  }

  @override
  String get loanRejected => 'Loan rejected';

  @override
  String yourLoanRequestOfHasBeenRejected(
    Object amount,
    Object currency,
    Object reason,
  ) {
    return 'Your loan request of $amount $currency has been rejected$reason';
  }

  @override
  String get aNewMember => 'A new member';

  @override
  String joined(Object memberName, Object tontine) {
    return '$memberName joined$tontine';
  }

  @override
  String get theTontine => ' the tontine';

  @override
  String aNewReportHasBeenCreated2(Object title) {
    return 'A new report \"$title\" has been created';
  }

  @override
  String aPenaltyHasBeenGivenTo(Object memberName, Object reason) {
    return 'A penalty has been given to $memberName$reason';
  }

  @override
  String get shareAdded => 'Share added';

  @override
  String aShareHasBeenAssignedTo(Object value, Object memberName) {
    return 'A share$value has been assigned to $memberName';
  }

  @override
  String order2(Object value) {
    return ' (order $value)';
  }

  @override
  String get paymentReminder => 'Payment reminder';

  @override
  String beneficiary2(Object beneficiaryName) {
    return 'Beneficiary: $beneficiaryName';
  }

  @override
  String membersLate(int missingCount) {
    String _temp0 = intl.Intl.pluralLogic(
      missingCount,
      locale: localeName,
      other: '$missingCount members late',
      one: '1 member late',
    );
    return '$_temp0';
  }

  @override
  String get pleaseBringYourPaymentUpToDate =>
      'Please bring your payment up to date.';

  @override
  String get january => 'January';

  @override
  String get february => 'February';

  @override
  String get march => 'March';

  @override
  String get april => 'April';

  @override
  String get may => 'May';

  @override
  String get june => 'June';

  @override
  String get july => 'July';

  @override
  String get august => 'August';

  @override
  String get september => 'September';

  @override
  String get october => 'October';

  @override
  String get november => 'November';

  @override
  String get december => 'December';

  @override
  String pageAvailableAt(Object privacyPolicy) {
    return 'Page available at $privacyPolicy';
  }

  @override
  String get pleaseEnterAnAmount => 'Please enter an amount';

  @override
  String get invalidAmountPositiveNumberRequired =>
      'Invalid amount (positive number required)';

  @override
  String get invalidAmountPositiveWholeNumberRequired =>
      'Invalid amount (positive whole number required)';

  @override
  String get transactionsOverTheYear => 'Transactions over the year';

  @override
  String get moneyIn => 'Money in';

  @override
  String get moneyOut => 'Money out';

  @override
  String monthlyTarget(Object amount) {
    return 'Monthly target: $amount';
  }

  @override
  String get current => 'Current';

  @override
  String get noPayoutOrder => 'No payout order';

  @override
  String get addAShareToSetWhoReceives =>
      'Add a share to set who receives the pot and when.';

  @override
  String get payoutCalendar => 'Payout calendar';

  @override
  String shares(int displayParts) {
    String _temp0 = intl.Intl.pluralLogic(
      displayParts,
      locale: localeName,
      other: '$displayParts shares',
      one: '1 share',
    );
    return '$_temp0';
  }

  @override
  String get eachLineShowsWhoReceivesThePot =>
      'Each line shows who receives the pot and on which date.';

  @override
  String get dateNotSet => 'Date not set';

  @override
  String get done => 'Done';

  @override
  String get signOut3 => 'Sign out?';

  @override
  String get youWillNeedYourPasswordToCome =>
      'You will need your password to come back.';

  @override
  String get bank => 'Bank';

  @override
  String get account => 'Account';

  @override
  String get tontine2 => 'Tontine';

  @override
  String get recentTransactions => 'Recent transactions';

  @override
  String get shareCalendar => 'Share calendar';

  @override
  String payoutOn(Object date) {
    return 'Payout on $date';
  }

  @override
  String get language => 'Language';

  @override
  String get usernameExample => 'firstname.lastname';

  @override
  String get searchByName => 'Name';

  @override
  String get home => 'Home';

  @override
  String get cashBalance => 'Cash balance';

  @override
  String get detail => 'Details';

  @override
  String myContributionOfMonth(Object period) {
    return 'My $period contribution';
  }

  @override
  String get myContributionThisWeek => 'My contribution this week';

  @override
  String get myContributionToday => 'My contribution today';

  @override
  String groupInMonth(Object month) {
    return 'The group in $month';
  }

  @override
  String get groupThisWeek => 'The group this week';

  @override
  String get groupToday => 'The group today';

  @override
  String get contributionPaid => 'Paid';

  @override
  String get contributionToApprove => 'To approve';

  @override
  String get contributionToPay => 'To pay';

  @override
  String get contributionLate => 'Late';

  @override
  String get contributionUpToDate => 'Up to date';

  @override
  String get includedInYourPayout => 'Included in your payout';

  @override
  String amountPaidOn(Object amount, Object date) {
    return '$amount paid on $date';
  }

  @override
  String amountAwaitingApproval(Object amount) {
    return '$amount awaiting approval';
  }

  @override
  String amountDueOn(Object amount, Object date) {
    return '$amount due on $date';
  }

  @override
  String amountDue(Object amount) {
    return '$amount due';
  }

  @override
  String amountLeftOf(Object amount, Object total) {
    return '$amount left of $total';
  }

  @override
  String dueOnDate(Object date) {
    return 'Due on $date';
  }

  @override
  String get noPaymentYet => 'No payment yet';

  @override
  String fundLeftToPay(Object amount) {
    return 'Fund: $amount to pay';
  }

  @override
  String get declareMyPayment => 'Record my payment';

  @override
  String upToDateOutOf(int done, int total) {
    return '$done of $total up to date';
  }

  @override
  String waitingFor(Object names) {
    return 'Waiting for: $names';
  }

  @override
  String toApproveList(Object names) {
    return 'To approve: $names';
  }

  @override
  String get youInList => 'you';

  @override
  String get youAlone => 'You';

  @override
  String namesAndOthers(int count, Object names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count others',
      one: '1 other',
    );
    return '$names and $_temp0';
  }

  @override
  String get seeAll => 'See all';

  @override
  String receivesThePotOn(Object date) {
    return 'Receives the pot on $date';
  }

  @override
  String youReceiveThePotOn(Object date) {
    return 'You receive the pot on $date';
  }

  @override
  String shareThePotOn(Object date) {
    return 'Share the pot on $date';
  }

  @override
  String nextOn(Object date) {
    return 'Next, on $date';
  }

  @override
  String get unableToLoadContributions =>
      'Unable to load the contributions. Check your connection.';

  @override
  String get unableToLoadShares =>
      'Unable to load the shares. Check your connection.';

  @override
  String get addPayment => 'Payment';

  @override
  String get paymentsPlural => 'Payments';

  @override
  String get repaymentsPlural => 'Repayments';

  @override
  String get othersPlural => 'Other';

  @override
  String paymentsToApprove(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count payments to approve',
      one: '1 payment to approve',
    );
    return '$_temp0';
  }

  @override
  String get review => 'Review';

  @override
  String get search => 'Search';

  @override
  String unreadNotifications(int count) {
    return 'Notifications, $count unread';
  }

  @override
  String get yearTab => 'Year';

  @override
  String includingFund(Object amount) {
    return 'including $amount for the fund';
  }

  @override
  String contributionAndFund(Object contribution, Object fund) {
    return '$contribution contribution + $fund fund';
  }

  @override
  String get contributionAndFundTitle => 'Contribution and fund';

  @override
  String get contributionPerShare => 'Contribution per share';

  @override
  String get enableTheFund => 'Enable the fund';

  @override
  String get theFundIsTakenFromEachPayment =>
      'It is taken from the members’ payments, once per period.';

  @override
  String get fundPerShare => 'Fund per share';

  @override
  String eachSharePays(Object detail, Object total) {
    return 'Each share pays $total: $detail.';
  }

  @override
  String get contributionReminders => 'Contribution reminders';

  @override
  String get remindMembersToPay => 'Remind members to pay';

  @override
  String get reminderExplanation =>
      'Each member is notified on their phone before the payout date, then the day after if their payment is missing. The member receiving the pot is not reminded.';

  @override
  String get firstReminder => 'First reminder';

  @override
  String get reminderSameDay => 'On the day';

  @override
  String reminderDaysBefore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days before',
      one: '1 day before',
    );
    return '$_temp0';
  }

  @override
  String reminderDueOn(Object date) {
    return 'Your contribution is due on $date.';
  }

  @override
  String reminderAmountDueOn(Object amount, Object date) {
    return 'Your contribution of $amount is due on $date.';
  }

  @override
  String reminderLate(Object date) {
    return 'The $date due date has passed. If you have not done so yet, please pay your contribution.';
  }

  @override
  String get potHandover => 'Pot hand-over';

  @override
  String get recordPotHandover => 'Record pot hand-overs';

  @override
  String get potHandoverExplanation =>
      'The treasurer records each pot handed over: its amount is taken off the cash balance and the recipient can confirm they received it.';

  @override
  String get recordHandover => 'Record hand-over';

  @override
  String potHandedTo(Object name) {
    return 'Pot handed to $name';
  }

  @override
  String handedOverOn(Object date) {
    return 'Handed over on $date';
  }

  @override
  String ownContributionDeducted(Object amount) {
    return 'Their unpaid contribution ($amount) is already deducted.';
  }

  @override
  String balanceAfterHandover(Object amount) {
    return 'Cash balance after the hand-over: $amount';
  }

  @override
  String get onlyPotsStillInBalance =>
      'Only record a pot that has not been taken off the balance yet.';

  @override
  String get potExceedsBalance => 'The pot is more than the cash balance.';

  @override
  String didYouReceiveThePot(Object amount) {
    return 'Did you receive the pot of $amount?';
  }

  @override
  String get confirmReceipt => 'Confirm receipt';

  @override
  String get receiptConfirmed => 'Receipt confirmed';

  @override
  String get awaitingConfirmation => 'To be confirmed';

  @override
  String get cancelHandover => 'Cancel the hand-over';

  @override
  String cancelHandoverQuestion(Object amount, Object name) {
    return 'Cancel the $amount hand-over to $name? The amount will return to the balance.';
  }

  @override
  String get keep => 'Keep';

  @override
  String get unpaidContribution => 'Unpaid contribution';

  @override
  String get repeatedLateness => 'Repeated lateness';

  @override
  String get repeatedAbsences => 'Repeated absences';

  @override
  String get rulesNotFollowed => 'Rules not followed';

  @override
  String get reportReason => 'Reason';

  @override
  String get chooseAReason => 'Choose a reason';

  @override
  String get reportExplanation => 'Explanation';

  @override
  String get explainTheReason => 'Explain the reason';

  @override
  String get reportsVisibleToCommitteeOnly =>
      'Visible to this tontine’s committee only. Keep to the facts.';

  @override
  String get memberReportSaved => 'Report saved';

  @override
  String get reportMember => 'Report to committee';

  @override
  String reportMemberNamed(Object name) {
    return 'Report $name to the committee';
  }

  @override
  String get saveReport => 'Save report';

  @override
  String get memberReports => 'Reported members';

  @override
  String get noMemberReports => 'No current reports.';

  @override
  String reportedByOn(Object name, Object date) {
    return 'Reported by $name, $date';
  }

  @override
  String get removedFromTheTontine => 'Removed from the tontine';

  @override
  String get withdrawReport => 'Withdraw report';

  @override
  String withdrawReportQuestion(Object name) {
    return 'Withdraw this report about $name? A record is kept.';
  }

  @override
  String get reportAgain => 'Add a report';

  @override
  String get reportAsProblematic => 'Report this member as problematic';

  @override
  String reportCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reports',
      one: '$count report',
    );
    return '$_temp0';
  }

  @override
  String get reportsSharedNote =>
      'The committee and the reported person can read this report. After 7 days and for one year, it also counts in the warning shown to presidents who want to add them to another tontine, without the reason. Keep to the facts, and withdraw it as soon as the problem is solved.';

  @override
  String contestedBy(Object name) {
    return 'Contested: $name';
  }

  @override
  String get reportMaintained => 'Upheld by the committee';

  @override
  String get maintainReport => 'Uphold report';

  @override
  String memberReportedElsewhere(Object name) {
    return 'Check the profile of $name';
  }

  @override
  String get warningNotVerified =>
      'This information comes from the committee of one or more tontines. Thoua has not verified it: talk to the person before deciding.';

  @override
  String get addAnyway => 'Add anyway';

  @override
  String get doNotAdd => 'Do not add';

  @override
  String get reportsAboutYou => 'Reports about you';

  @override
  String get contestationPending =>
      'Contested: other tontines are no longer warned until the committee replies.';

  @override
  String reportSharedBetween(Object name, Object date) {
    return 'Counts in the warning to other tontines from $name to $date, without the reason.';
  }

  @override
  String get contestReport => 'Contest';

  @override
  String get contestationNote =>
      'The committee will read your explanation. You can contest only once.';

  @override
  String get sendContestation => 'Send';

  @override
  String get excludedElsewhere => 'Removed from a tontine';

  @override
  String get sanctionedElsewhere => 'Penalty in a tontine';

  @override
  String get savingsChallenge => 'Savings challenge';

  @override
  String get savingsChallengeIntro =>
      'Choose an amount and a rhythm. Everyone saves on their own, ticks their steps and sees how the group is doing.';

  @override
  String get startAChallenge => 'Start a challenge';

  @override
  String get startTheChallenge => 'Start the challenge';

  @override
  String get challengeName => 'Challenge name';

  @override
  String get challengeNameNeeded => 'Give the challenge a name';

  @override
  String get everyWeek => 'Every week';

  @override
  String get everyMonth => 'Every month';

  @override
  String get firstWeekAmount => 'Amount for the first week';

  @override
  String get firstMonthAmount => 'Amount for the first month';

  @override
  String get addedEachWeek => 'Added each week';

  @override
  String get addedEachMonth => 'Added each month';

  @override
  String get zeroKeepsTheSameAmount => '0 to keep the same amount throughout';

  @override
  String get numberOfWeeks => 'Number of weeks';

  @override
  String get numberOfMonths => 'Number of months';

  @override
  String get between2And52 => 'Between 2 and 52';

  @override
  String challengePreview(Object last, Object goal) {
    return 'Last amount: $last. Goal for each person: $goal.';
  }

  @override
  String get savingsStayWithMembers =>
      'Everyone keeps their own money. Nothing is added to the tontine balance.';

  @override
  String youSavedOf(Object saved, Object goal) {
    return 'You have saved $saved of $goal';
  }

  @override
  String savingsParticipants(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count participants',
      one: '1 participant',
      zero: 'No one has joined yet',
    );
    return '$_temp0';
  }

  @override
  String get challengeStopped => 'Stopped';

  @override
  String get challengeFinished => 'Finished';

  @override
  String startsOn(Object date) {
    return 'Starts on $date';
  }

  @override
  String weekOf(int step, int count) {
    return 'Week $step of $count';
  }

  @override
  String monthOf(int step, int count) {
    return 'Month $step of $count';
  }

  @override
  String weekNumber(int step) {
    return 'Week $step';
  }

  @override
  String monthNumber(int step) {
    return 'Month $step';
  }

  @override
  String fromDate(Object date) {
    return 'from $date';
  }

  @override
  String get noChallengeYet => 'No challenge yet.';

  @override
  String sameEachWeek(Object amount) {
    return '$amount every week';
  }

  @override
  String sameEachMonth(Object amount) {
    return '$amount every month';
  }

  @override
  String growsEachWeek(Object amount, Object more) {
    return '$amount the first week, then $more more each week';
  }

  @override
  String growsEachMonth(Object amount, Object more) {
    return '$amount the first month, then $more more each month';
  }

  @override
  String goalForEach(Object goal) {
    return 'Goal for each person: $goal';
  }

  @override
  String get joinTheChallenge => 'Join';

  @override
  String get joiningShowsYourProgress =>
      'If you join, the tontine members will see the steps you tick and the matching total.';

  @override
  String get leaveTheChallenge => 'Leave the challenge';

  @override
  String get leaveChallengeQuestion =>
      'Leave the challenge? Your ticked steps will be erased.';

  @override
  String get stopTheChallenge => 'Stop the challenge';

  @override
  String get stopChallengeQuestion =>
      'Stop the challenge for the whole group? Progress stays visible, but no one can tick any more steps.';

  @override
  String get mySavings => 'My savings';

  @override
  String nextAmountOn(Object amount, Object date) {
    return 'Next: $amount on $date';
  }

  @override
  String get everyonesProgress => 'Everyone’s progress';

  @override
  String savedInSteps(Object amount, int done, int count) {
    return '$amount (steps ticked: $done of $count)';
  }

  @override
  String get pastChallenges => 'Past challenges';

  @override
  String get savingsChallenges => 'Savings challenges';

  @override
  String get enableSavingsChallenges => 'Offer savings challenges';

  @override
  String get savingsChallengesExplanation =>
      'The committee starts a challenge, each member chooses whether to join and ticks what they have saved. The tontine balance does not change.';

  @override
  String get reportContent => 'Report this content';

  @override
  String get whyReportThisContent => 'Why are you reporting this?';

  @override
  String get reasonOffensive => 'Offensive content';

  @override
  String get reasonHarassment => 'Harassment';

  @override
  String get reasonFalse => 'False or misleading';

  @override
  String get reasonOther => 'Other';

  @override
  String get reportMailSubject => 'Thoua: report content';

  @override
  String reportMailBody(
    Object type,
    Object contentId,
    Object tontineId,
    Object reason,
  ) {
    return 'Type: $type\nContent no. $contentId\nTontine no. $tontineId\nReason: $reason\n\nDetails (optional):\n';
  }

  @override
  String get hideThisMembersContent => 'Hide this member\'s content';

  @override
  String hideContentOf(Object name) {
    return 'Hide content from $name?';
  }

  @override
  String get hideContentDetails =>
      'You will no longer see their events or reports on this device. Payments and the treasury stay visible.\n\nTo undo: Account, then Hidden members.';

  @override
  String get hide => 'Hide';

  @override
  String contentHidden(Object name) {
    return 'Content from $name hidden';
  }

  @override
  String get hiddenMembers => 'Hidden members';

  @override
  String get noHiddenMembers => 'You have not hidden any members.';

  @override
  String get closeWindow => 'Close';

  @override
  String get showAgain => 'Show';

  @override
  String get helpAndContact => 'Help and contact';

  @override
  String get helpMailSubject => 'Thoua: help';

  @override
  String get writeToUs => 'Write to us';

  @override
  String noMailAppWriteTo(Object address) {
    return 'No mail app could be opened. Write to us at $address.';
  }

  @override
  String get copyTheMessage => 'Copy the message';

  @override
  String get messageCopied => 'Message copied';

  @override
  String get meetingReport => 'Meeting report';

  @override
  String get seriousReportsSharedNote =>
      'Only serious facts count in the warning shown to presidents of other tontines: unpaid contribution, broken rules, suspension or removal. Withdraw the report as soon as the problem is solved.';

  @override
  String get anotherCommitteeMemberMustAnswer =>
      'Another committee member must answer this contestation.';

  @override
  String get askThoua => 'Ask Thoua to decide';

  @override
  String get appealNote =>
      'Thoua will read your explanation and decide. Until then, other tontines are no longer warned. You can ask only once.';

  @override
  String get appealPending =>
      'Thoua is reviewing your request: other tontines are not warned in the meantime.';

  @override
  String get appealRejected => 'Upheld by Thoua';

  @override
  String get profileNotChecked => 'Profile not checked';

  @override
  String get tooManyProfileChecks =>
      'You have checked too many profiles in 24 hours. Try again tomorrow, or add this person without a check.';
}
