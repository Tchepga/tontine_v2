import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'localization/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fr'),
  ];

  /// App name
  ///
  /// In en, this message translates to:
  /// **'Thoua'**
  String get appTitle;

  /// No description provided for @newEvent.
  ///
  /// In en, this message translates to:
  /// **'New event'**
  String get newEvent;

  /// No description provided for @aNewEventHasBeenCreated.
  ///
  /// In en, this message translates to:
  /// **'A new event \"{title}\" has been created'**
  String aNewEventHasBeenCreated(Object title);

  /// No description provided for @eventUpdated.
  ///
  /// In en, this message translates to:
  /// **'Event updated'**
  String get eventUpdated;

  /// No description provided for @theEventHasBeenUpdated.
  ///
  /// In en, this message translates to:
  /// **'The event \"{title}\" has been updated'**
  String theEventHasBeenUpdated(Object title);

  /// No description provided for @eventDeleted.
  ///
  /// In en, this message translates to:
  /// **'Event deleted'**
  String get eventDeleted;

  /// No description provided for @theEventHasBeenDeleted.
  ///
  /// In en, this message translates to:
  /// **'The event \"{eventId}\" has been deleted'**
  String theEventHasBeenDeleted(Object eventId);

  /// No description provided for @member.
  ///
  /// In en, this message translates to:
  /// **'Member #{memberId}'**
  String member(Object memberId);

  /// No description provided for @contribution.
  ///
  /// In en, this message translates to:
  /// **'Contribution'**
  String get contribution;

  /// No description provided for @repayment.
  ///
  /// In en, this message translates to:
  /// **'Repayment'**
  String get repayment;

  /// No description provided for @penalty.
  ///
  /// In en, this message translates to:
  /// **'Penalty'**
  String get penalty;

  /// No description provided for @other.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get other;

  /// No description provided for @fund.
  ///
  /// In en, this message translates to:
  /// **'Fund'**
  String get fund;

  /// No description provided for @meeting.
  ///
  /// In en, this message translates to:
  /// **'Meeting'**
  String get meeting;

  /// No description provided for @birthday.
  ///
  /// In en, this message translates to:
  /// **'Birthday'**
  String get birthday;

  /// No description provided for @wedding.
  ///
  /// In en, this message translates to:
  /// **'Wedding'**
  String get wedding;

  /// No description provided for @party.
  ///
  /// In en, this message translates to:
  /// **'Party'**
  String get party;

  /// No description provided for @conference.
  ///
  /// In en, this message translates to:
  /// **'Conference'**
  String get conference;

  /// No description provided for @workshop.
  ///
  /// In en, this message translates to:
  /// **'Workshop'**
  String get workshop;

  /// No description provided for @seminar.
  ///
  /// In en, this message translates to:
  /// **'Seminar'**
  String get seminar;

  /// No description provided for @funeral.
  ///
  /// In en, this message translates to:
  /// **'Funeral'**
  String get funeral;

  /// No description provided for @illness.
  ///
  /// In en, this message translates to:
  /// **'Illness'**
  String get illness;

  /// No description provided for @birth.
  ///
  /// In en, this message translates to:
  /// **'Birth'**
  String get birth;

  /// No description provided for @daily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get daily;

  /// No description provided for @weekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get weekly;

  /// No description provided for @monthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get monthly;

  /// No description provided for @president.
  ///
  /// In en, this message translates to:
  /// **'President'**
  String get president;

  /// No description provided for @vicePresident.
  ///
  /// In en, this message translates to:
  /// **'Vice president'**
  String get vicePresident;

  /// No description provided for @treasurer.
  ///
  /// In en, this message translates to:
  /// **'Treasurer'**
  String get treasurer;

  /// No description provided for @manager.
  ///
  /// In en, this message translates to:
  /// **'Manager'**
  String get manager;

  /// No description provided for @secretary.
  ///
  /// In en, this message translates to:
  /// **'Secretary'**
  String get secretary;

  /// No description provided for @member2.
  ///
  /// In en, this message translates to:
  /// **'Member'**
  String get member2;

  /// No description provided for @allRightsFullManagement.
  ///
  /// In en, this message translates to:
  /// **'All rights - Full management'**
  String get allRightsFullManagement;

  /// No description provided for @extendedRightsExceptActionsReservedForThe.
  ///
  /// In en, this message translates to:
  /// **'Extended rights (except actions reserved for the president)'**
  String get extendedRightsExceptActionsReservedForThe;

  /// No description provided for @treasuryManagement.
  ///
  /// In en, this message translates to:
  /// **'Treasury management'**
  String get treasuryManagement;

  /// No description provided for @loanApproval.
  ///
  /// In en, this message translates to:
  /// **'Loan approval'**
  String get loanApproval;

  /// No description provided for @committeeAndPenaltyManagement.
  ///
  /// In en, this message translates to:
  /// **'Committee and penalty management'**
  String get committeeAndPenaltyManagement;

  /// No description provided for @reportManagement.
  ///
  /// In en, this message translates to:
  /// **'Report management'**
  String get reportManagement;

  /// No description provided for @viewAndRequestLoans.
  ///
  /// In en, this message translates to:
  /// **'View and request loans'**
  String get viewAndRequestLoans;

  /// No description provided for @viewOnly.
  ///
  /// In en, this message translates to:
  /// **'View only'**
  String get viewOnly;

  /// No description provided for @pending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get pending;

  /// No description provided for @approved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get approved;

  /// No description provided for @rejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get rejected;

  /// No description provided for @paid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get paid;

  /// No description provided for @cancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get cancelled;

  /// No description provided for @approved2.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get approved2;

  /// No description provided for @shareSystem.
  ///
  /// In en, this message translates to:
  /// **'Share system'**
  String get shareSystem;

  /// No description provided for @auctionSystem.
  ///
  /// In en, this message translates to:
  /// **'Auction system'**
  String get auctionSystem;

  /// No description provided for @membersReceiveTheirShareInASet.
  ///
  /// In en, this message translates to:
  /// **'Members receive their share in a set order'**
  String get membersReceiveTheirShareInASet;

  /// No description provided for @membersBidToGetTheAvailableFunds.
  ///
  /// In en, this message translates to:
  /// **'Members bid to get the available funds'**
  String get membersBidToGetTheAvailableFunds;

  /// No description provided for @active.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get active;

  /// No description provided for @closed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get closed;

  /// No description provided for @rotating.
  ///
  /// In en, this message translates to:
  /// **'Rotating'**
  String get rotating;

  /// No description provided for @cumulative.
  ///
  /// In en, this message translates to:
  /// **'Cumulative'**
  String get cumulative;

  /// No description provided for @deposit.
  ///
  /// In en, this message translates to:
  /// **'Deposit'**
  String get deposit;

  /// No description provided for @report.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get report;

  /// No description provided for @loan.
  ///
  /// In en, this message translates to:
  /// **'Loan'**
  String get loan;

  /// No description provided for @event.
  ///
  /// In en, this message translates to:
  /// **'Event'**
  String get event;

  /// No description provided for @reminder.
  ///
  /// In en, this message translates to:
  /// **'Reminder'**
  String get reminder;

  /// No description provided for @financialPenalty.
  ///
  /// In en, this message translates to:
  /// **'Financial penalty'**
  String get financialPenalty;

  /// No description provided for @suspension.
  ///
  /// In en, this message translates to:
  /// **'Suspension'**
  String get suspension;

  /// No description provided for @warning.
  ///
  /// In en, this message translates to:
  /// **'Warning'**
  String get warning;

  /// No description provided for @exclusion.
  ///
  /// In en, this message translates to:
  /// **'Exclusion'**
  String get exclusion;

  /// No description provided for @notProvided.
  ///
  /// In en, this message translates to:
  /// **'not provided'**
  String get notProvided;

  /// No description provided for @reportCreated.
  ///
  /// In en, this message translates to:
  /// **'Report created'**
  String get reportCreated;

  /// No description provided for @aNewReportHasBeenCreated.
  ///
  /// In en, this message translates to:
  /// **'A new report has been created'**
  String get aNewReportHasBeenCreated;

  /// No description provided for @penaltyCreated.
  ///
  /// In en, this message translates to:
  /// **'Penalty created'**
  String get penaltyCreated;

  /// No description provided for @aNewPenaltyHasBeenCreated.
  ///
  /// In en, this message translates to:
  /// **'A new penalty has been created'**
  String get aNewPenaltyHasBeenCreated;

  /// No description provided for @payoutRecorded.
  ///
  /// In en, this message translates to:
  /// **'Payout recorded'**
  String get payoutRecorded;

  /// No description provided for @thePotPayoutHasBeenRecorded.
  ///
  /// In en, this message translates to:
  /// **'The pot payout has been recorded'**
  String get thePotPayoutHasBeenRecorded;

  /// No description provided for @forgottenPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgotten password'**
  String get forgottenPassword;

  /// No description provided for @enterYourEmailAddressToReceiveA.
  ///
  /// In en, this message translates to:
  /// **'Enter your email address to receive a reset link'**
  String get enterYourEmailAddressToReceiveA;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @emailIsRequired.
  ///
  /// In en, this message translates to:
  /// **'Email is required'**
  String get emailIsRequired;

  /// No description provided for @pleaseEnterAValidEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email'**
  String get pleaseEnterAValidEmail;

  /// No description provided for @yourEmailExampleCom.
  ///
  /// In en, this message translates to:
  /// **'your.email@example.com'**
  String get yourEmailExampleCom;

  /// No description provided for @sending.
  ///
  /// In en, this message translates to:
  /// **'Sending...'**
  String get sending;

  /// No description provided for @sendTheResetLink.
  ///
  /// In en, this message translates to:
  /// **'Send the reset link'**
  String get sendTheResetLink;

  /// No description provided for @backToSignIn.
  ///
  /// In en, this message translates to:
  /// **'Back to sign in'**
  String get backToSignIn;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Error: {error}'**
  String error(Object error);

  /// No description provided for @france.
  ///
  /// In en, this message translates to:
  /// **'France'**
  String get france;

  /// No description provided for @belgium.
  ///
  /// In en, this message translates to:
  /// **'Belgium'**
  String get belgium;

  /// No description provided for @switzerland.
  ///
  /// In en, this message translates to:
  /// **'Switzerland'**
  String get switzerland;

  /// No description provided for @canada.
  ///
  /// In en, this message translates to:
  /// **'Canada'**
  String get canada;

  /// No description provided for @unitedStates.
  ///
  /// In en, this message translates to:
  /// **'United States'**
  String get unitedStates;

  /// No description provided for @unitedKingdom.
  ///
  /// In en, this message translates to:
  /// **'United Kingdom'**
  String get unitedKingdom;

  /// No description provided for @germany.
  ///
  /// In en, this message translates to:
  /// **'Germany'**
  String get germany;

  /// No description provided for @spain.
  ///
  /// In en, this message translates to:
  /// **'Spain'**
  String get spain;

  /// No description provided for @italy.
  ///
  /// In en, this message translates to:
  /// **'Italy'**
  String get italy;

  /// No description provided for @portugal.
  ///
  /// In en, this message translates to:
  /// **'Portugal'**
  String get portugal;

  /// No description provided for @netherlands.
  ///
  /// In en, this message translates to:
  /// **'Netherlands'**
  String get netherlands;

  /// No description provided for @senegal.
  ///
  /// In en, this message translates to:
  /// **'Senegal'**
  String get senegal;

  /// No description provided for @ivoryCoast.
  ///
  /// In en, this message translates to:
  /// **'Ivory Coast'**
  String get ivoryCoast;

  /// No description provided for @cameroon.
  ///
  /// In en, this message translates to:
  /// **'Cameroon'**
  String get cameroon;

  /// No description provided for @madagascar.
  ///
  /// In en, this message translates to:
  /// **'Madagascar'**
  String get madagascar;

  /// No description provided for @mali.
  ///
  /// In en, this message translates to:
  /// **'Mali'**
  String get mali;

  /// No description provided for @burkinaFaso.
  ///
  /// In en, this message translates to:
  /// **'Burkina Faso'**
  String get burkinaFaso;

  /// No description provided for @benin.
  ///
  /// In en, this message translates to:
  /// **'Benin'**
  String get benin;

  /// No description provided for @togo.
  ///
  /// In en, this message translates to:
  /// **'Togo'**
  String get togo;

  /// No description provided for @guinea.
  ///
  /// In en, this message translates to:
  /// **'Guinea'**
  String get guinea;

  /// No description provided for @niger.
  ///
  /// In en, this message translates to:
  /// **'Niger'**
  String get niger;

  /// No description provided for @chad.
  ///
  /// In en, this message translates to:
  /// **'Chad'**
  String get chad;

  /// No description provided for @centralAfricanRepublic.
  ///
  /// In en, this message translates to:
  /// **'Central African Republic'**
  String get centralAfricanRepublic;

  /// No description provided for @congo.
  ///
  /// In en, this message translates to:
  /// **'Congo'**
  String get congo;

  /// No description provided for @drCongo.
  ///
  /// In en, this message translates to:
  /// **'DR Congo'**
  String get drCongo;

  /// No description provided for @gabon.
  ///
  /// In en, this message translates to:
  /// **'Gabon'**
  String get gabon;

  /// No description provided for @mauritania.
  ///
  /// In en, this message translates to:
  /// **'Mauritania'**
  String get mauritania;

  /// No description provided for @algeria.
  ///
  /// In en, this message translates to:
  /// **'Algeria'**
  String get algeria;

  /// No description provided for @morocco.
  ///
  /// In en, this message translates to:
  /// **'Morocco'**
  String get morocco;

  /// No description provided for @tunisia.
  ///
  /// In en, this message translates to:
  /// **'Tunisia'**
  String get tunisia;

  /// No description provided for @egypt.
  ///
  /// In en, this message translates to:
  /// **'Egypt'**
  String get egypt;

  /// No description provided for @ethiopia.
  ///
  /// In en, this message translates to:
  /// **'Ethiopia'**
  String get ethiopia;

  /// No description provided for @kenya.
  ///
  /// In en, this message translates to:
  /// **'Kenya'**
  String get kenya;

  /// No description provided for @nigeria.
  ///
  /// In en, this message translates to:
  /// **'Nigeria'**
  String get nigeria;

  /// No description provided for @southAfrica.
  ///
  /// In en, this message translates to:
  /// **'South Africa'**
  String get southAfrica;

  /// No description provided for @ghana.
  ///
  /// In en, this message translates to:
  /// **'Ghana'**
  String get ghana;

  /// No description provided for @angola.
  ///
  /// In en, this message translates to:
  /// **'Angola'**
  String get angola;

  /// No description provided for @mozambique.
  ///
  /// In en, this message translates to:
  /// **'Mozambique'**
  String get mozambique;

  /// No description provided for @zimbabwe.
  ///
  /// In en, this message translates to:
  /// **'Zimbabwe'**
  String get zimbabwe;

  /// No description provided for @tanzania.
  ///
  /// In en, this message translates to:
  /// **'Tanzania'**
  String get tanzania;

  /// No description provided for @uganda.
  ///
  /// In en, this message translates to:
  /// **'Uganda'**
  String get uganda;

  /// No description provided for @rwanda.
  ///
  /// In en, this message translates to:
  /// **'Rwanda'**
  String get rwanda;

  /// No description provided for @burundi.
  ///
  /// In en, this message translates to:
  /// **'Burundi'**
  String get burundi;

  /// No description provided for @createAnAccount.
  ///
  /// In en, this message translates to:
  /// **'Create an account'**
  String get createAnAccount;

  /// No description provided for @joinOurCommunityOfTontines.
  ///
  /// In en, this message translates to:
  /// **'Join our community of tontines'**
  String get joinOurCommunityOfTontines;

  /// No description provided for @firstName.
  ///
  /// In en, this message translates to:
  /// **'First name'**
  String get firstName;

  /// No description provided for @thisFieldIsRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get thisFieldIsRequired;

  /// No description provided for @lastName.
  ///
  /// In en, this message translates to:
  /// **'Last name'**
  String get lastName;

  /// No description provided for @emailRecommended.
  ///
  /// In en, this message translates to:
  /// **'Email (recommended)'**
  String get emailRecommended;

  /// No description provided for @invalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Invalid email'**
  String get invalidEmail;

  /// No description provided for @ifYourEmailIsValidYouWill.
  ///
  /// In en, this message translates to:
  /// **'If your email is valid, you will receive a confirmation message with your sign-in details.'**
  String get ifYourEmailIsValidYouWill;

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phone;

  /// No description provided for @security.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get security;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @atLeast8CharactersRequired.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters required'**
  String get atLeast8CharactersRequired;

  /// No description provided for @thePasswordMustContainAtLeast8.
  ///
  /// In en, this message translates to:
  /// **'The password must contain\nat least 8 characters'**
  String get thePasswordMustContainAtLeast8;

  /// No description provided for @confirmThePassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm the password'**
  String get confirmThePassword;

  /// No description provided for @thePasswordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'The passwords do not match'**
  String get thePasswordsDoNotMatch;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Sign up'**
  String get signUp;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyPolicy;

  /// No description provided for @alreadyHaveAnAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? '**
  String get alreadyHaveAnAccount;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @howToSignIn.
  ///
  /// In en, this message translates to:
  /// **'How to sign in'**
  String get howToSignIn;

  /// No description provided for @yourUsernameWillBeGeneratedAutomatically.
  ///
  /// In en, this message translates to:
  /// **'Your username will be generated automatically:'**
  String get yourUsernameWillBeGeneratedAutomatically;

  /// No description provided for @formatFirstnameLastnameInLowerCaseWithout.
  ///
  /// In en, this message translates to:
  /// **'Format: firstname.lastname in lower case, without accents or spaces (e.g. Jean Dupont → jean.dupont).'**
  String get formatFirstnameLastnameInLowerCaseWithout;

  /// No description provided for @toSignInUseThisUsernameAnd.
  ///
  /// In en, this message translates to:
  /// **'To sign in, use this username and the password chosen below.'**
  String get toSignInUseThisUsernameAnd;

  /// No description provided for @country.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get country;

  /// No description provided for @pleaseSelectACountry.
  ///
  /// In en, this message translates to:
  /// **'Please select a country'**
  String get pleaseSelectACountry;

  /// No description provided for @anAccountAlreadyExistsWithTheseDetails.
  ///
  /// In en, this message translates to:
  /// **'An account already exists with these details. Please sign in.'**
  String get anAccountAlreadyExistsWithTheseDetails;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// No description provided for @invalidInformationCheckTheFormFields.
  ///
  /// In en, this message translates to:
  /// **'Invalid information. Check the form fields.'**
  String get invalidInformationCheckTheFormFields;

  /// No description provided for @signUpFailed.
  ///
  /// In en, this message translates to:
  /// **'Sign-up failed'**
  String get signUpFailed;

  /// No description provided for @aConfirmationEmailWithYourSignIn.
  ///
  /// In en, this message translates to:
  /// **'A confirmation email with your sign-in details has been sent to your address.'**
  String get aConfirmationEmailWithYourSignIn;

  /// No description provided for @yourEmailHasBeenSavedIfYou.
  ///
  /// In en, this message translates to:
  /// **'Your email has been saved. If you do not receive a message, use the details below to sign in.'**
  String get yourEmailHasBeenSavedIfYou;

  /// No description provided for @writeDownYourUsernameWithoutAnEmail.
  ///
  /// In en, this message translates to:
  /// **'Write down your username: without an email, we will not be able to send it to you again.'**
  String get writeDownYourUsernameWithoutAnEmail;

  /// No description provided for @signUpComplete.
  ///
  /// In en, this message translates to:
  /// **'Sign-up complete'**
  String get signUpComplete;

  /// No description provided for @youCanNowSignInWith.
  ///
  /// In en, this message translates to:
  /// **'You can now sign in with:'**
  String get youCanNowSignInWith;

  /// No description provided for @username.
  ///
  /// In en, this message translates to:
  /// **'Username: {username}'**
  String username(Object username);

  /// No description provided for @passwordTheOneYouHaveJustChosen.
  ///
  /// In en, this message translates to:
  /// **'Password: the one you have just chosen'**
  String get passwordTheOneYouHaveJustChosen;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPassword;

  /// No description provided for @enterYourNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter your new password'**
  String get enterYourNewPassword;

  /// No description provided for @theNewPasswordIsRequired.
  ///
  /// In en, this message translates to:
  /// **'The new password is required'**
  String get theNewPasswordIsRequired;

  /// No description provided for @thePasswordMustContainAtLeast6.
  ///
  /// In en, this message translates to:
  /// **'The password must contain at least 6 characters'**
  String get thePasswordMustContainAtLeast6;

  /// No description provided for @passwordConfirmationIsRequired.
  ///
  /// In en, this message translates to:
  /// **'Password confirmation is required'**
  String get passwordConfirmationIsRequired;

  /// No description provided for @confirmYourNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm your new password'**
  String get confirmYourNewPassword;

  /// No description provided for @resetting.
  ///
  /// In en, this message translates to:
  /// **'Resetting...'**
  String get resetting;

  /// No description provided for @resetThePassword.
  ///
  /// In en, this message translates to:
  /// **'Reset the password'**
  String get resetThePassword;

  /// No description provided for @resetTokenNotFound.
  ///
  /// In en, this message translates to:
  /// **'Reset token not found'**
  String get resetTokenNotFound;

  /// No description provided for @yourPasswordHasBeenReset.
  ///
  /// In en, this message translates to:
  /// **'Your password has been reset'**
  String get yourPasswordHasBeenReset;

  /// No description provided for @treasury.
  ///
  /// In en, this message translates to:
  /// **'Treasury'**
  String get treasury;

  /// No description provided for @transactions.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get transactions;

  /// No description provided for @seeMore.
  ///
  /// In en, this message translates to:
  /// **'See more'**
  String get seeMore;

  /// No description provided for @unableToLoadThePaymentsCheckYour.
  ///
  /// In en, this message translates to:
  /// **'Unable to load the payments. Check your connection.'**
  String get unableToLoadThePaymentsCheckYour;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @currentBalance.
  ///
  /// In en, this message translates to:
  /// **'Current balance'**
  String get currentBalance;

  /// No description provided for @availableFunds.
  ///
  /// In en, this message translates to:
  /// **'Available funds'**
  String get availableFunds;

  /// No description provided for @seeSharesByMember.
  ///
  /// In en, this message translates to:
  /// **'See shares by member'**
  String get seeSharesByMember;

  /// No description provided for @type.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get type;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @pendingPayments.
  ///
  /// In en, this message translates to:
  /// **'Pending payments ({pendingDeposits})'**
  String pendingPayments(Object pendingDeposits);

  /// No description provided for @showLess.
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get showLess;

  /// No description provided for @seeOtherPendingPayments.
  ///
  /// In en, this message translates to:
  /// **'{pendingDeposits,plural,=1{See 1 other pending payment}other{See {pendingDeposits} other pending payments}}'**
  String seeOtherPendingPayments(int pendingDeposits);

  /// No description provided for @approve.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get approve;

  /// No description provided for @reject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get reject;

  /// No description provided for @noTransactionFound.
  ///
  /// In en, this message translates to:
  /// **'No transaction found'**
  String get noTransactionFound;

  /// No description provided for @changeYourFiltersOrAddANew.
  ///
  /// In en, this message translates to:
  /// **'Change your filters or add a new transaction'**
  String get changeYourFiltersOrAddANew;

  /// No description provided for @paymentApproved.
  ///
  /// In en, this message translates to:
  /// **'Payment approved'**
  String get paymentApproved;

  /// No description provided for @unableToApproveThePayment.
  ///
  /// In en, this message translates to:
  /// **'Unable to approve the payment: {error}'**
  String unableToApproveThePayment(Object error);

  /// No description provided for @paymentRejected.
  ///
  /// In en, this message translates to:
  /// **'Payment rejected'**
  String get paymentRejected;

  /// No description provided for @unableToRejectThePayment.
  ///
  /// In en, this message translates to:
  /// **'Unable to reject the payment: {error}'**
  String unableToRejectThePayment(Object error);

  /// No description provided for @paymentsOpenOnceTheTontineIsFull.
  ///
  /// In en, this message translates to:
  /// **'Payments open once the tontine is full ({count} of {max} members). Add members or change the maximum in the settings.'**
  String paymentsOpenOnceTheTontineIsFull(Object count, Object max);

  /// No description provided for @firstSetThePayoutOrderInThe.
  ///
  /// In en, this message translates to:
  /// **'First set the payout order in the settings.'**
  String get firstSetThePayoutOrderInThe;

  /// No description provided for @editTheTransaction.
  ///
  /// In en, this message translates to:
  /// **'Edit the transaction'**
  String get editTheTransaction;

  /// No description provided for @newTransaction.
  ///
  /// In en, this message translates to:
  /// **'New transaction'**
  String get newTransaction;

  /// No description provided for @newPayment.
  ///
  /// In en, this message translates to:
  /// **'New payment'**
  String get newPayment;

  /// No description provided for @whoIsPaying.
  ///
  /// In en, this message translates to:
  /// **'Who is paying?'**
  String get whoIsPaying;

  /// No description provided for @me.
  ///
  /// In en, this message translates to:
  /// **'Me'**
  String get me;

  /// No description provided for @text1Member.
  ///
  /// In en, this message translates to:
  /// **'1 member'**
  String get text1Member;

  /// No description provided for @several.
  ///
  /// In en, this message translates to:
  /// **'Several'**
  String get several;

  /// No description provided for @searchForAMember.
  ///
  /// In en, this message translates to:
  /// **'Search for a member'**
  String get searchForAMember;

  /// No description provided for @tickTheMembersWhoPaidTheSame.
  ///
  /// In en, this message translates to:
  /// **'Tick the members who paid the same amount.'**
  String get tickTheMembersWhoPaidTheSame;

  /// No description provided for @beneficiary.
  ///
  /// In en, this message translates to:
  /// **'Beneficiary'**
  String get beneficiary;

  /// No description provided for @amount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amount;

  /// No description provided for @amountPaid.
  ///
  /// In en, this message translates to:
  /// **'Amount paid'**
  String get amountPaid;

  /// No description provided for @eG10000.
  ///
  /// In en, this message translates to:
  /// **'E.g. 10000'**
  String get eG10000;

  /// No description provided for @lastContribution.
  ///
  /// In en, this message translates to:
  /// **'Last contribution: {amount}'**
  String lastContribution(Object amount);

  /// No description provided for @paymentDate.
  ///
  /// In en, this message translates to:
  /// **'Payment date'**
  String get paymentDate;

  /// No description provided for @transactionType.
  ///
  /// In en, this message translates to:
  /// **'Transaction type'**
  String get transactionType;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get saveChanges;

  /// No description provided for @savePayments.
  ///
  /// In en, this message translates to:
  /// **'{selectedMemberIds,plural,=1{Save 1 payment}other{Save {selectedMemberIds} payments}}'**
  String savePayments(int selectedMemberIds);

  /// No description provided for @saveThePayment.
  ///
  /// In en, this message translates to:
  /// **'Save the payment'**
  String get saveThePayment;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @invalidAmount.
  ///
  /// In en, this message translates to:
  /// **'Invalid amount'**
  String get invalidAmount;

  /// No description provided for @selectAMember.
  ///
  /// In en, this message translates to:
  /// **'Select a member'**
  String get selectAMember;

  /// No description provided for @selectAtLeastOneMember.
  ///
  /// In en, this message translates to:
  /// **'Select at least one member'**
  String get selectAtLeastOneMember;

  /// No description provided for @transactionUpdated.
  ///
  /// In en, this message translates to:
  /// **'Transaction updated'**
  String get transactionUpdated;

  /// No description provided for @paymentsSaved.
  ///
  /// In en, this message translates to:
  /// **'{memberIds,plural,=1{1 payment saved}other{{memberIds} payments saved}}'**
  String paymentsSaved(int memberIds);

  /// No description provided for @paymentSaved.
  ///
  /// In en, this message translates to:
  /// **'Payment saved'**
  String get paymentSaved;

  /// No description provided for @contributionOfTheMonth.
  ///
  /// In en, this message translates to:
  /// **'Contribution of the month'**
  String get contributionOfTheMonth;

  /// No description provided for @alreadyAPaymentThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Already a payment this month'**
  String get alreadyAPaymentThisMonth;

  /// No description provided for @unknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get unknown;

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @currency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get currency;

  /// No description provided for @comment.
  ///
  /// In en, this message translates to:
  /// **'Comment'**
  String get comment;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @approveThePayment.
  ///
  /// In en, this message translates to:
  /// **'Approve the payment'**
  String get approveThePayment;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @deleteLabel.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteLabel;

  /// No description provided for @deleteThisTransaction.
  ///
  /// In en, this message translates to:
  /// **'Delete this transaction?'**
  String get deleteThisTransaction;

  /// No description provided for @thisActionCannotBeUndoneTheTransaction.
  ///
  /// In en, this message translates to:
  /// **'This action cannot be undone. The transaction will be permanently deleted.'**
  String get thisActionCannotBeUndoneTheTransaction;

  /// No description provided for @transactionDeleted.
  ///
  /// In en, this message translates to:
  /// **'Transaction deleted'**
  String get transactionDeleted;

  /// No description provided for @deletionFailed.
  ///
  /// In en, this message translates to:
  /// **'Deletion failed'**
  String get deletionFailed;

  /// No description provided for @sharesByMember.
  ///
  /// In en, this message translates to:
  /// **'Shares by member'**
  String get sharesByMember;

  /// No description provided for @noContributionRecorded.
  ///
  /// In en, this message translates to:
  /// **'No contribution recorded'**
  String get noContributionRecorded;

  /// No description provided for @pending2.
  ///
  /// In en, this message translates to:
  /// **'Pending {amount}'**
  String pending2(Object amount);

  /// No description provided for @contributed.
  ///
  /// In en, this message translates to:
  /// **'Contributed'**
  String get contributed;

  /// No description provided for @shareOfThePot.
  ///
  /// In en, this message translates to:
  /// **'Share of the pot'**
  String get shareOfThePot;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share (%)'**
  String get share;

  /// No description provided for @checkingTheConnection.
  ///
  /// In en, this message translates to:
  /// **'Checking the connection...'**
  String get checkingTheConnection;

  /// No description provided for @connectionProblemOrServiceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Connection problem or service unavailable'**
  String get connectionProblemOrServiceUnavailable;

  /// No description provided for @pleaseCheckYourConnectionAndTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Please check your connection and try again later'**
  String get pleaseCheckYourConnectionAndTryAgain;

  /// No description provided for @noTontineSelected.
  ///
  /// In en, this message translates to:
  /// **'No tontine selected'**
  String get noTontineSelected;

  /// No description provided for @dashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get dashboard;

  /// No description provided for @payoutOrder.
  ///
  /// In en, this message translates to:
  /// **'Payout order'**
  String get payoutOrder;

  /// No description provided for @members.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get members;

  /// No description provided for @loans.
  ///
  /// In en, this message translates to:
  /// **'Loans'**
  String get loans;

  /// No description provided for @events.
  ///
  /// In en, this message translates to:
  /// **'Events'**
  String get events;

  /// No description provided for @reports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get reports;

  /// No description provided for @quickAccess.
  ///
  /// In en, this message translates to:
  /// **'Quick access'**
  String get quickAccess;

  /// No description provided for @calendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get calendar;

  /// No description provided for @eventsOn.
  ///
  /// In en, this message translates to:
  /// **'Events on {date}'**
  String eventsOn(Object date);

  /// No description provided for @noEvents.
  ///
  /// In en, this message translates to:
  /// **'No events'**
  String get noEvents;

  /// No description provided for @on.
  ///
  /// In en, this message translates to:
  /// **'on {date}'**
  String on(Object date);

  /// No description provided for @creating.
  ///
  /// In en, this message translates to:
  /// **'Creating...'**
  String get creating;

  /// No description provided for @addAnEvent.
  ///
  /// In en, this message translates to:
  /// **'Add an event'**
  String get addAnEvent;

  /// No description provided for @notSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get notSet;

  /// No description provided for @participantsOptional.
  ///
  /// In en, this message translates to:
  /// **'Participants (optional)'**
  String get participantsOptional;

  /// No description provided for @selectTheParticipants.
  ///
  /// In en, this message translates to:
  /// **'Select the participants:'**
  String get selectTheParticipants;

  /// No description provided for @participantsSelected.
  ///
  /// In en, this message translates to:
  /// **'{selectedParticipants,plural,=0{No participant selected}=1{1 participant selected}other{{selectedParticipants} participants selected}}'**
  String participantsSelected(int selectedParticipants);

  /// No description provided for @eventTitle.
  ///
  /// In en, this message translates to:
  /// **'Event title'**
  String get eventTitle;

  /// No description provided for @eGMonthlyMeeting.
  ///
  /// In en, this message translates to:
  /// **'E.g. Monthly meeting'**
  String get eGMonthlyMeeting;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @describeTheEvent.
  ///
  /// In en, this message translates to:
  /// **'Describe the event...'**
  String get describeTheEvent;

  /// No description provided for @eventType.
  ///
  /// In en, this message translates to:
  /// **'Event type'**
  String get eventType;

  /// No description provided for @startDate.
  ///
  /// In en, this message translates to:
  /// **'Start date'**
  String get startDate;

  /// No description provided for @endDateOptional.
  ///
  /// In en, this message translates to:
  /// **'End date (optional)'**
  String get endDateOptional;

  /// No description provided for @pleaseFillInAllTheRequiredFields.
  ///
  /// In en, this message translates to:
  /// **'Please fill in all the required fields'**
  String get pleaseFillInAllTheRequiredFields;

  /// No description provided for @anEventWithThisTitleAlreadyExists.
  ///
  /// In en, this message translates to:
  /// **'An event with this title already exists on this date'**
  String get anEventWithThisTitleAlreadyExists;

  /// No description provided for @eventCreated.
  ///
  /// In en, this message translates to:
  /// **'Event created'**
  String get eventCreated;

  /// No description provided for @createTheEvent.
  ///
  /// In en, this message translates to:
  /// **'Create the event'**
  String get createTheEvent;

  /// No description provided for @endDate.
  ///
  /// In en, this message translates to:
  /// **'End date'**
  String get endDate;

  /// No description provided for @author.
  ///
  /// In en, this message translates to:
  /// **'Author'**
  String get author;

  /// No description provided for @participants.
  ///
  /// In en, this message translates to:
  /// **'Participants ({participants})'**
  String participants(Object participants);

  /// No description provided for @confirmDeletion.
  ///
  /// In en, this message translates to:
  /// **'Confirm deletion'**
  String get confirmDeletion;

  /// No description provided for @doYouReallyWantToDeleteThe.
  ///
  /// In en, this message translates to:
  /// **'Do you really want to delete the event \"{title}\"?'**
  String doYouReallyWantToDeleteThe(Object title);

  /// No description provided for @eventDeletedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Event deleted successfully'**
  String get eventDeletedSuccessfully;

  /// No description provided for @deletionFailed2.
  ///
  /// In en, this message translates to:
  /// **'Deletion failed: {error}'**
  String deletionFailed2(Object error);

  /// No description provided for @welcomeToTontine.
  ///
  /// In en, this message translates to:
  /// **'🎉 Welcome to Tontine'**
  String get welcomeToTontine;

  /// No description provided for @aCompleteAppToManageYourTontines.
  ///
  /// In en, this message translates to:
  /// **'A complete app to manage your tontines (group savings) in a simple and transparent way.'**
  String get aCompleteAppToManageYourTontines;

  /// No description provided for @easyManagementOfContributions.
  ///
  /// In en, this message translates to:
  /// **'Easy management of contributions'**
  String get easyManagementOfContributions;

  /// No description provided for @transparentTrackingOfTransactions.
  ///
  /// In en, this message translates to:
  /// **'Transparent tracking of transactions'**
  String get transparentTrackingOfTransactions;

  /// No description provided for @fairDistributionOfShares.
  ///
  /// In en, this message translates to:
  /// **'Fair distribution of shares'**
  String get fairDistributionOfShares;

  /// No description provided for @manageTontines.
  ///
  /// In en, this message translates to:
  /// **'💰 Manage tontines'**
  String get manageTontines;

  /// No description provided for @createATontineInviteYourFriendsAnd.
  ///
  /// In en, this message translates to:
  /// **'Create a tontine, invite your friends and manage contributions together.'**
  String get createATontineInviteYourFriendsAnd;

  /// No description provided for @createANewTontine.
  ///
  /// In en, this message translates to:
  /// **'Create a new tontine'**
  String get createANewTontine;

  /// No description provided for @inviteMembers.
  ///
  /// In en, this message translates to:
  /// **'Invite members'**
  String get inviteMembers;

  /// No description provided for @setTheContributions.
  ///
  /// In en, this message translates to:
  /// **'Set the contributions'**
  String get setTheContributions;

  /// No description provided for @moneyManagement.
  ///
  /// In en, this message translates to:
  /// **'💳 Money management'**
  String get moneyManagement;

  /// No description provided for @recordYourContributionsAndFollowEveryTransaction.
  ///
  /// In en, this message translates to:
  /// **'Record your contributions and follow every transaction in real time.'**
  String get recordYourContributionsAndFollowEveryTransaction;

  /// No description provided for @recordContributions.
  ///
  /// In en, this message translates to:
  /// **'Record contributions'**
  String get recordContributions;

  /// No description provided for @viewTheHistory.
  ///
  /// In en, this message translates to:
  /// **'View the history'**
  String get viewTheHistory;

  /// No description provided for @seeYourCurrentBalance.
  ///
  /// In en, this message translates to:
  /// **'See your current balance'**
  String get seeYourCurrentBalance;

  /// No description provided for @requestALoan.
  ///
  /// In en, this message translates to:
  /// **'🏦 Request a loan'**
  String get requestALoan;

  /// No description provided for @needALoanAskYourTontineOn.
  ///
  /// In en, this message translates to:
  /// **'Need a loan? Ask your tontine, on agreed terms.'**
  String get needALoanAskYourTontineOn;

  /// No description provided for @requestALoan2.
  ///
  /// In en, this message translates to:
  /// **'Request a loan'**
  String get requestALoan2;

  /// No description provided for @setTheTerms.
  ///
  /// In en, this message translates to:
  /// **'Set the terms'**
  String get setTheTerms;

  /// No description provided for @manageRepayment.
  ///
  /// In en, this message translates to:
  /// **'Manage repayment'**
  String get manageRepayment;

  /// No description provided for @reportsAndStatistics.
  ///
  /// In en, this message translates to:
  /// **'📊 Reports and statistics'**
  String get reportsAndStatistics;

  /// No description provided for @viewDetailedReportsAndStatisticsToBetter.
  ///
  /// In en, this message translates to:
  /// **'View detailed reports and statistics to better understand your tontine.'**
  String get viewDetailedReportsAndStatisticsToBetter;

  /// No description provided for @chartsAndStatistics.
  ///
  /// In en, this message translates to:
  /// **'Charts and statistics'**
  String get chartsAndStatistics;

  /// No description provided for @fullHistory.
  ///
  /// In en, this message translates to:
  /// **'Full history'**
  String get fullHistory;

  /// No description provided for @downloadableReports.
  ///
  /// In en, this message translates to:
  /// **'Downloadable reports'**
  String get downloadableReports;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @previous.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get previous;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get getStarted;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @step.
  ///
  /// In en, this message translates to:
  /// **'Step {currentIndex} / {features}'**
  String step(Object currentIndex, Object features);

  /// No description provided for @pleaseEnterYourUsername.
  ///
  /// In en, this message translates to:
  /// **'Please enter your username'**
  String get pleaseEnterYourUsername;

  /// No description provided for @pleaseEnterYourPassword.
  ///
  /// In en, this message translates to:
  /// **'Please enter your password'**
  String get pleaseEnterYourPassword;

  /// No description provided for @youMustChangeYourTemporaryPassword.
  ///
  /// In en, this message translates to:
  /// **'You must change your temporary password'**
  String get youMustChangeYourTemporaryPassword;

  /// No description provided for @wrongUsernameOrPassword.
  ///
  /// In en, this message translates to:
  /// **'Wrong username or password'**
  String get wrongUsernameOrPassword;

  /// No description provided for @signInToYourAccount.
  ///
  /// In en, this message translates to:
  /// **'Sign in to your account'**
  String get signInToYourAccount;

  /// No description provided for @username2.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get username2;

  /// No description provided for @forgottenYourPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgotten your password?'**
  String get forgottenYourPassword;

  /// No description provided for @noAccountYet.
  ///
  /// In en, this message translates to:
  /// **'No account yet? '**
  String get noAccountYet;

  /// No description provided for @myAccount.
  ///
  /// In en, this message translates to:
  /// **'My account'**
  String get myAccount;

  /// No description provided for @personalInformation.
  ///
  /// In en, this message translates to:
  /// **'Personal information'**
  String get personalInformation;

  /// No description provided for @notProvided2.
  ///
  /// In en, this message translates to:
  /// **'Not provided'**
  String get notProvided2;

  /// No description provided for @activeTontine.
  ///
  /// In en, this message translates to:
  /// **'Active tontine'**
  String get activeTontine;

  /// No description provided for @members2.
  ///
  /// In en, this message translates to:
  /// **'{members,plural,=1{1 member}other{{members} members}}'**
  String members2(int members);

  /// No description provided for @switchTontine.
  ///
  /// In en, this message translates to:
  /// **'Switch tontine'**
  String get switchTontine;

  /// No description provided for @switchTontine2.
  ///
  /// In en, this message translates to:
  /// **'Switch tontine?'**
  String get switchTontine2;

  /// No description provided for @youAreAboutToLeaveAndChoose.
  ///
  /// In en, this message translates to:
  /// **'You are about to leave \"{title}\" and choose another tontine. Do you confirm?'**
  String youAreAboutToLeaveAndChoose(Object title);

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @changeThePassword.
  ///
  /// In en, this message translates to:
  /// **'Change the password'**
  String get changeThePassword;

  /// No description provided for @changeThePasswordYouUseToSign.
  ///
  /// In en, this message translates to:
  /// **'Change the password you use to sign in'**
  String get changeThePasswordYouUseToSign;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @signOut2.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut2;

  /// No description provided for @closeYourSessionAndReturnToThe.
  ///
  /// In en, this message translates to:
  /// **'Close your session and return to the sign-in screen'**
  String get closeYourSessionAndReturnToThe;

  /// No description provided for @editPersonalInformation.
  ///
  /// In en, this message translates to:
  /// **'Edit personal information'**
  String get editPersonalInformation;

  /// No description provided for @firstNameIsRequired.
  ///
  /// In en, this message translates to:
  /// **'First name is required'**
  String get firstNameIsRequired;

  /// No description provided for @lastNameIsRequired.
  ///
  /// In en, this message translates to:
  /// **'Last name is required'**
  String get lastNameIsRequired;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @informationUpdated.
  ///
  /// In en, this message translates to:
  /// **'Information updated'**
  String get informationUpdated;

  /// No description provided for @updateFailed.
  ///
  /// In en, this message translates to:
  /// **'Update failed'**
  String get updateFailed;

  /// No description provided for @changeYourPassword.
  ///
  /// In en, this message translates to:
  /// **'Change your password'**
  String get changeYourPassword;

  /// No description provided for @currentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get currentPassword;

  /// No description provided for @enterYourCurrentPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter your current password'**
  String get enterYourCurrentPassword;

  /// No description provided for @theCurrentPasswordIsRequired.
  ///
  /// In en, this message translates to:
  /// **'The current password is required'**
  String get theCurrentPasswordIsRequired;

  /// No description provided for @confirmTheNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm the new password'**
  String get confirmTheNewPassword;

  /// No description provided for @passwordChanged.
  ///
  /// In en, this message translates to:
  /// **'Password changed'**
  String get passwordChanged;

  /// No description provided for @updating.
  ///
  /// In en, this message translates to:
  /// **'Updating...'**
  String get updating;

  /// No description provided for @unableToShareTheMessageHasBeen.
  ///
  /// In en, this message translates to:
  /// **'Unable to share. The message has been copied to the clipboard.'**
  String get unableToShareTheMessageHasBeen;

  /// No description provided for @unableToShare.
  ///
  /// In en, this message translates to:
  /// **'Unable to share: {error}'**
  String unableToShare(Object error);

  /// No description provided for @sharingFailedTheMessageHasBeenCopied.
  ///
  /// In en, this message translates to:
  /// **'Sharing failed. The message has been copied to the clipboard.'**
  String get sharingFailedTheMessageHasBeenCopied;

  /// No description provided for @sharingFailed.
  ///
  /// In en, this message translates to:
  /// **'Sharing failed: {error}'**
  String sharingFailed(Object error);

  /// No description provided for @shareTheInvitationLink.
  ///
  /// In en, this message translates to:
  /// **'Share the invitation link'**
  String get shareTheInvitationLink;

  /// No description provided for @committee.
  ///
  /// In en, this message translates to:
  /// **'Committee'**
  String get committee;

  /// No description provided for @tontineCommittee.
  ///
  /// In en, this message translates to:
  /// **'Tontine committee'**
  String get tontineCommittee;

  /// No description provided for @notAssigned.
  ///
  /// In en, this message translates to:
  /// **'Not assigned'**
  String get notAssigned;

  /// No description provided for @totalMembers.
  ///
  /// In en, this message translates to:
  /// **'Total members'**
  String get totalMembers;

  /// No description provided for @placesLeft.
  ///
  /// In en, this message translates to:
  /// **'Places left'**
  String get placesLeft;

  /// No description provided for @noUsername.
  ///
  /// In en, this message translates to:
  /// **'No username'**
  String get noUsername;

  /// No description provided for @noPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'No phone number'**
  String get noPhoneNumber;

  /// No description provided for @shareTheInvitation.
  ///
  /// In en, this message translates to:
  /// **'Share the invitation'**
  String get shareTheInvitation;

  /// No description provided for @addAMember.
  ///
  /// In en, this message translates to:
  /// **'Add a member'**
  String get addAMember;

  /// No description provided for @newMember.
  ///
  /// In en, this message translates to:
  /// **'New member'**
  String get newMember;

  /// No description provided for @aNewMemberHasBeenAddedTo.
  ///
  /// In en, this message translates to:
  /// **'A new member has been added to the tontine'**
  String get aNewMemberHasBeenAddedTo;

  /// No description provided for @memberAdded.
  ///
  /// In en, this message translates to:
  /// **'Member added'**
  String get memberAdded;

  /// No description provided for @memberAddedButTheirRoleWasNot.
  ///
  /// In en, this message translates to:
  /// **'Member added, but their role was not saved'**
  String get memberAddedButTheirRoleWasNot;

  /// No description provided for @unableToAddTheMember.
  ///
  /// In en, this message translates to:
  /// **'Unable to add the member'**
  String get unableToAddTheMember;

  /// No description provided for @manageSRoles.
  ///
  /// In en, this message translates to:
  /// **'Manage {firstname}\'s roles'**
  String manageSRoles(Object firstname);

  /// No description provided for @heldBy.
  ///
  /// In en, this message translates to:
  /// **'Held by {username}'**
  String heldBy(Object username);

  /// No description provided for @alreadyAssignedTickingItTransfersItTo.
  ///
  /// In en, this message translates to:
  /// **'Already assigned — ticking it transfers it to this member'**
  String get alreadyAssignedTickingItTransfersItTo;

  /// No description provided for @thereMustBeAtLeastOnePresident.
  ///
  /// In en, this message translates to:
  /// **'There must be at least one president'**
  String get thereMustBeAtLeastOnePresident;

  /// No description provided for @aMemberMustHaveAtLeastOne.
  ///
  /// In en, this message translates to:
  /// **'A member must have at least one role'**
  String get aMemberMustHaveAtLeastOne;

  /// No description provided for @rolesUpdated.
  ///
  /// In en, this message translates to:
  /// **'Roles updated'**
  String get rolesUpdated;

  /// No description provided for @confirmation.
  ///
  /// In en, this message translates to:
  /// **'Confirmation'**
  String get confirmation;

  /// No description provided for @doYouReallyWantToRemove.
  ///
  /// In en, this message translates to:
  /// **'Do you really want to remove {firstname} {lastname}?'**
  String doYouReallyWantToRemove(Object firstname, Object lastname);

  /// No description provided for @memberRemoved.
  ///
  /// In en, this message translates to:
  /// **'Member removed'**
  String get memberRemoved;

  /// No description provided for @aMemberHasBeenRemovedFromThe.
  ///
  /// In en, this message translates to:
  /// **'A member has been removed from the tontine'**
  String get aMemberHasBeenRemovedFromThe;

  /// No description provided for @memberRemovedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Member removed successfully'**
  String get memberRemovedSuccessfully;

  /// No description provided for @text1DownloadTheTontineApp.
  ///
  /// In en, this message translates to:
  /// **'1. Download the Tontine app: {downloadLink}'**
  String text1DownloadTheTontineApp(Object downloadLink);

  /// No description provided for @text1DownloadTheTontineApp2.
  ///
  /// In en, this message translates to:
  /// **'1. Download the Tontine app'**
  String get text1DownloadTheTontineApp2;

  /// No description provided for @invitationToJoinTheTontineHelloYou.
  ///
  /// In en, this message translates to:
  /// **'🏦 *Invitation to join the tontine \"{title}\"*\n\nHello! You are invited to join our tontine \"{title2}\".\n\n📱 *To sign in:*\n{step1}\n2. Use the temporary details given to you by the president\n3. Change your password the first time you sign in\n\n🔐 *IMPORTANT - Security:*\n⚠️ *Change your password the first time you sign in!*\n• Go to \"My account\" → \"Change the password\"\n• Choose a strong password (8+ characters, capital letters, numbers)\n• Never share your sign-in details\n\n💰 *About the tontine:*\n• Name: {title3}\n• Current members: {members}\n• System: {systemType}\n\nJoin us in this shared savings adventure! 🚀\n\n---\n*Message sent from the Thoua app*\n'**
  String invitationToJoinTheTontineHelloYou(
    Object title,
    Object title2,
    Object step1,
    Object title3,
    Object members,
    Object systemType,
  );

  /// No description provided for @invitationToJoinTheTontine.
  ///
  /// In en, this message translates to:
  /// **'Invitation to join the tontine'**
  String get invitationToJoinTheTontine;

  /// No description provided for @downloadTheTontineApp.
  ///
  /// In en, this message translates to:
  /// **'• Download the Tontine app: {downloadLink}'**
  String downloadTheTontineApp(Object downloadLink);

  /// No description provided for @downloadTheTontineApp2.
  ///
  /// In en, this message translates to:
  /// **'• Download the Tontine app'**
  String get downloadTheTontineApp2;

  /// No description provided for @personalInvitationTontineHelloYouAreInvited.
  ///
  /// In en, this message translates to:
  /// **'🏦 *Personal invitation - Tontine \"{title}\"*\n\nHello {firstname} {lastname}!\n\nYou are invited to join our tontine \"{title2}\".\n\n📱 *Your sign-in details:*\n   👤 *Username:* {username}\n   🔑 *Temporary password:* the one given to you when you were added\n   (otherwise use \"Forgotten your password?\" in the app)\n\n🔐 *IMPORTANT - Security:*\n⚠️ *Change your password the first time you sign in!*\n{downloadLine}\n• Sign in with the details above\n• Go to \"My account\" → \"Change the password\"\n• Choose a strong password (8+ characters, capital letters, numbers)\n\n💰 *About the tontine:*\n• Name: {title3}\n• Current members: {members}\n• System: {systemType}\n\nWelcome to our tontine! 🚀\n\n---\n*Message sent from the Thoua app*\n'**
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
  );

  /// No description provided for @chooseHowToShare.
  ///
  /// In en, this message translates to:
  /// **'Choose how to share:'**
  String get chooseHowToShare;

  /// No description provided for @whatsapp.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp'**
  String get whatsapp;

  /// No description provided for @otherApps.
  ///
  /// In en, this message translates to:
  /// **'Other apps'**
  String get otherApps;

  /// No description provided for @deleteMyAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete my account'**
  String get deleteMyAccount;

  /// No description provided for @yourAccountHasBeenDeleted.
  ///
  /// In en, this message translates to:
  /// **'Your account has been deleted.'**
  String get yourAccountHasBeenDeleted;

  /// No description provided for @enterYourPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get enterYourPassword;

  /// No description provided for @wrongPassword.
  ///
  /// In en, this message translates to:
  /// **'Wrong password'**
  String get wrongPassword;

  /// No description provided for @unableToDeleteTryAgainLater.
  ///
  /// In en, this message translates to:
  /// **'Unable to delete. Try again later.'**
  String get unableToDeleteTryAgainLater;

  /// No description provided for @deleteMyAccount2.
  ///
  /// In en, this message translates to:
  /// **'Delete my account?'**
  String get deleteMyAccount2;

  /// No description provided for @thisActionIsPermanentYourNameContact.
  ///
  /// In en, this message translates to:
  /// **'This action is permanent. Your name, contact details and access will be erased.\n\n{contributions} will stay in the tontine accounts under the name \"Former member\".\n\nIf you are the only president, the presidency will pass to another committee member or, failing that, to the longest-standing member.'**
  String thisActionIsPermanentYourNameContact(Object contributions);

  /// No description provided for @yourContributionsAndLoans.
  ///
  /// In en, this message translates to:
  /// **'Your contributions and loans'**
  String get yourContributionsAndLoans;

  /// No description provided for @yourContributionsAndTheOtherAmountsAlready.
  ///
  /// In en, this message translates to:
  /// **'Your contributions and the other amounts already recorded'**
  String get yourContributionsAndTheOtherAmountsAlready;

  /// No description provided for @deleting.
  ///
  /// In en, this message translates to:
  /// **'Deleting…'**
  String get deleting;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @noNotifications.
  ///
  /// In en, this message translates to:
  /// **'No notifications'**
  String get noNotifications;

  /// No description provided for @newReport.
  ///
  /// In en, this message translates to:
  /// **'New report'**
  String get newReport;

  /// No description provided for @title.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get title;

  /// No description provided for @titleIsRequired.
  ///
  /// In en, this message translates to:
  /// **'Title is required'**
  String get titleIsRequired;

  /// No description provided for @content.
  ///
  /// In en, this message translates to:
  /// **'Content'**
  String get content;

  /// No description provided for @enterTheReportContent.
  ///
  /// In en, this message translates to:
  /// **'Enter the report content...'**
  String get enterTheReportContent;

  /// No description provided for @reportSaved.
  ///
  /// In en, this message translates to:
  /// **'Report saved'**
  String get reportSaved;

  /// No description provided for @unableToCreateTheReport.
  ///
  /// In en, this message translates to:
  /// **'Unable to create the report.'**
  String get unableToCreateTheReport;

  /// No description provided for @saveTheReport.
  ///
  /// In en, this message translates to:
  /// **'Save the report'**
  String get saveTheReport;

  /// No description provided for @attachment.
  ///
  /// In en, this message translates to:
  /// **'Attachment'**
  String get attachment;

  /// No description provided for @noFileSelected.
  ///
  /// In en, this message translates to:
  /// **'No file selected'**
  String get noFileSelected;

  /// No description provided for @choose.
  ///
  /// In en, this message translates to:
  /// **'Choose'**
  String get choose;

  /// No description provided for @unableToSelectTheFile.
  ///
  /// In en, this message translates to:
  /// **'Unable to select the file'**
  String get unableToSelectTheFile;

  /// No description provided for @reportsPenalties.
  ///
  /// In en, this message translates to:
  /// **'Reports and penalties'**
  String get reportsPenalties;

  /// No description provided for @penalties.
  ///
  /// In en, this message translates to:
  /// **'Penalties'**
  String get penalties;

  /// No description provided for @noReports.
  ///
  /// In en, this message translates to:
  /// **'No reports'**
  String get noReports;

  /// No description provided for @thereIsNoMeetingReportYetOnly.
  ///
  /// In en, this message translates to:
  /// **'There is no meeting report yet.\nOnly committee members can create reports.'**
  String get thereIsNoMeetingReportYetOnly;

  /// No description provided for @createAReport.
  ///
  /// In en, this message translates to:
  /// **'Create a report'**
  String get createAReport;

  /// No description provided for @noPenalties.
  ///
  /// In en, this message translates to:
  /// **'No penalties'**
  String get noPenalties;

  /// No description provided for @thereIsNoPenaltyRecordedYetOnly.
  ///
  /// In en, this message translates to:
  /// **'There is no penalty recorded yet.\nOnly committee members can create penalties.'**
  String get thereIsNoPenaltyRecordedYetOnly;

  /// No description provided for @createAPenalty.
  ///
  /// In en, this message translates to:
  /// **'Create a penalty'**
  String get createAPenalty;

  /// No description provided for @newPenalty.
  ///
  /// In en, this message translates to:
  /// **'New penalty'**
  String get newPenalty;

  /// No description provided for @penaltyType.
  ///
  /// In en, this message translates to:
  /// **'Penalty type'**
  String get penaltyType;

  /// No description provided for @descriptionIsRequired.
  ///
  /// In en, this message translates to:
  /// **'Description is required'**
  String get descriptionIsRequired;

  /// No description provided for @penaltySaved.
  ///
  /// In en, this message translates to:
  /// **'Penalty saved'**
  String get penaltySaved;

  /// No description provided for @creationFailed.
  ///
  /// In en, this message translates to:
  /// **'Creation failed'**
  String get creationFailed;

  /// No description provided for @create.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get create;

  /// No description provided for @download.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get download;

  /// No description provided for @deleteThePenalty.
  ///
  /// In en, this message translates to:
  /// **'Delete the penalty'**
  String get deleteThePenalty;

  /// No description provided for @deletionConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Deletion confirmation'**
  String get deletionConfirmation;

  /// No description provided for @areYouSureYouWantToDelete.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this penalty?'**
  String get areYouSureYouWantToDelete;

  /// No description provided for @penaltyToDelete.
  ///
  /// In en, this message translates to:
  /// **'Penalty to delete:'**
  String get penaltyToDelete;

  /// No description provided for @member3.
  ///
  /// In en, this message translates to:
  /// **'• Member: {firstname} {lastname}'**
  String member3(Object firstname, Object lastname);

  /// No description provided for @type2.
  ///
  /// In en, this message translates to:
  /// **'• Type: {getSanctionTypeName}'**
  String type2(Object getSanctionTypeName);

  /// No description provided for @description2.
  ///
  /// In en, this message translates to:
  /// **'• Description: {description}'**
  String description2(Object description);

  /// No description provided for @date2.
  ///
  /// In en, this message translates to:
  /// **'• Date: {date}'**
  String date2(Object date);

  /// No description provided for @deleting2.
  ///
  /// In en, this message translates to:
  /// **'Deleting...'**
  String get deleting2;

  /// No description provided for @penaltyDeleted.
  ///
  /// In en, this message translates to:
  /// **'Penalty deleted'**
  String get penaltyDeleted;

  /// No description provided for @deletionFailed3.
  ///
  /// In en, this message translates to:
  /// **'Deletion failed: {error}'**
  String deletionFailed3(Object error);

  /// No description provided for @downloadComplete.
  ///
  /// In en, this message translates to:
  /// **'Download complete'**
  String get downloadComplete;

  /// No description provided for @downloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Download failed'**
  String get downloadFailed;

  /// No description provided for @openTheFile.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get openTheFile;

  /// No description provided for @saveOnThePhone.
  ///
  /// In en, this message translates to:
  /// **'Save on the phone'**
  String get saveOnThePhone;

  /// No description provided for @shareTheFile.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get shareTheFile;

  /// No description provided for @fileSaved.
  ///
  /// In en, this message translates to:
  /// **'File saved'**
  String get fileSaved;

  /// No description provided for @noAppToOpenTheFile.
  ///
  /// In en, this message translates to:
  /// **'No app could open this file. Save it or share it.'**
  String get noAppToOpenTheFile;

  /// No description provided for @downloadFailedTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Download failed. Check your connection, then try again.'**
  String get downloadFailedTryAgain;

  /// No description provided for @chooseTheLanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose the language'**
  String get chooseTheLanguage;

  /// No description provided for @selectYourPreferredLanguage.
  ///
  /// In en, this message translates to:
  /// **'Select your preferred language'**
  String get selectYourPreferredLanguage;

  /// No description provided for @unableToCreateTheEventHttp.
  ///
  /// In en, this message translates to:
  /// **'Unable to create the event (HTTP {statusCode})'**
  String unableToCreateTheEventHttp(Object statusCode);

  /// No description provided for @somethingWentWrongPleaseTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get somethingWentWrongPleaseTryAgain;

  /// No description provided for @invalidToken.
  ///
  /// In en, this message translates to:
  /// **'Invalid token'**
  String get invalidToken;

  /// No description provided for @unableToUpdateTheProfile.
  ///
  /// In en, this message translates to:
  /// **'Unable to update the profile ({statusCode})'**
  String unableToUpdateTheProfile(Object statusCode);

  /// No description provided for @unableToDeleteTheAccount.
  ///
  /// In en, this message translates to:
  /// **'Unable to delete the account ({statusCode})'**
  String unableToDeleteTheAccount(Object statusCode);

  /// No description provided for @unableToUpdateTheRoles.
  ///
  /// In en, this message translates to:
  /// **'Unable to update the roles'**
  String get unableToUpdateTheRoles;

  /// No description provided for @unableToChangeThePassword.
  ///
  /// In en, this message translates to:
  /// **'Unable to change the password'**
  String get unableToChangeThePassword;

  /// No description provided for @ifAnAccountExistsForThisUsername.
  ///
  /// In en, this message translates to:
  /// **'If an account exists for this username, a reset email has been sent.'**
  String get ifAnAccountExistsForThisUsername;

  /// No description provided for @resetRequestFailed.
  ///
  /// In en, this message translates to:
  /// **'Reset request failed: {errorBody}'**
  String resetRequestFailed(Object errorBody);

  /// No description provided for @resetFailed.
  ///
  /// In en, this message translates to:
  /// **'Reset failed: {errorBody}'**
  String resetFailed(Object errorBody);

  /// No description provided for @unableToCreateTheTontine.
  ///
  /// In en, this message translates to:
  /// **'Unable to create the tontine.'**
  String get unableToCreateTheTontine;

  /// No description provided for @unableToUpdateTheTontine.
  ///
  /// In en, this message translates to:
  /// **'Unable to update the tontine.'**
  String get unableToUpdateTheTontine;

  /// No description provided for @aMember.
  ///
  /// In en, this message translates to:
  /// **'A member'**
  String get aMember;

  /// No description provided for @onlyCommitteeMembersCanDeleteAPenalty.
  ///
  /// In en, this message translates to:
  /// **'Only committee members can delete a penalty'**
  String get onlyCommitteeMembersCanDeleteAPenalty;

  /// No description provided for @unableToLoadThePayments.
  ///
  /// In en, this message translates to:
  /// **'Unable to load the payments ({statusCode})'**
  String unableToLoadThePayments(Object statusCode);

  /// No description provided for @onlyThePresidentCanChangeMembersRoles.
  ///
  /// In en, this message translates to:
  /// **'Only the president can change members\' roles.'**
  String get onlyThePresidentCanChangeMembersRoles;

  /// No description provided for @unableToUpdateTheRoles2.
  ///
  /// In en, this message translates to:
  /// **'Unable to update the roles.'**
  String get unableToUpdateTheRoles2;

  /// No description provided for @onlyThePresidentCanCloseTheTontine.
  ///
  /// In en, this message translates to:
  /// **'Only the president can close the tontine.'**
  String get onlyThePresidentCanCloseTheTontine;

  /// No description provided for @unableToCloseTheTontine.
  ///
  /// In en, this message translates to:
  /// **'Unable to close the tontine.'**
  String get unableToCloseTheTontine;

  /// No description provided for @unexpectedResponseFormatForTheSummary.
  ///
  /// In en, this message translates to:
  /// **'Unexpected response format for the summary'**
  String get unexpectedResponseFormatForTheSummary;

  /// No description provided for @unableToLoadTheClosingSummary.
  ///
  /// In en, this message translates to:
  /// **'Unable to load the closing summary.'**
  String get unableToLoadTheClosingSummary;

  /// No description provided for @onlyThePresidentCanRestartTheTontine.
  ///
  /// In en, this message translates to:
  /// **'Only the president can restart the tontine.'**
  String get onlyThePresidentCanRestartTheTontine;

  /// No description provided for @unableToRestartTheTontine.
  ///
  /// In en, this message translates to:
  /// **'Unable to restart the tontine.'**
  String get unableToRestartTheTontine;

  /// No description provided for @searchForAnExistingUser.
  ///
  /// In en, this message translates to:
  /// **'Search for an existing user'**
  String get searchForAnExistingUser;

  /// No description provided for @usersUsername.
  ///
  /// In en, this message translates to:
  /// **'User\'s username'**
  String get usersUsername;

  /// No description provided for @enterTheUsername.
  ///
  /// In en, this message translates to:
  /// **'Enter the username'**
  String get enterTheUsername;

  /// No description provided for @userNotFound.
  ///
  /// In en, this message translates to:
  /// **'User not found'**
  String get userNotFound;

  /// No description provided for @password2.
  ///
  /// In en, this message translates to:
  /// **'Password*'**
  String get password2;

  /// No description provided for @thePasswordMustContainAtLeast82.
  ///
  /// In en, this message translates to:
  /// **'The password must contain at least 8 characters'**
  String get thePasswordMustContainAtLeast82;

  /// No description provided for @firstName2.
  ///
  /// In en, this message translates to:
  /// **'First name*'**
  String get firstName2;

  /// No description provided for @lastName2.
  ///
  /// In en, this message translates to:
  /// **'Last name*'**
  String get lastName2;

  /// No description provided for @phone2.
  ///
  /// In en, this message translates to:
  /// **'Phone*'**
  String get phone2;

  /// No description provided for @addTheMember.
  ///
  /// In en, this message translates to:
  /// **'Add the member'**
  String get addTheMember;

  /// No description provided for @createAndAdd.
  ///
  /// In en, this message translates to:
  /// **'Create and add'**
  String get createAndAdd;

  /// No description provided for @rolesOptional.
  ///
  /// In en, this message translates to:
  /// **'Roles (optional)'**
  String get rolesOptional;

  /// No description provided for @taken.
  ///
  /// In en, this message translates to:
  /// **'Taken'**
  String get taken;

  /// No description provided for @defaultLabel.
  ///
  /// In en, this message translates to:
  /// **'Default: {value}'**
  String defaultLabel(Object value);

  /// No description provided for @searchForAUserFirst.
  ///
  /// In en, this message translates to:
  /// **'Search for a user first'**
  String get searchForAUserFirst;

  /// No description provided for @aUserWithThisNameAlreadyExists.
  ///
  /// In en, this message translates to:
  /// **'A user with this name already exists'**
  String get aUserWithThisNameAlreadyExists;

  /// No description provided for @unableToCheckTheUser.
  ///
  /// In en, this message translates to:
  /// **'Unable to check the user'**
  String get unableToCheckTheUser;

  /// No description provided for @addMembers.
  ///
  /// In en, this message translates to:
  /// **'Add members'**
  String get addMembers;

  /// No description provided for @membersMissingToCompleteTheTontine.
  ///
  /// In en, this message translates to:
  /// **'{remainingMembers,plural,=1{1 member missing to complete the tontine}other{{remainingMembers} members missing to complete the tontine}}'**
  String membersMissingToCompleteTheTontine(int remainingMembers);

  /// No description provided for @currentMembers.
  ///
  /// In en, this message translates to:
  /// **'Current members'**
  String get currentMembers;

  /// No description provided for @continueToTheDashboard.
  ///
  /// In en, this message translates to:
  /// **'Continue to the dashboard'**
  String get continueToTheDashboard;

  /// No description provided for @closingSummary.
  ///
  /// In en, this message translates to:
  /// **'Closing summary'**
  String get closingSummary;

  /// No description provided for @unableToLoadTheSummary.
  ///
  /// In en, this message translates to:
  /// **'Unable to load the summary'**
  String get unableToLoadTheSummary;

  /// No description provided for @remainingBalance.
  ///
  /// In en, this message translates to:
  /// **'Remaining balance'**
  String get remainingBalance;

  /// No description provided for @noSharesCalculated.
  ///
  /// In en, this message translates to:
  /// **'No shares calculated'**
  String get noSharesCalculated;

  /// No description provided for @temporarySignInDetails.
  ///
  /// In en, this message translates to:
  /// **'Temporary sign-in details'**
  String get temporarySignInDetails;

  /// No description provided for @giveTheseDetailsToTheMemberIn.
  ///
  /// In en, this message translates to:
  /// **'Give these details to the member in a secure way. They will not be shown again.'**
  String get giveTheseDetailsToTheMemberIn;

  /// No description provided for @user.
  ///
  /// In en, this message translates to:
  /// **'User: {username}'**
  String user(Object username);

  /// No description provided for @password3.
  ///
  /// In en, this message translates to:
  /// **'Password: {password}'**
  String password3(Object password);

  /// No description provided for @userPassword.
  ///
  /// In en, this message translates to:
  /// **'User: {username}\nPassword: {password}'**
  String userPassword(Object username, Object password);

  /// No description provided for @signInDetailsCopied.
  ///
  /// In en, this message translates to:
  /// **'Sign-in details copied'**
  String get signInDetailsCopied;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @unableToLoadTheTontines.
  ///
  /// In en, this message translates to:
  /// **'Unable to load the tontines'**
  String get unableToLoadTheTontines;

  /// No description provided for @newTontine.
  ///
  /// In en, this message translates to:
  /// **'New tontine'**
  String get newTontine;

  /// No description provided for @generalInformation.
  ///
  /// In en, this message translates to:
  /// **'General information'**
  String get generalInformation;

  /// No description provided for @tontineName.
  ///
  /// In en, this message translates to:
  /// **'Tontine name*'**
  String get tontineName;

  /// No description provided for @aTontineWithThisNameAlreadyExists.
  ///
  /// In en, this message translates to:
  /// **'A tontine with this name already exists'**
  String get aTontineWithThisNameAlreadyExists;

  /// No description provided for @loanSettings.
  ///
  /// In en, this message translates to:
  /// **'Loan settings'**
  String get loanSettings;

  /// No description provided for @loanRate.
  ///
  /// In en, this message translates to:
  /// **'Loan rate (%)*'**
  String get loanRate;

  /// No description provided for @loanDurationDays.
  ///
  /// In en, this message translates to:
  /// **'Loan duration (days)*'**
  String get loanDurationDays;

  /// No description provided for @minimumLoanAmount.
  ///
  /// In en, this message translates to:
  /// **'Minimum loan amount*'**
  String get minimumLoanAmount;

  /// No description provided for @generalSettings.
  ///
  /// In en, this message translates to:
  /// **'General settings'**
  String get generalSettings;

  /// No description provided for @maximumNumberOfMembers.
  ///
  /// In en, this message translates to:
  /// **'Maximum number of members*'**
  String get maximumNumberOfMembers;

  /// No description provided for @numberOfPeoplePerPayout.
  ///
  /// In en, this message translates to:
  /// **'Number of people per payout*'**
  String get numberOfPeoplePerPayout;

  /// No description provided for @period.
  ///
  /// In en, this message translates to:
  /// **'Period*'**
  String get period;

  /// No description provided for @tontineType.
  ///
  /// In en, this message translates to:
  /// **'Tontine type*'**
  String get tontineType;

  /// No description provided for @currency2.
  ///
  /// In en, this message translates to:
  /// **'Currency*'**
  String get currency2;

  /// No description provided for @createTheTontine.
  ///
  /// In en, this message translates to:
  /// **'Create the tontine'**
  String get createTheTontine;

  /// No description provided for @pleaseEnterAValidNumber.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid number'**
  String get pleaseEnterAValidNumber;

  /// No description provided for @pleaseEnterAWholeNumber.
  ///
  /// In en, this message translates to:
  /// **'Please enter a whole number'**
  String get pleaseEnterAWholeNumber;

  /// No description provided for @userProfileUnavailableSignInAgainThen.
  ///
  /// In en, this message translates to:
  /// **'User profile unavailable. Sign in again, then retry.'**
  String get userProfileUnavailableSignInAgainThen;

  /// No description provided for @selectATontine.
  ///
  /// In en, this message translates to:
  /// **'Select a tontine'**
  String get selectATontine;

  /// No description provided for @welcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome!'**
  String get welcome;

  /// No description provided for @youDoNotHaveATontineYet.
  ///
  /// In en, this message translates to:
  /// **'You do not have a tontine yet. Create your first one with the + button below.'**
  String get youDoNotHaveATontineYet;

  /// No description provided for @createATontine.
  ///
  /// In en, this message translates to:
  /// **'Create a tontine'**
  String get createATontine;

  /// No description provided for @balance.
  ///
  /// In en, this message translates to:
  /// **'Balance: {amount}'**
  String balance(Object amount);

  /// No description provided for @readOnly.
  ///
  /// In en, this message translates to:
  /// **'Read only'**
  String get readOnly;

  /// No description provided for @rateRanges.
  ///
  /// In en, this message translates to:
  /// **'Rate ranges'**
  String get rateRanges;

  /// No description provided for @noRateRangeSet.
  ///
  /// In en, this message translates to:
  /// **'No rate range set'**
  String get noRateRangeSet;

  /// No description provided for @rate.
  ///
  /// In en, this message translates to:
  /// **'Rate: {rate}%'**
  String rate(Object rate);

  /// No description provided for @newRateRange.
  ///
  /// In en, this message translates to:
  /// **'New rate range'**
  String get newRateRange;

  /// No description provided for @minimumAmount.
  ///
  /// In en, this message translates to:
  /// **'Minimum amount'**
  String get minimumAmount;

  /// No description provided for @maximumAmount.
  ///
  /// In en, this message translates to:
  /// **'Maximum amount'**
  String get maximumAmount;

  /// No description provided for @rate2.
  ///
  /// In en, this message translates to:
  /// **'Rate (%)'**
  String get rate2;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @shareOrder.
  ///
  /// In en, this message translates to:
  /// **'Share order'**
  String get shareOrder;

  /// No description provided for @addAShare.
  ///
  /// In en, this message translates to:
  /// **'Add a share'**
  String get addAShare;

  /// No description provided for @selectTheOrder.
  ///
  /// In en, this message translates to:
  /// **'Select the order'**
  String get selectTheOrder;

  /// No description provided for @order.
  ///
  /// In en, this message translates to:
  /// **'Order {value}'**
  String order(Object value);

  /// No description provided for @pleaseSelectAnOrder.
  ///
  /// In en, this message translates to:
  /// **'Please select an order'**
  String get pleaseSelectAnOrder;

  /// No description provided for @pleaseSelectAMember.
  ///
  /// In en, this message translates to:
  /// **'Please select a member'**
  String get pleaseSelectAMember;

  /// No description provided for @payoutDate.
  ///
  /// In en, this message translates to:
  /// **'Payout date'**
  String get payoutDate;

  /// No description provided for @selectADate.
  ///
  /// In en, this message translates to:
  /// **'Select a date'**
  String get selectADate;

  /// No description provided for @pleaseSelectADate.
  ///
  /// In en, this message translates to:
  /// **'Please select a date'**
  String get pleaseSelectADate;

  /// No description provided for @shareAddedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Share added successfully'**
  String get shareAddedSuccessfully;

  /// No description provided for @unableToAddTheShare.
  ///
  /// In en, this message translates to:
  /// **'Unable to add the share'**
  String get unableToAddTheShare;

  /// No description provided for @goBackToYourListOfTontines.
  ///
  /// In en, this message translates to:
  /// **'Go back to your list of tontines to open another one. Your data is not deleted.'**
  String get goBackToYourListOfTontines;

  /// No description provided for @chooseAnotherTontine.
  ///
  /// In en, this message translates to:
  /// **'Choose another tontine'**
  String get chooseAnotherTontine;

  /// No description provided for @closeTheTontine.
  ///
  /// In en, this message translates to:
  /// **'Close the tontine'**
  String get closeTheTontine;

  /// No description provided for @closingMakesTheTontineReadOnlyNo.
  ///
  /// In en, this message translates to:
  /// **'Closing makes the tontine read only: no more payments, events or changes. You can still view the history and restart a new tontine with the same members.'**
  String get closingMakesTheTontineReadOnlyNo;

  /// No description provided for @closeTheTontine2.
  ///
  /// In en, this message translates to:
  /// **'Close the tontine?'**
  String get closeTheTontine2;

  /// No description provided for @willBecomeReadOnly.
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" will become read only.'**
  String willBecomeReadOnly(Object title);

  /// No description provided for @noChangesWillBePossibleTheHistory.
  ///
  /// In en, this message translates to:
  /// **'• No changes will be possible\n• The history stays available\n• You can restart a new tontine from the settings\n• A closing report will be created in \"Reports\"'**
  String get noChangesWillBePossibleTheHistory;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @closing.
  ///
  /// In en, this message translates to:
  /// **'Closing...'**
  String get closing;

  /// No description provided for @tontineClosedReadOnly.
  ///
  /// In en, this message translates to:
  /// **'Tontine closed — read only'**
  String get tontineClosedReadOnly;

  /// No description provided for @tontineClosedReportReady.
  ///
  /// In en, this message translates to:
  /// **'Tontine closed. The closing report is in \"Reports\".'**
  String get tontineClosedReportReady;

  /// No description provided for @beforeTheStart.
  ///
  /// In en, this message translates to:
  /// **'Before the start'**
  String get beforeTheStart;

  /// No description provided for @beforeTheStartExplanation.
  ///
  /// In en, this message translates to:
  /// **'Keep a record of the money returned before this tontine started, even to people who have left. It changes neither the balance nor the shares.'**
  String get beforeTheStartExplanation;

  /// No description provided for @totalBeforeWithdrawals.
  ///
  /// In en, this message translates to:
  /// **'Total before withdrawals'**
  String get totalBeforeWithdrawals;

  /// No description provided for @withdrawalOf.
  ///
  /// In en, this message translates to:
  /// **'Withdrawal: {name}'**
  String withdrawalOf(Object name);

  /// No description provided for @startingAmount.
  ///
  /// In en, this message translates to:
  /// **'Starting amount'**
  String get startingAmount;

  /// No description provided for @withdrawnBy.
  ///
  /// In en, this message translates to:
  /// **'Withdrawn by'**
  String get withdrawnBy;

  /// No description provided for @removeThisWithdrawal.
  ///
  /// In en, this message translates to:
  /// **'Remove this withdrawal'**
  String get removeThisWithdrawal;

  /// No description provided for @addAWithdrawal.
  ///
  /// In en, this message translates to:
  /// **'Add a withdrawal'**
  String get addAWithdrawal;

  /// No description provided for @withdrawalsExceedTotal.
  ///
  /// In en, this message translates to:
  /// **'Withdrawals exceed the total.'**
  String get withdrawalsExceedTotal;

  /// No description provided for @eraseThisHistory.
  ///
  /// In en, this message translates to:
  /// **'Erase this history'**
  String get eraseThisHistory;

  /// No description provided for @changesSaved.
  ///
  /// In en, this message translates to:
  /// **'Changes saved'**
  String get changesSaved;

  /// No description provided for @openTheReports.
  ///
  /// In en, this message translates to:
  /// **'Open the reports'**
  String get openTheReports;

  /// No description provided for @restartTheTontine.
  ///
  /// In en, this message translates to:
  /// **'Restart the tontine'**
  String get restartTheTontine;

  /// No description provided for @createANewTontineFromThisOne.
  ///
  /// In en, this message translates to:
  /// **'Create a new tontine from this one, with the same members. You can also carry over the remaining balance.'**
  String get createANewTontineFromThisOne;

  /// No description provided for @restart.
  ///
  /// In en, this message translates to:
  /// **'Restart'**
  String get restart;

  /// No description provided for @continued.
  ///
  /// In en, this message translates to:
  /// **'{title} (continued)'**
  String continued(Object title);

  /// No description provided for @nameOfTheNewTontine.
  ///
  /// In en, this message translates to:
  /// **'Name of the new tontine'**
  String get nameOfTheNewTontine;

  /// No description provided for @carryOverTheRemainingBalance.
  ///
  /// In en, this message translates to:
  /// **'Carry over the remaining balance'**
  String get carryOverTheRemainingBalance;

  /// No description provided for @theRemainingBalanceWillBeMovedTo.
  ///
  /// In en, this message translates to:
  /// **'The remaining balance will be moved to the new tontine'**
  String get theRemainingBalanceWillBeMovedTo;

  /// No description provided for @creationInProgress.
  ///
  /// In en, this message translates to:
  /// **'Creation in progress...'**
  String get creationInProgress;

  /// No description provided for @newTontineCreated.
  ///
  /// In en, this message translates to:
  /// **'New tontine \"{title}\" created'**
  String newTontineCreated(Object title);

  /// No description provided for @dangerousActions.
  ///
  /// In en, this message translates to:
  /// **'Dangerous actions'**
  String get dangerousActions;

  /// No description provided for @deactivateTheTontine.
  ///
  /// In en, this message translates to:
  /// **'Deactivate the tontine'**
  String get deactivateTheTontine;

  /// No description provided for @deactivationHidesTheTontine.
  ///
  /// In en, this message translates to:
  /// **'The tontine will disappear from the app for all members. Nothing is erased: the payments, reports and history are kept.'**
  String get deactivationHidesTheTontine;

  /// No description provided for @deactivationConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Deactivate the tontine?'**
  String get deactivationConfirmation;

  /// No description provided for @deactivationCannotBeUndoneInTheApp.
  ///
  /// In en, this message translates to:
  /// **'No member will be able to open it, and you cannot reactivate it yourself in the app.'**
  String get deactivationCannotBeUndoneInTheApp;

  /// No description provided for @deactivate.
  ///
  /// In en, this message translates to:
  /// **'Deactivate'**
  String get deactivate;

  /// No description provided for @deactivating.
  ///
  /// In en, this message translates to:
  /// **'Deactivating...'**
  String get deactivating;

  /// No description provided for @tontineDeactivated.
  ///
  /// In en, this message translates to:
  /// **'Tontine deactivated'**
  String get tontineDeactivated;

  /// No description provided for @unableToDeactivateTheTontine.
  ///
  /// In en, this message translates to:
  /// **'Unable to deactivate the tontine'**
  String get unableToDeactivateTheTontine;

  /// No description provided for @onlyThePresidentCanDeactivateTheTontine.
  ///
  /// In en, this message translates to:
  /// **'Only the president can deactivate the tontine'**
  String get onlyThePresidentCanDeactivateTheTontine;

  /// No description provided for @tontineSettings.
  ///
  /// In en, this message translates to:
  /// **'Tontine settings'**
  String get tontineSettings;

  /// No description provided for @lendingSettings.
  ///
  /// In en, this message translates to:
  /// **'Lending settings'**
  String get lendingSettings;

  /// No description provided for @money.
  ///
  /// In en, this message translates to:
  /// **'Money'**
  String get money;

  /// No description provided for @tontineCurrency.
  ///
  /// In en, this message translates to:
  /// **'Tontine currency: '**
  String get tontineCurrency;

  /// No description provided for @defaultInterestRate.
  ///
  /// In en, this message translates to:
  /// **'Default interest rate (%)'**
  String get defaultInterestRate;

  /// No description provided for @pleaseEnterAValidRate.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid rate'**
  String get pleaseEnterAValidRate;

  /// No description provided for @defaultDurationDays.
  ///
  /// In en, this message translates to:
  /// **'Default duration (days)'**
  String get defaultDurationDays;

  /// No description provided for @pleaseEnterAValidDuration.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid duration'**
  String get pleaseEnterAValidDuration;

  /// No description provided for @minimumLoanAmount2.
  ///
  /// In en, this message translates to:
  /// **'Minimum loan amount'**
  String get minimumLoanAmount2;

  /// No description provided for @pleaseEnterAValidAmount.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid amount'**
  String get pleaseEnterAValidAmount;

  /// No description provided for @frequency.
  ///
  /// In en, this message translates to:
  /// **'Frequency'**
  String get frequency;

  /// No description provided for @numberOfPeoplePerPayout2.
  ///
  /// In en, this message translates to:
  /// **'Number of people per payout'**
  String get numberOfPeoplePerPayout2;

  /// No description provided for @maximumNumberOfMembers2.
  ///
  /// In en, this message translates to:
  /// **'Maximum number of members'**
  String get maximumNumberOfMembers2;

  /// No description provided for @theMaximumCannotBeLowerThanThe.
  ///
  /// In en, this message translates to:
  /// **'The maximum cannot be lower than the current number of members ({currentMemberCount})'**
  String theMaximumCannotBeLowerThanThe(Object currentMemberCount);

  /// No description provided for @settingsUpdated.
  ///
  /// In en, this message translates to:
  /// **'Settings updated'**
  String get settingsUpdated;

  /// No description provided for @saveTheSettings.
  ///
  /// In en, this message translates to:
  /// **'Save the settings'**
  String get saveTheSettings;

  /// No description provided for @tontineNotifications.
  ///
  /// In en, this message translates to:
  /// **'Tontine notifications'**
  String get tontineNotifications;

  /// No description provided for @notificationsAboutTontineEvents.
  ///
  /// In en, this message translates to:
  /// **'Notifications about tontine events'**
  String get notificationsAboutTontineEvents;

  /// No description provided for @madeAPaymentOf.
  ///
  /// In en, this message translates to:
  /// **'{memberName} made a payment of {amount} {currency}'**
  String madeAPaymentOf(Object memberName, Object amount, Object currency);

  /// No description provided for @tontine.
  ///
  /// In en, this message translates to:
  /// **'Tontine: {tontineName}'**
  String tontine(Object tontineName);

  /// No description provided for @yourPaymentIsApproved.
  ///
  /// In en, this message translates to:
  /// **'Your payment is approved'**
  String get yourPaymentIsApproved;

  /// No description provided for @yourPaymentOfHasBeenApproved.
  ///
  /// In en, this message translates to:
  /// **'Your payment of {amount} {currency} has been approved'**
  String yourPaymentOfHasBeenApproved(Object amount, Object currency);

  /// No description provided for @requestedALoanOf.
  ///
  /// In en, this message translates to:
  /// **'{memberName} requested a loan of {amount} {currency}'**
  String requestedALoanOf(Object memberName, Object amount, Object currency);

  /// No description provided for @newLoanRequest.
  ///
  /// In en, this message translates to:
  /// **'New loan request'**
  String get newLoanRequest;

  /// No description provided for @yourLoanIsApproved.
  ///
  /// In en, this message translates to:
  /// **'Your loan is approved'**
  String get yourLoanIsApproved;

  /// No description provided for @yourLoanRequestOfHasBeenApproved.
  ///
  /// In en, this message translates to:
  /// **'Your loan request of {amount} {currency} has been approved'**
  String yourLoanRequestOfHasBeenApproved(Object amount, Object currency);

  /// No description provided for @loanRejected.
  ///
  /// In en, this message translates to:
  /// **'Loan rejected'**
  String get loanRejected;

  /// No description provided for @yourLoanRequestOfHasBeenRejected.
  ///
  /// In en, this message translates to:
  /// **'Your loan request of {amount} {currency} has been rejected{reason}'**
  String yourLoanRequestOfHasBeenRejected(
    Object amount,
    Object currency,
    Object reason,
  );

  /// No description provided for @aNewMember.
  ///
  /// In en, this message translates to:
  /// **'A new member'**
  String get aNewMember;

  /// No description provided for @joined.
  ///
  /// In en, this message translates to:
  /// **'{memberName} joined{tontine}'**
  String joined(Object memberName, Object tontine);

  /// No description provided for @theTontine.
  ///
  /// In en, this message translates to:
  /// **' the tontine'**
  String get theTontine;

  /// No description provided for @aNewReportHasBeenCreated2.
  ///
  /// In en, this message translates to:
  /// **'A new report \"{title}\" has been created'**
  String aNewReportHasBeenCreated2(Object title);

  /// No description provided for @aPenaltyHasBeenGivenTo.
  ///
  /// In en, this message translates to:
  /// **'A penalty has been given to {memberName}{reason}'**
  String aPenaltyHasBeenGivenTo(Object memberName, Object reason);

  /// No description provided for @shareAdded.
  ///
  /// In en, this message translates to:
  /// **'Share added'**
  String get shareAdded;

  /// No description provided for @aShareHasBeenAssignedTo.
  ///
  /// In en, this message translates to:
  /// **'A share{value} has been assigned to {memberName}'**
  String aShareHasBeenAssignedTo(Object value, Object memberName);

  /// No description provided for @order2.
  ///
  /// In en, this message translates to:
  /// **' (order {value})'**
  String order2(Object value);

  /// No description provided for @paymentReminder.
  ///
  /// In en, this message translates to:
  /// **'Payment reminder'**
  String get paymentReminder;

  /// No description provided for @beneficiary2.
  ///
  /// In en, this message translates to:
  /// **'Beneficiary: {beneficiaryName}'**
  String beneficiary2(Object beneficiaryName);

  /// No description provided for @membersLate.
  ///
  /// In en, this message translates to:
  /// **'{missingCount,plural,=1{1 member late}other{{missingCount} members late}}'**
  String membersLate(int missingCount);

  /// No description provided for @pleaseBringYourPaymentUpToDate.
  ///
  /// In en, this message translates to:
  /// **'Please bring your payment up to date.'**
  String get pleaseBringYourPaymentUpToDate;

  /// No description provided for @january.
  ///
  /// In en, this message translates to:
  /// **'January'**
  String get january;

  /// No description provided for @february.
  ///
  /// In en, this message translates to:
  /// **'February'**
  String get february;

  /// No description provided for @march.
  ///
  /// In en, this message translates to:
  /// **'March'**
  String get march;

  /// No description provided for @april.
  ///
  /// In en, this message translates to:
  /// **'April'**
  String get april;

  /// No description provided for @may.
  ///
  /// In en, this message translates to:
  /// **'May'**
  String get may;

  /// No description provided for @june.
  ///
  /// In en, this message translates to:
  /// **'June'**
  String get june;

  /// No description provided for @july.
  ///
  /// In en, this message translates to:
  /// **'July'**
  String get july;

  /// No description provided for @august.
  ///
  /// In en, this message translates to:
  /// **'August'**
  String get august;

  /// No description provided for @september.
  ///
  /// In en, this message translates to:
  /// **'September'**
  String get september;

  /// No description provided for @october.
  ///
  /// In en, this message translates to:
  /// **'October'**
  String get october;

  /// No description provided for @november.
  ///
  /// In en, this message translates to:
  /// **'November'**
  String get november;

  /// No description provided for @december.
  ///
  /// In en, this message translates to:
  /// **'December'**
  String get december;

  /// No description provided for @pageAvailableAt.
  ///
  /// In en, this message translates to:
  /// **'Page available at {privacyPolicy}'**
  String pageAvailableAt(Object privacyPolicy);

  /// No description provided for @pleaseEnterAnAmount.
  ///
  /// In en, this message translates to:
  /// **'Please enter an amount'**
  String get pleaseEnterAnAmount;

  /// No description provided for @invalidAmountPositiveNumberRequired.
  ///
  /// In en, this message translates to:
  /// **'Invalid amount (positive number required)'**
  String get invalidAmountPositiveNumberRequired;

  /// No description provided for @invalidAmountPositiveWholeNumberRequired.
  ///
  /// In en, this message translates to:
  /// **'Invalid amount (positive whole number required)'**
  String get invalidAmountPositiveWholeNumberRequired;

  /// No description provided for @transactionsOverTheYear.
  ///
  /// In en, this message translates to:
  /// **'Transactions over the year'**
  String get transactionsOverTheYear;

  /// No description provided for @moneyIn.
  ///
  /// In en, this message translates to:
  /// **'Money in'**
  String get moneyIn;

  /// No description provided for @moneyOut.
  ///
  /// In en, this message translates to:
  /// **'Money out'**
  String get moneyOut;

  /// No description provided for @monthlyTarget.
  ///
  /// In en, this message translates to:
  /// **'Monthly target: {amount}'**
  String monthlyTarget(Object amount);

  /// No description provided for @current.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get current;

  /// No description provided for @noPayoutOrder.
  ///
  /// In en, this message translates to:
  /// **'No payout order'**
  String get noPayoutOrder;

  /// No description provided for @addAShareToSetWhoReceives.
  ///
  /// In en, this message translates to:
  /// **'Add a share to set who receives the pot and when.'**
  String get addAShareToSetWhoReceives;

  /// No description provided for @payoutCalendar.
  ///
  /// In en, this message translates to:
  /// **'Payout calendar'**
  String get payoutCalendar;

  /// No description provided for @shares.
  ///
  /// In en, this message translates to:
  /// **'{displayParts,plural,=1{1 share}other{{displayParts} shares}}'**
  String shares(int displayParts);

  /// No description provided for @eachLineShowsWhoReceivesThePot.
  ///
  /// In en, this message translates to:
  /// **'Each line shows who receives the pot and on which date.'**
  String get eachLineShowsWhoReceivesThePot;

  /// No description provided for @dateNotSet.
  ///
  /// In en, this message translates to:
  /// **'Date not set'**
  String get dateNotSet;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @signOut3.
  ///
  /// In en, this message translates to:
  /// **'Sign out?'**
  String get signOut3;

  /// No description provided for @youWillNeedYourPasswordToCome.
  ///
  /// In en, this message translates to:
  /// **'You will need your password to come back.'**
  String get youWillNeedYourPasswordToCome;

  /// No description provided for @bank.
  ///
  /// In en, this message translates to:
  /// **'Bank'**
  String get bank;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @tontine2.
  ///
  /// In en, this message translates to:
  /// **'Tontine'**
  String get tontine2;

  /// No description provided for @recentTransactions.
  ///
  /// In en, this message translates to:
  /// **'Recent transactions'**
  String get recentTransactions;

  /// No description provided for @shareCalendar.
  ///
  /// In en, this message translates to:
  /// **'Share calendar'**
  String get shareCalendar;

  /// No description provided for @payoutOn.
  ///
  /// In en, this message translates to:
  /// **'Payout on {date}'**
  String payoutOn(Object date);

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @usernameExample.
  ///
  /// In en, this message translates to:
  /// **'firstname.lastname'**
  String get usernameExample;

  /// No description provided for @searchByName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get searchByName;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @cashBalance.
  ///
  /// In en, this message translates to:
  /// **'Cash balance'**
  String get cashBalance;

  /// No description provided for @detail.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get detail;

  /// No description provided for @myContributionOfMonth.
  ///
  /// In en, this message translates to:
  /// **'My {period} contribution'**
  String myContributionOfMonth(Object period);

  /// No description provided for @myContributionThisWeek.
  ///
  /// In en, this message translates to:
  /// **'My contribution this week'**
  String get myContributionThisWeek;

  /// No description provided for @myContributionToday.
  ///
  /// In en, this message translates to:
  /// **'My contribution today'**
  String get myContributionToday;

  /// No description provided for @groupInMonth.
  ///
  /// In en, this message translates to:
  /// **'The group in {month}'**
  String groupInMonth(Object month);

  /// No description provided for @groupThisWeek.
  ///
  /// In en, this message translates to:
  /// **'The group this week'**
  String get groupThisWeek;

  /// No description provided for @groupToday.
  ///
  /// In en, this message translates to:
  /// **'The group today'**
  String get groupToday;

  /// No description provided for @contributionPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get contributionPaid;

  /// No description provided for @contributionToApprove.
  ///
  /// In en, this message translates to:
  /// **'To approve'**
  String get contributionToApprove;

  /// No description provided for @contributionToPay.
  ///
  /// In en, this message translates to:
  /// **'To pay'**
  String get contributionToPay;

  /// No description provided for @contributionLate.
  ///
  /// In en, this message translates to:
  /// **'Late'**
  String get contributionLate;

  /// No description provided for @contributionUpToDate.
  ///
  /// In en, this message translates to:
  /// **'Up to date'**
  String get contributionUpToDate;

  /// No description provided for @includedInYourPayout.
  ///
  /// In en, this message translates to:
  /// **'Included in your payout'**
  String get includedInYourPayout;

  /// No description provided for @amountPaidOn.
  ///
  /// In en, this message translates to:
  /// **'{amount} paid on {date}'**
  String amountPaidOn(Object amount, Object date);

  /// No description provided for @amountAwaitingApproval.
  ///
  /// In en, this message translates to:
  /// **'{amount} awaiting approval'**
  String amountAwaitingApproval(Object amount);

  /// No description provided for @amountDueOn.
  ///
  /// In en, this message translates to:
  /// **'{amount} due on {date}'**
  String amountDueOn(Object amount, Object date);

  /// No description provided for @amountDue.
  ///
  /// In en, this message translates to:
  /// **'{amount} due'**
  String amountDue(Object amount);

  /// No description provided for @amountLeftOf.
  ///
  /// In en, this message translates to:
  /// **'{amount} left of {total}'**
  String amountLeftOf(Object amount, Object total);

  /// No description provided for @dueOnDate.
  ///
  /// In en, this message translates to:
  /// **'Due on {date}'**
  String dueOnDate(Object date);

  /// No description provided for @noPaymentYet.
  ///
  /// In en, this message translates to:
  /// **'No payment yet'**
  String get noPaymentYet;

  /// No description provided for @fundLeftToPay.
  ///
  /// In en, this message translates to:
  /// **'Fund: {amount} to pay'**
  String fundLeftToPay(Object amount);

  /// No description provided for @declareMyPayment.
  ///
  /// In en, this message translates to:
  /// **'Record my payment'**
  String get declareMyPayment;

  /// No description provided for @upToDateOutOf.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} up to date'**
  String upToDateOutOf(int done, int total);

  /// No description provided for @waitingFor.
  ///
  /// In en, this message translates to:
  /// **'Waiting for: {names}'**
  String waitingFor(Object names);

  /// No description provided for @toApproveList.
  ///
  /// In en, this message translates to:
  /// **'To approve: {names}'**
  String toApproveList(Object names);

  /// No description provided for @youInList.
  ///
  /// In en, this message translates to:
  /// **'you'**
  String get youInList;

  /// No description provided for @youAlone.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get youAlone;

  /// No description provided for @namesAndOthers.
  ///
  /// In en, this message translates to:
  /// **'{names} and {count, plural, =1{1 other} other{{count} others}}'**
  String namesAndOthers(int count, Object names);

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @receivesThePotOn.
  ///
  /// In en, this message translates to:
  /// **'Receives the pot on {date}'**
  String receivesThePotOn(Object date);

  /// No description provided for @youReceiveThePotOn.
  ///
  /// In en, this message translates to:
  /// **'You receive the pot on {date}'**
  String youReceiveThePotOn(Object date);

  /// No description provided for @shareThePotOn.
  ///
  /// In en, this message translates to:
  /// **'Share the pot on {date}'**
  String shareThePotOn(Object date);

  /// No description provided for @nextOn.
  ///
  /// In en, this message translates to:
  /// **'Next, on {date}'**
  String nextOn(Object date);

  /// No description provided for @unableToLoadContributions.
  ///
  /// In en, this message translates to:
  /// **'Unable to load the contributions. Check your connection.'**
  String get unableToLoadContributions;

  /// No description provided for @unableToLoadShares.
  ///
  /// In en, this message translates to:
  /// **'Unable to load the shares. Check your connection.'**
  String get unableToLoadShares;

  /// No description provided for @addPayment.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get addPayment;

  /// No description provided for @paymentsPlural.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get paymentsPlural;

  /// No description provided for @repaymentsPlural.
  ///
  /// In en, this message translates to:
  /// **'Repayments'**
  String get repaymentsPlural;

  /// No description provided for @othersPlural.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get othersPlural;

  /// No description provided for @paymentsToApprove.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 payment to approve} other{{count} payments to approve}}'**
  String paymentsToApprove(int count);

  /// No description provided for @review.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get review;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @unreadNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications, {count} unread'**
  String unreadNotifications(int count);

  /// No description provided for @yearTab.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get yearTab;

  /// No description provided for @includingFund.
  ///
  /// In en, this message translates to:
  /// **'including {amount} for the fund'**
  String includingFund(Object amount);

  /// No description provided for @contributionAndFund.
  ///
  /// In en, this message translates to:
  /// **'{contribution} contribution + {fund} fund'**
  String contributionAndFund(Object contribution, Object fund);

  /// No description provided for @contributionAndFundTitle.
  ///
  /// In en, this message translates to:
  /// **'Contribution and fund'**
  String get contributionAndFundTitle;

  /// No description provided for @contributionPerShare.
  ///
  /// In en, this message translates to:
  /// **'Contribution per share'**
  String get contributionPerShare;

  /// No description provided for @enableTheFund.
  ///
  /// In en, this message translates to:
  /// **'Enable the fund'**
  String get enableTheFund;

  /// No description provided for @theFundIsTakenFromEachPayment.
  ///
  /// In en, this message translates to:
  /// **'It is taken from the members’ payments, once per period.'**
  String get theFundIsTakenFromEachPayment;

  /// No description provided for @fundPerShare.
  ///
  /// In en, this message translates to:
  /// **'Fund per share'**
  String get fundPerShare;

  /// No description provided for @eachSharePays.
  ///
  /// In en, this message translates to:
  /// **'Each share pays {total}: {detail}.'**
  String eachSharePays(Object detail, Object total);

  /// No description provided for @contributionReminders.
  ///
  /// In en, this message translates to:
  /// **'Contribution reminders'**
  String get contributionReminders;

  /// No description provided for @remindMembersToPay.
  ///
  /// In en, this message translates to:
  /// **'Remind members to pay'**
  String get remindMembersToPay;

  /// No description provided for @reminderExplanation.
  ///
  /// In en, this message translates to:
  /// **'Each member is notified on their phone before the payout date, then the day after if their payment is missing. The member receiving the pot is not reminded.'**
  String get reminderExplanation;

  /// No description provided for @firstReminder.
  ///
  /// In en, this message translates to:
  /// **'First reminder'**
  String get firstReminder;

  /// No description provided for @reminderSameDay.
  ///
  /// In en, this message translates to:
  /// **'On the day'**
  String get reminderSameDay;

  /// No description provided for @reminderDaysBefore.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day before} other{{count} days before}}'**
  String reminderDaysBefore(int count);

  /// No description provided for @reminderDueOn.
  ///
  /// In en, this message translates to:
  /// **'Your contribution is due on {date}.'**
  String reminderDueOn(Object date);

  /// No description provided for @reminderAmountDueOn.
  ///
  /// In en, this message translates to:
  /// **'Your contribution of {amount} is due on {date}.'**
  String reminderAmountDueOn(Object amount, Object date);

  /// No description provided for @reminderLate.
  ///
  /// In en, this message translates to:
  /// **'The {date} due date has passed. If you have not done so yet, please pay your contribution.'**
  String reminderLate(Object date);

  /// No description provided for @potHandover.
  ///
  /// In en, this message translates to:
  /// **'Pot hand-over'**
  String get potHandover;

  /// No description provided for @recordPotHandover.
  ///
  /// In en, this message translates to:
  /// **'Record pot hand-overs'**
  String get recordPotHandover;

  /// No description provided for @potHandoverExplanation.
  ///
  /// In en, this message translates to:
  /// **'The treasurer records each pot handed over: its amount is taken off the cash balance and the recipient can confirm they received it.'**
  String get potHandoverExplanation;

  /// No description provided for @recordHandover.
  ///
  /// In en, this message translates to:
  /// **'Record hand-over'**
  String get recordHandover;

  /// No description provided for @potHandedTo.
  ///
  /// In en, this message translates to:
  /// **'Pot handed to {name}'**
  String potHandedTo(Object name);

  /// No description provided for @handedOverOn.
  ///
  /// In en, this message translates to:
  /// **'Handed over on {date}'**
  String handedOverOn(Object date);

  /// No description provided for @ownContributionDeducted.
  ///
  /// In en, this message translates to:
  /// **'Their unpaid contribution ({amount}) is already deducted.'**
  String ownContributionDeducted(Object amount);

  /// No description provided for @balanceAfterHandover.
  ///
  /// In en, this message translates to:
  /// **'Cash balance after the hand-over: {amount}'**
  String balanceAfterHandover(Object amount);

  /// No description provided for @onlyPotsStillInBalance.
  ///
  /// In en, this message translates to:
  /// **'Only record a pot that has not been taken off the balance yet.'**
  String get onlyPotsStillInBalance;

  /// No description provided for @potExceedsBalance.
  ///
  /// In en, this message translates to:
  /// **'The pot is more than the cash balance.'**
  String get potExceedsBalance;

  /// No description provided for @didYouReceiveThePot.
  ///
  /// In en, this message translates to:
  /// **'Did you receive the pot of {amount}?'**
  String didYouReceiveThePot(Object amount);

  /// No description provided for @confirmReceipt.
  ///
  /// In en, this message translates to:
  /// **'Confirm receipt'**
  String get confirmReceipt;

  /// No description provided for @receiptConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Receipt confirmed'**
  String get receiptConfirmed;

  /// No description provided for @awaitingConfirmation.
  ///
  /// In en, this message translates to:
  /// **'To be confirmed'**
  String get awaitingConfirmation;

  /// No description provided for @cancelHandover.
  ///
  /// In en, this message translates to:
  /// **'Cancel the hand-over'**
  String get cancelHandover;

  /// No description provided for @cancelHandoverQuestion.
  ///
  /// In en, this message translates to:
  /// **'Cancel the {amount} hand-over to {name}? The amount will return to the balance.'**
  String cancelHandoverQuestion(Object amount, Object name);

  /// No description provided for @keep.
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get keep;

  /// No description provided for @unpaidContribution.
  ///
  /// In en, this message translates to:
  /// **'Unpaid contribution'**
  String get unpaidContribution;

  /// No description provided for @repeatedLateness.
  ///
  /// In en, this message translates to:
  /// **'Repeated lateness'**
  String get repeatedLateness;

  /// No description provided for @repeatedAbsences.
  ///
  /// In en, this message translates to:
  /// **'Repeated absences'**
  String get repeatedAbsences;

  /// No description provided for @rulesNotFollowed.
  ///
  /// In en, this message translates to:
  /// **'Rules not followed'**
  String get rulesNotFollowed;

  /// No description provided for @reportReason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get reportReason;

  /// No description provided for @chooseAReason.
  ///
  /// In en, this message translates to:
  /// **'Choose a reason'**
  String get chooseAReason;

  /// No description provided for @reportExplanation.
  ///
  /// In en, this message translates to:
  /// **'Explanation'**
  String get reportExplanation;

  /// No description provided for @explainTheReason.
  ///
  /// In en, this message translates to:
  /// **'Explain the reason'**
  String get explainTheReason;

  /// No description provided for @reportsVisibleToCommitteeOnly.
  ///
  /// In en, this message translates to:
  /// **'Visible to this tontine’s committee only. Keep to the facts.'**
  String get reportsVisibleToCommitteeOnly;

  /// No description provided for @memberReportSaved.
  ///
  /// In en, this message translates to:
  /// **'Report saved'**
  String get memberReportSaved;

  /// No description provided for @reportMember.
  ///
  /// In en, this message translates to:
  /// **'Report to committee'**
  String get reportMember;

  /// No description provided for @reportMemberNamed.
  ///
  /// In en, this message translates to:
  /// **'Report {name} to the committee'**
  String reportMemberNamed(Object name);

  /// No description provided for @saveReport.
  ///
  /// In en, this message translates to:
  /// **'Save report'**
  String get saveReport;

  /// No description provided for @memberReports.
  ///
  /// In en, this message translates to:
  /// **'Reported members'**
  String get memberReports;

  /// No description provided for @noMemberReports.
  ///
  /// In en, this message translates to:
  /// **'No current reports.'**
  String get noMemberReports;

  /// No description provided for @reportedByOn.
  ///
  /// In en, this message translates to:
  /// **'Reported by {name}, {date}'**
  String reportedByOn(Object name, Object date);

  /// No description provided for @removedFromTheTontine.
  ///
  /// In en, this message translates to:
  /// **'Removed from the tontine'**
  String get removedFromTheTontine;

  /// No description provided for @withdrawReport.
  ///
  /// In en, this message translates to:
  /// **'Withdraw report'**
  String get withdrawReport;

  /// No description provided for @withdrawReportQuestion.
  ///
  /// In en, this message translates to:
  /// **'Withdraw this report about {name}? A record is kept.'**
  String withdrawReportQuestion(Object name);

  /// No description provided for @reportAgain.
  ///
  /// In en, this message translates to:
  /// **'Add a report'**
  String get reportAgain;

  /// No description provided for @reportAsProblematic.
  ///
  /// In en, this message translates to:
  /// **'Report this member as problematic'**
  String get reportAsProblematic;

  /// No description provided for @reportCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} report} other{{count} reports}}'**
  String reportCount(int count);

  /// No description provided for @reportsSharedNote.
  ///
  /// In en, this message translates to:
  /// **'The committee and the reported person can read this report. After 7 days and for one year, it also counts in the warning shown to presidents who want to add them to another tontine, without the reason. Keep to the facts, and withdraw it as soon as the problem is solved.'**
  String get reportsSharedNote;

  /// No description provided for @contestedBy.
  ///
  /// In en, this message translates to:
  /// **'Contested: {name}'**
  String contestedBy(Object name);

  /// No description provided for @reportMaintained.
  ///
  /// In en, this message translates to:
  /// **'Upheld by the committee'**
  String get reportMaintained;

  /// No description provided for @maintainReport.
  ///
  /// In en, this message translates to:
  /// **'Uphold report'**
  String get maintainReport;

  /// No description provided for @memberReportedElsewhere.
  ///
  /// In en, this message translates to:
  /// **'Check the profile of {name}'**
  String memberReportedElsewhere(Object name);

  /// No description provided for @warningNotVerified.
  ///
  /// In en, this message translates to:
  /// **'This information comes from the committee of one or more tontines. Thoua has not verified it: talk to the person before deciding.'**
  String get warningNotVerified;

  /// No description provided for @addAnyway.
  ///
  /// In en, this message translates to:
  /// **'Add anyway'**
  String get addAnyway;

  /// No description provided for @doNotAdd.
  ///
  /// In en, this message translates to:
  /// **'Do not add'**
  String get doNotAdd;

  /// No description provided for @reportsAboutYou.
  ///
  /// In en, this message translates to:
  /// **'Reports about you'**
  String get reportsAboutYou;

  /// No description provided for @contestationPending.
  ///
  /// In en, this message translates to:
  /// **'Contested: other tontines are no longer warned until the committee replies.'**
  String get contestationPending;

  /// No description provided for @reportSharedBetween.
  ///
  /// In en, this message translates to:
  /// **'Counts in the warning to other tontines from {name} to {date}, without the reason.'**
  String reportSharedBetween(Object name, Object date);

  /// No description provided for @contestReport.
  ///
  /// In en, this message translates to:
  /// **'Contest'**
  String get contestReport;

  /// No description provided for @contestationNote.
  ///
  /// In en, this message translates to:
  /// **'The committee will read your explanation. You can contest only once.'**
  String get contestationNote;

  /// No description provided for @sendContestation.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get sendContestation;

  /// No description provided for @excludedElsewhere.
  ///
  /// In en, this message translates to:
  /// **'Removed from a tontine'**
  String get excludedElsewhere;

  /// No description provided for @sanctionedElsewhere.
  ///
  /// In en, this message translates to:
  /// **'Penalty in a tontine'**
  String get sanctionedElsewhere;

  /// No description provided for @savingsChallenge.
  ///
  /// In en, this message translates to:
  /// **'Savings challenge'**
  String get savingsChallenge;

  /// No description provided for @savingsChallengeIntro.
  ///
  /// In en, this message translates to:
  /// **'Choose an amount and a rhythm. Everyone saves on their own, ticks their steps and sees how the group is doing.'**
  String get savingsChallengeIntro;

  /// No description provided for @startAChallenge.
  ///
  /// In en, this message translates to:
  /// **'Start a challenge'**
  String get startAChallenge;

  /// No description provided for @startTheChallenge.
  ///
  /// In en, this message translates to:
  /// **'Start the challenge'**
  String get startTheChallenge;

  /// No description provided for @challengeName.
  ///
  /// In en, this message translates to:
  /// **'Challenge name'**
  String get challengeName;

  /// No description provided for @challengeNameNeeded.
  ///
  /// In en, this message translates to:
  /// **'Give the challenge a name'**
  String get challengeNameNeeded;

  /// No description provided for @everyWeek.
  ///
  /// In en, this message translates to:
  /// **'Every week'**
  String get everyWeek;

  /// No description provided for @everyMonth.
  ///
  /// In en, this message translates to:
  /// **'Every month'**
  String get everyMonth;

  /// No description provided for @firstWeekAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount for the first week'**
  String get firstWeekAmount;

  /// No description provided for @firstMonthAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount for the first month'**
  String get firstMonthAmount;

  /// No description provided for @addedEachWeek.
  ///
  /// In en, this message translates to:
  /// **'Added each week'**
  String get addedEachWeek;

  /// No description provided for @addedEachMonth.
  ///
  /// In en, this message translates to:
  /// **'Added each month'**
  String get addedEachMonth;

  /// No description provided for @zeroKeepsTheSameAmount.
  ///
  /// In en, this message translates to:
  /// **'0 to keep the same amount throughout'**
  String get zeroKeepsTheSameAmount;

  /// No description provided for @numberOfWeeks.
  ///
  /// In en, this message translates to:
  /// **'Number of weeks'**
  String get numberOfWeeks;

  /// No description provided for @numberOfMonths.
  ///
  /// In en, this message translates to:
  /// **'Number of months'**
  String get numberOfMonths;

  /// No description provided for @between2And52.
  ///
  /// In en, this message translates to:
  /// **'Between 2 and 52'**
  String get between2And52;

  /// No description provided for @challengePreview.
  ///
  /// In en, this message translates to:
  /// **'Last amount: {last}. Goal for each person: {goal}.'**
  String challengePreview(Object last, Object goal);

  /// No description provided for @savingsStayWithMembers.
  ///
  /// In en, this message translates to:
  /// **'Everyone keeps their own money. Nothing is added to the tontine balance.'**
  String get savingsStayWithMembers;

  /// No description provided for @youSavedOf.
  ///
  /// In en, this message translates to:
  /// **'You have saved {saved} of {goal}'**
  String youSavedOf(Object saved, Object goal);

  /// No description provided for @savingsParticipants.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No one has joined yet} =1{1 participant} other{{count} participants}}'**
  String savingsParticipants(int count);

  /// No description provided for @challengeStopped.
  ///
  /// In en, this message translates to:
  /// **'Stopped'**
  String get challengeStopped;

  /// No description provided for @challengeFinished.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get challengeFinished;

  /// No description provided for @startsOn.
  ///
  /// In en, this message translates to:
  /// **'Starts on {date}'**
  String startsOn(Object date);

  /// No description provided for @weekOf.
  ///
  /// In en, this message translates to:
  /// **'Week {step} of {count}'**
  String weekOf(int step, int count);

  /// No description provided for @monthOf.
  ///
  /// In en, this message translates to:
  /// **'Month {step} of {count}'**
  String monthOf(int step, int count);

  /// No description provided for @weekNumber.
  ///
  /// In en, this message translates to:
  /// **'Week {step}'**
  String weekNumber(int step);

  /// No description provided for @monthNumber.
  ///
  /// In en, this message translates to:
  /// **'Month {step}'**
  String monthNumber(int step);

  /// No description provided for @fromDate.
  ///
  /// In en, this message translates to:
  /// **'from {date}'**
  String fromDate(Object date);

  /// No description provided for @noChallengeYet.
  ///
  /// In en, this message translates to:
  /// **'No challenge yet.'**
  String get noChallengeYet;

  /// No description provided for @sameEachWeek.
  ///
  /// In en, this message translates to:
  /// **'{amount} every week'**
  String sameEachWeek(Object amount);

  /// No description provided for @sameEachMonth.
  ///
  /// In en, this message translates to:
  /// **'{amount} every month'**
  String sameEachMonth(Object amount);

  /// No description provided for @growsEachWeek.
  ///
  /// In en, this message translates to:
  /// **'{amount} the first week, then {more} more each week'**
  String growsEachWeek(Object amount, Object more);

  /// No description provided for @growsEachMonth.
  ///
  /// In en, this message translates to:
  /// **'{amount} the first month, then {more} more each month'**
  String growsEachMonth(Object amount, Object more);

  /// No description provided for @goalForEach.
  ///
  /// In en, this message translates to:
  /// **'Goal for each person: {goal}'**
  String goalForEach(Object goal);

  /// No description provided for @joinTheChallenge.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get joinTheChallenge;

  /// No description provided for @joiningShowsYourProgress.
  ///
  /// In en, this message translates to:
  /// **'If you join, the tontine members will see the steps you tick and the matching total.'**
  String get joiningShowsYourProgress;

  /// No description provided for @leaveTheChallenge.
  ///
  /// In en, this message translates to:
  /// **'Leave the challenge'**
  String get leaveTheChallenge;

  /// No description provided for @leaveChallengeQuestion.
  ///
  /// In en, this message translates to:
  /// **'Leave the challenge? Your ticked steps will be erased.'**
  String get leaveChallengeQuestion;

  /// No description provided for @stopTheChallenge.
  ///
  /// In en, this message translates to:
  /// **'Stop the challenge'**
  String get stopTheChallenge;

  /// No description provided for @stopChallengeQuestion.
  ///
  /// In en, this message translates to:
  /// **'Stop the challenge for the whole group? Progress stays visible, but no one can tick any more steps.'**
  String get stopChallengeQuestion;

  /// No description provided for @mySavings.
  ///
  /// In en, this message translates to:
  /// **'My savings'**
  String get mySavings;

  /// No description provided for @nextAmountOn.
  ///
  /// In en, this message translates to:
  /// **'Next: {amount} on {date}'**
  String nextAmountOn(Object amount, Object date);

  /// No description provided for @everyonesProgress.
  ///
  /// In en, this message translates to:
  /// **'Everyone’s progress'**
  String get everyonesProgress;

  /// No description provided for @savedInSteps.
  ///
  /// In en, this message translates to:
  /// **'{amount} (steps ticked: {done} of {count})'**
  String savedInSteps(Object amount, int done, int count);

  /// No description provided for @pastChallenges.
  ///
  /// In en, this message translates to:
  /// **'Past challenges'**
  String get pastChallenges;

  /// No description provided for @savingsChallenges.
  ///
  /// In en, this message translates to:
  /// **'Savings challenges'**
  String get savingsChallenges;

  /// No description provided for @enableSavingsChallenges.
  ///
  /// In en, this message translates to:
  /// **'Offer savings challenges'**
  String get enableSavingsChallenges;

  /// No description provided for @savingsChallengesExplanation.
  ///
  /// In en, this message translates to:
  /// **'The committee starts a challenge, each member chooses whether to join and ticks what they have saved. The tontine balance does not change.'**
  String get savingsChallengesExplanation;

  /// No description provided for @reportContent.
  ///
  /// In en, this message translates to:
  /// **'Report this content'**
  String get reportContent;

  /// No description provided for @whyReportThisContent.
  ///
  /// In en, this message translates to:
  /// **'Why are you reporting this?'**
  String get whyReportThisContent;

  /// No description provided for @reasonOffensive.
  ///
  /// In en, this message translates to:
  /// **'Offensive content'**
  String get reasonOffensive;

  /// No description provided for @reasonHarassment.
  ///
  /// In en, this message translates to:
  /// **'Harassment'**
  String get reasonHarassment;

  /// No description provided for @reasonFalse.
  ///
  /// In en, this message translates to:
  /// **'False or misleading'**
  String get reasonFalse;

  /// No description provided for @reasonOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get reasonOther;

  /// No description provided for @reportMailSubject.
  ///
  /// In en, this message translates to:
  /// **'Thoua: report content'**
  String get reportMailSubject;

  /// No description provided for @reportMailBody.
  ///
  /// In en, this message translates to:
  /// **'Type: {type}\nContent no. {contentId}\nTontine no. {tontineId}\nReason: {reason}\n\nDetails (optional):\n'**
  String reportMailBody(
    Object type,
    Object contentId,
    Object tontineId,
    Object reason,
  );

  /// No description provided for @hideThisMembersContent.
  ///
  /// In en, this message translates to:
  /// **'Hide this member\'s content'**
  String get hideThisMembersContent;

  /// No description provided for @hideContentOf.
  ///
  /// In en, this message translates to:
  /// **'Hide content from {name}?'**
  String hideContentOf(Object name);

  /// No description provided for @hideContentDetails.
  ///
  /// In en, this message translates to:
  /// **'You will no longer see their events or reports on this device. Payments and the treasury stay visible.\n\nTo undo: Account, then Hidden members.'**
  String get hideContentDetails;

  /// No description provided for @hide.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get hide;

  /// No description provided for @contentHidden.
  ///
  /// In en, this message translates to:
  /// **'Content from {name} hidden'**
  String contentHidden(Object name);

  /// No description provided for @hiddenMembers.
  ///
  /// In en, this message translates to:
  /// **'Hidden members'**
  String get hiddenMembers;

  /// No description provided for @noHiddenMembers.
  ///
  /// In en, this message translates to:
  /// **'You have not hidden any members.'**
  String get noHiddenMembers;

  /// No description provided for @closeWindow.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get closeWindow;

  /// No description provided for @showAgain.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get showAgain;

  /// No description provided for @helpAndContact.
  ///
  /// In en, this message translates to:
  /// **'Help and contact'**
  String get helpAndContact;

  /// No description provided for @helpMailSubject.
  ///
  /// In en, this message translates to:
  /// **'Thoua: help'**
  String get helpMailSubject;

  /// No description provided for @writeToUs.
  ///
  /// In en, this message translates to:
  /// **'Write to us'**
  String get writeToUs;

  /// No description provided for @noMailAppWriteTo.
  ///
  /// In en, this message translates to:
  /// **'No mail app could be opened. Write to us at {address}.'**
  String noMailAppWriteTo(Object address);

  /// No description provided for @copyTheMessage.
  ///
  /// In en, this message translates to:
  /// **'Copy the message'**
  String get copyTheMessage;

  /// No description provided for @messageCopied.
  ///
  /// In en, this message translates to:
  /// **'Message copied'**
  String get messageCopied;

  /// No description provided for @meetingReport.
  ///
  /// In en, this message translates to:
  /// **'Meeting report'**
  String get meetingReport;

  /// No description provided for @seriousReportsSharedNote.
  ///
  /// In en, this message translates to:
  /// **'Only serious facts count in the warning shown to presidents of other tontines: unpaid contribution, broken rules, suspension or removal. Withdraw the report as soon as the problem is solved.'**
  String get seriousReportsSharedNote;

  /// No description provided for @anotherCommitteeMemberMustAnswer.
  ///
  /// In en, this message translates to:
  /// **'Another committee member must answer this contestation.'**
  String get anotherCommitteeMemberMustAnswer;

  /// No description provided for @askThoua.
  ///
  /// In en, this message translates to:
  /// **'Ask Thoua to decide'**
  String get askThoua;

  /// No description provided for @appealNote.
  ///
  /// In en, this message translates to:
  /// **'Thoua will read your explanation and decide. Until then, other tontines are no longer warned. You can ask only once.'**
  String get appealNote;

  /// No description provided for @appealPending.
  ///
  /// In en, this message translates to:
  /// **'Thoua is reviewing your request: other tontines are not warned in the meantime.'**
  String get appealPending;

  /// No description provided for @appealRejected.
  ///
  /// In en, this message translates to:
  /// **'Upheld by Thoua'**
  String get appealRejected;

  /// No description provided for @profileNotChecked.
  ///
  /// In en, this message translates to:
  /// **'Profile not checked'**
  String get profileNotChecked;

  /// No description provided for @tooManyProfileChecks.
  ///
  /// In en, this message translates to:
  /// **'You have checked too many profiles in 24 hours. Try again tomorrow, or add this person without a check.'**
  String get tooManyProfileChecks;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
