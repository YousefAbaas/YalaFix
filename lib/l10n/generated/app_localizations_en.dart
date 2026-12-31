// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'YalaFix';

  @override
  String get defaultUserName => 'Layla';

  @override
  String greeting(String name) {
    return 'Hello $name';
  }

  @override
  String get next => 'Next';

  @override
  String get skip => 'Skip';

  @override
  String get startNow => 'Get started';

  @override
  String get ok => 'OK';

  @override
  String get viewDetails => 'View details';

  @override
  String get viewAll => 'View all';

  @override
  String comingSoonTab(String title) {
    return '$title - coming soon';
  }

  @override
  String get searchHint => 'Search...';

  @override
  String get languageTitle => 'Language';

  @override
  String get languageSystem => 'System language';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageEnglish => 'English';

  @override
  String get navHome => 'Home';

  @override
  String get navRequests => 'My requests';

  @override
  String get navMessages => 'Messages';

  @override
  String get navAccount => 'Account';

  @override
  String get onb1Title => 'Diagnose faults with AI';

  @override
  String get onb1Body =>
      'Describe the problem in text or a photo - it may be solved in minutes without a technician visit';

  @override
  String get onb2Title => 'Verified technicians, clear costs upfront';

  @override
  String get onb2Body =>
      'Your report reaches the right technician together with an estimated price';

  @override
  String get onb3Title => '30-day warranty after repair';

  @override
  String get onb3Body =>
      'Pay in cash after the job is done, with a digital warranty inside the app';

  @override
  String get loginWithEmail => 'Log in with email';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get createNewAccount => 'Create a new account';

  @override
  String get termsNotice =>
      'By continuing you agree to the Terms and Privacy Policy';

  @override
  String get login => 'Log in';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get confirmPassword => 'Confirm password';

  @override
  String get confirmPasswordHint => 'Re-enter your password';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get noAccount => 'I don\'t have an account';

  @override
  String get haveAccount => 'I already have an account';

  @override
  String get createAccount => 'Create account';

  @override
  String get createMyAccount => 'Create my account';

  @override
  String get permissionsIntro =>
      'For a better experience, the app needs a few permissions';

  @override
  String get errEmailCheck => 'Check your email address';

  @override
  String get errPasswordCheck => 'Check your password';

  @override
  String get errPasswordWeak =>
      'Use at least 10 characters, including letters and numbers';

  @override
  String get errPasswordMismatch => 'The passwords do not match';

  @override
  String errTooManyAttempts(int seconds) {
    return 'Too many attempts. Try again in ${seconds}s';
  }

  @override
  String get forgotTitle => 'Forgot your password?';

  @override
  String get otpTitle => 'Enter the code';

  @override
  String get newPasswordTitle => 'New password';

  @override
  String get enterEmail => 'Enter your email';

  @override
  String get errOtpLength => 'Enter the 6-digit code';

  @override
  String get passwordChanged => 'Password changed - log in now';

  @override
  String get fullName => 'Full name';

  @override
  String get fullNameHint => 'Your name';

  @override
  String get agreeTerms => 'I agree to the Terms and Privacy Policy';

  @override
  String get errNameRequired => 'Enter your full name';

  @override
  String get errGovernorateRequired => 'Enter the governorate';

  @override
  String get errCityRequired => 'Enter the city';

  @override
  String get errDistrictRequired => 'Enter the district or area';

  @override
  String get errUseLocationFirst => 'Tap \"Use my current location\" first';

  @override
  String get errLocationPermission => 'Please allow access to your location';

  @override
  String get errLocationFailed => 'Could not determine your location';

  @override
  String get location => 'Location';

  @override
  String get useCurrentLocation => 'Use my current location';

  @override
  String get locationPrivacyNote =>
      'Your exact location is not shown to the technician before the order is accepted - only an approximate one';

  @override
  String get governorate => 'Governorate';

  @override
  String get governorateHint => 'Your governorate';

  @override
  String get city => 'City';

  @override
  String get cityHint => 'Your city';

  @override
  String get district => 'District or area';

  @override
  String get districtHint => 'District / area name';

  @override
  String get extraDetails => 'Additional details (optional)';

  @override
  String get extraDetailsHint => 'Street name / building / floor';

  @override
  String get addressSavedNote =>
      'This location will be saved as your \"main address\"; you can change it when you place a maintenance request';

  @override
  String get confirmLocation => 'Confirm location';

  @override
  String get homeProblemTitle => 'What\'s the problem?';

  @override
  String get homeProblemBody =>
      'Let your smart assistant diagnose the fault and suggest simple first fixes';

  @override
  String get startNewDiagnosis => 'Start a new diagnosis';

  @override
  String get ongoingRequests => 'Ongoing requests';

  @override
  String get noRequests => 'You have no maintenance requests';

  @override
  String get activeWarranty => 'Active warranty';

  @override
  String get statusDone => 'Completed';

  @override
  String get statusInProgress => 'In progress';

  @override
  String get comingSoonRequestDetails => 'Coming soon: request details';

  @override
  String get sampleRequestMicrowave => 'Request #1239 - microwave fault';

  @override
  String get sampleRequestHeater => 'Request #4567 - water heater broken';

  @override
  String get sampleWarrantyItem => 'DELL laptop';

  @override
  String get conversationsTitle => 'Conversations';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get markAllRead => 'Mark all as read';

  @override
  String get noNotifications => 'No notifications';

  @override
  String get sampleNotification =>
      'Your request #4567 was accepted - the technician will arrive soon';

  @override
  String get assistantTitle => 'Smart assistant';

  @override
  String get assistantReady => 'Ready to diagnose the fault';

  @override
  String assistantWelcome(String name) {
    return 'Hi $name, I\'m your smart assistant. Tell me what is happening, or send a photo or a voice note, and I\'ll identify the fault right away!';
  }

  @override
  String get assistantResolved =>
      'Glad the problem is solved! If another fault appears, I\'m here to help.';

  @override
  String get assistantInputHint => 'Describe or photograph the fault...';

  @override
  String severityLabel(String label) {
    return 'Severity: $label';
  }

  @override
  String get severitySimple => 'simple and safe to fix yourself';

  @override
  String get severityComplex => 'complex - needs a specialist technician';

  @override
  String get severityDanger => 'imminent danger - do not intervene';

  @override
  String get assistantResultQuestion =>
      'What was the result after applying the steps?';

  @override
  String get recommendedStep => 'Recommended next step:';

  @override
  String get actionResolved => 'Problem solved';

  @override
  String get actionPrepareReport => 'Prepare a technical report';

  @override
  String get actionPrepareFullReport => 'Prepare a full report';

  @override
  String get actionRequestTechNow => 'Request a technician now';

  @override
  String get actionEmergencyTech => 'Request an emergency technician';

  @override
  String get actionCivilDefense => 'Civil defence emergency';

  @override
  String get comingSoonCivilDefense => 'Coming soon: calling civil defence';

  @override
  String get newChat => 'New chat';

  @override
  String get comingSoonSearchChats => 'Coming soon: search chats';

  @override
  String get comingSoonOpenChat => 'Coming soon: open chat';

  @override
  String get historyToday => 'Today';

  @override
  String get historyYesterday => 'Yesterday';

  @override
  String get historyLastWeek => 'Last week';

  @override
  String get historyFaucetRepair => 'Faucet repair';

  @override
  String get dangerKeywords =>
      'spark|fire|gas|smoke|shock|short circuit|burning smell';

  @override
  String get complexKeywords =>
      'leak|pipe|air conditioner|a/c|heater|fridge|refrigerator|blocked';

  @override
  String get dangerHeading =>
      'Urgent safety instructions (do not try to fix this yourself):';

  @override
  String get dangerStep1 =>
      'Move away from the breaker panel immediately and avoid touching the breakers.';

  @override
  String get dangerStep2 =>
      'Switch off the main breaker only if you have a safe meter breaker; otherwise call the nearest qualified person.';

  @override
  String get dangerStep3 =>
      'Never use water: do not pour water or use an extinguisher that is not rated for electrical fires.';

  @override
  String get dangerNote =>
      'Critical warning: never touch the panel or the wires - wait for the emergency technician or civil defence.';

  @override
  String get safetyHeadingColon => 'Safety recommendations and precautions:';

  @override
  String get safetyStep1 =>
      'Close the main valve immediately to stop water flowing inside the walls.';

  @override
  String get safetyStep2 =>
      'Avoid switching on power or touching breakers and sockets near the wet area.';

  @override
  String get safetyStep3 =>
      'Take a clear photo of the leak to attach to the report for the specialist technician.';

  @override
  String get safetyNoteFull =>
      'Caution: breaking tiles or dismantling internal pipes without proper equipment may worsen the damage and cause an electrical short.';

  @override
  String get simpleHeading => 'Try the following steps:';

  @override
  String get simpleStep1 =>
      'Close the small valve under the faucet to stop the water temporarily.';

  @override
  String get simpleStep2 =>
      'Carefully remove the handle and inspect the rubber washer.';

  @override
  String get simpleStep3 =>
      'Replace it with the same size if worn, then refit the handle and open the valve to test.';

  @override
  String get simpleNote =>
      'You will need an adjustable wrench and a regular screwdriver.';

  @override
  String get reportDetailsTitle => 'Technical report details';

  @override
  String get requestTechnician => 'Request a technician';

  @override
  String get reportLeakTitle => 'Water leak inspection report';

  @override
  String get reportDescriptionLabel => 'Report description';

  @override
  String get reportDescriptionText =>
      'The faucet keeps dripping, with a strong leak visible from inside the wall.';

  @override
  String get reportDiagnosisTitle => 'Preliminary technical diagnosis';

  @override
  String get reportDiagnosisPoint1 =>
      'Possible crack or corrosion in the internal pipe fitting feeding the faucet behind the wall.';

  @override
  String get reportDiagnosisPoint2 =>
      'Continued leakage under pressure saturates the wall with moisture and stains appear gradually.';

  @override
  String get safetyTitle => 'Safety recommendations and precautions';

  @override
  String get reportSafetyNote =>
      'Caution: breaking tiles or dismantling internal pipes without proper equipment may worsen the damage.';

  @override
  String get requirementsTitle => 'Work requirements and specialty';

  @override
  String get requiredSpecialty => 'Required specialty';

  @override
  String get specialtyLeakPlumber => 'Leak-detection plumber';

  @override
  String get estimatedDuration => 'Estimated duration';

  @override
  String get durationRange => '45 - 60 minutes';

  @override
  String get expectedEquipment => 'Expected equipment';

  @override
  String get equipmentList =>
      'Thermal detector, precision tile cutter, replacement copper fittings.';

  @override
  String get reportSentTitle => 'Report sent successfully';

  @override
  String get reportSentBody =>
      'The report reached the specialist technician - you can now continue with them directly in the chat.';

  @override
  String get goToChat => 'Go to the chat';

  @override
  String reportSentSummary(String id, String eta) {
    return 'Report $id • $eta';
  }

  @override
  String get sentLabel => 'Sent';

  @override
  String get suggestedTechsTitle => 'Nearest suggested technicians';

  @override
  String get suggestedTechsSubtitle =>
      'The AI picked these based on plumbing specialty and proximity.';

  @override
  String get reportAttachedAuto =>
      'The technical report will be attached automatically';

  @override
  String sendReportTo(String name) {
    return 'Send the report to $name';
  }

  @override
  String get bestMatch => 'Best match';

  @override
  String get reportFileTitle => 'Fault technical report';

  @override
  String get techniciansTitle => 'Available technicians';

  @override
  String get techSearchHint => 'Search by fault type';

  @override
  String get noMatchingTechs => 'No matching technicians';

  @override
  String get availableNow => 'Available now';

  @override
  String get categoryAll => 'All';

  @override
  String get categoryAc => 'A/C';

  @override
  String get categoryPlumbing => 'Plumbing';

  @override
  String get categoryElectrical => 'Electrical';

  @override
  String get categoryElectronics => 'Electronics';

  @override
  String get yearsOfExperience => 'Years of experience';

  @override
  String get awayFromYou => 'Away from you';

  @override
  String get aboutAndSpecialties => 'About and specialties';

  @override
  String get servicesAndPrices => 'Services and estimated prices';

  @override
  String get customerReviews => 'Customer reviews';

  @override
  String get comingSoonAllReviews => 'Coming soon: all reviews';

  @override
  String get orderTechNow => 'Order the technician now';

  @override
  String get errPasswordChangedAfterSignup => 'This account was already created with a different password. Use that password, or sign up with another e-mail.';

  @override
  String get inspectionFee => 'Inspection fee';

  @override
  String price(int amount) {
    return 'SAR $amount';
  }

  @override
  String distanceKm(num km) {
    return '$km km';
  }

  @override
  String distanceAndEta(num km, int minutes) {
    return '$km km  •  $minutes min';
  }

  @override
  String etaWithinMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Within $count minutes',
      one: 'Within 1 minute',
    );
    return '$_temp0';
  }

  @override
  String reviewsParen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reviews',
      one: '1 review',
    );
    return '($_temp0)';
  }

  @override
  String ratingWithReviews(num rating, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reviews',
      one: '1 review',
    );
    return '$rating ($_temp0)';
  }

  @override
  String get orderConfirmedTitle => 'Your order is confirmed';

  @override
  String get orderConfirmedBody =>
      'The technician will contact you within the expected time, and we will keep you updated.';

  @override
  String get assignedTechnician => 'Assigned technician';

  @override
  String get orderNumber => 'Order number';

  @override
  String get expectedArrival => 'Expected arrival';

  @override
  String get trackOrder => 'Track order status';

  @override
  String get comingSoonTrackOrder => 'Coming soon: order tracking';

  @override
  String get onlineNow => 'Online now';

  @override
  String get offline => 'Offline';

  @override
  String get comingSoonCallTech => 'Coming soon: call the technician';

  @override
  String get chatInputHint => 'Write a message to the technician...';

  @override
  String get sampleReviewerName => 'Sara Al-Shehri';

  @override
  String get sampleReviewText =>
      'On time, and fixed the fault quickly and professionally.';

  @override
  String get sampleTechKhaledName => 'Khaled Al-Otaibi';

  @override
  String get sampleTechKhaledSpecialty =>
      'Certified A/C and refrigeration technician';

  @override
  String get sampleTechKhaledBio =>
      'Specialised in servicing central and split A/C units, leak detection and refrigerant refills, with a 90-day service warranty.';

  @override
  String get sampleTechAhmedName => 'Ahmed Al-Mansour';

  @override
  String get sampleTechAhmedSpecialty => 'Certified leak-detection plumber';

  @override
  String get sampleTechAhmedBio =>
      'Extensive experience detecting water leaks with thermal devices and repairing internal pipes without breaking walls.';

  @override
  String get sampleTechSaeedName => 'Saeed Al-Haddad';

  @override
  String get sampleTechSaeedSpecialty => 'Home electrician';

  @override
  String get sampleTechSaeedBio =>
      'Electrical panel maintenance, lighting wiring and fixing electrical faults with full safety procedures.';

  @override
  String get tagSplit => 'Split';

  @override
  String get tagCentral => 'Central';

  @override
  String get tagLeakDetection => 'Leak detection';

  @override
  String get tagPipework => 'Pipework';

  @override
  String get tagHeaters => 'Water heaters';

  @override
  String get tagPanels => 'Panels';

  @override
  String get tagLighting => 'Lighting';

  @override
  String get tagBreakers => 'Breakers';

  @override
  String get serviceInspectDiagnose => 'Fault inspection and diagnosis';

  @override
  String get serviceCleaningMaintenance => 'Cleaning and routine maintenance';

  @override
  String get serviceRefrigerantRefill => 'Refrigerant refill and repair';

  @override
  String get serviceLeakInspect => 'Leak inspection and detection';

  @override
  String get servicePipeRepair => 'Internal pipe repair';

  @override
  String get serviceHeaterInstall => 'Water heater installation and service';

  @override
  String get serviceElectricalInspect => 'Electrical fault inspection';

  @override
  String get serviceBreakerReplace => 'Breaker and panel replacement';

  @override
  String get serviceWiringPoint => 'New electrical point wiring';

  @override
  String get sampleChatMsg1 =>
      'Hello, I received the technical report and reviewed the leak details. I have the thermal detector and replacement fittings ready and I\'m on my way.';

  @override
  String get sampleChatMsg2 =>
      'Thank you - I closed the main valve as recommended and I\'m waiting for you.';

  @override
  String get sampleChatMsg3 =>
      'Excellent, I\'ll call you as soon as I reach the gate.';

  @override
  String get sampleTime1145 => '11:45 AM';

  @override
  String get sampleTime1146 => '11:46 AM';

  @override
  String get sampleYesterday => 'Yesterday';

  @override
  String get sampleDateNov14 => 'Nov 14';

  @override
  String get errLoginInvalid => 'Incorrect email or password';

  @override
  String get errNetwork =>
      'Unable to reach YalaFix. Check your connection and try again';

  @override
  String get errTimeout => 'The server is taking too long. Please try again';

  @override
  String get errCustomerOnly =>
      'This app is for customer accounts only. Admin and technician accounts cannot sign in here.';

  @override
  String get errGeneric => 'Something went wrong. Please try again';

  @override
  String get logout => 'Log out';

  @override
  String get errEmailNotVerified =>
      'Please verify your email address before logging in';

  @override
  String get errAccountLocked =>
      'This account is suspended or blocked. Please contact support.';

  @override
  String get ordersTitle => 'Ongoing requests';

  @override
  String get ordersSearchHint => 'Search by order number or device...';

  @override
  String get ordersEmpty => 'You have no maintenance requests';

  @override
  String get orderViewDetails => 'View details';

  @override
  String get orderDetailsSoon => 'Order details are coming soon';

  @override
  String get orderFilterAll => 'All';

  @override
  String get orderFilterInProgress => 'In progress';

  @override
  String get orderFilterAwaiting => 'Awaiting approval';

  @override
  String get orderFilterDone => 'Completed';

  @override
  String get orderFilterCancelled => 'Cancelled';

  @override
  String get orderStatusInProgress => 'In progress';

  @override
  String get orderStatusDone => 'Completed';

  @override
  String get orderStatusAwaiting => 'Awaiting your approval';

  @override
  String get orderStatusCancelled => 'Cancelled';

  @override
  String get orderStatusDiagnosing => 'Diagnosing';

  @override
  String get orderStatusDispute => 'Disputed';

  @override
  String orderTitle(String number, String device) {
    return 'Order #$number - $device';
  }

  @override
  String get sampleOrderMicrowave => 'Microwave fault';

  @override
  String get sampleOrderWaterHeater => 'Water heater not working';

  @override
  String get sampleOrderPhone => 'Phone screen replacement';

  @override
  String get sampleOrderTv => 'TV does not turn on';

  @override
  String get sampleOrderHairDryer => 'Hair dryer makes noise';

  @override
  String get sampleOrderGasLeak => 'Gas leak';

  @override
  String get homeSubtitle => 'How are your home appliances today?';

  @override
  String get requestInstantTechnician => 'Request an instant technician';

  @override
  String get viewMore => 'View more';

  @override
  String get latestOngoingRequests => 'Latest ongoing requests';

  @override
  String get latestActiveWarranty => 'Latest active warranty';

  @override
  String get warrantyValid => 'Valid';

  @override
  String get sampleWarrantyRemaining => '(1 month and 21 days left)';

  @override
  String get warrantyValidUntil => 'Valid until: ';

  @override
  String get requestMaintenance => 'Request maintenance';

  @override
  String get viewWarrantyDocument => 'View warranty document';

  @override
  String get counterCompleted => 'Completed requests';

  @override
  String get counterOngoing => 'Ongoing requests';

  @override
  String get counterWarranties => 'Active warranties';

  @override
  String get editProfile => 'Edit';

  @override
  String get appearanceTitle => 'Appearance';

  @override
  String get supportAndHelp => 'Support and help';

  @override
  String get myCurrentLocation => 'My current location';

  @override
  String civilDefenseDialFailed(String number) {
    return 'Unable to place the call. Please dial $number yourself';
  }

  @override
  String get accountSignedInAs => 'Signed in as';

  @override
  String get serviceInspectDiagnoseNote =>
      'Deducted from the cost when you approve the repair';

  @override
  String get serviceCleaningMaintenanceNote =>
      'Washing of the indoor and outdoor units';

  @override
  String get serviceRefrigerantRefillNote =>
      'Includes a pressure check and confirmation that there is no leak';

  @override
  String get loading => 'Loading';

  @override
  String get errRateLimited =>
      'Too many attempts. Please wait a few minutes and try again.';

  @override
  String get errValidation =>
      'Please check the information you entered and try again.';

  @override
  String get errEmailTaken =>
      'An account with this email already exists. Try logging in instead.';

  @override
  String get errCodeInvalid =>
      'The code is incorrect or has expired. Request a new code.';

  @override
  String get verifyEmailTitle => 'Verify your email';

  @override
  String get verifyEmailBody => 'We sent a 6-digit verification code to:';

  @override
  String get verifyAction => 'Verify';

  @override
  String get verifyNow => 'Verify email';

  @override
  String get resendCode => 'Resend code';

  @override
  String get codeResent => 'A new code has been sent.';

  @override
  String get resetCodeSent =>
      'If an account exists for this email, we sent it a code.';

  @override
  String get zoomIn => 'Zoom in';

  @override
  String get zoomOut => 'Zoom out';

  @override
  String get severityPrefix => 'Severity:';

  @override
  String get changePasswordTitle => 'Change password';

  @override
  String get currentPassword => 'Current password';

  @override
  String get newPasswordLabel => 'New password';

  @override
  String get changePasswordAction => 'Update password';

  @override
  String get passwordUpdated => 'Your password was updated.';

  @override
  String get errCurrentPassword => 'The current password is incorrect.';

  @override
  String get errCurrentRequired => 'Enter your current password.';

  @override
  String get errSessionExpired =>
      'Your session has expired. Please log in again.';

  @override
  String get logoutAllTitle => 'Log out of all devices';

  @override
  String get logoutAllBody =>
      'You will be signed out everywhere, including this device, and will need to log in again.';

  @override
  String get logoutAllConfirm => 'Log out everywhere';

  @override
  String get dialogCancel => 'Cancel';
}
