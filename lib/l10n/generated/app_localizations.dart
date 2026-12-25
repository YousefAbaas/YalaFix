// ignore_for_file: type=lint
// GENERATED CODE - equivalent to `flutter gen-l10n` output for lib/l10n/*.arb.
// Re-generate with `flutter gen-l10n` after editing the ARB files.

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// App
  String get appTitle;

  /// App
  String get defaultUserName;

  /// App
  String greeting(String name);

  /// App
  String get next;

  /// App
  String get skip;

  /// App
  String get startNow;

  /// App
  String get ok;

  /// App
  String get viewDetails;

  /// App
  String get viewAll;

  /// App
  String comingSoonTab(String title);

  /// App
  String get searchHint;

  /// Language
  String get languageTitle;

  /// Language
  String get languageSystem;

  /// Language
  String get languageArabic;

  /// Language
  String get languageEnglish;

  /// Navigation
  String get navHome;

  /// Navigation
  String get navRequests;

  /// Navigation
  String get navMessages;

  /// Navigation
  String get navAccount;

  /// Onboarding
  String get onb1Title;

  /// Onboarding
  String get onb1Body;

  /// Onboarding
  String get onb2Title;

  /// Onboarding
  String get onb2Body;

  /// Onboarding
  String get onb3Title;

  /// Onboarding
  String get onb3Body;

  /// Welcome and auth
  String get loginWithEmail;

  /// Welcome and auth
  String get continueWithGoogle;

  /// Welcome and auth
  String get createNewAccount;

  /// Welcome and auth
  String get termsNotice;

  /// Welcome and auth
  String get login;

  /// Welcome and auth
  String get email;

  /// Welcome and auth
  String get password;

  /// Welcome and auth
  String get confirmPassword;

  /// Welcome and auth
  String get confirmPasswordHint;

  /// Welcome and auth
  String get forgotPassword;

  /// Welcome and auth
  String get noAccount;

  /// Welcome and auth
  String get haveAccount;

  /// Welcome and auth
  String get createAccount;

  /// Welcome and auth
  String get createMyAccount;

  /// Welcome and auth
  String get permissionsIntro;

  /// Welcome and auth
  String get errEmailCheck;

  /// Welcome and auth
  String get errPasswordCheck;

  /// Welcome and auth
  String get errPasswordWeak;

  /// Welcome and auth
  String get errPasswordMismatch;

  /// Welcome and auth
  String errTooManyAttempts(int seconds);

  /// Forgot password
  String get forgotTitle;

  /// Forgot password
  String get otpTitle;

  /// Forgot password
  String get newPasswordTitle;

  /// Forgot password
  String get enterEmail;

  /// Forgot password
  String get errOtpLength;

  /// Forgot password
  String get passwordChanged;

  /// Sign up
  String get fullName;

  /// Sign up
  String get fullNameHint;

  /// Sign up
  String get agreeTerms;

  /// Sign up
  String get errNameRequired;

  /// Sign up
  String get errGovernorateRequired;

  /// Sign up
  String get errCityRequired;

  /// Sign up
  String get errDistrictRequired;

  /// Sign up
  String get errUseLocationFirst;

  /// Sign up
  String get errLocationPermission;

  /// Sign up
  String get errLocationFailed;

  /// Sign up
  String get location;

  /// Sign up
  String get useCurrentLocation;

  /// Sign up
  String get locationPrivacyNote;

  /// Sign up
  String get governorate;

  /// Sign up
  String get governorateHint;

  /// Sign up
  String get city;

  /// Sign up
  String get cityHint;

  /// Sign up
  String get district;

  /// Sign up
  String get districtHint;

  /// Sign up
  String get extraDetails;

  /// Sign up
  String get extraDetailsHint;

  /// Sign up
  String get addressSavedNote;

  /// Sign up
  String get confirmLocation;

  /// Home
  String get homeProblemTitle;

  /// Home
  String get homeProblemBody;

  /// Home
  String get startNewDiagnosis;

  /// Home
  String get ongoingRequests;

  /// Home
  String get noRequests;

  /// Home
  String get activeWarranty;

  /// Home
  String get statusDone;

  /// Home
  String get statusInProgress;

  /// Home
  String get comingSoonRequestDetails;

  /// Home
  String get sampleRequestMicrowave;

  /// Home
  String get sampleRequestHeater;

  /// Home
  String get sampleWarrantyItem;

  /// Messages and notifications
  String get conversationsTitle;

  /// Messages and notifications
  String get notificationsTitle;

  /// Messages and notifications
  String get markAllRead;

  /// Messages and notifications
  String get noNotifications;

  /// Messages and notifications
  String get sampleNotification;

  /// AI assistant
  String get assistantTitle;

  /// AI assistant
  String get assistantReady;

  /// AI assistant
  String assistantWelcome(String name);

  /// AI assistant
  String get assistantResolved;

  /// AI assistant
  String get assistantInputHint;

  /// AI assistant
  String severityLabel(String label);

  /// AI assistant
  String get severitySimple;

  /// AI assistant
  String get severityComplex;

  /// AI assistant
  String get severityDanger;

  /// AI assistant
  String get assistantResultQuestion;

  /// AI assistant
  String get recommendedStep;

  /// AI assistant
  String get actionResolved;

  /// AI assistant
  String get actionPrepareReport;

  /// AI assistant
  String get actionPrepareFullReport;

  /// AI assistant
  String get actionRequestTechNow;

  /// AI assistant
  String get actionEmergencyTech;

  /// AI assistant
  String get actionCivilDefense;

  /// AI assistant
  String get comingSoonCivilDefense;

  /// AI assistant
  String get newChat;

  /// AI assistant
  String get comingSoonSearchChats;

  /// AI assistant
  String get comingSoonOpenChat;

  /// AI assistant
  String get historyToday;

  /// AI assistant
  String get historyYesterday;

  /// AI assistant
  String get historyLastWeek;

  /// AI assistant
  String get historyFaucetRepair;

  /// AI assistant
  String get dangerKeywords;

  /// AI assistant
  String get complexKeywords;

  /// AI assistant
  String get dangerHeading;

  /// AI assistant
  String get dangerStep1;

  /// AI assistant
  String get dangerStep2;

  /// AI assistant
  String get dangerStep3;

  /// AI assistant
  String get dangerNote;

  /// AI assistant
  String get safetyHeadingColon;

  /// AI assistant
  String get safetyStep1;

  /// AI assistant
  String get safetyStep2;

  /// AI assistant
  String get safetyStep3;

  /// AI assistant
  String get safetyNoteFull;

  /// AI assistant
  String get simpleHeading;

  /// AI assistant
  String get simpleStep1;

  /// AI assistant
  String get simpleStep2;

  /// AI assistant
  String get simpleStep3;

  /// AI assistant
  String get simpleNote;

  /// Technical report
  String get reportDetailsTitle;

  /// Technical report
  String get requestTechnician;

  /// Technical report
  String get reportLeakTitle;

  /// Technical report
  String get reportDescriptionLabel;

  /// Technical report
  String get reportDescriptionText;

  /// Technical report
  String get reportDiagnosisTitle;

  /// Technical report
  String get reportDiagnosisPoint1;

  /// Technical report
  String get reportDiagnosisPoint2;

  /// Technical report
  String get safetyTitle;

  /// Technical report
  String get reportSafetyNote;

  /// Technical report
  String get requirementsTitle;

  /// Technical report
  String get requiredSpecialty;

  /// Technical report
  String get specialtyLeakPlumber;

  /// Technical report
  String get estimatedDuration;

  /// Technical report
  String get durationRange;

  /// Technical report
  String get expectedEquipment;

  /// Technical report
  String get equipmentList;

  /// Technical report
  String get reportSentTitle;

  /// Technical report
  String get reportSentBody;

  /// Technical report
  String get goToChat;

  /// Technical report
  String reportSentSummary(String id, String eta);

  /// Technical report
  String get sentLabel;

  /// Technical report
  String get suggestedTechsTitle;

  /// Technical report
  String get suggestedTechsSubtitle;

  /// Technical report
  String get reportAttachedAuto;

  /// Technical report
  String sendReportTo(String name);

  /// Technical report
  String get bestMatch;

  /// Technical report
  String get reportFileTitle;

  /// Technicians
  String get techniciansTitle;

  /// Technicians
  String get techSearchHint;

  /// Technicians
  String get noMatchingTechs;

  /// Technicians
  String get availableNow;

  /// Technicians
  String get categoryAll;

  /// Technicians
  String get categoryAc;

  /// Technicians
  String get categoryPlumbing;

  /// Technicians
  String get categoryElectrical;

  /// Technicians
  String get categoryElectronics;

  /// Technicians
  String get yearsOfExperience;

  /// Technicians
  String get awayFromYou;

  /// Technicians
  String get aboutAndSpecialties;

  /// Technicians
  String get servicesAndPrices;

  /// Technicians
  String get customerReviews;

  /// Technicians
  String get comingSoonAllReviews;

  /// Technicians
  String get orderTechNow;

  /// Login screen
  String get loginSubtitle;

  /// Login screen
  String get orDivider;

  /// Login screen
  String get noAccountYet;

  /// Account security
  String get changePasswordTitle;

  /// Account security
  String get currentPassword;

  /// Account security
  String get newPasswordLabel;

  /// Account security
  String get changePasswordAction;

  /// Account security
  String get passwordUpdated;

  /// Account security
  String get errCurrentPassword;

  /// Account security
  String get errCurrentRequired;

  /// Account security
  String get errSessionExpired;

  /// Account security
  String get logoutAllTitle;

  /// Account security
  String get logoutAllBody;

  /// Account security
  String get logoutAllConfirm;

  /// Account security
  String get dialogCancel;

  /// AI assistant
  String get severityPrefix;

  /// Map control
  String get zoomIn;

  /// Map control
  String get zoomOut;

  /// Authentication
  String get errRateLimited;

  /// Authentication
  String get errValidation;

  /// Authentication
  String get errEmailTaken;

  /// Authentication
  String get errCodeInvalid;

  /// Authentication
  String get verifyEmailTitle;

  /// Authentication
  String get verifyEmailBody;

  /// Authentication
  String get verifyAction;

  /// Authentication
  String get verifyNow;

  /// Authentication
  String get resendCode;

  /// Authentication
  String get codeResent;

  /// Authentication
  String get resetCodeSent;

  /// Accessibility label of the loading indicator
  String get loading;

  /// Technicians
  String get serviceInspectDiagnoseNote;

  /// Technicians
  String get serviceCleaningMaintenanceNote;

  /// Technicians
  String get serviceRefrigerantRefillNote;

  /// Technicians
  String get inspectionFee;

  /// Technicians
  String price(int amount);

  /// Technicians
  String distanceKm(num km);

  /// Technicians
  String distanceAndEta(num km, int minutes);

  /// Technicians
  String etaWithinMinutes(int count);

  /// Technicians
  String reviewsParen(int count);

  /// Technicians
  String ratingWithReviews(num rating, int count);

  /// Technicians
  String get orderConfirmedTitle;

  /// Technicians
  String get orderConfirmedBody;

  /// Technicians
  String get assignedTechnician;

  /// Technicians
  String get orderNumber;

  /// Technicians
  String get expectedArrival;

  /// Technicians
  String get trackOrder;

  /// Technicians
  String get comingSoonTrackOrder;

  /// Technician chat
  String get onlineNow;

  /// Technician chat
  String get offline;

  /// Technician chat
  String get comingSoonCallTech;

  /// Technician chat
  String get chatInputHint;

  /// Sample content (mock data, to be replaced by the backend)
  String get sampleReviewerName;

  /// Sample content (mock data, to be replaced by the backend)
  String get sampleReviewText;

  /// Sample content (mock data, to be replaced by the backend)
  String get sampleTechKhaledName;

  /// Sample content (mock data, to be replaced by the backend)
  String get sampleTechKhaledSpecialty;

  /// Sample content (mock data, to be replaced by the backend)
  String get sampleTechKhaledBio;

  /// Sample content (mock data, to be replaced by the backend)
  String get sampleTechAhmedName;

  /// Sample content (mock data, to be replaced by the backend)
  String get sampleTechAhmedSpecialty;

  /// Sample content (mock data, to be replaced by the backend)
  String get sampleTechAhmedBio;

  /// Sample content (mock data, to be replaced by the backend)
  String get sampleTechSaeedName;

  /// Sample content (mock data, to be replaced by the backend)
  String get sampleTechSaeedSpecialty;

  /// Sample content (mock data, to be replaced by the backend)
  String get sampleTechSaeedBio;

  /// Sample content (mock data, to be replaced by the backend)
  String get tagSplit;

  /// Sample content (mock data, to be replaced by the backend)
  String get tagCentral;

  /// Sample content (mock data, to be replaced by the backend)
  String get tagLeakDetection;

  /// Sample content (mock data, to be replaced by the backend)
  String get tagPipework;

  /// Sample content (mock data, to be replaced by the backend)
  String get tagHeaters;

  /// Sample content (mock data, to be replaced by the backend)
  String get tagPanels;

  /// Sample content (mock data, to be replaced by the backend)
  String get tagLighting;

  /// Sample content (mock data, to be replaced by the backend)
  String get tagBreakers;

  /// Sample content (mock data, to be replaced by the backend)
  String get serviceInspectDiagnose;

  /// Sample content (mock data, to be replaced by the backend)
  String get serviceCleaningMaintenance;

  /// Sample content (mock data, to be replaced by the backend)
  String get serviceRefrigerantRefill;

  /// Sample content (mock data, to be replaced by the backend)
  String get serviceLeakInspect;

  /// Sample content (mock data, to be replaced by the backend)
  String get servicePipeRepair;

  /// Sample content (mock data, to be replaced by the backend)
  String get serviceHeaterInstall;

  /// Sample content (mock data, to be replaced by the backend)
  String get serviceElectricalInspect;

  /// Sample content (mock data, to be replaced by the backend)
  String get serviceBreakerReplace;

  /// Sample content (mock data, to be replaced by the backend)
  String get serviceWiringPoint;

  /// Sample content (mock data, to be replaced by the backend)
  String get sampleChatMsg1;

  /// Sample content (mock data, to be replaced by the backend)
  String get sampleChatMsg2;

  /// Sample content (mock data, to be replaced by the backend)
  String get sampleChatMsg3;

  /// Sample content (mock data, to be replaced by the backend)
  String get sampleTime1145;

  /// Sample content (mock data, to be replaced by the backend)
  String get sampleTime1146;

  /// Sample content (mock data, to be replaced by the backend)
  String get sampleYesterday;

  /// Sample content (mock data, to be replaced by the backend)
  String get sampleDateNov14;

  /// Sign-in errors and sign-out.
  String get errLoginInvalid;

  /// Sign-in errors and sign-out.
  String get errNetwork;

  /// Sign-in errors and sign-out.
  String get errTimeout;

  /// Sign-in errors and sign-out.
  String get errCustomerOnly;

  /// Sign-in errors and sign-out.
  String get errGeneric;

  /// Sign-in errors and sign-out.
  String get logout;

  /// Sign-in errors and sign-out.
  String get errEmailNotVerified;

  /// Sign-in errors and sign-out.
  String get errAccountLocked;

  /// Orders tab.
  String get ordersTitle;

  /// Orders tab.
  String get ordersSearchHint;

  /// Orders tab.
  String get ordersEmpty;

  /// Orders tab.
  String get orderViewDetails;

  /// Orders tab.
  String get orderDetailsSoon;

  /// Orders tab.
  String get orderFilterAll;

  /// Orders tab.
  String get orderFilterInProgress;

  /// Orders tab.
  String get orderFilterAwaiting;

  /// Orders tab.
  String get orderFilterDone;

  /// Orders tab.
  String get orderFilterCancelled;

  /// Orders tab.
  String get orderStatusInProgress;

  /// Orders tab.
  String get orderStatusDone;

  /// Orders tab.
  String get orderStatusAwaiting;

  /// Orders tab.
  String get orderStatusCancelled;

  /// Orders tab.
  String get orderStatusDiagnosing;

  /// Orders tab.
  String get orderStatusDispute;

  /// Orders tab.
  String orderTitle(String number, String device);

  /// Orders tab.
  String get sampleOrderMicrowave;

  /// Orders tab.
  String get sampleOrderWaterHeater;

  /// Orders tab.
  String get sampleOrderPhone;

  /// Orders tab.
  String get sampleOrderTv;

  /// Orders tab.
  String get sampleOrderHairDryer;

  /// Orders tab.
  String get sampleOrderGasLeak;

  /// Shown when the phone dialer cannot open for the civil defence emergency number.
  String civilDefenseDialFailed(String number);

  /// Label above the signed-in email on the Account tab.
  String get accountSignedInAs;

  /// App
  String get homeSubtitle;

  /// App
  String get requestInstantTechnician;

  /// App
  String get viewMore;

  /// App
  String get latestOngoingRequests;

  /// App
  String get latestActiveWarranty;

  /// App
  String get warrantyValid;

  /// App
  String get sampleWarrantyRemaining;

  /// App
  String get warrantyValidUntil;

  /// App
  String get requestMaintenance;

  /// App
  String get viewWarrantyDocument;

  /// App
  String get counterCompleted;

  /// App
  String get counterOngoing;

  /// App
  String get counterWarranties;

  /// App
  String get editProfile;

  /// App
  String get appearanceTitle;

  /// App
  String get supportAndHelp;

  /// App
  String get myCurrentLocation;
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
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". '
    'This is likely an issue with the localizations delegate or the locale.',
  );
}
