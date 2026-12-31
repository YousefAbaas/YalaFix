import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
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

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    ...GlobalMaterialLocalizations.delegates,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en')
  ];

  /// App.
  ///
  /// In en, this message translates to:
  /// **'YalaFix'**
  String get appTitle;

  /// App.
  ///
  /// In en, this message translates to:
  /// **'Layla'**
  String get defaultUserName;

  /// App.
  ///
  /// In en, this message translates to:
  /// **'Hello {name}'**
  String greeting(String name);

  /// App.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// App.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// App.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get startNow;

  /// App.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// App.
  ///
  /// In en, this message translates to:
  /// **'View details'**
  String get viewDetails;

  /// App.
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get viewAll;

  /// App.
  ///
  /// In en, this message translates to:
  /// **'{title} - coming soon'**
  String comingSoonTab(String title);

  /// App.
  ///
  /// In en, this message translates to:
  /// **'Search...'**
  String get searchHint;

  /// Language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageTitle;

  /// Language.
  ///
  /// In en, this message translates to:
  /// **'System language'**
  String get languageSystem;

  /// Language.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get languageArabic;

  /// Language.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// Navigation.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// Navigation.
  ///
  /// In en, this message translates to:
  /// **'My requests'**
  String get navRequests;

  /// Navigation.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get navMessages;

  /// Navigation.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get navAccount;

  /// Onboarding.
  ///
  /// In en, this message translates to:
  /// **'Diagnose faults with AI'**
  String get onb1Title;

  /// Onboarding.
  ///
  /// In en, this message translates to:
  /// **'Describe the problem in text or a photo - it may be solved in minutes without a technician visit'**
  String get onb1Body;

  /// Onboarding.
  ///
  /// In en, this message translates to:
  /// **'Verified technicians, clear costs upfront'**
  String get onb2Title;

  /// Onboarding.
  ///
  /// In en, this message translates to:
  /// **'Your report reaches the right technician together with an estimated price'**
  String get onb2Body;

  /// Onboarding.
  ///
  /// In en, this message translates to:
  /// **'30-day warranty after repair'**
  String get onb3Title;

  /// Onboarding.
  ///
  /// In en, this message translates to:
  /// **'Pay in cash after the job is done, with a digital warranty inside the app'**
  String get onb3Body;

  /// Welcome and auth.
  ///
  /// In en, this message translates to:
  /// **'Log in with email'**
  String get loginWithEmail;

  /// Welcome and auth.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueWithGoogle;

  /// Welcome and auth.
  ///
  /// In en, this message translates to:
  /// **'Create a new account'**
  String get createNewAccount;

  /// Welcome and auth.
  ///
  /// In en, this message translates to:
  /// **'By continuing you agree to the Terms and Privacy Policy'**
  String get termsNotice;

  /// Welcome and auth.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get login;

  /// Welcome and auth.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// Welcome and auth.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// Welcome and auth.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get confirmPassword;

  /// Welcome and auth.
  ///
  /// In en, this message translates to:
  /// **'Re-enter your password'**
  String get confirmPasswordHint;

  /// Welcome and auth.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPassword;

  /// Welcome and auth.
  ///
  /// In en, this message translates to:
  /// **'I don\'t have an account'**
  String get noAccount;

  /// Welcome and auth.
  ///
  /// In en, this message translates to:
  /// **'I already have an account'**
  String get haveAccount;

  /// Welcome and auth.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccount;

  /// Welcome and auth.
  ///
  /// In en, this message translates to:
  /// **'Create my account'**
  String get createMyAccount;

  /// Welcome and auth.
  ///
  /// In en, this message translates to:
  /// **'For a better experience, the app needs a few permissions'**
  String get permissionsIntro;

  /// Welcome and auth.
  ///
  /// In en, this message translates to:
  /// **'Check your email address'**
  String get errEmailCheck;

  /// Welcome and auth.
  ///
  /// In en, this message translates to:
  /// **'Check your password'**
  String get errPasswordCheck;

  /// Welcome and auth.
  ///
  /// In en, this message translates to:
  /// **'Use at least 10 characters, including letters and numbers'**
  String get errPasswordWeak;

  /// Welcome and auth.
  ///
  /// In en, this message translates to:
  /// **'The passwords do not match'**
  String get errPasswordMismatch;

  /// Welcome and auth.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Try again in {seconds}s'**
  String errTooManyAttempts(int seconds);

  /// Forgot password.
  ///
  /// In en, this message translates to:
  /// **'Forgot your password?'**
  String get forgotTitle;

  /// Forgot password.
  ///
  /// In en, this message translates to:
  /// **'Enter the code'**
  String get otpTitle;

  /// Forgot password.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPasswordTitle;

  /// Forgot password.
  ///
  /// In en, this message translates to:
  /// **'Enter your email'**
  String get enterEmail;

  /// Forgot password.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code'**
  String get errOtpLength;

  /// Forgot password.
  ///
  /// In en, this message translates to:
  /// **'Password changed - log in now'**
  String get passwordChanged;

  /// Sign up.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullName;

  /// Sign up.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get fullNameHint;

  /// Sign up.
  ///
  /// In en, this message translates to:
  /// **'I agree to the Terms and Privacy Policy'**
  String get agreeTerms;

  /// Sign up.
  ///
  /// In en, this message translates to:
  /// **'Enter your full name'**
  String get errNameRequired;

  /// Sign up.
  ///
  /// In en, this message translates to:
  /// **'Enter the governorate'**
  String get errGovernorateRequired;

  /// Sign up.
  ///
  /// In en, this message translates to:
  /// **'Enter the city'**
  String get errCityRequired;

  /// Sign up.
  ///
  /// In en, this message translates to:
  /// **'Enter the district or area'**
  String get errDistrictRequired;

  /// Sign up.
  ///
  /// In en, this message translates to:
  /// **'Tap \"Use my current location\" first'**
  String get errUseLocationFirst;

  /// Sign up.
  ///
  /// In en, this message translates to:
  /// **'Please allow access to your location'**
  String get errLocationPermission;

  /// Sign up.
  ///
  /// In en, this message translates to:
  /// **'Could not determine your location'**
  String get errLocationFailed;

  /// Sign up.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get location;

  /// Sign up.
  ///
  /// In en, this message translates to:
  /// **'Use my current location'**
  String get useCurrentLocation;

  /// Sign up.
  ///
  /// In en, this message translates to:
  /// **'Your exact location is not shown to the technician before the order is accepted - only an approximate one'**
  String get locationPrivacyNote;

  /// Sign up.
  ///
  /// In en, this message translates to:
  /// **'Governorate'**
  String get governorate;

  /// Sign up.
  ///
  /// In en, this message translates to:
  /// **'Your governorate'**
  String get governorateHint;

  /// Sign up.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get city;

  /// Sign up.
  ///
  /// In en, this message translates to:
  /// **'Your city'**
  String get cityHint;

  /// Sign up.
  ///
  /// In en, this message translates to:
  /// **'District or area'**
  String get district;

  /// Sign up.
  ///
  /// In en, this message translates to:
  /// **'District / area name'**
  String get districtHint;

  /// Sign up.
  ///
  /// In en, this message translates to:
  /// **'Additional details (optional)'**
  String get extraDetails;

  /// Sign up.
  ///
  /// In en, this message translates to:
  /// **'Street name / building / floor'**
  String get extraDetailsHint;

  /// Sign up.
  ///
  /// In en, this message translates to:
  /// **'This location will be saved as your \"main address\"; you can change it when you place a maintenance request'**
  String get addressSavedNote;

  /// Sign up.
  ///
  /// In en, this message translates to:
  /// **'Confirm location'**
  String get confirmLocation;

  /// Home.
  ///
  /// In en, this message translates to:
  /// **'What\'s the problem?'**
  String get homeProblemTitle;

  /// Home.
  ///
  /// In en, this message translates to:
  /// **'Let your smart assistant diagnose the fault and suggest simple first fixes'**
  String get homeProblemBody;

  /// Home.
  ///
  /// In en, this message translates to:
  /// **'Start a new diagnosis'**
  String get startNewDiagnosis;

  /// Home.
  ///
  /// In en, this message translates to:
  /// **'Ongoing requests'**
  String get ongoingRequests;

  /// Home.
  ///
  /// In en, this message translates to:
  /// **'You have no maintenance requests'**
  String get noRequests;

  /// Home.
  ///
  /// In en, this message translates to:
  /// **'Active warranty'**
  String get activeWarranty;

  /// Home.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get statusDone;

  /// Home.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get statusInProgress;

  /// Home.
  ///
  /// In en, this message translates to:
  /// **'Coming soon: request details'**
  String get comingSoonRequestDetails;

  /// Home.
  ///
  /// In en, this message translates to:
  /// **'Request #1239 - microwave fault'**
  String get sampleRequestMicrowave;

  /// Home.
  ///
  /// In en, this message translates to:
  /// **'Request #4567 - water heater broken'**
  String get sampleRequestHeater;

  /// Home.
  ///
  /// In en, this message translates to:
  /// **'DELL laptop'**
  String get sampleWarrantyItem;

  /// Messages and notifications.
  ///
  /// In en, this message translates to:
  /// **'Conversations'**
  String get conversationsTitle;

  /// Messages and notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// Messages and notifications.
  ///
  /// In en, this message translates to:
  /// **'Mark all as read'**
  String get markAllRead;

  /// Messages and notifications.
  ///
  /// In en, this message translates to:
  /// **'No notifications'**
  String get noNotifications;

  /// Messages and notifications.
  ///
  /// In en, this message translates to:
  /// **'Your request #4567 was accepted - the technician will arrive soon'**
  String get sampleNotification;

  /// AI assistant.
  ///
  /// In en, this message translates to:
  /// **'Smart assistant'**
  String get assistantTitle;

  /// AI assistant.
  ///
  /// In en, this message translates to:
  /// **'Ready to diagnose the fault'**
  String get assistantReady;

  /// AI assistant.
  ///
  /// In en, this message translates to:
  /// **'Hi {name}, I\'m your smart assistant. Tell me what is happening, or send a photo or a voice note, and I\'ll identify the fault right away!'**
  String assistantWelcome(String name);

  /// AI assistant.
  ///
  /// In en, this message translates to:
  /// **'Glad the problem is solved! If another fault appears, I\'m here to help.'**
  String get assistantResolved;

  /// AI assistant.
  ///
  /// In en, this message translates to:
  /// **'Describe or photograph the fault...'**
  String get assistantInputHint;

  /// AI assistant.
  ///
  /// In en, this message translates to:
  /// **'Severity: {label}'**
  String severityLabel(String label);

  /// AI assistant.
  ///
  /// In en, this message translates to:
  /// **'simple and safe to fix yourself'**
  String get severitySimple;

  /// AI assistant.
  ///
  /// In en, this message translates to:
  /// **'complex - needs a specialist technician'**
  String get severityComplex;

  /// AI assistant.
  ///
  /// In en, this message translates to:
  /// **'imminent danger - do not intervene'**
  String get severityDanger;

  /// AI assistant.
  ///
  /// In en, this message translates to:
  /// **'What was the result after applying the steps?'**
  String get assistantResultQuestion;

  /// AI assistant.
  ///
  /// In en, this message translates to:
  /// **'Recommended next step:'**
  String get recommendedStep;

  /// AI assistant.
  ///
  /// In en, this message translates to:
  /// **'Problem solved'**
  String get actionResolved;

  /// AI assistant.
  ///
  /// In en, this message translates to:
  /// **'Prepare a technical report'**
  String get actionPrepareReport;

  /// AI assistant.
  ///
  /// In en, this message translates to:
  /// **'Prepare a full report'**
  String get actionPrepareFullReport;

  /// AI assistant.
  ///
  /// In en, this message translates to:
  /// **'Request a technician now'**
  String get actionRequestTechNow;

  /// AI assistant.
  ///
  /// In en, this message translates to:
  /// **'Request an emergency technician'**
  String get actionEmergencyTech;

  /// AI assistant.
  ///
  /// In en, this message translates to:
  /// **'Civil defence emergency'**
  String get actionCivilDefense;

  /// AI assistant.
  ///
  /// In en, this message translates to:
  /// **'Coming soon: calling civil defence'**
  String get comingSoonCivilDefense;

  /// AI assistant.
  ///
  /// In en, this message translates to:
  /// **'New chat'**
  String get newChat;

  /// AI assistant.
  ///
  /// In en, this message translates to:
  /// **'Coming soon: search chats'**
  String get comingSoonSearchChats;

  /// AI assistant.
  ///
  /// In en, this message translates to:
  /// **'Coming soon: open chat'**
  String get comingSoonOpenChat;

  /// AI assistant.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get historyToday;

  /// AI assistant.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get historyYesterday;

  /// AI assistant.
  ///
  /// In en, this message translates to:
  /// **'Last week'**
  String get historyLastWeek;

  /// AI assistant.
  ///
  /// In en, this message translates to:
  /// **'Faucet repair'**
  String get historyFaucetRepair;

  /// AI assistant.
  ///
  /// In en, this message translates to:
  /// **'spark|fire|gas|smoke|shock|short circuit|burning smell'**
  String get dangerKeywords;

  /// AI assistant.
  ///
  /// In en, this message translates to:
  /// **'leak|pipe|air conditioner|a/c|heater|fridge|refrigerator|blocked'**
  String get complexKeywords;

  /// AI assistant.
  ///
  /// In en, this message translates to:
  /// **'Urgent safety instructions (do not try to fix this yourself):'**
  String get dangerHeading;

  /// AI assistant.
  ///
  /// In en, this message translates to:
  /// **'Move away from the breaker panel immediately and avoid touching the breakers.'**
  String get dangerStep1;

  /// AI assistant.
  ///
  /// In en, this message translates to:
  /// **'Switch off the main breaker only if you have a safe meter breaker; otherwise call the nearest qualified person.'**
  String get dangerStep2;

  /// AI assistant.
  ///
  /// In en, this message translates to:
  /// **'Never use water: do not pour water or use an extinguisher that is not rated for electrical fires.'**
  String get dangerStep3;

  /// AI assistant.
  ///
  /// In en, this message translates to:
  /// **'Critical warning: never touch the panel or the wires - wait for the emergency technician or civil defence.'**
  String get dangerNote;

  /// AI assistant.
  ///
  /// In en, this message translates to:
  /// **'Safety recommendations and precautions:'**
  String get safetyHeadingColon;

  /// AI assistant.
  ///
  /// In en, this message translates to:
  /// **'Close the main valve immediately to stop water flowing inside the walls.'**
  String get safetyStep1;

  /// AI assistant.
  ///
  /// In en, this message translates to:
  /// **'Avoid switching on power or touching breakers and sockets near the wet area.'**
  String get safetyStep2;

  /// AI assistant.
  ///
  /// In en, this message translates to:
  /// **'Take a clear photo of the leak to attach to the report for the specialist technician.'**
  String get safetyStep3;

  /// AI assistant.
  ///
  /// In en, this message translates to:
  /// **'Caution: breaking tiles or dismantling internal pipes without proper equipment may worsen the damage and cause an electrical short.'**
  String get safetyNoteFull;

  /// AI assistant.
  ///
  /// In en, this message translates to:
  /// **'Try the following steps:'**
  String get simpleHeading;

  /// AI assistant.
  ///
  /// In en, this message translates to:
  /// **'Close the small valve under the faucet to stop the water temporarily.'**
  String get simpleStep1;

  /// AI assistant.
  ///
  /// In en, this message translates to:
  /// **'Carefully remove the handle and inspect the rubber washer.'**
  String get simpleStep2;

  /// AI assistant.
  ///
  /// In en, this message translates to:
  /// **'Replace it with the same size if worn, then refit the handle and open the valve to test.'**
  String get simpleStep3;

  /// AI assistant.
  ///
  /// In en, this message translates to:
  /// **'You will need an adjustable wrench and a regular screwdriver.'**
  String get simpleNote;

  /// Technical report.
  ///
  /// In en, this message translates to:
  /// **'Technical report details'**
  String get reportDetailsTitle;

  /// Technical report.
  ///
  /// In en, this message translates to:
  /// **'Request a technician'**
  String get requestTechnician;

  /// Technical report.
  ///
  /// In en, this message translates to:
  /// **'Water leak inspection report'**
  String get reportLeakTitle;

  /// Technical report.
  ///
  /// In en, this message translates to:
  /// **'Report description'**
  String get reportDescriptionLabel;

  /// Technical report.
  ///
  /// In en, this message translates to:
  /// **'The faucet keeps dripping, with a strong leak visible from inside the wall.'**
  String get reportDescriptionText;

  /// Technical report.
  ///
  /// In en, this message translates to:
  /// **'Preliminary technical diagnosis'**
  String get reportDiagnosisTitle;

  /// Technical report.
  ///
  /// In en, this message translates to:
  /// **'Possible crack or corrosion in the internal pipe fitting feeding the faucet behind the wall.'**
  String get reportDiagnosisPoint1;

  /// Technical report.
  ///
  /// In en, this message translates to:
  /// **'Continued leakage under pressure saturates the wall with moisture and stains appear gradually.'**
  String get reportDiagnosisPoint2;

  /// Technical report.
  ///
  /// In en, this message translates to:
  /// **'Safety recommendations and precautions'**
  String get safetyTitle;

  /// Technical report.
  ///
  /// In en, this message translates to:
  /// **'Caution: breaking tiles or dismantling internal pipes without proper equipment may worsen the damage.'**
  String get reportSafetyNote;

  /// Technical report.
  ///
  /// In en, this message translates to:
  /// **'Work requirements and specialty'**
  String get requirementsTitle;

  /// Technical report.
  ///
  /// In en, this message translates to:
  /// **'Required specialty'**
  String get requiredSpecialty;

  /// Technical report.
  ///
  /// In en, this message translates to:
  /// **'Leak-detection plumber'**
  String get specialtyLeakPlumber;

  /// Technical report.
  ///
  /// In en, this message translates to:
  /// **'Estimated duration'**
  String get estimatedDuration;

  /// Technical report.
  ///
  /// In en, this message translates to:
  /// **'45 - 60 minutes'**
  String get durationRange;

  /// Technical report.
  ///
  /// In en, this message translates to:
  /// **'Expected equipment'**
  String get expectedEquipment;

  /// Technical report.
  ///
  /// In en, this message translates to:
  /// **'Thermal detector, precision tile cutter, replacement copper fittings.'**
  String get equipmentList;

  /// Technical report.
  ///
  /// In en, this message translates to:
  /// **'Report sent successfully'**
  String get reportSentTitle;

  /// Technical report.
  ///
  /// In en, this message translates to:
  /// **'The report reached the specialist technician - you can now continue with them directly in the chat.'**
  String get reportSentBody;

  /// Technical report.
  ///
  /// In en, this message translates to:
  /// **'Go to the chat'**
  String get goToChat;

  /// Technical report.
  ///
  /// In en, this message translates to:
  /// **'Report {id} • {eta}'**
  String reportSentSummary(String id, String eta);

  /// Technical report.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get sentLabel;

  /// Technical report.
  ///
  /// In en, this message translates to:
  /// **'Nearest suggested technicians'**
  String get suggestedTechsTitle;

  /// Technical report.
  ///
  /// In en, this message translates to:
  /// **'The AI picked these based on plumbing specialty and proximity.'**
  String get suggestedTechsSubtitle;

  /// Technical report.
  ///
  /// In en, this message translates to:
  /// **'The technical report will be attached automatically'**
  String get reportAttachedAuto;

  /// Technical report.
  ///
  /// In en, this message translates to:
  /// **'Send the report to {name}'**
  String sendReportTo(String name);

  /// Technical report.
  ///
  /// In en, this message translates to:
  /// **'Best match'**
  String get bestMatch;

  /// Technical report.
  ///
  /// In en, this message translates to:
  /// **'Fault technical report'**
  String get reportFileTitle;

  /// Technicians.
  ///
  /// In en, this message translates to:
  /// **'Available technicians'**
  String get techniciansTitle;

  /// Technicians.
  ///
  /// In en, this message translates to:
  /// **'Search by fault type'**
  String get techSearchHint;

  /// Technicians.
  ///
  /// In en, this message translates to:
  /// **'No matching technicians'**
  String get noMatchingTechs;

  /// Technicians.
  ///
  /// In en, this message translates to:
  /// **'Available now'**
  String get availableNow;

  /// Technicians.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get categoryAll;

  /// Technicians.
  ///
  /// In en, this message translates to:
  /// **'A/C'**
  String get categoryAc;

  /// Technicians.
  ///
  /// In en, this message translates to:
  /// **'Plumbing'**
  String get categoryPlumbing;

  /// Technicians.
  ///
  /// In en, this message translates to:
  /// **'Electrical'**
  String get categoryElectrical;

  /// Technicians.
  ///
  /// In en, this message translates to:
  /// **'Electronics'**
  String get categoryElectronics;

  /// Technicians.
  ///
  /// In en, this message translates to:
  /// **'Years of experience'**
  String get yearsOfExperience;

  /// Technicians.
  ///
  /// In en, this message translates to:
  /// **'Away from you'**
  String get awayFromYou;

  /// Technicians.
  ///
  /// In en, this message translates to:
  /// **'About and specialties'**
  String get aboutAndSpecialties;

  /// Technicians.
  ///
  /// In en, this message translates to:
  /// **'Services and estimated prices'**
  String get servicesAndPrices;

  /// Technicians.
  ///
  /// In en, this message translates to:
  /// **'Customer reviews'**
  String get customerReviews;

  /// Technicians.
  ///
  /// In en, this message translates to:
  /// **'Coming soon: all reviews'**
  String get comingSoonAllReviews;

  /// Technicians.
  ///
  /// In en, this message translates to:
  /// **'Order the technician now'**
  String get orderTechNow;

  /// Sign-up
  String get errPasswordChangedAfterSignup;

  /// Technicians.
  ///
  /// In en, this message translates to:
  /// **'Inspection fee'**
  String get inspectionFee;

  /// Technicians.
  ///
  /// In en, this message translates to:
  /// **'SAR {amount}'**
  String price(int amount);

  /// Technicians.
  ///
  /// In en, this message translates to:
  /// **'{km} km'**
  String distanceKm(num km);

  /// Technicians.
  ///
  /// In en, this message translates to:
  /// **'{km} km  •  {minutes} min'**
  String distanceAndEta(num km, int minutes);

  /// Technicians.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Within 1 minute} other{Within {count} minutes}}'**
  String etaWithinMinutes(int count);

  /// Technicians.
  ///
  /// In en, this message translates to:
  /// **'({count, plural, one{1 review} other{{count} reviews}})'**
  String reviewsParen(int count);

  /// Technicians.
  ///
  /// In en, this message translates to:
  /// **'{rating} ({count, plural, one{1 review} other{{count} reviews}})'**
  String ratingWithReviews(num rating, int count);

  /// Technicians.
  ///
  /// In en, this message translates to:
  /// **'Your order is confirmed'**
  String get orderConfirmedTitle;

  /// Technicians.
  ///
  /// In en, this message translates to:
  /// **'The technician will contact you within the expected time, and we will keep you updated.'**
  String get orderConfirmedBody;

  /// Technicians.
  ///
  /// In en, this message translates to:
  /// **'Assigned technician'**
  String get assignedTechnician;

  /// Technicians.
  ///
  /// In en, this message translates to:
  /// **'Order number'**
  String get orderNumber;

  /// Technicians.
  ///
  /// In en, this message translates to:
  /// **'Expected arrival'**
  String get expectedArrival;

  /// Technicians.
  ///
  /// In en, this message translates to:
  /// **'Track order status'**
  String get trackOrder;

  /// Technicians.
  ///
  /// In en, this message translates to:
  /// **'Coming soon: order tracking'**
  String get comingSoonTrackOrder;

  /// Technician chat.
  ///
  /// In en, this message translates to:
  /// **'Online now'**
  String get onlineNow;

  /// Technician chat.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get offline;

  /// Technician chat.
  ///
  /// In en, this message translates to:
  /// **'Coming soon: call the technician'**
  String get comingSoonCallTech;

  /// Technician chat.
  ///
  /// In en, this message translates to:
  /// **'Write a message to the technician...'**
  String get chatInputHint;

  /// Sample content (mock data, to be replaced by the backend).
  ///
  /// In en, this message translates to:
  /// **'Sara Al-Shehri'**
  String get sampleReviewerName;

  /// Sample content (mock data, to be replaced by the backend).
  ///
  /// In en, this message translates to:
  /// **'On time, and fixed the fault quickly and professionally.'**
  String get sampleReviewText;

  /// Sample content (mock data, to be replaced by the backend).
  ///
  /// In en, this message translates to:
  /// **'Khaled Al-Otaibi'**
  String get sampleTechKhaledName;

  /// Sample content (mock data, to be replaced by the backend).
  ///
  /// In en, this message translates to:
  /// **'Certified A/C and refrigeration technician'**
  String get sampleTechKhaledSpecialty;

  /// Sample content (mock data, to be replaced by the backend).
  ///
  /// In en, this message translates to:
  /// **'Specialised in servicing central and split A/C units, leak detection and refrigerant refills, with a 90-day service warranty.'**
  String get sampleTechKhaledBio;

  /// Sample content (mock data, to be replaced by the backend).
  ///
  /// In en, this message translates to:
  /// **'Ahmed Al-Mansour'**
  String get sampleTechAhmedName;

  /// Sample content (mock data, to be replaced by the backend).
  ///
  /// In en, this message translates to:
  /// **'Certified leak-detection plumber'**
  String get sampleTechAhmedSpecialty;

  /// Sample content (mock data, to be replaced by the backend).
  ///
  /// In en, this message translates to:
  /// **'Extensive experience detecting water leaks with thermal devices and repairing internal pipes without breaking walls.'**
  String get sampleTechAhmedBio;

  /// Sample content (mock data, to be replaced by the backend).
  ///
  /// In en, this message translates to:
  /// **'Saeed Al-Haddad'**
  String get sampleTechSaeedName;

  /// Sample content (mock data, to be replaced by the backend).
  ///
  /// In en, this message translates to:
  /// **'Home electrician'**
  String get sampleTechSaeedSpecialty;

  /// Sample content (mock data, to be replaced by the backend).
  ///
  /// In en, this message translates to:
  /// **'Electrical panel maintenance, lighting wiring and fixing electrical faults with full safety procedures.'**
  String get sampleTechSaeedBio;

  /// Sample content (mock data, to be replaced by the backend).
  ///
  /// In en, this message translates to:
  /// **'Split'**
  String get tagSplit;

  /// Sample content (mock data, to be replaced by the backend).
  ///
  /// In en, this message translates to:
  /// **'Central'**
  String get tagCentral;

  /// Sample content (mock data, to be replaced by the backend).
  ///
  /// In en, this message translates to:
  /// **'Leak detection'**
  String get tagLeakDetection;

  /// Sample content (mock data, to be replaced by the backend).
  ///
  /// In en, this message translates to:
  /// **'Pipework'**
  String get tagPipework;

  /// Sample content (mock data, to be replaced by the backend).
  ///
  /// In en, this message translates to:
  /// **'Water heaters'**
  String get tagHeaters;

  /// Sample content (mock data, to be replaced by the backend).
  ///
  /// In en, this message translates to:
  /// **'Panels'**
  String get tagPanels;

  /// Sample content (mock data, to be replaced by the backend).
  ///
  /// In en, this message translates to:
  /// **'Lighting'**
  String get tagLighting;

  /// Sample content (mock data, to be replaced by the backend).
  ///
  /// In en, this message translates to:
  /// **'Breakers'**
  String get tagBreakers;

  /// Sample content (mock data, to be replaced by the backend).
  ///
  /// In en, this message translates to:
  /// **'Fault inspection and diagnosis'**
  String get serviceInspectDiagnose;

  /// Sample content (mock data, to be replaced by the backend).
  ///
  /// In en, this message translates to:
  /// **'Cleaning and routine maintenance'**
  String get serviceCleaningMaintenance;

  /// Sample content (mock data, to be replaced by the backend).
  ///
  /// In en, this message translates to:
  /// **'Refrigerant refill and repair'**
  String get serviceRefrigerantRefill;

  /// Sample content (mock data, to be replaced by the backend).
  ///
  /// In en, this message translates to:
  /// **'Leak inspection and detection'**
  String get serviceLeakInspect;

  /// Sample content (mock data, to be replaced by the backend).
  ///
  /// In en, this message translates to:
  /// **'Internal pipe repair'**
  String get servicePipeRepair;

  /// Sample content (mock data, to be replaced by the backend).
  ///
  /// In en, this message translates to:
  /// **'Water heater installation and service'**
  String get serviceHeaterInstall;

  /// Sample content (mock data, to be replaced by the backend).
  ///
  /// In en, this message translates to:
  /// **'Electrical fault inspection'**
  String get serviceElectricalInspect;

  /// Sample content (mock data, to be replaced by the backend).
  ///
  /// In en, this message translates to:
  /// **'Breaker and panel replacement'**
  String get serviceBreakerReplace;

  /// Sample content (mock data, to be replaced by the backend).
  ///
  /// In en, this message translates to:
  /// **'New electrical point wiring'**
  String get serviceWiringPoint;

  /// Sample content (mock data, to be replaced by the backend).
  ///
  /// In en, this message translates to:
  /// **'Hello, I received the technical report and reviewed the leak details. I have the thermal detector and replacement fittings ready and I\'m on my way.'**
  String get sampleChatMsg1;

  /// Sample content (mock data, to be replaced by the backend).
  ///
  /// In en, this message translates to:
  /// **'Thank you - I closed the main valve as recommended and I\'m waiting for you.'**
  String get sampleChatMsg2;

  /// Sample content (mock data, to be replaced by the backend).
  ///
  /// In en, this message translates to:
  /// **'Excellent, I\'ll call you as soon as I reach the gate.'**
  String get sampleChatMsg3;

  /// Sample content (mock data, to be replaced by the backend).
  ///
  /// In en, this message translates to:
  /// **'11:45 AM'**
  String get sampleTime1145;

  /// Sample content (mock data, to be replaced by the backend).
  ///
  /// In en, this message translates to:
  /// **'11:46 AM'**
  String get sampleTime1146;

  /// Sample content (mock data, to be replaced by the backend).
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get sampleYesterday;

  /// Sample content (mock data, to be replaced by the backend).
  ///
  /// In en, this message translates to:
  /// **'Nov 14'**
  String get sampleDateNov14;

  /// Sign-in errors and sign-out.
  ///
  /// In en, this message translates to:
  /// **'Incorrect email or password'**
  String get errLoginInvalid;

  /// Sign-in errors and sign-out.
  ///
  /// In en, this message translates to:
  /// **'Unable to reach YalaFix. Check your connection and try again'**
  String get errNetwork;

  /// Sign-in errors and sign-out.
  ///
  /// In en, this message translates to:
  /// **'The server is taking too long. Please try again'**
  String get errTimeout;

  /// Sign-in errors and sign-out.
  ///
  /// In en, this message translates to:
  /// **'This app is for customer accounts only. Admin and technician accounts cannot sign in here.'**
  String get errCustomerOnly;

  /// Sign-in errors and sign-out.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again'**
  String get errGeneric;

  /// Sign-in errors and sign-out.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logout;

  /// Sign-in errors and sign-out.
  ///
  /// In en, this message translates to:
  /// **'Please verify your email address before logging in'**
  String get errEmailNotVerified;

  /// Sign-in errors and sign-out.
  ///
  /// In en, this message translates to:
  /// **'This account is suspended or blocked. Please contact support.'**
  String get errAccountLocked;

  /// Orders tab.
  ///
  /// In en, this message translates to:
  /// **'Ongoing requests'**
  String get ordersTitle;

  /// Orders tab.
  ///
  /// In en, this message translates to:
  /// **'Search by order number or device...'**
  String get ordersSearchHint;

  /// Orders tab.
  ///
  /// In en, this message translates to:
  /// **'You have no maintenance requests'**
  String get ordersEmpty;

  /// Orders tab.
  ///
  /// In en, this message translates to:
  /// **'View details'**
  String get orderViewDetails;

  /// Orders tab.
  ///
  /// In en, this message translates to:
  /// **'Order details are coming soon'**
  String get orderDetailsSoon;

  /// Orders tab.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get orderFilterAll;

  /// Orders tab.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get orderFilterInProgress;

  /// Orders tab.
  ///
  /// In en, this message translates to:
  /// **'Awaiting approval'**
  String get orderFilterAwaiting;

  /// Orders tab.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get orderFilterDone;

  /// Orders tab.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get orderFilterCancelled;

  /// Orders tab.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get orderStatusInProgress;

  /// Orders tab.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get orderStatusDone;

  /// Orders tab.
  ///
  /// In en, this message translates to:
  /// **'Awaiting your approval'**
  String get orderStatusAwaiting;

  /// Orders tab.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get orderStatusCancelled;

  /// Orders tab.
  ///
  /// In en, this message translates to:
  /// **'Diagnosing'**
  String get orderStatusDiagnosing;

  /// Orders tab.
  ///
  /// In en, this message translates to:
  /// **'Disputed'**
  String get orderStatusDispute;

  /// Orders tab.
  ///
  /// In en, this message translates to:
  /// **'Order #{number} - {device}'**
  String orderTitle(String number, String device);

  /// Orders tab.
  ///
  /// In en, this message translates to:
  /// **'Microwave fault'**
  String get sampleOrderMicrowave;

  /// Orders tab.
  ///
  /// In en, this message translates to:
  /// **'Water heater not working'**
  String get sampleOrderWaterHeater;

  /// Orders tab.
  ///
  /// In en, this message translates to:
  /// **'Phone screen replacement'**
  String get sampleOrderPhone;

  /// Orders tab.
  ///
  /// In en, this message translates to:
  /// **'TV does not turn on'**
  String get sampleOrderTv;

  /// Orders tab.
  ///
  /// In en, this message translates to:
  /// **'Hair dryer makes noise'**
  String get sampleOrderHairDryer;

  /// Orders tab.
  ///
  /// In en, this message translates to:
  /// **'Gas leak'**
  String get sampleOrderGasLeak;

  /// App.
  ///
  /// In en, this message translates to:
  /// **'How are your home appliances today?'**
  String get homeSubtitle;

  /// App.
  ///
  /// In en, this message translates to:
  /// **'Request an instant technician'**
  String get requestInstantTechnician;

  /// App.
  ///
  /// In en, this message translates to:
  /// **'View more'**
  String get viewMore;

  /// App.
  ///
  /// In en, this message translates to:
  /// **'Latest ongoing requests'**
  String get latestOngoingRequests;

  /// App.
  ///
  /// In en, this message translates to:
  /// **'Latest active warranty'**
  String get latestActiveWarranty;

  /// App.
  ///
  /// In en, this message translates to:
  /// **'Valid'**
  String get warrantyValid;

  /// App.
  ///
  /// In en, this message translates to:
  /// **'(1 month and 21 days left)'**
  String get sampleWarrantyRemaining;

  /// App.
  ///
  /// In en, this message translates to:
  /// **'Valid until: '**
  String get warrantyValidUntil;

  /// App.
  ///
  /// In en, this message translates to:
  /// **'Request maintenance'**
  String get requestMaintenance;

  /// App.
  ///
  /// In en, this message translates to:
  /// **'View warranty document'**
  String get viewWarrantyDocument;

  /// App.
  ///
  /// In en, this message translates to:
  /// **'Completed requests'**
  String get counterCompleted;

  /// App.
  ///
  /// In en, this message translates to:
  /// **'Ongoing requests'**
  String get counterOngoing;

  /// App.
  ///
  /// In en, this message translates to:
  /// **'Active warranties'**
  String get counterWarranties;

  /// App.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get editProfile;

  /// App.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearanceTitle;

  /// App.
  ///
  /// In en, this message translates to:
  /// **'Support and help'**
  String get supportAndHelp;

  /// App.
  ///
  /// In en, this message translates to:
  /// **'My current location'**
  String get myCurrentLocation;

  /// Shown when the phone dialer cannot open for the civil defence emergency number.
  ///
  /// In en, this message translates to:
  /// **'Unable to place the call. Please dial {number} yourself'**
  String civilDefenseDialFailed(String number);

  /// Label above the signed-in email on the Account tab.
  ///
  /// In en, this message translates to:
  /// **'Signed in as'**
  String get accountSignedInAs;

  /// Technicians.
  ///
  /// In en, this message translates to:
  /// **'Deducted from the cost when you approve the repair'**
  String get serviceInspectDiagnoseNote;

  /// Technicians.
  ///
  /// In en, this message translates to:
  /// **'Washing of the indoor and outdoor units'**
  String get serviceCleaningMaintenanceNote;

  /// Technicians.
  ///
  /// In en, this message translates to:
  /// **'Includes a pressure check and confirmation that there is no leak'**
  String get serviceRefrigerantRefillNote;

  /// Accessibility label of the loading indicator.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get loading;

  /// Authentication.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please wait a few minutes and try again.'**
  String get errRateLimited;

  /// Authentication.
  ///
  /// In en, this message translates to:
  /// **'Please check the information you entered and try again.'**
  String get errValidation;

  /// Authentication.
  ///
  /// In en, this message translates to:
  /// **'An account with this email already exists. Try logging in instead.'**
  String get errEmailTaken;

  /// Authentication.
  ///
  /// In en, this message translates to:
  /// **'The code is incorrect or has expired. Request a new code.'**
  String get errCodeInvalid;

  /// Authentication.
  ///
  /// In en, this message translates to:
  /// **'Verify your email'**
  String get verifyEmailTitle;

  /// Authentication.
  ///
  /// In en, this message translates to:
  /// **'We sent a 6-digit verification code to:'**
  String get verifyEmailBody;

  /// Authentication.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get verifyAction;

  /// Authentication.
  ///
  /// In en, this message translates to:
  /// **'Verify email'**
  String get verifyNow;

  /// Authentication.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get resendCode;

  /// Authentication.
  ///
  /// In en, this message translates to:
  /// **'A new code has been sent.'**
  String get codeResent;

  /// Authentication.
  ///
  /// In en, this message translates to:
  /// **'If an account exists for this email, we sent it a code.'**
  String get resetCodeSent;

  /// Map control.
  ///
  /// In en, this message translates to:
  /// **'Zoom in'**
  String get zoomIn;

  /// Map control.
  ///
  /// In en, this message translates to:
  /// **'Zoom out'**
  String get zoomOut;

  /// App.
  ///
  /// In en, this message translates to:
  /// **'Severity:'**
  String get severityPrefix;

  /// Account security.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get changePasswordTitle;

  /// Account security.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get currentPassword;

  /// Account security.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPasswordLabel;

  /// Account security.
  ///
  /// In en, this message translates to:
  /// **'Update password'**
  String get changePasswordAction;

  /// Account security.
  ///
  /// In en, this message translates to:
  /// **'Your password was updated.'**
  String get passwordUpdated;

  /// Account security.
  ///
  /// In en, this message translates to:
  /// **'The current password is incorrect.'**
  String get errCurrentPassword;

  /// Account security.
  ///
  /// In en, this message translates to:
  /// **'Enter your current password.'**
  String get errCurrentRequired;

  /// Account security.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Please log in again.'**
  String get errSessionExpired;

  /// Account security.
  ///
  /// In en, this message translates to:
  /// **'Log out of all devices'**
  String get logoutAllTitle;

  /// Account security.
  ///
  /// In en, this message translates to:
  /// **'You will be signed out everywhere, including this device, and will need to log in again.'**
  String get logoutAllBody;

  /// Account security.
  ///
  /// In en, this message translates to:
  /// **'Log out everywhere'**
  String get logoutAllConfirm;

  /// Account security.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get dialogCancel;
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
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
