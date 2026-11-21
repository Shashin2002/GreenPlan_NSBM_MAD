import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_am.dart';
import 'app_localizations_en.dart';
import 'app_localizations_om.dart';
import 'app_localizations_si.dart';
import 'app_localizations_ta.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of GeneratedAppLocalizations
/// returned by `GeneratedAppLocalizations.of(context)`.
///
/// Applications need to include `GeneratedAppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: GeneratedAppLocalizations.localizationsDelegates,
///   supportedLocales: GeneratedAppLocalizations.supportedLocales,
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
/// be consistent with the languages listed in the GeneratedAppLocalizations.supportedLocales
/// property.
abstract class GeneratedAppLocalizations {
  GeneratedAppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static GeneratedAppLocalizations? of(BuildContext context) {
    return Localizations.of<GeneratedAppLocalizations>(
        context, GeneratedAppLocalizations);
  }

  static const LocalizationsDelegate<GeneratedAppLocalizations> delegate =
      _GeneratedAppLocalizationsDelegate();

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
    Locale('am'),
    Locale('en'),
    Locale('om'),
    Locale('si'),
    Locale('ta')
  ];

  /// No description provided for @marketPrices.
  ///
  /// In en, this message translates to:
  /// **'Market Prices'**
  String get marketPrices;

  /// No description provided for @currentPrices.
  ///
  /// In en, this message translates to:
  /// **'Current Prices'**
  String get currentPrices;

  /// No description provided for @priceHistory.
  ///
  /// In en, this message translates to:
  /// **'Price History'**
  String get priceHistory;

  /// No description provided for @sellRecommendation.
  ///
  /// In en, this message translates to:
  /// **'Sell Recommendation'**
  String get sellRecommendation;

  /// No description provided for @getRecommendation.
  ///
  /// In en, this message translates to:
  /// **'Get Recommendation'**
  String get getRecommendation;

  /// No description provided for @noticeUnread.
  ///
  /// In en, this message translates to:
  /// **'unread'**
  String get noticeUnread;

  /// No description provided for @noticeCaughtUp.
  ///
  /// In en, this message translates to:
  /// **'All caught up'**
  String get noticeCaughtUp;

  /// No description provided for @noticeMarkAll.
  ///
  /// In en, this message translates to:
  /// **'Mark all read'**
  String get noticeMarkAll;

  /// No description provided for @noticeUnreadFilter.
  ///
  /// In en, this message translates to:
  /// **'Unread'**
  String get noticeUnreadFilter;

  /// No description provided for @noticeAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get noticeAll;

  /// No description provided for @noticeHarvest.
  ///
  /// In en, this message translates to:
  /// **'Harvest'**
  String get noticeHarvest;

  /// No description provided for @noticeAlerts.
  ///
  /// In en, this message translates to:
  /// **'Alerts'**
  String get noticeAlerts;

  /// No description provided for @noticeTips.
  ///
  /// In en, this message translates to:
  /// **'Tips'**
  String get noticeTips;

  /// No description provided for @noticeToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get noticeToday;

  /// No description provided for @noticeYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get noticeYesterday;

  /// No description provided for @noticeThisWeek.
  ///
  /// In en, this message translates to:
  /// **'Earlier this week'**
  String get noticeThisWeek;

  /// No description provided for @noticeEarlier.
  ///
  /// In en, this message translates to:
  /// **'Earlier'**
  String get noticeEarlier;

  /// No description provided for @noticeEmpty.
  ///
  /// In en, this message translates to:
  /// **'No notifications here yet.'**
  String get noticeEmpty;

  /// No description provided for @noticeSaveError.
  ///
  /// In en, this message translates to:
  /// **'Could not save read status. Please try again.'**
  String get noticeSaveError;

  /// No description provided for @noticeLoadError.
  ///
  /// In en, this message translates to:
  /// **'Some notifications could not be loaded.'**
  String get noticeLoadError;

  /// No description provided for @noticeHarvestDue.
  ///
  /// In en, this message translates to:
  /// **'Harvest reminder'**
  String get noticeHarvestDue;

  /// No description provided for @noticeTaskDue.
  ///
  /// In en, this message translates to:
  /// **'Crop care due'**
  String get noticeTaskDue;

  /// No description provided for @noticeViewHarvest.
  ///
  /// In en, this message translates to:
  /// **'View harvest'**
  String get noticeViewHarvest;

  /// No description provided for @noticeViewSchedule.
  ///
  /// In en, this message translates to:
  /// **'View schedule'**
  String get noticeViewSchedule;

  /// No description provided for @dashboardWeatherUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Weather is unavailable. Check location access and retry.'**
  String get dashboardWeatherUnavailable;

  /// No description provided for @cropAdvisor.
  ///
  /// In en, this message translates to:
  /// **'Crop Advisor'**
  String get cropAdvisor;

  /// No description provided for @cropLibrary.
  ///
  /// In en, this message translates to:
  /// **'Crop Library'**
  String get cropLibrary;

  /// No description provided for @mixCalculator.
  ///
  /// In en, this message translates to:
  /// **'Mix Calculator'**
  String get mixCalculator;

  /// No description provided for @harvestCalendar.
  ///
  /// In en, this message translates to:
  /// **'Harvest Calendar'**
  String get harvestCalendar;

  /// No description provided for @logHarvest.
  ///
  /// In en, this message translates to:
  /// **'Log Harvest'**
  String get logHarvest;

  /// No description provided for @incomeTracker.
  ///
  /// In en, this message translates to:
  /// **'Income Tracker'**
  String get incomeTracker;

  /// No description provided for @costAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Cost Analysis'**
  String get costAnalysis;

  /// No description provided for @dashboardViewAll.
  ///
  /// In en, this message translates to:
  /// **'View All'**
  String get dashboardViewAll;

  /// No description provided for @dashboardShowLess.
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get dashboardShowLess;

  /// No description provided for @dashboardWelcome.
  ///
  /// In en, this message translates to:
  /// **'Manage your greenhouse, monitor crops, and grow smarter.'**
  String get dashboardWelcome;

  /// No description provided for @dashboardProgress.
  ///
  /// In en, this message translates to:
  /// **'My Crops Progress'**
  String get dashboardProgress;

  /// No description provided for @dashboardProgressHint.
  ///
  /// In en, this message translates to:
  /// **'Track growing stages and progress in your crop plans.'**
  String get dashboardProgressHint;

  /// No description provided for @dashboardEvents.
  ///
  /// In en, this message translates to:
  /// **'Upcoming farming activities'**
  String get dashboardEvents;

  /// No description provided for @dashboardRain.
  ///
  /// In en, this message translates to:
  /// **'Rainfall'**
  String get dashboardRain;

  /// No description provided for @dashboardYield.
  ///
  /// In en, this message translates to:
  /// **'Crop-wise Yield'**
  String get dashboardYield;

  /// No description provided for @dashboardNoHarvest.
  ///
  /// In en, this message translates to:
  /// **'No harvests recorded yet.'**
  String get dashboardNoHarvest;

  /// No description provided for @dashboardHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get dashboardHome;

  /// No description provided for @dashboardSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Smart Greenhouse Farming'**
  String get dashboardSubtitle;

  /// No description provided for @dashboardDaysRemaining.
  ///
  /// In en, this message translates to:
  /// **'Days remaining'**
  String get dashboardDaysRemaining;

  /// No description provided for @dashboardDesigner.
  ///
  /// In en, this message translates to:
  /// **'Designer'**
  String get dashboardDesigner;

  /// No description provided for @dashboardBot.
  ///
  /// In en, this message translates to:
  /// **'AI Bot'**
  String get dashboardBot;

  /// No description provided for @dashboardCalendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get dashboardCalendar;

  /// No description provided for @dashboardOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get dashboardOverdue;

  /// No description provided for @dashboardUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get dashboardUpcoming;

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'GreenPlan'**
  String get appName;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @confirmLogoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out of GreenPlan?'**
  String get confirmLogoutTitle;

  /// No description provided for @confirmLogoutBody.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to sign out? You\'\'ll need to log in again to access your greenhouses and saved plans.'**
  String get confirmLogoutBody;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @createTask.
  ///
  /// In en, this message translates to:
  /// **'Create Task'**
  String get createTask;

  /// No description provided for @createdTasks.
  ///
  /// In en, this message translates to:
  /// **'Created Tasks'**
  String get createdTasks;

  /// No description provided for @expectedEvents.
  ///
  /// In en, this message translates to:
  /// **'Expected Events'**
  String get expectedEvents;

  /// No description provided for @welcomeToApp.
  ///
  /// In en, this message translates to:
  /// **'Welcome to GreenPlan'**
  String get welcomeToApp;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Greenhouse planning for Sri Lankan growers'**
  String get tagline;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get createAccount;

  /// No description provided for @firstName.
  ///
  /// In en, this message translates to:
  /// **'First Name'**
  String get firstName;

  /// No description provided for @lastName.
  ///
  /// In en, this message translates to:
  /// **'Last Name'**
  String get lastName;

  /// No description provided for @country.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get country;

  /// No description provided for @phoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get phoneNumber;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get confirmPassword;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get signUp;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get alreadyHaveAccount;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// No description provided for @dontHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'\'t have an account?'**
  String get dontHaveAccount;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageAmharic.
  ///
  /// In en, this message translates to:
  /// **'Amharic'**
  String get languageAmharic;

  /// No description provided for @languageAfanOromo.
  ///
  /// In en, this message translates to:
  /// **'Afaan Oromo'**
  String get languageAfanOromo;

  /// No description provided for @languageSinhala.
  ///
  /// In en, this message translates to:
  /// **'සිංහල'**
  String get languageSinhala;

  /// No description provided for @languageTamil.
  ///
  /// In en, this message translates to:
  /// **'தமிழ்'**
  String get languageTamil;

  /// No description provided for @languageDescription.
  ///
  /// In en, this message translates to:
  /// **'Choose app language'**
  String get languageDescription;

  /// No description provided for @createYourAccount.
  ///
  /// In en, this message translates to:
  /// **'Create your account 🌱'**
  String get createYourAccount;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullName;

  /// No description provided for @fullNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your full name'**
  String get fullNameHint;

  /// No description provided for @fullNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Full name is required.'**
  String get fullNameRequired;

  /// No description provided for @selectCountryForPhone.
  ///
  /// In en, this message translates to:
  /// **'Select the country for your phone number'**
  String get selectCountryForPhone;

  /// No description provided for @selectCountry.
  ///
  /// In en, this message translates to:
  /// **'Select country'**
  String get selectCountry;

  /// No description provided for @countrySemantics.
  ///
  /// In en, this message translates to:
  /// **'Country {country}, calling code {code}'**
  String countrySemantics(String country, String code);

  /// No description provided for @selectCountryFirst.
  ///
  /// In en, this message translates to:
  /// **'Select a country first'**
  String get selectCountryFirst;

  /// No description provided for @phoneNumberRequired.
  ///
  /// In en, this message translates to:
  /// **'Phone number is required.'**
  String get phoneNumberRequired;

  /// No description provided for @validSriLankanMobile.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid Sri Lankan mobile number.'**
  String get validSriLankanMobile;

  /// No description provided for @phoneNumberClearedAfterCountryChange.
  ///
  /// In en, this message translates to:
  /// **'Phone number cleared after changing country. Enter a number for {country}.'**
  String phoneNumberClearedAfterCountryChange(String country);

  /// No description provided for @passwordHint.
  ///
  /// In en, this message translates to:
  /// **'Create a password'**
  String get passwordHint;

  /// No description provided for @passwordMinimumLength.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters.'**
  String get passwordMinimumLength;

  /// No description provided for @confirmPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get confirmPasswordLabel;

  /// No description provided for @confirmPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Re-enter your password'**
  String get confirmPasswordHint;

  /// No description provided for @confirmPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Please confirm your password.'**
  String get confirmPasswordRequired;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match.'**
  String get passwordsDoNotMatch;

  /// No description provided for @passwordStrengthWeak.
  ///
  /// In en, this message translates to:
  /// **'Weak'**
  String get passwordStrengthWeak;

  /// No description provided for @passwordStrengthFair.
  ///
  /// In en, this message translates to:
  /// **'Fair'**
  String get passwordStrengthFair;

  /// No description provided for @passwordStrengthGood.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get passwordStrengthGood;

  /// No description provided for @passwordStrengthStrong.
  ///
  /// In en, this message translates to:
  /// **'Strong'**
  String get passwordStrengthStrong;

  /// No description provided for @passwordRequirementLength.
  ///
  /// In en, this message translates to:
  /// **'8+ characters'**
  String get passwordRequirementLength;

  /// No description provided for @passwordRequirementUppercase.
  ///
  /// In en, this message translates to:
  /// **'Uppercase'**
  String get passwordRequirementUppercase;

  /// No description provided for @passwordRequirementNumber.
  ///
  /// In en, this message translates to:
  /// **'Number'**
  String get passwordRequirementNumber;

  /// No description provided for @passwordRequirementSpecial.
  ///
  /// In en, this message translates to:
  /// **'Special'**
  String get passwordRequirementSpecial;

  /// No description provided for @agreeToTermsPrefix.
  ///
  /// In en, this message translates to:
  /// **'I agree to the '**
  String get agreeToTermsPrefix;

  /// No description provided for @and.
  ///
  /// In en, this message translates to:
  /// **' and '**
  String get and;

  /// No description provided for @period.
  ///
  /// In en, this message translates to:
  /// **'.'**
  String get period;

  /// No description provided for @pleaseAgreeToTerms.
  ///
  /// In en, this message translates to:
  /// **'Please agree to the Terms of Service and Privacy Policy.'**
  String get pleaseAgreeToTerms;

  /// No description provided for @optionalFarmingUpdates.
  ///
  /// In en, this message translates to:
  /// **'Send me optional farming updates'**
  String get optionalFarmingUpdates;

  /// No description provided for @creatingAccount.
  ///
  /// In en, this message translates to:
  /// **'Creating account…'**
  String get creatingAccount;

  /// No description provided for @unexpectedSignupError.
  ///
  /// In en, this message translates to:
  /// **'An unexpected error occurred. Please try again.'**
  String get unexpectedSignupError;

  /// No description provided for @accountAlreadyExists.
  ///
  /// In en, this message translates to:
  /// **'An account already exists with this email. Please log in instead.'**
  String get accountAlreadyExists;

  /// No description provided for @invalidSignupEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email address.'**
  String get invalidSignupEmail;

  /// No description provided for @weakSignupPassword.
  ///
  /// In en, this message translates to:
  /// **'Password is too weak. Please use a stronger password.'**
  String get weakSignupPassword;

  /// No description provided for @accountCreationDisabled.
  ///
  /// In en, this message translates to:
  /// **'Account creation is currently disabled.'**
  String get accountCreationDisabled;

  /// No description provided for @signupFailed.
  ///
  /// In en, this message translates to:
  /// **'Sign-up failed. Please try again.'**
  String get signupFailed;

  /// No description provided for @otpInvalidCode.
  ///
  /// In en, this message translates to:
  /// **'That code is not valid. Try again.'**
  String get otpInvalidCode;

  /// No description provided for @otpExpired.
  ///
  /// In en, this message translates to:
  /// **'This code expired. Request a new one.'**
  String get otpExpired;

  /// No description provided for @otpRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please wait and try again.'**
  String get otpRateLimited;

  /// No description provided for @otpNetworkFailure.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get otpNetworkFailure;

  /// No description provided for @otpAlreadyInUse.
  ///
  /// In en, this message translates to:
  /// **'This phone number is linked to another account.'**
  String get otpAlreadyInUse;

  /// No description provided for @otpAlreadyLinked.
  ///
  /// In en, this message translates to:
  /// **'This account already has a verified phone number.'**
  String get otpAlreadyLinked;

  /// No description provided for @otpUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Phone verification is not available on this platform.'**
  String get otpUnavailable;

  /// No description provided for @otpCancelled.
  ///
  /// In en, this message translates to:
  /// **'Verification was cancelled. Sign in again and retry.'**
  String get otpCancelled;

  /// No description provided for @otpGenericFailure.
  ///
  /// In en, this message translates to:
  /// **'Phone verification could not be completed.'**
  String get otpGenericFailure;

  /// No description provided for @yourGreenhouseCompanion.
  ///
  /// In en, this message translates to:
  /// **'Your greenhouse companion'**
  String get yourGreenhouseCompanion;

  /// No description provided for @planGrowHarvest.
  ///
  /// In en, this message translates to:
  /// **'Plan, grow and harvest with confidence 🌱'**
  String get planGrowHarvest;

  /// No description provided for @greenPlanDescription.
  ///
  /// In en, this message translates to:
  /// **'GreenPlan supports greenhouse planning, crop care and harvest decisions for Sri Lankan growers.'**
  String get greenPlanDescription;

  /// No description provided for @bomLayout.
  ///
  /// In en, this message translates to:
  /// **'BOM & Layout'**
  String get bomLayout;

  /// No description provided for @materialsGreenhousePlanning.
  ///
  /// In en, this message translates to:
  /// **'Materials list and greenhouse planning in seconds.'**
  String get materialsGreenhousePlanning;

  /// No description provided for @diseaseScan.
  ///
  /// In en, this message translates to:
  /// **'Disease Scan'**
  String get diseaseScan;

  /// No description provided for @leafPhotoGuidance.
  ///
  /// In en, this message translates to:
  /// **'Capture a leaf photo and receive guidance.'**
  String get leafPhotoGuidance;

  /// No description provided for @localGrowerSupport.
  ///
  /// In en, this message translates to:
  /// **'Agricultural support designed for local growers.'**
  String get localGrowerSupport;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get getStarted;

  /// No description provided for @logIn.
  ///
  /// In en, this message translates to:
  /// **'Log In'**
  String get logIn;

  /// No description provided for @loginDescription.
  ///
  /// In en, this message translates to:
  /// **'Log in to continue planning your greenhouse.'**
  String get loginDescription;

  /// No description provided for @emailAddressUpper.
  ///
  /// In en, this message translates to:
  /// **'EMAIL ADDRESS'**
  String get emailAddressUpper;

  /// No description provided for @emailRequired.
  ///
  /// In en, this message translates to:
  /// **'Email address is required.'**
  String get emailRequired;

  /// No description provided for @passwordUpper.
  ///
  /// In en, this message translates to:
  /// **'PASSWORD'**
  String get passwordUpper;

  /// No description provided for @passwordRequired.
  ///
  /// In en, this message translates to:
  /// **'Password is required.'**
  String get passwordRequired;

  /// No description provided for @loggingIn.
  ///
  /// In en, this message translates to:
  /// **'Logging in…'**
  String get loggingIn;

  /// No description provided for @keepAccountPrivate.
  ///
  /// In en, this message translates to:
  /// **'Keep your account details private when using a shared device.'**
  String get keepAccountPrivate;

  /// No description provided for @incorrectEmailOrPassword.
  ///
  /// In en, this message translates to:
  /// **'Incorrect email or password.'**
  String get incorrectEmailOrPassword;

  /// No description provided for @enterValidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get enterValidEmail;

  /// No description provided for @tooManyAttempts.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please try again later.'**
  String get tooManyAttempts;

  /// No description provided for @unableToLogIn.
  ///
  /// In en, this message translates to:
  /// **'Unable to log in. Please try again.'**
  String get unableToLogIn;

  /// No description provided for @unableToLogInConnection.
  ///
  /// In en, this message translates to:
  /// **'Unable to log in. Check your connection and try again.'**
  String get unableToLogInConnection;

  /// No description provided for @firstNameRequired.
  ///
  /// In en, this message translates to:
  /// **'First name is required'**
  String get firstNameRequired;

  /// No description provided for @lastNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Last name is required'**
  String get lastNameRequired;

  /// No description provided for @validPhoneRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid phone number'**
  String get validPhoneRequired;

  /// No description provided for @profileSetupRequired.
  ///
  /// In en, this message translates to:
  /// **'Personal profile setup is required before editing.'**
  String get profileSetupRequired;

  /// No description provided for @profileSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save your profile. Check your connection and try again.'**
  String get profileSaveFailed;

  /// No description provided for @passwordResetConfirmation.
  ///
  /// In en, this message translates to:
  /// **'We will send you an email to reset your password. Do you want to continue?'**
  String get passwordResetConfirmation;

  /// No description provided for @settingsPasswordResetPrompt.
  ///
  /// In en, this message translates to:
  /// **'A password-reset email will be requested for this verified address:'**
  String get settingsPasswordResetPrompt;

  /// No description provided for @passwordResetIdentityUnavailable.
  ///
  /// In en, this message translates to:
  /// **'A verified email address is not available for this account.'**
  String get passwordResetIdentityUnavailable;

  /// No description provided for @passwordResetProviderUnsupported.
  ///
  /// In en, this message translates to:
  /// **'This account uses a different sign-in provider. Manage its password with that provider.'**
  String get passwordResetProviderUnsupported;

  /// No description provided for @passwordResetEmailNotVerified.
  ///
  /// In en, this message translates to:
  /// **'Verify your email address before requesting a password reset.'**
  String get passwordResetEmailNotVerified;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @manageYourProfile.
  ///
  /// In en, this message translates to:
  /// **'Manage your profile'**
  String get manageYourProfile;

  /// No description provided for @openProfile.
  ///
  /// In en, this message translates to:
  /// **'Open profile'**
  String get openProfile;

  /// No description provided for @languageRegion.
  ///
  /// In en, this message translates to:
  /// **'Language & Region'**
  String get languageRegion;

  /// No description provided for @localizationSettings.
  ///
  /// In en, this message translates to:
  /// **'Localization settings'**
  String get localizationSettings;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @alertPreferences.
  ///
  /// In en, this message translates to:
  /// **'Alert preferences'**
  String get alertPreferences;

  /// No description provided for @dataStorage.
  ///
  /// In en, this message translates to:
  /// **'Data & Storage'**
  String get dataStorage;

  /// No description provided for @manageAppData.
  ///
  /// In en, this message translates to:
  /// **'Manage app data'**
  String get manageAppData;

  /// No description provided for @locationPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Location & Privacy'**
  String get locationPrivacy;

  /// No description provided for @permissionsPreferences.
  ///
  /// In en, this message translates to:
  /// **'Permissions and preferences'**
  String get permissionsPreferences;

  /// No description provided for @aiAssistant.
  ///
  /// In en, this message translates to:
  /// **'AI Assistant'**
  String get aiAssistant;

  /// No description provided for @configureAiFeatures.
  ///
  /// In en, this message translates to:
  /// **'Configure AI features'**
  String get configureAiFeatures;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @appInformation.
  ///
  /// In en, this message translates to:
  /// **'App information'**
  String get appInformation;

  /// No description provided for @cacheSize.
  ///
  /// In en, this message translates to:
  /// **'Cache Size'**
  String get cacheSize;

  /// No description provided for @sendEmail.
  ///
  /// In en, this message translates to:
  /// **'Send Email'**
  String get sendEmail;

  /// No description provided for @sendPasswordResetConfirmation.
  ///
  /// In en, this message translates to:
  /// **'We will send you an email to reset your password. Do you want to continue?'**
  String get sendPasswordResetConfirmation;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get editProfile;

  /// No description provided for @updatePersonalInformation.
  ///
  /// In en, this message translates to:
  /// **'Update your personal information'**
  String get updatePersonalInformation;

  /// No description provided for @changePassword.
  ///
  /// In en, this message translates to:
  /// **'Change Password'**
  String get changePassword;

  /// No description provided for @updateSecurityCredentials.
  ///
  /// In en, this message translates to:
  /// **'Update your security credentials'**
  String get updateSecurityCredentials;

  /// No description provided for @measurementUnit.
  ///
  /// In en, this message translates to:
  /// **'Measurement Unit'**
  String get measurementUnit;

  /// No description provided for @forFieldSizes.
  ///
  /// In en, this message translates to:
  /// **'For field sizes'**
  String get forFieldSizes;

  /// No description provided for @temperatureUnit.
  ///
  /// In en, this message translates to:
  /// **'Temperature Unit'**
  String get temperatureUnit;

  /// No description provided for @forWeatherDisplay.
  ///
  /// In en, this message translates to:
  /// **'For weather display'**
  String get forWeatherDisplay;

  /// No description provided for @hectares.
  ///
  /// In en, this message translates to:
  /// **'Hectares'**
  String get hectares;

  /// No description provided for @acres.
  ///
  /// In en, this message translates to:
  /// **'Acres'**
  String get acres;

  /// No description provided for @celsius.
  ///
  /// In en, this message translates to:
  /// **'Celsius (°C)'**
  String get celsius;

  /// No description provided for @fahrenheit.
  ///
  /// In en, this message translates to:
  /// **'Fahrenheit (°F)'**
  String get fahrenheit;

  /// No description provided for @pushNotifications.
  ///
  /// In en, this message translates to:
  /// **'Push Notifications'**
  String get pushNotifications;

  /// No description provided for @receiveTaskReminders.
  ///
  /// In en, this message translates to:
  /// **'Receive task reminders'**
  String get receiveTaskReminders;

  /// No description provided for @reminderTime.
  ///
  /// In en, this message translates to:
  /// **'Reminder Time'**
  String get reminderTime;

  /// No description provided for @setDailyReminderTime.
  ///
  /// In en, this message translates to:
  /// **'Set when to receive daily reminders'**
  String get setDailyReminderTime;

  /// No description provided for @weatherAlertsSetting.
  ///
  /// In en, this message translates to:
  /// **'Weather Alerts'**
  String get weatherAlertsSetting;

  /// No description provided for @weatherChangesNotification.
  ///
  /// In en, this message translates to:
  /// **'Get notified about weather changes'**
  String get weatherChangesNotification;

  /// No description provided for @downloadForOfflineUse.
  ///
  /// In en, this message translates to:
  /// **'Download data for offline use'**
  String get downloadForOfflineUse;

  /// No description provided for @autoSync.
  ///
  /// In en, this message translates to:
  /// **'Auto Sync'**
  String get autoSync;

  /// No description provided for @automaticallySyncWhenOnline.
  ///
  /// In en, this message translates to:
  /// **'Automatically sync when online'**
  String get automaticallySyncWhenOnline;

  /// No description provided for @cacheSizeUsed.
  ///
  /// In en, this message translates to:
  /// **'{size} MB used'**
  String cacheSizeUsed(String size);

  /// No description provided for @exportDataTitle.
  ///
  /// In en, this message translates to:
  /// **'Export Data'**
  String get exportDataTitle;

  /// No description provided for @downloadFarmData.
  ///
  /// In en, this message translates to:
  /// **'Download your farm data'**
  String get downloadFarmData;

  /// No description provided for @locationServices.
  ///
  /// In en, this message translates to:
  /// **'Location Services'**
  String get locationServices;

  /// No description provided for @allowLocationAccess.
  ///
  /// In en, this message translates to:
  /// **'Allow access to your location'**
  String get allowLocationAccess;

  /// No description provided for @helpImproveApp.
  ///
  /// In en, this message translates to:
  /// **'Help improve the app'**
  String get helpImproveApp;

  /// No description provided for @readPrivacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Read our privacy policy'**
  String get readPrivacyPolicy;

  /// No description provided for @readTerms.
  ///
  /// In en, this message translates to:
  /// **'Read our terms'**
  String get readTerms;

  /// No description provided for @aiLanguage.
  ///
  /// In en, this message translates to:
  /// **'AI Language'**
  String get aiLanguage;

  /// No description provided for @languageForAiResponses.
  ///
  /// In en, this message translates to:
  /// **'Language for AI responses'**
  String get languageForAiResponses;

  /// No description provided for @chatHistory.
  ///
  /// In en, this message translates to:
  /// **'Chat History'**
  String get chatHistory;

  /// No description provided for @clearAiConversationHistory.
  ///
  /// In en, this message translates to:
  /// **'Clear AI conversation history'**
  String get clearAiConversationHistory;

  /// No description provided for @reportAiIssue.
  ///
  /// In en, this message translates to:
  /// **'Report AI Issue'**
  String get reportAiIssue;

  /// No description provided for @helpImproveAiAccuracy.
  ///
  /// In en, this message translates to:
  /// **'Help us improve AI accuracy'**
  String get helpImproveAiAccuracy;

  /// No description provided for @appVersion.
  ///
  /// In en, this message translates to:
  /// **'App Version'**
  String get appVersion;

  /// No description provided for @rateApp.
  ///
  /// In en, this message translates to:
  /// **'Rate App'**
  String get rateApp;

  /// No description provided for @shareFeedback.
  ///
  /// In en, this message translates to:
  /// **'Share your feedback'**
  String get shareFeedback;

  /// No description provided for @shareApp.
  ///
  /// In en, this message translates to:
  /// **'Share App'**
  String get shareApp;

  /// No description provided for @inviteFarmers.
  ///
  /// In en, this message translates to:
  /// **'Invite other farmers'**
  String get inviteFarmers;

  /// No description provided for @helpSupport.
  ///
  /// In en, this message translates to:
  /// **'Help & Support'**
  String get helpSupport;

  /// No description provided for @getHelpWithApp.
  ///
  /// In en, this message translates to:
  /// **'Get help with the app'**
  String get getHelpWithApp;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'{feature} - Coming Soon!'**
  String comingSoon(String feature);

  /// No description provided for @clearCacheQuestion.
  ///
  /// In en, this message translates to:
  /// **'Clear Cache?'**
  String get clearCacheQuestion;

  /// No description provided for @clearCacheConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to clear the cache?'**
  String get clearCacheConfirmation;

  /// No description provided for @cacheCleared.
  ///
  /// In en, this message translates to:
  /// **'Cache cleared successfully'**
  String get cacheCleared;

  /// No description provided for @clearAiHistoryQuestion.
  ///
  /// In en, this message translates to:
  /// **'Clear AI History?'**
  String get clearAiHistoryQuestion;

  /// No description provided for @clearAiHistoryConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to clear your AI history?'**
  String get clearAiHistoryConfirmation;

  /// No description provided for @aiHistoryCleared.
  ///
  /// In en, this message translates to:
  /// **'AI history cleared'**
  String get aiHistoryCleared;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get signOut;

  /// No description provided for @confirmSignOut.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to sign out?'**
  String get confirmSignOut;

  /// No description provided for @emailAddress.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get emailAddress;

  /// No description provided for @resetPassword.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get resetPassword;

  /// No description provided for @passwordResetEmailSent.
  ///
  /// In en, this message translates to:
  /// **'Password reset email sent'**
  String get passwordResetEmailSent;

  /// No description provided for @unableToSendResetEmail.
  ///
  /// In en, this message translates to:
  /// **'Unable to send reset email.'**
  String get unableToSendResetEmail;

  /// No description provided for @sendLink.
  ///
  /// In en, this message translates to:
  /// **'Send link'**
  String get sendLink;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back 👋'**
  String get welcomeBack;

  /// No description provided for @rememberMe.
  ///
  /// In en, this message translates to:
  /// **'Remember me'**
  String get rememberMe;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPassword;

  /// No description provided for @forgotPasswordHeading.
  ///
  /// In en, this message translates to:
  /// **'Forgot your password?'**
  String get forgotPasswordHeading;

  /// No description provided for @forgotPasswordDescription.
  ///
  /// In en, this message translates to:
  /// **'Enter your email address and we\'\'ll send you a secure link to reset your password.'**
  String get forgotPasswordDescription;

  /// No description provided for @sendResetLink.
  ///
  /// In en, this message translates to:
  /// **'Send Reset Link'**
  String get sendResetLink;

  /// No description provided for @sending.
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get sending;

  /// No description provided for @backToLogin.
  ///
  /// In en, this message translates to:
  /// **'Back to Login'**
  String get backToLogin;

  /// No description provided for @checkYourEmail.
  ///
  /// In en, this message translates to:
  /// **'Check your email'**
  String get checkYourEmail;

  /// No description provided for @resetLinkSent.
  ///
  /// In en, this message translates to:
  /// **'Reset link sent!'**
  String get resetLinkSent;

  /// No description provided for @accountCreatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Account Created Successfully! 🎉'**
  String get accountCreatedSuccessfully;

  /// No description provided for @accountCreatedDescription.
  ///
  /// In en, this message translates to:
  /// **'Your GreenPlan account is ready. Let\'\'s set up your greenhouse next.'**
  String get accountCreatedDescription;

  /// No description provided for @diseaseDetected.
  ///
  /// In en, this message translates to:
  /// **'Disease Detected'**
  String get diseaseDetected;

  /// No description provided for @suggestedCare.
  ///
  /// In en, this message translates to:
  /// **'Suggested Care'**
  String get suggestedCare;

  /// No description provided for @higherYield.
  ///
  /// In en, this message translates to:
  /// **'Higher Yield'**
  String get higherYield;

  /// No description provided for @resetEmailPrivacyMessage.
  ///
  /// In en, this message translates to:
  /// **'If an account exists for this email address, you will receive a password reset link. Follow the instructions in the email to continue.'**
  String get resetEmailPrivacyMessage;

  /// No description provided for @resendResetLink.
  ///
  /// In en, this message translates to:
  /// **'Resend Reset Link'**
  String get resendResetLink;

  /// No description provided for @resendAvailableIn.
  ///
  /// In en, this message translates to:
  /// **'Resend available in {seconds}s'**
  String resendAvailableIn(String seconds);

  /// No description provided for @resetNetworkError.
  ///
  /// In en, this message translates to:
  /// **'Could not connect. Check your internet connection and try again.'**
  String get resetNetworkError;

  /// No description provided for @resetEmailRequested.
  ///
  /// In en, this message translates to:
  /// **'If an account exists for this email address, a reset email will be sent.'**
  String get resetEmailRequested;

  /// No description provided for @passwordRecoveryIcon.
  ///
  /// In en, this message translates to:
  /// **'Password recovery'**
  String get passwordRecoveryIcon;

  /// No description provided for @newToGreenPlan.
  ///
  /// In en, this message translates to:
  /// **'New to GreenPlan?'**
  String get newToGreenPlan;

  /// No description provided for @createAnAccount.
  ///
  /// In en, this message translates to:
  /// **'Create an account'**
  String get createAnAccount;

  /// No description provided for @verifyYourPhone.
  ///
  /// In en, this message translates to:
  /// **'Verify your phone'**
  String get verifyYourPhone;

  /// No description provided for @otpSecurityNotice.
  ///
  /// In en, this message translates to:
  /// **'For your security, never share this code with anyone.'**
  String get otpSecurityNotice;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @editProfilePage.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get editProfilePage;

  /// No description provided for @firstNameLabel.
  ///
  /// In en, this message translates to:
  /// **'First name'**
  String get firstNameLabel;

  /// No description provided for @lastNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Last name'**
  String get lastNameLabel;

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phone;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get saveChanges;

  /// No description provided for @myCrops.
  ///
  /// In en, this message translates to:
  /// **'My Crops'**
  String get myCrops;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @retryProfileSetup.
  ///
  /// In en, this message translates to:
  /// **'Retry profile setup'**
  String get retryProfileSetup;

  /// No description provided for @phoneVerified.
  ///
  /// In en, this message translates to:
  /// **'Your phone number is verified.'**
  String get phoneVerified;

  /// No description provided for @profileLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to load your profile. Try again.'**
  String get profileLoadFailed;

  /// No description provided for @viewFullDetails.
  ///
  /// In en, this message translates to:
  /// **'View Full Details'**
  String get viewFullDetails;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @detailedInformation.
  ///
  /// In en, this message translates to:
  /// **'Detailed Information'**
  String get detailedInformation;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get tryAgain;

  /// No description provided for @makeFirstPrediction.
  ///
  /// In en, this message translates to:
  /// **'Make First Prediction'**
  String get makeFirstPrediction;

  /// No description provided for @selectCrop.
  ///
  /// In en, this message translates to:
  /// **'Select Crop'**
  String get selectCrop;

  /// No description provided for @landSize.
  ///
  /// In en, this message translates to:
  /// **'Land Size'**
  String get landSize;

  /// No description provided for @seedAmountOptional.
  ///
  /// In en, this message translates to:
  /// **'Seed Amount (kg) - Optional'**
  String get seedAmountOptional;

  /// No description provided for @fertilizerUsedOptional.
  ///
  /// In en, this message translates to:
  /// **'Fertilizer Used - Optional'**
  String get fertilizerUsedOptional;

  /// No description provided for @pleaseLoginFirst.
  ///
  /// In en, this message translates to:
  /// **'Please login first'**
  String get pleaseLoginFirst;

  /// No description provided for @enableLocationServices.
  ///
  /// In en, this message translates to:
  /// **'Please enable location services'**
  String get enableLocationServices;

  /// No description provided for @pointAdded.
  ///
  /// In en, this message translates to:
  /// **'Point {point} added'**
  String pointAdded(String point);

  /// No description provided for @addThreePoints.
  ///
  /// In en, this message translates to:
  /// **'Add at least 3 points to create a field'**
  String get addThreePoints;

  /// No description provided for @enterFieldName.
  ///
  /// In en, this message translates to:
  /// **'Please enter a field name'**
  String get enterFieldName;

  /// No description provided for @fieldSaved.
  ///
  /// In en, this message translates to:
  /// **'Field saved successfully!'**
  String get fieldSaved;

  /// No description provided for @fieldName.
  ///
  /// In en, this message translates to:
  /// **'Field Name'**
  String get fieldName;

  /// No description provided for @fieldNameExample.
  ///
  /// In en, this message translates to:
  /// **'e.g., North Plot, Teff Field'**
  String get fieldNameExample;

  /// No description provided for @watchVideoGuide.
  ///
  /// In en, this message translates to:
  /// **'Watch Video Guide'**
  String get watchVideoGuide;

  /// No description provided for @views.
  ///
  /// In en, this message translates to:
  /// **'{count} views'**
  String views(String count);

  /// No description provided for @tipsForDiagnosis.
  ///
  /// In en, this message translates to:
  /// **'Tips for Better Diagnosis'**
  String get tipsForDiagnosis;

  /// No description provided for @newConversation.
  ///
  /// In en, this message translates to:
  /// **'New Conversation'**
  String get newConversation;

  /// No description provided for @askAboutCrops.
  ///
  /// In en, this message translates to:
  /// **'Ask about your crops...'**
  String get askAboutCrops;

  /// No description provided for @searchArticlesHint.
  ///
  /// In en, this message translates to:
  /// **'Search articles...'**
  String get searchArticlesHint;

  /// No description provided for @copiedToClipboard.
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard'**
  String copiedToClipboard(Object label);

  /// No description provided for @errorPrefix.
  ///
  /// In en, this message translates to:
  /// **'Error: {error}'**
  String errorPrefix(String error);

  /// No description provided for @errorGeneratingPrediction.
  ///
  /// In en, this message translates to:
  /// **'Error generating prediction: {error}'**
  String errorGeneratingPrediction(String error);

  /// No description provided for @noCropsYet.
  ///
  /// In en, this message translates to:
  /// **'No Crops Yet'**
  String get noCropsYet;

  /// No description provided for @signInToViewCropPlans.
  ///
  /// In en, this message translates to:
  /// **'Sign in to view your crop plans.'**
  String get signInToViewCropPlans;

  /// No description provided for @backToHome.
  ///
  /// In en, this message translates to:
  /// **'Back to Home'**
  String get backToHome;

  /// No description provided for @noAuthenticatedUser.
  ///
  /// In en, this message translates to:
  /// **'No authenticated user found.'**
  String get noAuthenticatedUser;

  /// No description provided for @noCropsToDelete.
  ///
  /// In en, this message translates to:
  /// **'No crops found to delete.'**
  String get noCropsToDelete;

  /// No description provided for @cropDeleted.
  ///
  /// In en, this message translates to:
  /// **'Crop deleted successfully!'**
  String get cropDeleted;

  /// No description provided for @failedDeleteCrop.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete crop: {error}'**
  String failedDeleteCrop(String error);

  /// No description provided for @deleteCropTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Crop'**
  String get deleteCropTitle;

  /// No description provided for @confirmDeleteCrop.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete \"{crop}\"? This action cannot be undone.'**
  String confirmDeleteCrop(String crop);

  /// No description provided for @addSriLankanPhone.
  ///
  /// In en, this message translates to:
  /// **'Add a Sri Lankan mobile number in Edit Profile first.'**
  String get addSriLankanPhone;

  /// No description provided for @verificationCodeSent.
  ///
  /// In en, this message translates to:
  /// **'Enter the verification code sent to your mobile number.'**
  String get verificationCodeSent;

  /// No description provided for @sixDigitCode.
  ///
  /// In en, this message translates to:
  /// **'Six digit verification code'**
  String get sixDigitCode;

  /// No description provided for @verify.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get verify;

  /// No description provided for @verifying.
  ///
  /// In en, this message translates to:
  /// **'Verifying…'**
  String get verifying;

  /// No description provided for @resendCode.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get resendCode;

  /// No description provided for @resendCodeIn.
  ///
  /// In en, this message translates to:
  /// **'Resend code in {seconds} s'**
  String resendCodeIn(String seconds);

  /// No description provided for @errorGettingLocation.
  ///
  /// In en, this message translates to:
  /// **'Error getting location: {error}'**
  String errorGettingLocation(String error);

  /// No description provided for @errorSavingField.
  ///
  /// In en, this message translates to:
  /// **'Error saving field: {error}'**
  String errorSavingField(String error);

  /// No description provided for @farmDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Farm Details'**
  String get farmDetailsTitle;

  /// No description provided for @factorsAffectingYield.
  ///
  /// In en, this message translates to:
  /// **'Factors Affecting Yield'**
  String get factorsAffectingYield;

  /// No description provided for @recommendations.
  ///
  /// In en, this message translates to:
  /// **'Recommendations'**
  String get recommendations;

  /// No description provided for @cropProgressOverview.
  ///
  /// In en, this message translates to:
  /// **'Crop Progress Overview'**
  String get cropProgressOverview;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @noCropData.
  ///
  /// In en, this message translates to:
  /// **'No crop data available.'**
  String get noCropData;

  /// No description provided for @lookSchedule.
  ///
  /// In en, this message translates to:
  /// **'Look Schedule'**
  String get lookSchedule;

  /// No description provided for @diseaseDetection.
  ///
  /// In en, this message translates to:
  /// **'Disease Detection'**
  String get diseaseDetection;

  /// No description provided for @fileManager.
  ///
  /// In en, this message translates to:
  /// **'File Manager'**
  String get fileManager;

  /// No description provided for @camera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get camera;

  /// No description provided for @detect.
  ///
  /// In en, this message translates to:
  /// **'Detect'**
  String get detect;

  /// No description provided for @week.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get week;

  /// No description provided for @days.
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get days;

  /// No description provided for @noCropsFound.
  ///
  /// In en, this message translates to:
  /// **'No crops found. Please add crops.'**
  String get noCropsFound;

  /// No description provided for @plantingGuide.
  ///
  /// In en, this message translates to:
  /// **'Planting Guide'**
  String get plantingGuide;

  /// No description provided for @plantIt.
  ///
  /// In en, this message translates to:
  /// **'Plant It'**
  String get plantIt;

  /// No description provided for @plantItQuestionTitle.
  ///
  /// In en, this message translates to:
  /// **'Plant It?'**
  String get plantItQuestionTitle;

  /// No description provided for @plantItQuestionBody.
  ///
  /// In en, this message translates to:
  /// **'Do you agree to proceed with planting this crop?'**
  String get plantItQuestionBody;

  /// No description provided for @agree.
  ///
  /// In en, this message translates to:
  /// **'Agree'**
  String get agree;

  /// No description provided for @disagree.
  ///
  /// In en, this message translates to:
  /// **'Disagree'**
  String get disagree;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @uploadingPleaseWait.
  ///
  /// In en, this message translates to:
  /// **'Uploading data... Please wait'**
  String get uploadingPleaseWait;

  /// No description provided for @uploadSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Success ✅'**
  String get uploadSuccessTitle;

  /// No description provided for @uploadFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Upload Failed ❌'**
  String get uploadFailedTitle;

  /// No description provided for @aiRespondIn.
  ///
  /// In en, this message translates to:
  /// **'Respond in {language}.'**
  String aiRespondIn(String language);

  /// No description provided for @profileSaved.
  ///
  /// In en, this message translates to:
  /// **'Profile saved successfully!'**
  String get profileSaved;

  /// No description provided for @farmProfile.
  ///
  /// In en, this message translates to:
  /// **'Farm Profile'**
  String get farmProfile;

  /// No description provided for @myProfile.
  ///
  /// In en, this message translates to:
  /// **'My Profile'**
  String get myProfile;

  /// No description provided for @myGreenhouses.
  ///
  /// In en, this message translates to:
  /// **'My Greenhouses'**
  String get myGreenhouses;

  /// No description provided for @myGreenhousesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'View and manage your created greenhouses'**
  String get myGreenhousesSubtitle;

  /// No description provided for @searchGreenhouses.
  ///
  /// In en, this message translates to:
  /// **'Search greenhouses...'**
  String get searchGreenhouses;

  /// No description provided for @clearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// No description provided for @growing.
  ///
  /// In en, this message translates to:
  /// **'Growing'**
  String get growing;

  /// No description provided for @planned.
  ///
  /// In en, this message translates to:
  /// **'Planned'**
  String get planned;

  /// No description provided for @createGreenhouse.
  ///
  /// In en, this message translates to:
  /// **'Create greenhouse'**
  String get createGreenhouse;

  /// No description provided for @noGreenhousesYet.
  ///
  /// In en, this message translates to:
  /// **'No greenhouses yet'**
  String get noGreenhousesYet;

  /// No description provided for @createFirstGreenhouseDescription.
  ///
  /// In en, this message translates to:
  /// **'Create your first greenhouse to start planning crops, irrigation, and materials.'**
  String get createFirstGreenhouseDescription;

  /// No description provided for @noGreenhouseSearchMatches.
  ///
  /// In en, this message translates to:
  /// **'No greenhouses match your search'**
  String get noGreenhouseSearchMatches;

  /// No description provided for @noFilterMatches.
  ///
  /// In en, this message translates to:
  /// **'No greenhouses in this category'**
  String get noFilterMatches;

  /// No description provided for @tryDifferentSearch.
  ///
  /// In en, this message translates to:
  /// **'Try another name, structure, or location.'**
  String get tryDifferentSearch;

  /// No description provided for @noFilterMatchesHelp.
  ///
  /// In en, this message translates to:
  /// **'Choose another filter to see more greenhouses.'**
  String get noFilterMatchesHelp;

  /// No description provided for @signInToManageGreenhouses.
  ///
  /// In en, this message translates to:
  /// **'Sign in to manage your greenhouses'**
  String get signInToManageGreenhouses;

  /// No description provided for @signInGreenhousesDescription.
  ///
  /// In en, this message translates to:
  /// **'Your greenhouse plans are available only to your account.'**
  String get signInGreenhousesDescription;

  /// No description provided for @greenhouseLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to load greenhouses'**
  String get greenhouseLoadFailed;

  /// No description provided for @structureIdea.
  ///
  /// In en, this message translates to:
  /// **'Structure idea'**
  String get structureIdea;

  /// No description provided for @noActiveCrop.
  ///
  /// In en, this message translates to:
  /// **'No active crop'**
  String get noActiveCrop;

  /// No description provided for @addCropToTrack.
  ///
  /// In en, this message translates to:
  /// **'Add a crop to start tracking'**
  String get addCropToTrack;

  /// No description provided for @plantPositions.
  ///
  /// In en, this message translates to:
  /// **'plant positions'**
  String get plantPositions;

  /// No description provided for @squareMeters.
  ///
  /// In en, this message translates to:
  /// **'m²'**
  String get squareMeters;

  /// No description provided for @greenhousePendingSync.
  ///
  /// In en, this message translates to:
  /// **'Some greenhouse changes are waiting to sync.'**
  String get greenhousePendingSync;

  /// No description provided for @syncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get syncNow;

  /// No description provided for @pendingSync.
  ///
  /// In en, this message translates to:
  /// **'Pending sync'**
  String get pendingSync;

  /// No description provided for @dripIrrigation.
  ///
  /// In en, this message translates to:
  /// **'Drip irrigation'**
  String get dripIrrigation;

  /// No description provided for @sprinkler.
  ///
  /// In en, this message translates to:
  /// **'Sprinkler'**
  String get sprinkler;

  /// No description provided for @manualWatering.
  ///
  /// In en, this message translates to:
  /// **'Manual watering'**
  String get manualWatering;

  /// No description provided for @basicInfo.
  ///
  /// In en, this message translates to:
  /// **'Basic Information'**
  String get basicInfo;

  /// No description provided for @farmerName.
  ///
  /// In en, this message translates to:
  /// **'Farmer Name'**
  String get farmerName;

  /// No description provided for @location.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get location;

  /// No description provided for @region.
  ///
  /// In en, this message translates to:
  /// **'Region'**
  String get region;

  /// No description provided for @zone.
  ///
  /// In en, this message translates to:
  /// **'Zone'**
  String get zone;

  /// No description provided for @woreda.
  ///
  /// In en, this message translates to:
  /// **'Woreda'**
  String get woreda;

  /// No description provided for @kebele.
  ///
  /// In en, this message translates to:
  /// **'Kebele'**
  String get kebele;

  /// No description provided for @farmDetails.
  ///
  /// In en, this message translates to:
  /// **'Farm Details'**
  String get farmDetails;

  /// No description provided for @farmSizeHectares.
  ///
  /// In en, this message translates to:
  /// **'Farm Size (Hectares)'**
  String get farmSizeHectares;

  /// No description provided for @soilType.
  ///
  /// In en, this message translates to:
  /// **'Soil Type'**
  String get soilType;

  /// No description provided for @irrigationType.
  ///
  /// In en, this message translates to:
  /// **'Irrigation Type'**
  String get irrigationType;

  /// No description provided for @hasWaterAccess.
  ///
  /// In en, this message translates to:
  /// **'Has Water Access'**
  String get hasWaterAccess;

  /// No description provided for @farmingPractice.
  ///
  /// In en, this message translates to:
  /// **'Farming Practice'**
  String get farmingPractice;

  /// No description provided for @farmingType.
  ///
  /// In en, this message translates to:
  /// **'Farming Type'**
  String get farmingType;

  /// No description provided for @subsistence.
  ///
  /// In en, this message translates to:
  /// **'Subsistence'**
  String get subsistence;

  /// No description provided for @commercial.
  ///
  /// In en, this message translates to:
  /// **'Commercial'**
  String get commercial;

  /// No description provided for @mixed.
  ///
  /// In en, this message translates to:
  /// **'Mixed'**
  String get mixed;

  /// No description provided for @experience.
  ///
  /// In en, this message translates to:
  /// **'Experience'**
  String get experience;

  /// No description provided for @usesChemicalFertilizers.
  ///
  /// In en, this message translates to:
  /// **'Uses Chemical Fertilizers'**
  String get usesChemicalFertilizers;

  /// No description provided for @usesOrganic.
  ///
  /// In en, this message translates to:
  /// **'Uses Organic Methods'**
  String get usesOrganic;

  /// No description provided for @crops.
  ///
  /// In en, this message translates to:
  /// **'Crops'**
  String get crops;

  /// No description provided for @currentCrops.
  ///
  /// In en, this message translates to:
  /// **'Current Crops'**
  String get currentCrops;

  /// No description provided for @preferredCrops.
  ///
  /// In en, this message translates to:
  /// **'Preferred Crops'**
  String get preferredCrops;

  /// No description provided for @equipment.
  ///
  /// In en, this message translates to:
  /// **'Equipment'**
  String get equipment;

  /// No description provided for @availableEquipment.
  ///
  /// In en, this message translates to:
  /// **'Available Equipment'**
  String get availableEquipment;

  /// No description provided for @marketAccess.
  ///
  /// In en, this message translates to:
  /// **'Market Access'**
  String get marketAccess;

  /// No description provided for @nearestMarket.
  ///
  /// In en, this message translates to:
  /// **'Nearest Market'**
  String get nearestMarket;

  /// No description provided for @distanceToMarketKm.
  ///
  /// In en, this message translates to:
  /// **'Distance to Market (km)'**
  String get distanceToMarketKm;

  /// No description provided for @hasTransport.
  ///
  /// In en, this message translates to:
  /// **'Has Transport'**
  String get hasTransport;

  /// No description provided for @saveProfile.
  ///
  /// In en, this message translates to:
  /// **'Save Profile'**
  String get saveProfile;

  /// No description provided for @weatherAdvisor.
  ///
  /// In en, this message translates to:
  /// **'Weather Advisor'**
  String get weatherAdvisor;

  /// No description provided for @currentWeather.
  ///
  /// In en, this message translates to:
  /// **'Current Weather'**
  String get currentWeather;

  /// No description provided for @humidity.
  ///
  /// In en, this message translates to:
  /// **'Humidity'**
  String get humidity;

  /// No description provided for @rain.
  ///
  /// In en, this message translates to:
  /// **'Rain'**
  String get rain;

  /// No description provided for @wind.
  ///
  /// In en, this message translates to:
  /// **'Wind'**
  String get wind;

  /// No description provided for @weatherAlerts.
  ///
  /// In en, this message translates to:
  /// **'Weather Alerts'**
  String get weatherAlerts;

  /// No description provided for @farmingAdvice.
  ///
  /// In en, this message translates to:
  /// **'Farming Advice'**
  String get farmingAdvice;

  /// No description provided for @sevenDayForecast.
  ///
  /// In en, this message translates to:
  /// **'7-Day Forecast'**
  String get sevenDayForecast;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @recordType.
  ///
  /// In en, this message translates to:
  /// **'Record Type'**
  String get recordType;

  /// No description provided for @crop.
  ///
  /// In en, this message translates to:
  /// **'Crop'**
  String get crop;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @amount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amount;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @quantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get quantity;

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notes;

  /// No description provided for @required.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get required;

  /// No description provided for @totalExpenses.
  ///
  /// In en, this message translates to:
  /// **'Total Expenses'**
  String get totalExpenses;

  /// No description provided for @totalIncome.
  ///
  /// In en, this message translates to:
  /// **'Total Income'**
  String get totalIncome;

  /// No description provided for @netProfit.
  ///
  /// In en, this message translates to:
  /// **'Net Profit'**
  String get netProfit;

  /// No description provided for @laborHours.
  ///
  /// In en, this message translates to:
  /// **'Labor Hours'**
  String get laborHours;

  /// No description provided for @incomeByMonth.
  ///
  /// In en, this message translates to:
  /// **'Income by Month'**
  String get incomeByMonth;

  /// No description provided for @harvestByCrop.
  ///
  /// In en, this message translates to:
  /// **'Harvest by Crop'**
  String get harvestByCrop;

  /// No description provided for @expensesByCategory.
  ///
  /// In en, this message translates to:
  /// **'Expenses by Category'**
  String get expensesByCategory;

  /// No description provided for @noDataForAnalytics.
  ///
  /// In en, this message translates to:
  /// **'No data for analytics'**
  String get noDataForAnalytics;

  /// No description provided for @knowledgeBase.
  ///
  /// In en, this message translates to:
  /// **'Knowledge Base'**
  String get knowledgeBase;

  /// No description provided for @searchArticles.
  ///
  /// In en, this message translates to:
  /// **'Search articles...'**
  String get searchArticles;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @noArticlesFound.
  ///
  /// In en, this message translates to:
  /// **'No articles found'**
  String get noArticlesFound;

  /// No description provided for @privacySettings.
  ///
  /// In en, this message translates to:
  /// **'Privacy & Data'**
  String get privacySettings;

  /// No description provided for @dataCollection.
  ///
  /// In en, this message translates to:
  /// **'Data Collection'**
  String get dataCollection;

  /// No description provided for @usageAnalytics.
  ///
  /// In en, this message translates to:
  /// **'Usage Analytics'**
  String get usageAnalytics;

  /// No description provided for @usageAnalyticsDesc.
  ///
  /// In en, this message translates to:
  /// **'Help improve the app with anonymous usage data'**
  String get usageAnalyticsDesc;

  /// No description provided for @locationAccess.
  ///
  /// In en, this message translates to:
  /// **'Location Access'**
  String get locationAccess;

  /// No description provided for @locationAccessDesc.
  ///
  /// In en, this message translates to:
  /// **'Used for weather and crop recommendations'**
  String get locationAccessDesc;

  /// No description provided for @dataSharing.
  ///
  /// In en, this message translates to:
  /// **'Data Sharing'**
  String get dataSharing;

  /// No description provided for @dataSharingDesc.
  ///
  /// In en, this message translates to:
  /// **'Share anonymized data for research'**
  String get dataSharingDesc;

  /// No description provided for @offlineMode.
  ///
  /// In en, this message translates to:
  /// **'Offline Mode'**
  String get offlineMode;

  /// No description provided for @offlineModeOnly.
  ///
  /// In en, this message translates to:
  /// **'Offline Mode Only'**
  String get offlineModeOnly;

  /// No description provided for @offlineModeOnlyDesc.
  ///
  /// In en, this message translates to:
  /// **'Never sync data to cloud'**
  String get offlineModeOnlyDesc;

  /// No description provided for @syncStatus.
  ///
  /// In en, this message translates to:
  /// **'Sync Status'**
  String get syncStatus;

  /// No description provided for @online.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get online;

  /// No description provided for @offline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get offline;

  /// No description provided for @dataManagement.
  ///
  /// In en, this message translates to:
  /// **'Data Management'**
  String get dataManagement;

  /// No description provided for @exportData.
  ///
  /// In en, this message translates to:
  /// **'Export My Data'**
  String get exportData;

  /// No description provided for @exportDataDesc.
  ///
  /// In en, this message translates to:
  /// **'Download all your farm data'**
  String get exportDataDesc;

  /// No description provided for @clearLocalData.
  ///
  /// In en, this message translates to:
  /// **'Clear Local Cache'**
  String get clearLocalData;

  /// No description provided for @clearLocalDataDesc.
  ///
  /// In en, this message translates to:
  /// **'Remove cached data from device'**
  String get clearLocalDataDesc;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete Account'**
  String get deleteAccount;

  /// No description provided for @deleteAccountDesc.
  ///
  /// In en, this message translates to:
  /// **'Permanently delete account and all data'**
  String get deleteAccountDesc;

  /// No description provided for @deleteAccountWarning.
  ///
  /// In en, this message translates to:
  /// **'This action cannot be undone!'**
  String get deleteAccountWarning;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @clearLocalDataConfirm.
  ///
  /// In en, this message translates to:
  /// **'This will clear all cached data. Continue?'**
  String get clearLocalDataConfirm;

  /// No description provided for @localDataCleared.
  ///
  /// In en, this message translates to:
  /// **'Local cache cleared'**
  String get localDataCleared;

  /// No description provided for @exportingData.
  ///
  /// In en, this message translates to:
  /// **'Exporting your data...'**
  String get exportingData;

  /// No description provided for @dataExported.
  ///
  /// In en, this message translates to:
  /// **'Data exported successfully'**
  String get dataExported;

  /// No description provided for @errorDeletingAccount.
  ///
  /// In en, this message translates to:
  /// **'Error deleting account'**
  String get errorDeletingAccount;

  /// No description provided for @consentInfo.
  ///
  /// In en, this message translates to:
  /// **'Data & Consent Information'**
  String get consentInfo;

  /// No description provided for @dataWeCollect.
  ///
  /// In en, this message translates to:
  /// **'Data We Collect'**
  String get dataWeCollect;

  /// No description provided for @profileInfo.
  ///
  /// In en, this message translates to:
  /// **'Profile information'**
  String get profileInfo;

  /// No description provided for @locationData.
  ///
  /// In en, this message translates to:
  /// **'Location data'**
  String get locationData;

  /// No description provided for @farmData.
  ///
  /// In en, this message translates to:
  /// **'Farm and crop data'**
  String get farmData;

  /// No description provided for @usageData.
  ///
  /// In en, this message translates to:
  /// **'App usage data'**
  String get usageData;

  /// No description provided for @howWeUseData.
  ///
  /// In en, this message translates to:
  /// **'How We Use Your Data'**
  String get howWeUseData;

  /// No description provided for @dataUsageDesc.
  ///
  /// In en, this message translates to:
  /// **'We use your data to provide personalized crop recommendations, weather alerts, and improve our AI models. Your data is stored securely and never sold to third parties.'**
  String get dataUsageDesc;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @termsOfService.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get termsOfService;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @diseaseDetails.
  ///
  /// In en, this message translates to:
  /// **'Disease Details'**
  String get diseaseDetails;

  /// No description provided for @confidence.
  ///
  /// In en, this message translates to:
  /// **'Confidence'**
  String get confidence;

  /// No description provided for @high.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get high;

  /// No description provided for @medium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get medium;

  /// No description provided for @low.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get low;

  /// No description provided for @unknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get unknown;

  /// No description provided for @shareResults.
  ///
  /// In en, this message translates to:
  /// **'Share Results'**
  String get shareResults;

  /// No description provided for @saveToHistory.
  ///
  /// In en, this message translates to:
  /// **'Save to History'**
  String get saveToHistory;

  /// No description provided for @detectionHistory.
  ///
  /// In en, this message translates to:
  /// **'Detection History'**
  String get detectionHistory;

  /// No description provided for @noHistoryYet.
  ///
  /// In en, this message translates to:
  /// **'No detection history yet'**
  String get noHistoryYet;

  /// No description provided for @clearHistory.
  ///
  /// In en, this message translates to:
  /// **'Clear History'**
  String get clearHistory;

  /// No description provided for @deleteEntry.
  ///
  /// In en, this message translates to:
  /// **'Delete Entry'**
  String get deleteEntry;

  /// No description provided for @healthy.
  ///
  /// In en, this message translates to:
  /// **'Healthy'**
  String get healthy;

  /// No description provided for @diseased.
  ///
  /// In en, this message translates to:
  /// **'Diseased'**
  String get diseased;

  /// No description provided for @analysisComplete.
  ///
  /// In en, this message translates to:
  /// **'Analysis Complete'**
  String get analysisComplete;

  /// No description provided for @selectImageFirst.
  ///
  /// In en, this message translates to:
  /// **'Please select an image first'**
  String get selectImageFirst;

  /// No description provided for @modelNotInitialized.
  ///
  /// In en, this message translates to:
  /// **'Model not initialized. Check your API key.'**
  String get modelNotInitialized;

  /// No description provided for @analyzing.
  ///
  /// In en, this message translates to:
  /// **'Analyzing...'**
  String get analyzing;

  /// No description provided for @retryAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Retry Analysis'**
  String get retryAnalysis;

  /// No description provided for @viewDetails.
  ///
  /// In en, this message translates to:
  /// **'View Details'**
  String get viewDetails;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @gallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get gallery;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take Photo'**
  String get takePhoto;

  /// No description provided for @chooseSource.
  ///
  /// In en, this message translates to:
  /// **'Choose Image Source'**
  String get chooseSource;

  /// No description provided for @recentDetections.
  ///
  /// In en, this message translates to:
  /// **'Recent Detections'**
  String get recentDetections;

  /// No description provided for @noDiseasesFound.
  ///
  /// In en, this message translates to:
  /// **'No diseases detected'**
  String get noDiseasesFound;

  /// No description provided for @plantHealthy.
  ///
  /// In en, this message translates to:
  /// **'Your plant appears healthy!'**
  String get plantHealthy;

  /// No description provided for @tapToAnalyze.
  ///
  /// In en, this message translates to:
  /// **'Tap Detect to analyze'**
  String get tapToAnalyze;

  /// No description provided for @resultsSaved.
  ///
  /// In en, this message translates to:
  /// **'Results saved to history'**
  String get resultsSaved;

  /// No description provided for @historyCleared.
  ///
  /// In en, this message translates to:
  /// **'History cleared'**
  String get historyCleared;

  /// No description provided for @timeline.
  ///
  /// In en, this message translates to:
  /// **'Timeline'**
  String get timeline;

  /// No description provided for @progress.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get progress;

  /// No description provided for @overview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get overview;

  /// No description provided for @currentWeek.
  ///
  /// In en, this message translates to:
  /// **'Current Week'**
  String get currentWeek;

  /// No description provided for @upcomingTasks.
  ///
  /// In en, this message translates to:
  /// **'Upcoming Tasks'**
  String get upcomingTasks;

  /// No description provided for @completedTasks.
  ///
  /// In en, this message translates to:
  /// **'Completed Tasks'**
  String get completedTasks;

  /// No description provided for @pendingTasks.
  ///
  /// In en, this message translates to:
  /// **'Pending Tasks'**
  String get pendingTasks;

  /// No description provided for @markComplete.
  ///
  /// In en, this message translates to:
  /// **'Mark Complete'**
  String get markComplete;

  /// No description provided for @taskDetails.
  ///
  /// In en, this message translates to:
  /// **'Task Details'**
  String get taskDetails;

  /// No description provided for @startDate.
  ///
  /// In en, this message translates to:
  /// **'Start Date'**
  String get startDate;

  /// No description provided for @endDate.
  ///
  /// In en, this message translates to:
  /// **'End Date'**
  String get endDate;

  /// No description provided for @plantingProgress.
  ///
  /// In en, this message translates to:
  /// **'Planting Progress'**
  String get plantingProgress;

  /// No description provided for @weekProgress.
  ///
  /// In en, this message translates to:
  /// **'Week Progress'**
  String get weekProgress;

  /// No description provided for @noTasksYet.
  ///
  /// In en, this message translates to:
  /// **'No tasks yet'**
  String get noTasksYet;

  /// No description provided for @generatePlan.
  ///
  /// In en, this message translates to:
  /// **'Generate Plan'**
  String get generatePlan;

  /// No description provided for @regeneratePlan.
  ///
  /// In en, this message translates to:
  /// **'Regenerate Plan'**
  String get regeneratePlan;

  /// No description provided for @savePlan.
  ///
  /// In en, this message translates to:
  /// **'Save Plan'**
  String get savePlan;

  /// No description provided for @planSaved.
  ///
  /// In en, this message translates to:
  /// **'Plan saved successfully!'**
  String get planSaved;

  /// No description provided for @viewCalendar.
  ///
  /// In en, this message translates to:
  /// **'View Calendar'**
  String get viewCalendar;

  /// No description provided for @weekOf.
  ///
  /// In en, this message translates to:
  /// **'Week of'**
  String get weekOf;

  /// No description provided for @tasksForWeek.
  ///
  /// In en, this message translates to:
  /// **'Tasks for Week'**
  String get tasksForWeek;

  /// No description provided for @cropCalendar.
  ///
  /// In en, this message translates to:
  /// **'Crop Calendar'**
  String get cropCalendar;

  /// No description provided for @farmingStage.
  ///
  /// In en, this message translates to:
  /// **'Farming Stage'**
  String get farmingStage;

  /// No description provided for @estimatedDuration.
  ///
  /// In en, this message translates to:
  /// **'Estimated Duration'**
  String get estimatedDuration;

  /// No description provided for @weeks.
  ///
  /// In en, this message translates to:
  /// **'weeks'**
  String get weeks;

  /// No description provided for @ready.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get ready;

  /// No description provided for @inProgress.
  ///
  /// In en, this message translates to:
  /// **'In Progress'**
  String get inProgress;

  /// No description provided for @completed.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get completed;

  /// No description provided for @notStarted.
  ///
  /// In en, this message translates to:
  /// **'Not Started'**
  String get notStarted;

  /// No description provided for @noUpcomingEvents.
  ///
  /// In en, this message translates to:
  /// **'No upcoming events'**
  String get noUpcomingEvents;

  /// No description provided for @tapToManageTasks.
  ///
  /// In en, this message translates to:
  /// **'Tap to manage tasks'**
  String get tapToManageTasks;

  /// No description provided for @weatherForecast.
  ///
  /// In en, this message translates to:
  /// **'Weather Forecast'**
  String get weatherForecast;

  /// No description provided for @farmingTips.
  ///
  /// In en, this message translates to:
  /// **'Farming Tips'**
  String get farmingTips;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @profileSetupFailed.
  ///
  /// In en, this message translates to:
  /// **'Profile setup failed.'**
  String get profileSetupFailed;

  /// No description provided for @joinGreenPlan.
  ///
  /// In en, this message translates to:
  /// **'Join GreenPlan and plan your growing season with ease.'**
  String get joinGreenPlan;

  /// No description provided for @mapYourField.
  ///
  /// In en, this message translates to:
  /// **'Map Your Field'**
  String get mapYourField;

  /// No description provided for @saveField.
  ///
  /// In en, this message translates to:
  /// **'Save Field'**
  String get saveField;

  /// No description provided for @yieldPrediction.
  ///
  /// In en, this message translates to:
  /// **'Yield Prediction'**
  String get yieldPrediction;

  /// No description provided for @predictedYield.
  ///
  /// In en, this message translates to:
  /// **'Predicted Yield'**
  String get predictedYield;

  /// No description provided for @deletingAccount.
  ///
  /// In en, this message translates to:
  /// **'Deleting account...'**
  String get deletingAccount;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @phoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phoneLabel;

  /// No description provided for @countryLabel.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get countryLabel;

  /// No description provided for @profileSetupRequiredToEdit.
  ///
  /// In en, this message translates to:
  /// **'Personal profile setup is required before editing.'**
  String get profileSetupRequiredToEdit;

  /// No description provided for @profileSaveError.
  ///
  /// In en, this message translates to:
  /// **'Could not save your profile. Check your connection and try again.'**
  String get profileSaveError;

  /// No description provided for @innovateAgriculture.
  ///
  /// In en, this message translates to:
  /// **'Let\'\'s Innovate Our Agriculture!'**
  String get innovateAgriculture;

  /// No description provided for @modernFarmingDescription.
  ///
  /// In en, this message translates to:
  /// **'Embrace modern farming techniques and improve productivity.'**
  String get modernFarmingDescription;

  /// No description provided for @detailedInfo.
  ///
  /// In en, this message translates to:
  /// **'Detailed Info'**
  String get detailedInfo;

  /// No description provided for @precisionFarmingBenefits.
  ///
  /// In en, this message translates to:
  /// **'Discover the benefits of precision farming, crop rotation, and sustainable practices for better yields.'**
  String get precisionFarmingBenefits;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @unableToLoadCrops.
  ///
  /// In en, this message translates to:
  /// **'Unable to load crops'**
  String get unableToLoadCrops;

  /// No description provided for @checkConnectionRetry.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get checkConnectionRetry;

  /// No description provided for @createFirstCropPlan.
  ///
  /// In en, this message translates to:
  /// **'Start by creating your first crop plan'**
  String get createFirstCropPlan;

  /// No description provided for @onboardingCropPlanning.
  ///
  /// In en, this message translates to:
  /// **'Smart Crop Planning'**
  String get onboardingCropPlanning;

  /// No description provided for @onboardingCropPlanningDesc.
  ///
  /// In en, this message translates to:
  /// **'Get AI-powered crop recommendations based on your location, soil type, and weather conditions in Sri Lanka.'**
  String get onboardingCropPlanningDesc;

  /// No description provided for @onboardingDiseaseDetection.
  ///
  /// In en, this message translates to:
  /// **'Disease Detection'**
  String get onboardingDiseaseDetection;

  /// No description provided for @onboardingDiseaseDetectionDesc.
  ///
  /// In en, this message translates to:
  /// **'Take a photo of your crops and instantly identify diseases with treatment recommendations.'**
  String get onboardingDiseaseDetectionDesc;

  /// No description provided for @onboardingMarketPrices.
  ///
  /// In en, this message translates to:
  /// **'Market Prices'**
  String get onboardingMarketPrices;

  /// No description provided for @onboardingMarketPricesDesc.
  ///
  /// In en, this message translates to:
  /// **'Track real-time market prices for Teff, Wheat, Coffee, and more. Know the best time to sell.'**
  String get onboardingMarketPricesDesc;

  /// No description provided for @onboardingWeatherAlerts.
  ///
  /// In en, this message translates to:
  /// **'Weather Alerts'**
  String get onboardingWeatherAlerts;

  /// No description provided for @onboardingWeatherAlertsDesc.
  ///
  /// In en, this message translates to:
  /// **'Get weather forecasts and farming advice. Protect your crops from extreme weather.'**
  String get onboardingWeatherAlertsDesc;

  /// No description provided for @onboardingWorksOffline.
  ///
  /// In en, this message translates to:
  /// **'Works Offline'**
  String get onboardingWorksOffline;

  /// No description provided for @onboardingWorksOfflineDesc.
  ///
  /// In en, this message translates to:
  /// **'Access your farm data even without internet. Sync automatically when connected.'**
  String get onboardingWorksOfflineDesc;

  /// No description provided for @appVersionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'GreenPlan'**
  String get appVersionSubtitle;

  /// No description provided for @registrationProfileIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Your account was created, but profile setup could not finish.'**
  String get registrationProfileIncomplete;

  /// No description provided for @retryProfileSetupMessage.
  ///
  /// In en, this message translates to:
  /// **'Profile setup still could not finish. Check your connection and retry.'**
  String get retryProfileSetupMessage;

  /// No description provided for @startFarmingJourney.
  ///
  /// In en, this message translates to:
  /// **'Start your farming journey'**
  String get startFarmingJourney;

  /// No description provided for @trackCropProgress.
  ///
  /// In en, this message translates to:
  /// **'Track your crop progress'**
  String get trackCropProgress;

  /// No description provided for @upcomingFarmingActivities.
  ///
  /// In en, this message translates to:
  /// **'Upcoming farming activities'**
  String get upcomingFarmingActivities;

  /// No description provided for @aiPowered.
  ///
  /// In en, this message translates to:
  /// **'AI-Powered'**
  String get aiPowered;

  /// No description provided for @detectDisease.
  ///
  /// In en, this message translates to:
  /// **'Detect Disease'**
  String get detectDisease;

  /// No description provided for @scanLeaves.
  ///
  /// In en, this message translates to:
  /// **'Scan Leaves'**
  String get scanLeaves;

  /// No description provided for @aiCropDoctor.
  ///
  /// In en, this message translates to:
  /// **'AI Crop Doctor'**
  String get aiCropDoctor;

  /// No description provided for @fieldMapping.
  ///
  /// In en, this message translates to:
  /// **'Field Mapping'**
  String get fieldMapping;

  /// No description provided for @aiPoweredGuidance.
  ///
  /// In en, this message translates to:
  /// **'AI-Powered Guidance'**
  String get aiPoweredGuidance;

  /// No description provided for @scanPlantLeaves.
  ///
  /// In en, this message translates to:
  /// **'Scan Plant Leaves'**
  String get scanPlantLeaves;

  /// No description provided for @developmentStages.
  ///
  /// In en, this message translates to:
  /// **'Development Stages'**
  String get developmentStages;

  /// No description provided for @complete.
  ///
  /// In en, this message translates to:
  /// **'Complete'**
  String get complete;

  /// No description provided for @currentProgress.
  ///
  /// In en, this message translates to:
  /// **'Current Progress'**
  String get currentProgress;

  /// No description provided for @currentWeekLabel.
  ///
  /// In en, this message translates to:
  /// **'Current Week'**
  String get currentWeekLabel;

  /// No description provided for @weeksRemaining.
  ///
  /// In en, this message translates to:
  /// **'Weeks Remaining'**
  String get weeksRemaining;

  /// No description provided for @weekNumber.
  ///
  /// In en, this message translates to:
  /// **'Week {n}'**
  String weekNumber(String n);

  /// No description provided for @taskCount.
  ///
  /// In en, this message translates to:
  /// **'{n} tasks'**
  String taskCount(String n);

  /// No description provided for @daysCount.
  ///
  /// In en, this message translates to:
  /// **'{n} days'**
  String daysCount(String n);

  /// No description provided for @progressLabel.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get progressLabel;

  /// No description provided for @errorLoadingEvents.
  ///
  /// In en, this message translates to:
  /// **'Error loading events'**
  String get errorLoadingEvents;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @completeAll.
  ///
  /// In en, this message translates to:
  /// **'Complete All'**
  String get completeAll;

  /// No description provided for @quickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick Actions'**
  String get quickActions;

  /// No description provided for @weeksPlanned.
  ///
  /// In en, this message translates to:
  /// **'{n} weeks planned'**
  String weeksPlanned(String n);

  /// No description provided for @weatherDataUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Weather data unavailable'**
  String get weatherDataUnavailable;

  /// No description provided for @tasksForThisWeek.
  ///
  /// In en, this message translates to:
  /// **'Tasks for This Week'**
  String get tasksForThisWeek;

  /// No description provided for @completedOfTotal.
  ///
  /// In en, this message translates to:
  /// **'{a} of {b} completed'**
  String completedOfTotal(String a, String b);

  /// No description provided for @processingRequest.
  ///
  /// In en, this message translates to:
  /// **'We are processing your request...'**
  String get processingRequest;

  /// No description provided for @getCropRecommendations.
  ///
  /// In en, this message translates to:
  /// **'Get Crop Recommendations'**
  String get getCropRecommendations;

  /// No description provided for @poweredByAiGps.
  ///
  /// In en, this message translates to:
  /// **'Powered by AI & GPS'**
  String get poweredByAiGps;

  /// No description provided for @selectMappedFieldHelp.
  ///
  /// In en, this message translates to:
  /// **'Select a mapped field for more accurate recommendations, or use your current GPS location.'**
  String get selectMappedFieldHelp;

  /// No description provided for @selectFieldOptional.
  ///
  /// In en, this message translates to:
  /// **'Select a Field (Optional)'**
  String get selectFieldOptional;

  /// No description provided for @noFieldsMapped.
  ///
  /// In en, this message translates to:
  /// **'No fields mapped yet'**
  String get noFieldsMapped;

  /// No description provided for @mapFieldsHelp.
  ///
  /// In en, this message translates to:
  /// **'Map your fields in Field Mapping for better recommendations'**
  String get mapFieldsHelp;

  /// No description provided for @useCurrentGps.
  ///
  /// In en, this message translates to:
  /// **'Use Current GPS Location'**
  String get useCurrentGps;

  /// No description provided for @currentLocationRecommendations.
  ///
  /// In en, this message translates to:
  /// **'Get recommendations based on your current location'**
  String get currentLocationRecommendations;

  /// No description provided for @getAiRecommendations.
  ///
  /// In en, this message translates to:
  /// **'Get AI Recommendations'**
  String get getAiRecommendations;

  /// No description provided for @hectaresAbbrev.
  ///
  /// In en, this message translates to:
  /// **'{n} ha'**
  String hectaresAbbrev(String n);

  /// No description provided for @recommendationsFor.
  ///
  /// In en, this message translates to:
  /// **'Recommendations for: {field}'**
  String recommendationsFor(String field);

  /// No description provided for @addPhotoDiagnosis.
  ///
  /// In en, this message translates to:
  /// **'Add Photo for Diagnosis'**
  String get addPhotoDiagnosis;

  /// No description provided for @closeupPhotoGuidance.
  ///
  /// In en, this message translates to:
  /// **'Take a close-up photo of the affected plant part'**
  String get closeupPhotoGuidance;

  /// No description provided for @aiCropDoctorTitle.
  ///
  /// In en, this message translates to:
  /// **'Dr. Gebere - AI Crop Doctor'**
  String get aiCropDoctorTitle;

  /// No description provided for @tipsBetterResults.
  ///
  /// In en, this message translates to:
  /// **'Tips for Better Results'**
  String get tipsBetterResults;

  /// No description provided for @gotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it!'**
  String get gotIt;

  /// No description provided for @myFields.
  ///
  /// In en, this message translates to:
  /// **'My Fields'**
  String get myFields;

  /// No description provided for @currentLocation.
  ///
  /// In en, this message translates to:
  /// **'Current Location'**
  String get currentLocation;

  /// No description provided for @fetchingLocation.
  ///
  /// In en, this message translates to:
  /// **'Fetching location...'**
  String get fetchingLocation;

  /// No description provided for @altitudeMeters.
  ///
  /// In en, this message translates to:
  /// **'Altitude: {n} m'**
  String altitudeMeters(String n);

  /// No description provided for @mapFieldGuidance.
  ///
  /// In en, this message translates to:
  /// **'Walk around your field boundaries and mark corner points to calculate the exact area'**
  String get mapFieldGuidance;

  /// No description provided for @startMapping.
  ///
  /// In en, this message translates to:
  /// **'Start Mapping'**
  String get startMapping;

  /// No description provided for @fieldDetails.
  ///
  /// In en, this message translates to:
  /// **'Field Details'**
  String get fieldDetails;

  /// No description provided for @boundaryPoints.
  ///
  /// In en, this message translates to:
  /// **'Boundary Points'**
  String get boundaryPoints;

  /// No description provided for @pointNumber.
  ///
  /// In en, this message translates to:
  /// **'P{n}'**
  String pointNumber(String n);

  /// No description provided for @addPoint.
  ///
  /// In en, this message translates to:
  /// **'Add Point'**
  String get addPoint;

  /// No description provided for @noCropPlanPrediction.
  ///
  /// In en, this message translates to:
  /// **'No crops found. Create a crop plan first.'**
  String get noCropPlanPrediction;

  /// No description provided for @predictionConfidence.
  ///
  /// In en, this message translates to:
  /// **'Prediction Confidence'**
  String get predictionConfidence;

  /// No description provided for @quality.
  ///
  /// In en, this message translates to:
  /// **'Quality'**
  String get quality;

  /// No description provided for @optimalHarvest.
  ///
  /// In en, this message translates to:
  /// **'Optimal Harvest'**
  String get optimalHarvest;

  /// No description provided for @predictionHistory.
  ///
  /// In en, this message translates to:
  /// **'Prediction History'**
  String get predictionHistory;

  /// No description provided for @pastPredictionsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your past predictions will appear here'**
  String get pastPredictionsEmpty;

  /// No description provided for @customizeExperience.
  ///
  /// In en, this message translates to:
  /// **'Customize your experience'**
  String get customizeExperience;

  /// No description provided for @active.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get active;

  /// No description provided for @cropPriceHistory.
  ///
  /// In en, this message translates to:
  /// **'{crop} {history}'**
  String cropPriceHistory(String crop, String history);

  /// No description provided for @quickActionsHeading.
  ///
  /// In en, this message translates to:
  /// **'Quick Actions'**
  String get quickActionsHeading;

  /// No description provided for @tipPhotoCloseup.
  ///
  /// In en, this message translates to:
  /// **'For photos, take close-up shots of affected areas'**
  String get tipPhotoCloseup;

  /// No description provided for @tipMentionLocationWeather.
  ///
  /// In en, this message translates to:
  /// **'Mention your location and current weather'**
  String get tipMentionLocationWeather;

  /// No description provided for @tipProblemStarted.
  ///
  /// In en, this message translates to:
  /// **'Tell me when the problem started'**
  String get tipProblemStarted;

  /// No description provided for @tipCropStage.
  ///
  /// In en, this message translates to:
  /// **'Specify the crop type and growth stage'**
  String get tipCropStage;

  /// No description provided for @tipTreatmentsTried.
  ///
  /// In en, this message translates to:
  /// **'List any treatments you\'\'ve already tried'**
  String get tipTreatmentsTried;

  /// No description provided for @tipWidespread.
  ///
  /// In en, this message translates to:
  /// **'Describe if the problem is widespread or localized'**
  String get tipWidespread;

  /// No description provided for @unnamedField.
  ///
  /// In en, this message translates to:
  /// **'Unnamed Field'**
  String get unnamedField;

  /// No description provided for @pointsCount.
  ///
  /// In en, this message translates to:
  /// **'{n} points'**
  String pointsCount(String n);

  /// No description provided for @areaHectares.
  ///
  /// In en, this message translates to:
  /// **'{n} ha'**
  String areaHectares(String n);

  /// No description provided for @areaAcres.
  ///
  /// In en, this message translates to:
  /// **'{n} acres'**
  String areaAcres(String n);

  /// No description provided for @sellRecommendationFor.
  ///
  /// In en, this message translates to:
  /// **'{label}: {crop}'**
  String sellRecommendationFor(String label, String crop);

  /// No description provided for @predictTab.
  ///
  /// In en, this message translates to:
  /// **'Predict'**
  String get predictTab;

  /// No description provided for @analyticsTab.
  ///
  /// In en, this message translates to:
  /// **'Analytics'**
  String get analyticsTab;

  /// No description provided for @historyTab.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get historyTab;

  /// No description provided for @generatePrediction.
  ///
  /// In en, this message translates to:
  /// **'Generate Prediction'**
  String get generatePrediction;

  /// No description provided for @marketValue.
  ///
  /// In en, this message translates to:
  /// **'Market Value'**
  String get marketValue;

  /// No description provided for @cropFallback.
  ///
  /// In en, this message translates to:
  /// **'Crop'**
  String get cropFallback;

  /// No description provided for @yieldKgRange.
  ///
  /// In en, this message translates to:
  /// **'{min} - {max} kg'**
  String yieldKgRange(String min, String max);

  /// No description provided for @daysUntil.
  ///
  /// In en, this message translates to:
  /// **'In {n} days'**
  String daysUntil(String n);

  /// No description provided for @current.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get current;

  /// No description provided for @ofTotal.
  ///
  /// In en, this message translates to:
  /// **'{a} of {b}'**
  String ofTotal(String a, String b);

  /// No description provided for @activeCrops.
  ///
  /// In en, this message translates to:
  /// **'Active crops'**
  String get activeCrops;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @addRecord.
  ///
  /// In en, this message translates to:
  /// **'Add Record'**
  String get addRecord;

  /// No description provided for @aiDoctor.
  ///
  /// In en, this message translates to:
  /// **'AI Doctor'**
  String get aiDoctor;

  /// No description provided for @analytics.
  ///
  /// In en, this message translates to:
  /// **'Analytics'**
  String get analytics;

  /// No description provided for @cropLabel.
  ///
  /// In en, this message translates to:
  /// **'Crop'**
  String get cropLabel;

  /// No description provided for @cropsNav.
  ///
  /// In en, this message translates to:
  /// **'Crops'**
  String get cropsNav;

  /// No description provided for @dashboardError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong.'**
  String get dashboardError;

  /// No description provided for @dashboardLoadError.
  ///
  /// In en, this message translates to:
  /// **'Unable to load the dashboard.'**
  String get dashboardLoadError;

  /// No description provided for @farmRecords.
  ///
  /// In en, this message translates to:
  /// **'Greenhouse Records'**
  String get farmRecords;

  /// No description provided for @farmer.
  ///
  /// In en, this message translates to:
  /// **'Farmer'**
  String get farmer;

  /// No description provided for @fieldMap.
  ///
  /// In en, this message translates to:
  /// **'Field Map'**
  String get fieldMap;

  /// No description provided for @greetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get greetingAfternoon;

  /// No description provided for @greetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get greetingEvening;

  /// No description provided for @greetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get greetingMorning;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @knowledge.
  ///
  /// In en, this message translates to:
  /// **'Knowledge'**
  String get knowledge;

  /// No description provided for @noRecords.
  ///
  /// In en, this message translates to:
  /// **'No records yet'**
  String get noRecords;

  /// No description provided for @prices.
  ///
  /// In en, this message translates to:
  /// **'Prices'**
  String get prices;

  /// No description provided for @profileNav.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileNav;

  /// No description provided for @records.
  ///
  /// In en, this message translates to:
  /// **'Records'**
  String get records;

  /// No description provided for @scanDisease.
  ///
  /// In en, this message translates to:
  /// **'Scan Disease'**
  String get scanDisease;

  /// No description provided for @startFirstCropPlan.
  ///
  /// In en, this message translates to:
  /// **'Start your first crop plan'**
  String get startFirstCropPlan;

  /// No description provided for @summary.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get summary;

  /// No description provided for @tapToAddRecord.
  ///
  /// In en, this message translates to:
  /// **'Tap + to add your first record'**
  String get tapToAddRecord;

  /// No description provided for @totalTasks.
  ///
  /// In en, this message translates to:
  /// **'Total tasks'**
  String get totalTasks;

  /// No description provided for @verifyPhone.
  ///
  /// In en, this message translates to:
  /// **'Verify phone'**
  String get verifyPhone;

  /// No description provided for @weather.
  ///
  /// In en, this message translates to:
  /// **'Weather'**
  String get weather;

  /// No description provided for @profileProvince.
  ///
  /// In en, this message translates to:
  /// **'Province'**
  String get profileProvince;

  /// No description provided for @profileDistrict.
  ///
  /// In en, this message translates to:
  /// **'District'**
  String get profileDistrict;

  /// No description provided for @profileCity.
  ///
  /// In en, this message translates to:
  /// **'City or town'**
  String get profileCity;

  /// No description provided for @profileAddress.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get profileAddress;

  /// No description provided for @profileOptional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get profileOptional;

  /// No description provided for @profileLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get profileLocation;

  /// No description provided for @profileAccountDetails.
  ///
  /// In en, this message translates to:
  /// **'Account details'**
  String get profileAccountDetails;

  /// No description provided for @profileActions.
  ///
  /// In en, this message translates to:
  /// **'Account actions'**
  String get profileActions;

  /// No description provided for @profileSignedOut.
  ///
  /// In en, this message translates to:
  /// **'Sign in to view your profile.'**
  String get profileSignedOut;

  /// No description provided for @recordsAdd.
  ///
  /// In en, this message translates to:
  /// **'Add Record'**
  String get recordsAdd;

  /// No description provided for @recordsEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get recordsEdit;

  /// No description provided for @recordsDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get recordsDelete;

  /// No description provided for @recordsDetails.
  ///
  /// In en, this message translates to:
  /// **'Record Details'**
  String get recordsDetails;

  /// No description provided for @recordsAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get recordsAll;

  /// No description provided for @recordsAllGreenhouses.
  ///
  /// In en, this message translates to:
  /// **'All greenhouses'**
  String get recordsAllGreenhouses;

  /// No description provided for @recordsSearch.
  ///
  /// In en, this message translates to:
  /// **'Search records'**
  String get recordsSearch;

  /// No description provided for @recordsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No matching greenhouse records.'**
  String get recordsEmpty;

  /// No description provided for @recordsRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get recordsRetry;

  /// No description provided for @recordsSave.
  ///
  /// In en, this message translates to:
  /// **'Save Record'**
  String get recordsSave;

  /// No description provided for @recordsDate.
  ///
  /// In en, this message translates to:
  /// **'Record date'**
  String get recordsDate;

  /// No description provided for @recordsTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get recordsTitle;

  /// No description provided for @recordsGreenhouse.
  ///
  /// In en, this message translates to:
  /// **'Greenhouse'**
  String get recordsGreenhouse;

  /// No description provided for @recordsNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get recordsNotes;

  /// No description provided for @recordsDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete record?'**
  String get recordsDeleteTitle;

  /// No description provided for @recordsDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'This cannot be undone.'**
  String get recordsDeleteBody;

  /// No description provided for @fertilizerStageSeedling.
  ///
  /// In en, this message translates to:
  /// **'Seedling'**
  String get fertilizerStageSeedling;

  /// No description provided for @fertilizerStageVegetative.
  ///
  /// In en, this message translates to:
  /// **'Vegetative'**
  String get fertilizerStageVegetative;

  /// No description provided for @fertilizerStageFlowering.
  ///
  /// In en, this message translates to:
  /// **'Flowering'**
  String get fertilizerStageFlowering;

  /// No description provided for @fertilizerStageFruiting.
  ///
  /// In en, this message translates to:
  /// **'Fruiting'**
  String get fertilizerStageFruiting;

  /// No description provided for @fertilizerStageTimeline.
  ///
  /// In en, this message translates to:
  /// **'Growth-stage timeline'**
  String get fertilizerStageTimeline;

  /// No description provided for @fertilizerStageEstimateNote.
  ///
  /// In en, this message translates to:
  /// **'Illustrative stage estimate only; actual crop timing varies.'**
  String get fertilizerStageEstimateNote;

  /// No description provided for @fertilizerStagePrePlanting.
  ///
  /// In en, this message translates to:
  /// **'The crop cycle has not started yet.'**
  String get fertilizerStagePrePlanting;

  /// No description provided for @fertilizerStageDayCount.
  ///
  /// In en, this message translates to:
  /// **'Day {day} of {total}'**
  String fertilizerStageDayCount(String day, String total);

  /// No description provided for @fertilizerStageDaysRange.
  ///
  /// In en, this message translates to:
  /// **'Days {start}-{end}'**
  String fertilizerStageDaysRange(String start, String end);

  /// No description provided for @fertilizerWeeklyPlan.
  ///
  /// In en, this message translates to:
  /// **'Weekly feeding plan'**
  String get fertilizerWeeklyPlan;

  /// No description provided for @fertilizerSampleRecommendation.
  ///
  /// In en, this message translates to:
  /// **'Sample recommendation'**
  String get fertilizerSampleRecommendation;

  /// No description provided for @fertilizerSampleDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Illustrative values only, not crop-specific advice. Follow the product label and local agronomic guidance.'**
  String get fertilizerSampleDisclaimer;

  /// No description provided for @fertilizerSampleRateLabel.
  ///
  /// In en, this message translates to:
  /// **'Sample rate'**
  String get fertilizerSampleRateLabel;

  /// No description provided for @fertilizerSampleProductLabel.
  ///
  /// In en, this message translates to:
  /// **'Sample product'**
  String get fertilizerSampleProductLabel;

  /// No description provided for @fertilizerSampleVolumeLabel.
  ///
  /// In en, this message translates to:
  /// **'Sample water per plant'**
  String get fertilizerSampleVolumeLabel;

  /// No description provided for @fertilizerSampleDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Sample review date'**
  String get fertilizerSampleDateLabel;

  /// No description provided for @fertilizerSampleReason.
  ///
  /// In en, this message translates to:
  /// **'Example for planning only; confirm the product and rate for this crop.'**
  String get fertilizerSampleReason;

  /// No description provided for @fertilizerNoStageData.
  ///
  /// In en, this message translates to:
  /// **'Growth-stage estimates are available for active Designer crop plans.'**
  String get fertilizerNoStageData;

  /// No description provided for @fertilizerMixingTimer.
  ///
  /// In en, this message translates to:
  /// **'Guided mixing timer'**
  String get fertilizerMixingTimer;

  /// No description provided for @fertilizerTimerInstructions.
  ///
  /// In en, this message translates to:
  /// **'Set the duration from the product label. This timer does not apply the mix or update stock or feeding records.'**
  String get fertilizerTimerInstructions;

  /// No description provided for @fertilizerTimerDurationLabel.
  ///
  /// In en, this message translates to:
  /// **'Label time per batch (seconds)'**
  String get fertilizerTimerDurationLabel;

  /// No description provided for @fertilizerTimerDurationHelp.
  ///
  /// In en, this message translates to:
  /// **'Use the product-label duration for each batch.'**
  String get fertilizerTimerDurationHelp;

  /// No description provided for @fertilizerChecklistTimerDescription.
  ///
  /// In en, this message translates to:
  /// **'Set a per-batch timer using the product label, or check each preparation step manually.'**
  String get fertilizerChecklistTimerDescription;

  /// No description provided for @fertilizerTimerInvalidDuration.
  ///
  /// In en, this message translates to:
  /// **'Enter a whole number from 1 to 86400 seconds.'**
  String get fertilizerTimerInvalidDuration;

  /// No description provided for @fertilizerTimerBatch.
  ///
  /// In en, this message translates to:
  /// **'Batch {n}'**
  String fertilizerTimerBatch(String n);

  /// No description provided for @fertilizerTimerWaterAmount.
  ///
  /// In en, this message translates to:
  /// **'Water'**
  String get fertilizerTimerWaterAmount;

  /// No description provided for @fertilizerTimerFertilizerAmount.
  ///
  /// In en, this message translates to:
  /// **'Fertilizer'**
  String get fertilizerTimerFertilizerAmount;

  /// No description provided for @fertilizerTimerStart.
  ///
  /// In en, this message translates to:
  /// **'Start timer'**
  String get fertilizerTimerStart;

  /// No description provided for @fertilizerTimerPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get fertilizerTimerPause;

  /// No description provided for @fertilizerTimerResume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get fertilizerTimerResume;

  /// No description provided for @fertilizerTimerSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip step'**
  String get fertilizerTimerSkip;

  /// No description provided for @fertilizerTimerNext.
  ///
  /// In en, this message translates to:
  /// **'Next step'**
  String get fertilizerTimerNext;

  /// No description provided for @fertilizerTimerUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming step'**
  String get fertilizerTimerUpcoming;

  /// No description provided for @fertilizerTimerProgress.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total}'**
  String fertilizerTimerProgress(String step, String total);

  /// No description provided for @fertilizerTimerElapsed.
  ///
  /// In en, this message translates to:
  /// **'Time complete'**
  String get fertilizerTimerElapsed;

  /// No description provided for @fertilizerTimerFinishTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm mixing steps are complete?'**
  String get fertilizerTimerFinishTitle;

  /// No description provided for @fertilizerTimerFinishBody.
  ///
  /// In en, this message translates to:
  /// **'This closes the timer only. No application, stock, or feeding record is saved.'**
  String get fertilizerTimerFinishBody;

  /// No description provided for @fertilizerTimerDone.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get fertilizerTimerDone;

  /// No description provided for @fertilizerInventoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Fertilizer inventory'**
  String get fertilizerInventoryTitle;

  /// No description provided for @fertilizerInventoryRulesBlocked.
  ///
  /// In en, this message translates to:
  /// **'Inventory storage is blocked by the current Firestore security rules. An owner-scoped inventory rule must be reviewed before this feature can read or save stock.'**
  String get fertilizerInventoryRulesBlocked;

  /// No description provided for @fertilizerInventoryNoWrites.
  ///
  /// In en, this message translates to:
  /// **'No inventory data was read or written. Existing fertilizer schedule and recipes are unchanged.'**
  String get fertilizerInventoryNoWrites;

  /// No description provided for @fertilizerInventoryBarcodeAndHistoryUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Stock records, additions and deductions, low/out-of-stock alerts, barcode scanning, and purchase history remain unavailable until inventory storage is authorized.'**
  String get fertilizerInventoryBarcodeAndHistoryUnavailable;

  /// No description provided for @fertilizerInventoryAddStock.
  ///
  /// In en, this message translates to:
  /// **'Add stock'**
  String get fertilizerInventoryAddStock;

  /// No description provided for @fertilizerInventorySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Fertilizers & Supplies'**
  String get fertilizerInventorySubtitle;

  /// No description provided for @fertilizerInventoryInStock.
  ///
  /// In en, this message translates to:
  /// **'In Stock'**
  String get fertilizerInventoryInStock;

  /// No description provided for @fertilizerInventoryLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get fertilizerInventoryLow;

  /// No description provided for @fertilizerInventoryOut.
  ///
  /// In en, this message translates to:
  /// **'Out'**
  String get fertilizerInventoryOut;

  /// No description provided for @fertilizerInventoryLowWarning.
  ///
  /// In en, this message translates to:
  /// **'{count} items are low or out of stock. Consider restocking before your next feeding.'**
  String fertilizerInventoryLowWarning(String count);

  /// No description provided for @fertilizerInventoryItemsHeading.
  ///
  /// In en, this message translates to:
  /// **'Your inventory'**
  String get fertilizerInventoryItemsHeading;

  /// No description provided for @fertilizerInventoryAddItem.
  ///
  /// In en, this message translates to:
  /// **'Add inventory item'**
  String get fertilizerInventoryAddItem;

  /// No description provided for @fertilizerInventoryEditItem.
  ///
  /// In en, this message translates to:
  /// **'Edit inventory item'**
  String get fertilizerInventoryEditItem;

  /// No description provided for @fertilizerInventoryEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get fertilizerInventoryEdit;

  /// No description provided for @fertilizerInventoryItemName.
  ///
  /// In en, this message translates to:
  /// **'Item name'**
  String get fertilizerInventoryItemName;

  /// No description provided for @fertilizerInventoryDescription.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get fertilizerInventoryDescription;

  /// No description provided for @fertilizerInventoryCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get fertilizerInventoryCategory;

  /// No description provided for @fertilizerInventoryUnit.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get fertilizerInventoryUnit;

  /// No description provided for @fertilizerInventoryCurrentQuantity.
  ///
  /// In en, this message translates to:
  /// **'Current quantity'**
  String get fertilizerInventoryCurrentQuantity;

  /// No description provided for @fertilizerInventoryStartingQuantity.
  ///
  /// In en, this message translates to:
  /// **'Starting quantity'**
  String get fertilizerInventoryStartingQuantity;

  /// No description provided for @fertilizerInventoryReferenceQuantity.
  ///
  /// In en, this message translates to:
  /// **'Maximum/reference quantity'**
  String get fertilizerInventoryReferenceQuantity;

  /// No description provided for @fertilizerInventoryLowThreshold.
  ///
  /// In en, this message translates to:
  /// **'Low-stock threshold'**
  String get fertilizerInventoryLowThreshold;

  /// No description provided for @fertilizerInventoryCategoryFertilizer.
  ///
  /// In en, this message translates to:
  /// **'Fertilizer'**
  String get fertilizerInventoryCategoryFertilizer;

  /// No description provided for @fertilizerInventoryCategoryGrowBags.
  ///
  /// In en, this message translates to:
  /// **'Grow bags'**
  String get fertilizerInventoryCategoryGrowBags;

  /// No description provided for @fertilizerInventoryCategorySeeds.
  ///
  /// In en, this message translates to:
  /// **'Seeds'**
  String get fertilizerInventoryCategorySeeds;

  /// No description provided for @fertilizerInventoryCategoryDripEmitters.
  ///
  /// In en, this message translates to:
  /// **'Drip emitters'**
  String get fertilizerInventoryCategoryDripEmitters;

  /// No description provided for @fertilizerInventoryCategoryCustom.
  ///
  /// In en, this message translates to:
  /// **'Other supply'**
  String get fertilizerInventoryCategoryCustom;

  /// No description provided for @fertilizerInventorySupplier.
  ///
  /// In en, this message translates to:
  /// **'Supplier (optional)'**
  String get fertilizerInventorySupplier;

  /// No description provided for @fertilizerInventoryTotalPrice.
  ///
  /// In en, this message translates to:
  /// **'Total price (LKR)'**
  String get fertilizerInventoryTotalPrice;

  /// No description provided for @fertilizerInventoryNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes (optional)'**
  String get fertilizerInventoryNotes;

  /// No description provided for @fertilizerInventoryInvalidNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid non-negative quantity.'**
  String get fertilizerInventoryInvalidNumber;

  /// No description provided for @fertilizerInventoryThresholdTooHigh.
  ///
  /// In en, this message translates to:
  /// **'The low-stock threshold cannot exceed the reference quantity.'**
  String get fertilizerInventoryThresholdTooHigh;

  /// No description provided for @fertilizerInventoryRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required.'**
  String get fertilizerInventoryRequired;

  /// No description provided for @fertilizerInventorySaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save this inventory item.'**
  String get fertilizerInventorySaveFailed;

  /// No description provided for @fertilizerInventoryRestockFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not record this restock.'**
  String get fertilizerInventoryRestockFailed;

  /// No description provided for @fertilizerInventoryDeductFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not deduct the requested quantity.'**
  String get fertilizerInventoryDeductFailed;

  /// No description provided for @fertilizerInventoryActionFailed.
  ///
  /// In en, this message translates to:
  /// **'This inventory action could not be completed.'**
  String get fertilizerInventoryActionFailed;

  /// No description provided for @fertilizerInventoryLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load inventory. Check your connection and try again.'**
  String get fertilizerInventoryLoadFailed;

  /// No description provided for @fertilizerInventorySignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in with the account that owns this inventory.'**
  String get fertilizerInventorySignIn;

  /// No description provided for @fertilizerInventoryAdded.
  ///
  /// In en, this message translates to:
  /// **'Inventory item added.'**
  String get fertilizerInventoryAdded;

  /// No description provided for @fertilizerInventoryUpdated.
  ///
  /// In en, this message translates to:
  /// **'Inventory item updated.'**
  String get fertilizerInventoryUpdated;

  /// No description provided for @fertilizerInventoryRestocked.
  ///
  /// In en, this message translates to:
  /// **'Stock and purchase history updated.'**
  String get fertilizerInventoryRestocked;

  /// No description provided for @fertilizerInventoryDeducted.
  ///
  /// In en, this message translates to:
  /// **'Stock quantity deducted.'**
  String get fertilizerInventoryDeducted;

  /// No description provided for @fertilizerInventoryDeleted.
  ///
  /// In en, this message translates to:
  /// **'Inventory item deleted. Purchase history was retained.'**
  String get fertilizerInventoryDeleted;

  /// No description provided for @fertilizerInventoryPurchaseHistory.
  ///
  /// In en, this message translates to:
  /// **'Purchase history'**
  String get fertilizerInventoryPurchaseHistory;

  /// No description provided for @fertilizerInventoryBarcodeAction.
  ///
  /// In en, this message translates to:
  /// **'Scan barcode'**
  String get fertilizerInventoryBarcodeAction;

  /// No description provided for @fertilizerInventoryBarcodeUnavailableLabel.
  ///
  /// In en, this message translates to:
  /// **'Barcode unavailable'**
  String get fertilizerInventoryBarcodeUnavailableLabel;

  /// No description provided for @fertilizerInventoryBarcodeUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Barcode scanning is unavailable because this app has no compatible scanner configured. Enter item details manually.'**
  String get fertilizerInventoryBarcodeUnavailable;

  /// No description provided for @fertilizerInventoryStatusInStock.
  ///
  /// In en, this message translates to:
  /// **'In stock'**
  String get fertilizerInventoryStatusInStock;

  /// No description provided for @fertilizerInventoryStatusLow.
  ///
  /// In en, this message translates to:
  /// **'Low stock'**
  String get fertilizerInventoryStatusLow;

  /// No description provided for @fertilizerInventoryStatusOut.
  ///
  /// In en, this message translates to:
  /// **'Out of stock'**
  String get fertilizerInventoryStatusOut;

  /// No description provided for @fertilizerInventoryStockLevel.
  ///
  /// In en, this message translates to:
  /// **'Stock level'**
  String get fertilizerInventoryStockLevel;

  /// No description provided for @fertilizerInventoryEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your inventory is empty'**
  String get fertilizerInventoryEmptyTitle;

  /// No description provided for @fertilizerInventoryEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add fertilizers or greenhouse supplies to start tracking stock.'**
  String get fertilizerInventoryEmptyBody;

  /// No description provided for @fertilizerInventoryDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete inventory item?'**
  String get fertilizerInventoryDeleteTitle;

  /// No description provided for @fertilizerInventoryDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'Remove {name} from current inventory? Purchase history will remain.'**
  String fertilizerInventoryDeleteBody(String name);

  /// No description provided for @fertilizerInventoryRestock.
  ///
  /// In en, this message translates to:
  /// **'Restock'**
  String get fertilizerInventoryRestock;

  /// No description provided for @fertilizerInventoryRestockQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity received'**
  String get fertilizerInventoryRestockQuantity;

  /// No description provided for @fertilizerInventoryDeduct.
  ///
  /// In en, this message translates to:
  /// **'Deduct'**
  String get fertilizerInventoryDeduct;

  /// No description provided for @fertilizerInventoryDeductQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity to deduct'**
  String get fertilizerInventoryDeductQuantity;

  /// No description provided for @fertilizerInventoryAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get fertilizerInventoryAvailable;

  /// No description provided for @fertilizerInventoryQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get fertilizerInventoryQuantity;

  /// No description provided for @fertilizerInventoryHistoryFailed.
  ///
  /// In en, this message translates to:
  /// **'Purchase history could not be loaded.'**
  String get fertilizerInventoryHistoryFailed;

  /// No description provided for @fertilizerInventoryHistoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No purchases have been recorded yet.'**
  String get fertilizerInventoryHistoryEmpty;

  /// No description provided for @notAvailable.
  ///
  /// In en, this message translates to:
  /// **'Not provided'**
  String get notAvailable;

  /// No description provided for @fcTitle.
  ///
  /// In en, this message translates to:
  /// **'Farming Calendar'**
  String get fcTitle;

  /// No description provided for @fcSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Plan, track and manage your farming activities'**
  String get fcSubtitle;

  /// No description provided for @fcAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get fcAll;

  /// No description provided for @fcGrowth.
  ///
  /// In en, this message translates to:
  /// **'Growth'**
  String get fcGrowth;

  /// No description provided for @fcWatering.
  ///
  /// In en, this message translates to:
  /// **'Watering'**
  String get fcWatering;

  /// No description provided for @fcFertilizer.
  ///
  /// In en, this message translates to:
  /// **'Fertilizer'**
  String get fcFertilizer;

  /// No description provided for @fcHarvest.
  ///
  /// In en, this message translates to:
  /// **'Harvest'**
  String get fcHarvest;

  /// No description provided for @fcReminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get fcReminders;

  /// No description provided for @fcUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming Activities'**
  String get fcUpcoming;

  /// No description provided for @fcAllActivities.
  ///
  /// In en, this message translates to:
  /// **'All Activities'**
  String get fcAllActivities;

  /// No description provided for @fcViewAll.
  ///
  /// In en, this message translates to:
  /// **'View All'**
  String get fcViewAll;

  /// No description provided for @fcAdd.
  ///
  /// In en, this message translates to:
  /// **'Add Activity'**
  String get fcAdd;

  /// No description provided for @fcToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get fcToday;

  /// No description provided for @fcDateActivities.
  ///
  /// In en, this message translates to:
  /// **'Activities for {date}'**
  String fcDateActivities(String date);

  /// No description provided for @fcNoActivities.
  ///
  /// In en, this message translates to:
  /// **'No farming activities yet.'**
  String get fcNoActivities;

  /// No description provided for @fcNoSelected.
  ///
  /// In en, this message translates to:
  /// **'No activities match this date or filter.'**
  String get fcNoSelected;

  /// No description provided for @fcError.
  ///
  /// In en, this message translates to:
  /// **'Some activities could not be loaded. Your available records are shown.'**
  String get fcError;

  /// No description provided for @fcRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get fcRetry;

  /// No description provided for @fcSignedOut.
  ///
  /// In en, this message translates to:
  /// **'Sign in to view your farming calendar.'**
  String get fcSignedOut;

  /// No description provided for @fcEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit Activity'**
  String get fcEdit;

  /// No description provided for @fcSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get fcSave;

  /// No description provided for @fcCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get fcCancel;

  /// No description provided for @fcType.
  ///
  /// In en, this message translates to:
  /// **'Activity type'**
  String get fcType;

  /// No description provided for @fcSubject.
  ///
  /// In en, this message translates to:
  /// **'Greenhouse or crop'**
  String get fcSubject;

  /// No description provided for @fcActivityTitle.
  ///
  /// In en, this message translates to:
  /// **'Activity title'**
  String get fcActivityTitle;

  /// No description provided for @fcDate.
  ///
  /// In en, this message translates to:
  /// **'Scheduled date'**
  String get fcDate;

  /// No description provided for @fcTime.
  ///
  /// In en, this message translates to:
  /// **'Scheduled time'**
  String get fcTime;

  /// No description provided for @fcNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes (optional)'**
  String get fcNotes;

  /// No description provided for @fcReminderToggle.
  ///
  /// In en, this message translates to:
  /// **'Remind me at the scheduled time'**
  String get fcReminderToggle;

  /// No description provided for @fcWebReminder.
  ///
  /// In en, this message translates to:
  /// **'Saved in your calendar. Background notifications are not supported in this browser.'**
  String get fcWebReminder;

  /// No description provided for @fcSaved.
  ///
  /// In en, this message translates to:
  /// **'Activity saved.'**
  String get fcSaved;

  /// No description provided for @fcSaveError.
  ///
  /// In en, this message translates to:
  /// **'Could not save. Check your connection and try again.'**
  String get fcSaveError;

  /// No description provided for @fcTitleRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter an activity title.'**
  String get fcTitleRequired;

  /// No description provided for @fcSubjectRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose a greenhouse or crop.'**
  String get fcSubjectRequired;

  /// No description provided for @fcComplete.
  ///
  /// In en, this message translates to:
  /// **'Mark completed'**
  String get fcComplete;

  /// No description provided for @fcReopen.
  ///
  /// In en, this message translates to:
  /// **'Reopen activity'**
  String get fcReopen;

  /// No description provided for @fcDetails.
  ///
  /// In en, this message translates to:
  /// **'Activity details'**
  String get fcDetails;

  /// No description provided for @fcOpenHarvest.
  ///
  /// In en, this message translates to:
  /// **'Open harvest history'**
  String get fcOpenHarvest;

  /// No description provided for @fcLogHarvest.
  ///
  /// In en, this message translates to:
  /// **'Log Harvest'**
  String get fcLogHarvest;

  /// No description provided for @fcOpenFarmRecords.
  ///
  /// In en, this message translates to:
  /// **'Open farm records'**
  String get fcOpenFarmRecords;

  /// No description provided for @fcOpenGreenhouse.
  ///
  /// In en, this message translates to:
  /// **'Open greenhouse'**
  String get fcOpenGreenhouse;

  /// No description provided for @fcNoSubjects.
  ///
  /// In en, this message translates to:
  /// **'Add a crop plan or greenhouse before scheduling an activity.'**
  String get fcNoSubjects;

  /// No description provided for @fcCreatePlan.
  ///
  /// In en, this message translates to:
  /// **'Open Designer'**
  String get fcCreatePlan;

  /// No description provided for @fcChooseMonth.
  ///
  /// In en, this message translates to:
  /// **'Choose month and year'**
  String get fcChooseMonth;

  /// No description provided for @fcSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get fcSaving;

  /// No description provided for @fcReminderFuture.
  ///
  /// In en, this message translates to:
  /// **'Choose a future time for a reminder.'**
  String get fcReminderFuture;

  /// No description provided for @fcNotificationUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Activity saved, but the device notification could not be scheduled.'**
  String get fcNotificationUnavailable;

  /// No description provided for @calendarUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get calendarUpcoming;

  /// No description provided for @calendarInProgress.
  ///
  /// In en, this message translates to:
  /// **'In Progress'**
  String get calendarInProgress;

  /// No description provided for @calendarCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get calendarCompleted;

  /// No description provided for @calendarOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get calendarOverdue;

  /// No description provided for @calendarCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get calendarCancelled;

  /// No description provided for @calendarPlanting.
  ///
  /// In en, this message translates to:
  /// **'Planting date'**
  String get calendarPlanting;

  /// No description provided for @calendarExpectedHarvest.
  ///
  /// In en, this message translates to:
  /// **'Expected Harvest'**
  String get calendarExpectedHarvest;

  /// No description provided for @calendarRecordedHarvest.
  ///
  /// In en, this message translates to:
  /// **'Recorded Harvest'**
  String get calendarRecordedHarvest;

  /// No description provided for @fcWindow.
  ///
  /// In en, this message translates to:
  /// **'Crop-plan date window'**
  String get fcWindow;

  /// No description provided for @fcSourceCropTask.
  ///
  /// In en, this message translates to:
  /// **'Crop schedule'**
  String get fcSourceCropTask;

  /// No description provided for @fcSourceGreenhouse.
  ///
  /// In en, this message translates to:
  /// **'Greenhouse plan'**
  String get fcSourceGreenhouse;

  /// No description provided for @fcSourceHarvest.
  ///
  /// In en, this message translates to:
  /// **'Harvest record'**
  String get fcSourceHarvest;

  /// No description provided for @fcSourceRecord.
  ///
  /// In en, this message translates to:
  /// **'Farm record'**
  String get fcSourceRecord;

  /// No description provided for @fcSourceReminder.
  ///
  /// In en, this message translates to:
  /// **'Scheduled activity'**
  String get fcSourceReminder;

  /// No description provided for @inventoryScanTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan barcode'**
  String get inventoryScanTitle;

  /// No description provided for @inventoryScanHelp.
  ///
  /// In en, this message translates to:
  /// **'Scan the fertilizer barcode or enter the printed code.'**
  String get inventoryScanHelp;

  /// No description provided for @inventoryOpenCamera.
  ///
  /// In en, this message translates to:
  /// **'Open camera'**
  String get inventoryOpenCamera;

  /// No description provided for @inventoryBarcodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Barcode (optional)'**
  String get inventoryBarcodeLabel;

  /// No description provided for @inventoryManualHelp.
  ///
  /// In en, this message translates to:
  /// **'You can also use a USB or Bluetooth barcode scanner.'**
  String get inventoryManualHelp;

  /// No description provided for @inventoryBarcodeInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid barcode up to 128 characters.'**
  String get inventoryBarcodeInvalid;

  /// No description provided for @inventoryUseBarcode.
  ///
  /// In en, this message translates to:
  /// **'Use barcode'**
  String get inventoryUseBarcode;

  /// No description provided for @inventoryCameraError.
  ///
  /// In en, this message translates to:
  /// **'Allow camera access, or enter the barcode below.'**
  String get inventoryCameraError;

  /// No description provided for @inventoryBarcodeInUse.
  ///
  /// In en, this message translates to:
  /// **'This barcode is already linked to another item. Edit that item instead.'**
  String get inventoryBarcodeInUse;

  /// No description provided for @inventoryBarcodeLookupError.
  ///
  /// In en, this message translates to:
  /// **'Could not look up the barcode. Check your connection and try again.'**
  String get inventoryBarcodeLookupError;

  /// No description provided for @uiCropAtScan.
  ///
  /// In en, this message translates to:
  /// **' Crop at scan: {value0}.'**
  String uiCropAtScan(String value0);

  /// No description provided for @uiWith.
  ///
  /// In en, this message translates to:
  /// **' with '**
  String get uiWith;

  /// No description provided for @uiAdd.
  ///
  /// In en, this message translates to:
  /// **'+ Add'**
  String get uiAdd;

  /// No description provided for @uiAddNewPlot.
  ///
  /// In en, this message translates to:
  /// **'+ Add new plot'**
  String get uiAddNewPlot;

  /// No description provided for @uiHarvest.
  ///
  /// In en, this message translates to:
  /// **'+ Harvest'**
  String get uiHarvest;

  /// No description provided for @uiMTunnelM.
  ///
  /// In en, this message translates to:
  /// **'12 × 6 m tunnel • 90 m²'**
  String get uiMTunnelM;

  /// No description provided for @uiLineItemsSuppliersSuggested.
  ///
  /// In en, this message translates to:
  /// **'22 line items • 3 suppliers suggested'**
  String get uiLineItemsSuppliersSuggested;

  /// No description provided for @uiNearbyShopsCanSupplyTheseMaterialsWithinKmTap.
  ///
  /// In en, this message translates to:
  /// **'3 nearby shops can supply these materials within 15 km. Tap to view contact and prices.'**
  String get uiNearbyShopsCanSupplyTheseMaterialsWithinKmTap;

  /// No description provided for @uiAConnectionIsRequiredToConfirmChangesSavingDoes.
  ///
  /// In en, this message translates to:
  /// **'A connection is required to confirm changes. Saving does not change inventory or crop task progress.'**
  String get uiAConnectionIsRequiredToConfirmChangesSavingDoes;

  /// No description provided for @uiACropWithThisNameAlreadyExists.
  ///
  /// In en, this message translates to:
  /// **'A crop with this name already exists.'**
  String get uiACropWithThisNameAlreadyExists;

  /// No description provided for @uiANaturallyVentilatedMTunnelWithDripIrrigationIs.
  ///
  /// In en, this message translates to:
  /// **'A naturally ventilated 12 × 6 m tunnel with drip irrigation is a good fit for this 90 m² area.'**
  String get uiANaturallyVentilatedMTunnelWithDripIrrigationIs;

  /// No description provided for @uiAIImageScreeningOnlyNotADiagnosis.
  ///
  /// In en, this message translates to:
  /// **'AI image screening only; not a diagnosis.{value0}'**
  String uiAIImageScreeningOnlyNotADiagnosis(String value0);

  /// No description provided for @uiAIRecommendation.
  ///
  /// In en, this message translates to:
  /// **'AI recommendation'**
  String get uiAIRecommendation;

  /// No description provided for @uiAIServiceNotConfiguredPleaseCheckYourAPIKey.
  ///
  /// In en, this message translates to:
  /// **'AI service not configured. Please check your API key.'**
  String get uiAIServiceNotConfiguredPleaseCheckYourAPIKey;

  /// No description provided for @uiAVGINTERVAL.
  ///
  /// In en, this message translates to:
  /// **'AVG INTERVAL'**
  String get uiAVGINTERVAL;

  /// No description provided for @uiAVGPERPLANT.
  ///
  /// In en, this message translates to:
  /// **'AVG PER PLANT'**
  String get uiAVGPERPLANT;

  /// No description provided for @uiAVGYIELD.
  ///
  /// In en, this message translates to:
  /// **'AVG YIELD'**
  String get uiAVGYIELD;

  /// No description provided for @uiAboutUs.
  ///
  /// In en, this message translates to:
  /// **'About Us'**
  String get uiAboutUs;

  /// No description provided for @uiActivityDetail.
  ///
  /// In en, this message translates to:
  /// **'Activity Detail'**
  String get uiActivityDetail;

  /// No description provided for @uiActivitySavedDeviceNotificationCouldNotBeScheduled.
  ///
  /// In en, this message translates to:
  /// **'Activity saved. Device notification could not be scheduled.'**
  String get uiActivitySavedDeviceNotificationCouldNotBeScheduled;

  /// No description provided for @uiActivitySavedDeviceNotificationCouldNotBeUpdated.
  ///
  /// In en, this message translates to:
  /// **'Activity saved. Device notification could not be updated.'**
  String get uiActivitySavedDeviceNotificationCouldNotBeUpdated;

  /// No description provided for @uiActualHarvestedWeight.
  ///
  /// In en, this message translates to:
  /// **'Actual harvested weight'**
  String get uiActualHarvestedWeight;

  /// No description provided for @uiActualHarvestedWeightEnteredByTheGrower.
  ///
  /// In en, this message translates to:
  /// **'Actual harvested weight entered by the grower.'**
  String get uiActualHarvestedWeightEnteredByTheGrower;

  /// No description provided for @uiAddNewFertilizer.
  ///
  /// In en, this message translates to:
  /// **'Add New Fertilizer'**
  String get uiAddNewFertilizer;

  /// No description provided for @uiAddABuyer.
  ///
  /// In en, this message translates to:
  /// **'Add a buyer'**
  String get uiAddABuyer;

  /// No description provided for @uiAddAGreenhouseOrPlot.
  ///
  /// In en, this message translates to:
  /// **'Add a greenhouse or plot'**
  String get uiAddAGreenhouseOrPlot;

  /// No description provided for @uiAddAHarvestEntryToRecordYourFirstSale.
  ///
  /// In en, this message translates to:
  /// **'Add a harvest entry to record your first sale.'**
  String get uiAddAHarvestEntryToRecordYourFirstSale;

  /// No description provided for @uiAddANoteAboutThisHarvest.
  ///
  /// In en, this message translates to:
  /// **'Add a note about this harvest'**
  String get uiAddANoteAboutThisHarvest;

  /// No description provided for @uiAddBuyer.
  ///
  /// In en, this message translates to:
  /// **'Add buyer'**
  String get uiAddBuyer;

  /// No description provided for @uiAddCustomCrop.
  ///
  /// In en, this message translates to:
  /// **'Add custom crop'**
  String get uiAddCustomCrop;

  /// No description provided for @uiAddFeeding.
  ///
  /// In en, this message translates to:
  /// **'Add feeding'**
  String get uiAddFeeding;

  /// No description provided for @uiAddGreenhouseOrPlot.
  ///
  /// In en, this message translates to:
  /// **'Add greenhouse or plot'**
  String get uiAddGreenhouseOrPlot;

  /// No description provided for @uiAddHarvestEntry.
  ///
  /// In en, this message translates to:
  /// **'Add harvest entry'**
  String get uiAddHarvestEntry;

  /// No description provided for @uiAddHarvestRecordsToCompareCrops.
  ///
  /// In en, this message translates to:
  /// **'Add harvest records to compare crops.'**
  String get uiAddHarvestRecordsToCompareCrops;

  /// No description provided for @uiAddPhotos.
  ///
  /// In en, this message translates to:
  /// **'Add photos'**
  String get uiAddPhotos;

  /// No description provided for @uiAddReminder.
  ///
  /// In en, this message translates to:
  /// **'Add reminder'**
  String get uiAddReminder;

  /// No description provided for @uiAdditionalSettings.
  ///
  /// In en, this message translates to:
  /// **'Additional settings'**
  String get uiAdditionalSettings;

  /// No description provided for @uiAdvice.
  ///
  /// In en, this message translates to:
  /// **'Advice'**
  String get uiAdvice;

  /// No description provided for @uiAisleWidthM.
  ///
  /// In en, this message translates to:
  /// **'Aisle Width (m)'**
  String get uiAisleWidthM;

  /// No description provided for @uiAllCropPlans.
  ///
  /// In en, this message translates to:
  /// **'All crop plans'**
  String get uiAllCropPlans;

  /// No description provided for @uiAllCropsAndPlots.
  ///
  /// In en, this message translates to:
  /// **'All crops and plots'**
  String get uiAllCropsAndPlots;

  /// No description provided for @uiAnnualRainfallUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Annual rainfall: unavailable'**
  String get uiAnnualRainfallUnavailable;

  /// No description provided for @uiAnythingYouWantToRememberForThisFeeding.
  ///
  /// In en, this message translates to:
  /// **'Anything you want to remember for this feeding.'**
  String get uiAnythingYouWantToRememberForThisFeeding;

  /// No description provided for @uiApplicationInitializationFailedCheckTheApprovedFirebaseConfigurationAnd.
  ///
  /// In en, this message translates to:
  /// **'Application initialization failed. Check the approved Firebase configuration and local device setup.'**
  String
      get uiApplicationInitializationFailedCheckTheApprovedFirebaseConfigurationAnd;

  /// No description provided for @uiAskAboutCropsGreenhouseIrrigationOrUploadAPlant.
  ///
  /// In en, this message translates to:
  /// **'Ask about crops, greenhouse, irrigation, or upload a plant photo?'**
  String get uiAskAboutCropsGreenhouseIrrigationOrUploadAPlant;

  /// No description provided for @uiAuthenticationError.
  ///
  /// In en, this message translates to:
  /// **'Authentication Error'**
  String get uiAuthenticationError;

  /// No description provided for @uiAutoCal.
  ///
  /// In en, this message translates to:
  /// **'Auto cal'**
  String get uiAutoCal;

  /// No description provided for @uiAutoCalculatedFromWeightRate.
  ///
  /// In en, this message translates to:
  /// **'Auto-calculated from weight × rate'**
  String get uiAutoCalculatedFromWeightRate;

  /// No description provided for @uiAvailableHeightM.
  ///
  /// In en, this message translates to:
  /// **'Available Height (m)'**
  String get uiAvailableHeightM;

  /// No description provided for @uiAverageKgCurrentKg.
  ///
  /// In en, this message translates to:
  /// **'Average {value0} kg • Current {value1} kg'**
  String uiAverageKgCurrentKg(String value0, String value1);

  /// No description provided for @uiAvoidPairingTomatoAndFennelInTheSameBed.
  ///
  /// In en, this message translates to:
  /// **'Avoid pairing tomato and fennel in the same bed. Fennel can suppress tomato growth and nutrient uptake.'**
  String get uiAvoidPairingTomatoAndFennelInTheSameBed;

  /// No description provided for @uiBOMCostUnavailable.
  ///
  /// In en, this message translates to:
  /// **'BOM cost unavailable'**
  String get uiBOMCostUnavailable;

  /// No description provided for @uiBUYER.
  ///
  /// In en, this message translates to:
  /// **'BUYER'**
  String get uiBUYER;

  /// No description provided for @uiBackToCalendar.
  ///
  /// In en, this message translates to:
  /// **'Back to calendar'**
  String get uiBackToCalendar;

  /// No description provided for @uiBackToDesign.
  ///
  /// In en, this message translates to:
  /// **'Back to design'**
  String get uiBackToDesign;

  /// No description provided for @uiBankTransfer.
  ///
  /// In en, this message translates to:
  /// **'Bank transfer'**
  String get uiBankTransfer;

  /// No description provided for @uiBasedOnRecordedHarvestCycles.
  ///
  /// In en, this message translates to:
  /// **'Based on recorded harvest cycles'**
  String get uiBasedOnRecordedHarvestCycles;

  /// No description provided for @uiBasedOnWeatherSizeSeason.
  ///
  /// In en, this message translates to:
  /// **'Based on weather, size & season'**
  String get uiBasedOnWeatherSizeSeason;

  /// No description provided for @uiBasedOnHarvestSTheNextCollectionIsEstimated.
  ///
  /// In en, this message translates to:
  /// **'Based on {value0} {value1} harvest(s), the next collection is estimated for '**
  String uiBasedOnHarvestSTheNextCollectionIsEstimated(
      String value0, String value1);

  /// No description provided for @uiBasicSetup.
  ///
  /// In en, this message translates to:
  /// **'Basic\nSetup'**
  String get uiBasicSetup;

  /// No description provided for @uiBasicSetup27c201.
  ///
  /// In en, this message translates to:
  /// **'Basic Setup'**
  String get uiBasicSetup27c201;

  /// No description provided for @uiBatchProgress.
  ///
  /// In en, this message translates to:
  /// **'Batch progress'**
  String get uiBatchProgress;

  /// No description provided for @uiBatch.
  ///
  /// In en, this message translates to:
  /// **'Batch {value0}: {value1}'**
  String uiBatch(String value0, String value1);

  /// No description provided for @uiBeforeYouStart.
  ///
  /// In en, this message translates to:
  /// **'Before you start'**
  String get uiBeforeYouStart;

  /// No description provided for @uiBestCropsForYourGreenhouse.
  ///
  /// In en, this message translates to:
  /// **'Best crops for your greenhouse'**
  String get uiBestCropsForYourGreenhouse;

  /// No description provided for @uiBillOfMaterials.
  ///
  /// In en, this message translates to:
  /// **'Bill of Materials'**
  String get uiBillOfMaterials;

  /// No description provided for @uiBillOfMaterialsb1fd14.
  ///
  /// In en, this message translates to:
  /// **'Bill of materials'**
  String get uiBillOfMaterialsb1fd14;

  /// No description provided for @uiBrowseAllCrops.
  ///
  /// In en, this message translates to:
  /// **'Browse all crops'**
  String get uiBrowseAllCrops;

  /// No description provided for @uiBudgetEnteredLKR.
  ///
  /// In en, this message translates to:
  /// **'Budget entered: LKR {value0}'**
  String uiBudgetEnteredLKR(String value0);

  /// No description provided for @uiBudgetIsTheGrowerEnteredAmountNoSupplierPrices.
  ///
  /// In en, this message translates to:
  /// **'Budget is the grower-entered amount; no supplier prices or yield forecasts are inferred.'**
  String get uiBudgetIsTheGrowerEnteredAmountNoSupplierPrices;

  /// No description provided for @uiBuiltForYourFarm.
  ///
  /// In en, this message translates to:
  /// **'Built for your farm'**
  String get uiBuiltForYourFarm;

  /// No description provided for @uiBuyer.
  ///
  /// In en, this message translates to:
  /// **'Buyer'**
  String get uiBuyer;

  /// No description provided for @uiBuyerName.
  ///
  /// In en, this message translates to:
  /// **'Buyer name'**
  String get uiBuyerName;

  /// No description provided for @uiBuyerRankingsAppearAfterYourFirstSale.
  ///
  /// In en, this message translates to:
  /// **'Buyer rankings appear after your first sale.'**
  String get uiBuyerRankingsAppearAfterYourFirstSale;

  /// No description provided for @uiBuyerSaved.
  ///
  /// In en, this message translates to:
  /// **'Buyer saved.'**
  String get uiBuyerSaved;

  /// No description provided for @uiBuyers.
  ///
  /// In en, this message translates to:
  /// **'Buyers'**
  String get uiBuyers;

  /// No description provided for @uiCRATESUSED.
  ///
  /// In en, this message translates to:
  /// **'CRATES USED'**
  String get uiCRATESUSED;

  /// No description provided for @uiCROPS.
  ///
  /// In en, this message translates to:
  /// **'CROPS'**
  String get uiCROPS;

  /// No description provided for @uiCURRENTWEATHER.
  ///
  /// In en, this message translates to:
  /// **'CURRENT WEATHER'**
  String get uiCURRENTWEATHER;

  /// No description provided for @uiCachedScheduleMayNotReflectCurrentCloudDataChanges.
  ///
  /// In en, this message translates to:
  /// **'Cached schedule — may not reflect current cloud data. Changes require a connection.'**
  String get uiCachedScheduleMayNotReflectCurrentCloudDataChanges;

  /// No description provided for @uiCalculateTheRightFertilizerMixWaterAndBatchesFor.
  ///
  /// In en, this message translates to:
  /// **'Calculate the right fertilizer mix, water, and batches for your crops.'**
  String get uiCalculateTheRightFertilizerMixWaterAndBatchesFor;

  /// No description provided for @uiCalculatedFromYourRecentCycles.
  ///
  /// In en, this message translates to:
  /// **'Calculated from your recent cycles'**
  String get uiCalculatedFromYourRecentCycles;

  /// No description provided for @uiCalculating.
  ///
  /// In en, this message translates to:
  /// **'Calculating...'**
  String get uiCalculating;

  /// No description provided for @uiCalendarEstimateFromTheGrowerEnteredPlantingDateAnd.
  ///
  /// In en, this message translates to:
  /// **'Calendar estimate from the grower-entered planting date and duration.'**
  String get uiCalendarEstimateFromTheGrowerEnteredPlantingDateAnd;

  /// No description provided for @uiCameraUnavailablePleaseUseGalleryToUploadAPhoto.
  ///
  /// In en, this message translates to:
  /// **'Camera unavailable. Please use Gallery to upload a photo.'**
  String get uiCameraUnavailablePleaseUseGalleryToUploadAPhoto;

  /// No description provided for @uiCancelFeeding.
  ///
  /// In en, this message translates to:
  /// **'Cancel feeding'**
  String get uiCancelFeeding;

  /// No description provided for @uiCancelSelection.
  ///
  /// In en, this message translates to:
  /// **'Cancel selection'**
  String get uiCancelSelection;

  /// No description provided for @uiCapturedUTCOffsetMinutes.
  ///
  /// In en, this message translates to:
  /// **'Captured UTC offset: {value0} minutes'**
  String uiCapturedUTCOffsetMinutes(String value0);

  /// No description provided for @uiCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get uiCash;

  /// No description provided for @uiChangePhoto.
  ///
  /// In en, this message translates to:
  /// **'Change Photo'**
  String get uiChangePhoto;

  /// No description provided for @uiChangeWasNotConfirmedCheckYourConnectionAndRetry.
  ///
  /// In en, this message translates to:
  /// **'Change was not confirmed. Check your connection and retry.'**
  String get uiChangeWasNotConfirmedCheckYourConnectionAndRetry;

  /// No description provided for @uiChooseAClimateZoneAndWaterSourceCoordinatesCan.
  ///
  /// In en, this message translates to:
  /// **'Choose a climate zone and water source. Coordinates can be entered manually; device location is optional.'**
  String get uiChooseAClimateZoneAndWaterSourceCoordinatesCan;

  /// No description provided for @uiChooseAContact.
  ///
  /// In en, this message translates to:
  /// **'Choose a contact'**
  String get uiChooseAContact;

  /// No description provided for @uiChooseAPhotoSmallerThanKBSoItCan.
  ///
  /// In en, this message translates to:
  /// **'Choose a photo smaller than 512 KB so it can be saved on this device.'**
  String get uiChooseAPhotoSmallerThanKBSoItCan;

  /// No description provided for @uiChooseAPhotoThatHelpsPeopleRecogniseYou.
  ///
  /// In en, this message translates to:
  /// **'Choose a photo that helps people recognise you.'**
  String get uiChooseAPhotoThatHelpsPeopleRecogniseYou;

  /// No description provided for @uiChooseAValidExportedVcfContactsFile.
  ///
  /// In en, this message translates to:
  /// **'Choose a valid exported .vcf contacts file.'**
  String get uiChooseAValidExportedVcfContactsFile;

  /// No description provided for @uiChooseAnEmojiOptional.
  ///
  /// In en, this message translates to:
  /// **'Choose an emoji (optional)'**
  String get uiChooseAnEmojiOptional;

  /// No description provided for @uiChooseAnotherFilterOrAddAnActivityToYour.
  ///
  /// In en, this message translates to:
  /// **'Choose another filter or add an activity to your calendar.'**
  String get uiChooseAnotherFilterOrAddAnActivityToYour;

  /// No description provided for @uiChooseAnotherFilterOrAddYourNextFeeding.
  ///
  /// In en, this message translates to:
  /// **'Choose another filter or add your next feeding.'**
  String get uiChooseAnotherFilterOrAddYourNextFeeding;

  /// No description provided for @uiChooseFertilizer.
  ///
  /// In en, this message translates to:
  /// **'Choose fertilizer'**
  String get uiChooseFertilizer;

  /// No description provided for @uiChooseHowYouDLikeToVerifyYourIdentity.
  ///
  /// In en, this message translates to:
  /// **'Choose how you\'\'d like to verify your identity and secure your GreenPlan account.'**
  String get uiChooseHowYouDLikeToVerifyYourIdentity;

  /// No description provided for @uiChooseMonth.
  ///
  /// In en, this message translates to:
  /// **'Choose month'**
  String get uiChooseMonth;

  /// No description provided for @uiClearDemo.
  ///
  /// In en, this message translates to:
  /// **'Clear demo'**
  String get uiClearDemo;

  /// No description provided for @uiClearDemoLedger.
  ///
  /// In en, this message translates to:
  /// **'Clear demo ledger?'**
  String get uiClearDemoLedger;

  /// No description provided for @uiClimateZoneSelectedByYou.
  ///
  /// In en, this message translates to:
  /// **'Climate zone (selected by you)'**
  String get uiClimateZoneSelectedByYou;

  /// No description provided for @uiColumns.
  ///
  /// In en, this message translates to:
  /// **'Columns'**
  String get uiColumns;

  /// No description provided for @uiComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get uiComingSoon;

  /// No description provided for @uiComingSoon63e356.
  ///
  /// In en, this message translates to:
  /// **'Coming soon. {value0}'**
  String uiComingSoon63e356(String value0);

  /// No description provided for @uiCompanionPlantingWarning.
  ///
  /// In en, this message translates to:
  /// **'Companion planting warning'**
  String get uiCompanionPlantingWarning;

  /// No description provided for @uiCompareToRecentHarvests.
  ///
  /// In en, this message translates to:
  /// **'Compare to recent harvests'**
  String get uiCompareToRecentHarvests;

  /// No description provided for @uiConcentrationGL.
  ///
  /// In en, this message translates to:
  /// **'Concentration (g/L)'**
  String get uiConcentrationGL;

  /// No description provided for @uiConcentrationGL411ea6.
  ///
  /// In en, this message translates to:
  /// **'Concentration: {value0} g/L'**
  String uiConcentrationGL411ea6(String value0);

  /// No description provided for @uiConfidenceBasedOn.
  ///
  /// In en, this message translates to:
  /// **'Confidence {value0}% • based on '**
  String uiConfidenceBasedOn(String value0);

  /// No description provided for @uiConfiguredLayoutValuesVerifyActualSiteAndCropSpacing.
  ///
  /// In en, this message translates to:
  /// **'Configured layout values; verify actual site and crop spacing.'**
  String get uiConfiguredLayoutValuesVerifyActualSiteAndCropSpacing;

  /// No description provided for @uiConfirmDateAndSave.
  ///
  /// In en, this message translates to:
  /// **'Confirm date and save'**
  String get uiConfirmDateAndSave;

  /// No description provided for @uiConfirmScheduledTime.
  ///
  /// In en, this message translates to:
  /// **'Confirm scheduled time'**
  String get uiConfirmScheduledTime;

  /// No description provided for @uiContinueToGreenhouseDesign.
  ///
  /// In en, this message translates to:
  /// **'Continue to greenhouse design'**
  String get uiContinueToGreenhouseDesign;

  /// No description provided for @uiCoordinatePreviewNotALiveMap.
  ///
  /// In en, this message translates to:
  /// **'Coordinate preview · not a live map'**
  String get uiCoordinatePreviewNotALiveMap;

  /// No description provided for @uiCouldNotAccessCameraGalleryPleaseCheckPermissions.
  ///
  /// In en, this message translates to:
  /// **'Could not access camera/gallery. Please check permissions.'**
  String get uiCouldNotAccessCameraGalleryPleaseCheckPermissions;

  /// No description provided for @uiCouldNotAddCrop.
  ///
  /// In en, this message translates to:
  /// **'Could not add crop: {value0}'**
  String uiCouldNotAddCrop(String value0);

  /// No description provided for @uiCouldNotDeleteFertilizerPleaseTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Could not delete fertilizer. Please try again.'**
  String get uiCouldNotDeleteFertilizerPleaseTryAgain;

  /// No description provided for @uiCouldNotDeleteHarvest.
  ///
  /// In en, this message translates to:
  /// **'Could not delete harvest: {value0}'**
  String uiCouldNotDeleteHarvest(String value0);

  /// No description provided for @uiCouldNotDeleteRecord.
  ///
  /// In en, this message translates to:
  /// **'Could not delete record.'**
  String get uiCouldNotDeleteRecord;

  /// No description provided for @uiCouldNotDelete.
  ///
  /// In en, this message translates to:
  /// **'Could not delete {value0} ({value1}).'**
  String uiCouldNotDelete(String value0, String value1);

  /// No description provided for @uiCouldNotDeleteRecipe.
  ///
  /// In en, this message translates to:
  /// **'Could not delete {value0} recipe.'**
  String uiCouldNotDeleteRecipe(String value0);

  /// No description provided for @uiCouldNotDeletee727d0.
  ///
  /// In en, this message translates to:
  /// **'Could not delete {value0}.'**
  String uiCouldNotDeletee727d0(String value0);

  /// No description provided for @uiCouldNotExportReport.
  ///
  /// In en, this message translates to:
  /// **'Could not export report: {value0}'**
  String uiCouldNotExportReport(String value0);

  /// No description provided for @uiCouldNotLoadCropLibrary.
  ///
  /// In en, this message translates to:
  /// **'Could not load Crop Library: {value0}'**
  String uiCouldNotLoadCropLibrary(String value0);

  /// No description provided for @uiCouldNotLoadChecklist.
  ///
  /// In en, this message translates to:
  /// **'Could not load checklist: {value0}'**
  String uiCouldNotLoadChecklist(String value0);

  /// No description provided for @uiCouldNotLoadCrops.
  ///
  /// In en, this message translates to:
  /// **'Could not load crops: {value0}'**
  String uiCouldNotLoadCrops(String value0);

  /// No description provided for @uiCouldNotLoadGreenhousePlans.
  ///
  /// In en, this message translates to:
  /// **'Could not load greenhouse plans.'**
  String get uiCouldNotLoadGreenhousePlans;

  /// No description provided for @uiCouldNotLoadHarvestHistory.
  ///
  /// In en, this message translates to:
  /// **'Could not load harvest history: {value0}'**
  String uiCouldNotLoadHarvestHistory(String value0);

  /// No description provided for @uiCouldNotLoadHarvest.
  ///
  /// In en, this message translates to:
  /// **'Could not load harvest: {value0}'**
  String uiCouldNotLoadHarvest(String value0);

  /// No description provided for @uiCouldNotLoadHarvests.
  ///
  /// In en, this message translates to:
  /// **'Could not load harvests: {value0}'**
  String uiCouldNotLoadHarvests(String value0);

  /// No description provided for @uiCouldNotLoadPlots.
  ///
  /// In en, this message translates to:
  /// **'Could not load plots: {value0}'**
  String uiCouldNotLoadPlots(String value0);

  /// No description provided for @uiCouldNotLoadRecipesCheckYourConnectionAndTry.
  ///
  /// In en, this message translates to:
  /// **'Could not load recipes. Check your connection and try again.'**
  String get uiCouldNotLoadRecipesCheckYourConnectionAndTry;

  /// No description provided for @uiCouldNotLoadReminders.
  ///
  /// In en, this message translates to:
  /// **'Could not load reminders: {value0}'**
  String uiCouldNotLoadReminders(String value0);

  /// No description provided for @uiCouldNotLoadSaleDetails.
  ///
  /// In en, this message translates to:
  /// **'Could not load sale details: {value0}'**
  String uiCouldNotLoadSaleDetails(String value0);

  /// No description provided for @uiCouldNotLoadSavedFertilizersPleaseTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Could not load saved fertilizers. Please try again.'**
  String get uiCouldNotLoadSavedFertilizersPleaseTryAgain;

  /// No description provided for @uiCouldNotLoadYourProfileCheckYourConnectionAnd.
  ///
  /// In en, this message translates to:
  /// **'Could not load your profile. Check your connection and retry.'**
  String get uiCouldNotLoadYourProfileCheckYourConnectionAnd;

  /// No description provided for @uiCouldNotOpenThePDFPrintDialog.
  ///
  /// In en, this message translates to:
  /// **'Could not open the PDF print dialog: {value0}'**
  String uiCouldNotOpenThePDFPrintDialog(String value0);

  /// No description provided for @uiCouldNotOpenTheImagePicker.
  ///
  /// In en, this message translates to:
  /// **'Could not open the image picker.'**
  String get uiCouldNotOpenTheImagePicker;

  /// No description provided for @uiCouldNotOpenTheShareSheet.
  ///
  /// In en, this message translates to:
  /// **'Could not open the share sheet: {value0}'**
  String uiCouldNotOpenTheShareSheet(String value0);

  /// No description provided for @uiCouldNotReadDeviceLocationYouCanEnterCoordinates.
  ///
  /// In en, this message translates to:
  /// **'Could not read device location. You can enter coordinates manually.'**
  String get uiCouldNotReadDeviceLocationYouCanEnterCoordinates;

  /// No description provided for @uiCouldNotReadThatPhotoPleaseChooseAnotherOne.
  ///
  /// In en, this message translates to:
  /// **'Could not read that photo. Please choose another one.'**
  String get uiCouldNotReadThatPhotoPleaseChooseAnotherOne;

  /// No description provided for @uiCouldNotRecordSale.
  ///
  /// In en, this message translates to:
  /// **'Could not record sale: {value0}'**
  String uiCouldNotRecordSale(String value0);

  /// No description provided for @uiCouldNotSaveBuyerPleaseRetry.
  ///
  /// In en, this message translates to:
  /// **'Could not save buyer. Please retry.'**
  String get uiCouldNotSaveBuyerPleaseRetry;

  /// No description provided for @uiCouldNotSaveBuyer.
  ///
  /// In en, this message translates to:
  /// **'Could not save buyer: {value0}'**
  String uiCouldNotSaveBuyer(String value0);

  /// No description provided for @uiCouldNotSaveFertilizerPleaseTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Could not save fertilizer. Please try again.'**
  String get uiCouldNotSaveFertilizerPleaseTryAgain;

  /// No description provided for @uiCouldNotSaveTheFarmProfile.
  ///
  /// In en, this message translates to:
  /// **'Could not save the farm profile.'**
  String get uiCouldNotSaveTheFarmProfile;

  /// No description provided for @uiCouldNotSaveTheRecipePleaseTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Could not save the recipe. Please try again.'**
  String get uiCouldNotSaveTheRecipePleaseTryAgain;

  /// No description provided for @uiCouldNotSaveTheRecordPleaseRetry.
  ///
  /// In en, this message translates to:
  /// **'Could not save the record. Please retry.'**
  String get uiCouldNotSaveTheRecordPleaseRetry;

  /// No description provided for @uiCouldNotSaveThisPlan.
  ///
  /// In en, this message translates to:
  /// **'Could not save this plan ({value0}).'**
  String uiCouldNotSaveThisPlan(String value0);

  /// No description provided for @uiCouldNotSaveThisPlanOnThisDevice.
  ///
  /// In en, this message translates to:
  /// **'Could not save this plan on this device.'**
  String get uiCouldNotSaveThisPlanOnThisDevice;

  /// No description provided for @uiCouldNotSavePleaseRetry.
  ///
  /// In en, this message translates to:
  /// **'Could not save. Please retry.'**
  String get uiCouldNotSavePleaseRetry;

  /// No description provided for @uiCouldNotUpdateChecklist.
  ///
  /// In en, this message translates to:
  /// **'Could not update checklist: {value0}'**
  String uiCouldNotUpdateChecklist(String value0);

  /// No description provided for @uiCouldNotUpdateTasksCheckYourConnectionAndTry.
  ///
  /// In en, this message translates to:
  /// **'Could not update tasks. Check your connection and try again.'**
  String get uiCouldNotUpdateTasksCheckYourConnectionAndTry;

  /// No description provided for @uiCountryChangedYourSavedPhoneNumberWillRemainUnchanged.
  ///
  /// In en, this message translates to:
  /// **'Country changed. Your saved phone number will remain unchanged until you edit it.'**
  String get uiCountryChangedYourSavedPhoneNumberWillRemainUnchanged;

  /// No description provided for @uiCountryPlus.
  ///
  /// In en, this message translates to:
  /// **'Country {value0}, plus {value1}'**
  String uiCountryPlus(String value0, String value1);

  /// No description provided for @uiCrates.
  ///
  /// In en, this message translates to:
  /// **'Crates'**
  String get uiCrates;

  /// No description provided for @uiCreateAnotherPlan.
  ///
  /// In en, this message translates to:
  /// **'Create Another Plan'**
  String get uiCreateAnotherPlan;

  /// No description provided for @uiCreateNewRecipe.
  ///
  /// In en, this message translates to:
  /// **'Create New Recipe'**
  String get uiCreateNewRecipe;

  /// No description provided for @uiCreateACropOrGreenhousePlanFirst.
  ///
  /// In en, this message translates to:
  /// **'Create a crop or greenhouse plan first.'**
  String get uiCreateACropOrGreenhousePlanFirst;

  /// No description provided for @uiCreateACustomPlanStepByStep.
  ///
  /// In en, this message translates to:
  /// **'Create a custom plan step by step.'**
  String get uiCreateACustomPlanStepByStep;

  /// No description provided for @uiCreateAGreenhousePlanBeforeAddingARecord.
  ///
  /// In en, this message translates to:
  /// **'Create a greenhouse plan before adding a record.'**
  String get uiCreateAGreenhousePlanBeforeAddingARecord;

  /// No description provided for @uiCreateAPlanBeforeRecordingGreenhouseActivity.
  ///
  /// In en, this message translates to:
  /// **'Create a plan before recording greenhouse activity.'**
  String get uiCreateAPlanBeforeRecordingGreenhouseActivity;

  /// No description provided for @uiCreateAPlanToConfigureYourFarmLocationStructure.
  ///
  /// In en, this message translates to:
  /// **'Create a plan to configure your farm location, structure and crop layout.'**
  String get uiCreateAPlanToConfigureYourFarmLocationStructure;

  /// No description provided for @uiCreateGreenhousePlan.
  ///
  /// In en, this message translates to:
  /// **'Create greenhouse plan'**
  String get uiCreateGreenhousePlan;

  /// No description provided for @uiCreatedByTheGreenPlanDevelopmentTeamWithAFocus.
  ///
  /// In en, this message translates to:
  /// **'Created by the GreenPlan development team, with a focus on practical tools for farming and greenhouse management.'**
  String get uiCreatedByTheGreenPlanDevelopmentTeamWithAFocus;

  /// No description provided for @uiCropPlan.
  ///
  /// In en, this message translates to:
  /// **'Crop / Plan'**
  String get uiCropPlan;

  /// No description provided for @uiCropCycle.
  ///
  /// In en, this message translates to:
  /// **'Crop Cycle'**
  String get uiCropCycle;

  /// No description provided for @uiCropRecommendation.
  ///
  /// In en, this message translates to:
  /// **'Crop Recommendation'**
  String get uiCropRecommendation;

  /// No description provided for @uiCropAndFertilizer.
  ///
  /// In en, this message translates to:
  /// **'Crop and fertilizer'**
  String get uiCropAndFertilizer;

  /// No description provided for @uiCropDeleted.
  ///
  /// In en, this message translates to:
  /// **'Crop deleted.'**
  String get uiCropDeleted;

  /// No description provided for @uiCropHealthToolsAndAnAIFarmingAssistantHelp.
  ///
  /// In en, this message translates to:
  /// **'Crop health tools and an AI farming assistant help you explore growing questions alongside your farm information.'**
  String get uiCropHealthToolsAndAnAIFarmingAssistantHelp;

  /// No description provided for @uiCropHistory.
  ///
  /// In en, this message translates to:
  /// **'Crop history'**
  String get uiCropHistory;

  /// No description provided for @uiCropName.
  ///
  /// In en, this message translates to:
  /// **'Crop name'**
  String get uiCropName;

  /// No description provided for @uiCropPlanfc3c2d.
  ///
  /// In en, this message translates to:
  /// **'Crop plan'**
  String get uiCropPlanfc3c2d;

  /// No description provided for @uiCropRecommendations.
  ///
  /// In en, this message translates to:
  /// **'Crop recommendations'**
  String get uiCropRecommendations;

  /// No description provided for @uiCurrentConditions.
  ///
  /// In en, this message translates to:
  /// **'Current conditions'**
  String get uiCurrentConditions;

  /// No description provided for @uiCurrentConditionsAreUnavailableTryAgainLater.
  ///
  /// In en, this message translates to:
  /// **'Current conditions are unavailable. Try again later.'**
  String get uiCurrentConditionsAreUnavailableTryAgainLater;

  /// No description provided for @uiCurrentCropCycle.
  ///
  /// In en, this message translates to:
  /// **'Current crop cycle'**
  String get uiCurrentCropCycle;

  /// No description provided for @uiCurrentMixConfigurationForThisSession.
  ///
  /// In en, this message translates to:
  /// **'Current mix configuration for this session.'**
  String get uiCurrentMixConfigurationForThisSession;

  /// No description provided for @uiCurrentProfilePhotoFor.
  ///
  /// In en, this message translates to:
  /// **'Current profile photo for {value0}'**
  String uiCurrentProfilePhotoFor(String value0);

  /// No description provided for @uiDEVELOPMENTPREVIEWDemoValuesRecipesStayInThisSession.
  ///
  /// In en, this message translates to:
  /// **'DEVELOPMENT PREVIEW | demo values; recipes stay in this session.'**
  String get uiDEVELOPMENTPREVIEWDemoValuesRecipesStayInThisSession;

  /// No description provided for @uiDEVELOPMENTPREVIEWNoInventoryChanges.
  ///
  /// In en, this message translates to:
  /// **'DEVELOPMENT PREVIEW | no inventory changes'**
  String get uiDEVELOPMENTPREVIEWNoInventoryChanges;

  /// No description provided for @uiDeletePlan.
  ///
  /// In en, this message translates to:
  /// **'Delete Plan'**
  String get uiDeletePlan;

  /// No description provided for @uiDeleteActivity.
  ///
  /// In en, this message translates to:
  /// **'Delete activity?'**
  String get uiDeleteActivity;

  /// No description provided for @uiDeleteFeeding.
  ///
  /// In en, this message translates to:
  /// **'Delete feeding?'**
  String get uiDeleteFeeding;

  /// No description provided for @uiDeleteFertilizer.
  ///
  /// In en, this message translates to:
  /// **'Delete fertilizer?'**
  String get uiDeleteFertilizer;

  /// No description provided for @uiDeleteGreenhousePlan.
  ///
  /// In en, this message translates to:
  /// **'Delete greenhouse plan?'**
  String get uiDeleteGreenhousePlan;

  /// No description provided for @uiDeleteHarvest.
  ///
  /// In en, this message translates to:
  /// **'Delete harvest'**
  String get uiDeleteHarvest;

  /// No description provided for @uiDeleteHarvestc22db5.
  ///
  /// In en, this message translates to:
  /// **'Delete harvest?'**
  String get uiDeleteHarvestc22db5;

  /// No description provided for @uiDeleteRecord.
  ///
  /// In en, this message translates to:
  /// **'Delete record'**
  String get uiDeleteRecord;

  /// No description provided for @uiDeleteReminder.
  ///
  /// In en, this message translates to:
  /// **'Delete reminder'**
  String get uiDeleteReminder;

  /// No description provided for @uiDeleteThisRecipeThisCannotBeUndone.
  ///
  /// In en, this message translates to:
  /// **'Delete this recipe? This cannot be undone.'**
  String get uiDeleteThisRecipeThisCannotBeUndone;

  /// No description provided for @uiDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete {value0}'**
  String uiDelete(String value0);

  /// No description provided for @uiDeleteRecipeForPlants.
  ///
  /// In en, this message translates to:
  /// **'Delete {value0} recipe for {value1} plants'**
  String uiDeleteRecipeForPlants(String value0, String value1);

  /// No description provided for @uiDeleteThisCannotBeUndone.
  ///
  /// In en, this message translates to:
  /// **'Delete “{value0}”? This cannot be undone.'**
  String uiDeleteThisCannotBeUndone(String value0);

  /// No description provided for @uiDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted {value0}.'**
  String uiDeleted(String value0);

  /// No description provided for @uiDeletingFeedingWaitingForServerAcknowledgement.
  ///
  /// In en, this message translates to:
  /// **'Deleting feeding, waiting for server acknowledgement'**
  String get uiDeletingFeedingWaitingForServerAcknowledgement;

  /// No description provided for @uiDeletingRecipe.
  ///
  /// In en, this message translates to:
  /// **'Deleting {value0} recipe'**
  String uiDeletingRecipe(String value0);

  /// No description provided for @uiDeletionPendingCloudConfirmationIfOfflineItWillWait.
  ///
  /// In en, this message translates to:
  /// **'Deletion pending cloud confirmation. If offline, it will wait for reconnection.'**
  String get uiDeletionPendingCloudConfirmationIfOfflineItWillWait;

  /// No description provided for @uiDeletionWasNotConfirmedCheckYourConnectionAndRetry.
  ///
  /// In en, this message translates to:
  /// **'Deletion was not confirmed. Check your connection and retry.'**
  String get uiDeletionWasNotConfirmedCheckYourConnectionAndRetry;

  /// No description provided for @uiDeletionWasNotConfirmedYourRecipeIsStillShown.
  ///
  /// In en, this message translates to:
  /// **'Deletion was not confirmed. Your recipe is still shown; retry when ready.'**
  String get uiDeletionWasNotConfirmedYourRecipeIsStillShown;

  /// No description provided for @uiDemoLedgerSampleData.
  ///
  /// In en, this message translates to:
  /// **'Demo ledger • sample data'**
  String get uiDemoLedgerSampleData;

  /// No description provided for @uiDescriptionNotes.
  ///
  /// In en, this message translates to:
  /// **'Description / notes'**
  String get uiDescriptionNotes;

  /// No description provided for @uiDesignThePlantingLayoutAndGrowingSetup.
  ///
  /// In en, this message translates to:
  /// **'Design the planting layout and growing setup.'**
  String get uiDesignThePlantingLayoutAndGrowingSetup;

  /// No description provided for @uiDeviceNotificationsAreAvailableOnAndroidAndIOS.
  ///
  /// In en, this message translates to:
  /// **'Device notifications are available on Android and iOS.'**
  String get uiDeviceNotificationsAreAvailableOnAndroidAndIOS;

  /// No description provided for @uiDictateAQuestion.
  ///
  /// In en, this message translates to:
  /// **'Dictate a question'**
  String get uiDictateAQuestion;

  /// No description provided for @uiDimensions.
  ///
  /// In en, this message translates to:
  /// **'Dimensions'**
  String get uiDimensions;

  /// No description provided for @uiDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get uiDiscard;

  /// No description provided for @uiDiscardChanges.
  ///
  /// In en, this message translates to:
  /// **'Discard changes?'**
  String get uiDiscardChanges;

  /// No description provided for @uiDismissIntroduction.
  ///
  /// In en, this message translates to:
  /// **'Dismiss introduction'**
  String get uiDismissIntroduction;

  /// No description provided for @uiDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get uiDraft;

  /// No description provided for @uiDrafts.
  ///
  /// In en, this message translates to:
  /// **'Drafts'**
  String get uiDrafts;

  /// No description provided for @uiEN.
  ///
  /// In en, this message translates to:
  /// **'EN'**
  String get uiEN;

  /// No description provided for @uiESTIMATEDTOTAL.
  ///
  /// In en, this message translates to:
  /// **'ESTIMATED TOTAL'**
  String get uiESTIMATEDTOTAL;

  /// No description provided for @uiEXPECTED.
  ///
  /// In en, this message translates to:
  /// **'EXPECTED'**
  String get uiEXPECTED;

  /// No description provided for @uiEditPlan.
  ///
  /// In en, this message translates to:
  /// **'Edit Plan'**
  String get uiEditPlan;

  /// No description provided for @uiEditBuyer.
  ///
  /// In en, this message translates to:
  /// **'Edit buyer'**
  String get uiEditBuyer;

  /// No description provided for @uiEditFarmLocation.
  ///
  /// In en, this message translates to:
  /// **'Edit farm location'**
  String get uiEditFarmLocation;

  /// No description provided for @uiEditFarmObservations.
  ///
  /// In en, this message translates to:
  /// **'Edit farm observations'**
  String get uiEditFarmObservations;

  /// No description provided for @uiEditFeeding.
  ///
  /// In en, this message translates to:
  /// **'Edit feeding'**
  String get uiEditFeeding;

  /// No description provided for @uiEditHarvest.
  ///
  /// In en, this message translates to:
  /// **'Edit harvest'**
  String get uiEditHarvest;

  /// No description provided for @uiEditLayout.
  ///
  /// In en, this message translates to:
  /// **'Edit layout'**
  String get uiEditLayout;

  /// No description provided for @uiEditLocation.
  ///
  /// In en, this message translates to:
  /// **'Edit location'**
  String get uiEditLocation;

  /// No description provided for @uiEditRecord.
  ///
  /// In en, this message translates to:
  /// **'Edit record'**
  String get uiEditRecord;

  /// No description provided for @uiEditSale.
  ///
  /// In en, this message translates to:
  /// **'Edit sale'**
  String get uiEditSale;

  /// No description provided for @uiEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit {value0}'**
  String uiEdit(String value0);

  /// No description provided for @uiEditPrice.
  ///
  /// In en, this message translates to:
  /// **'Edit {value0} price'**
  String uiEditPrice(String value0);

  /// No description provided for @uiElevationUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Elevation: unavailable'**
  String get uiElevationUnavailable;

  /// No description provided for @uiEnded.
  ///
  /// In en, this message translates to:
  /// **'Ended {value0}'**
  String uiEnded(String value0);

  /// No description provided for @uiEnterMeasurements.
  ///
  /// In en, this message translates to:
  /// **'Enter Measurements'**
  String get uiEnterMeasurements;

  /// No description provided for @uiEnterACropDurationFromToDays.
  ///
  /// In en, this message translates to:
  /// **'Enter a crop duration from 1 to 1500 days.'**
  String get uiEnterACropDurationFromToDays;

  /// No description provided for @uiEnterACropNameBetweenAndCharacters.
  ///
  /// In en, this message translates to:
  /// **'Enter a crop name between 2 and 30 characters.'**
  String get uiEnterACropNameBetweenAndCharacters;

  /// No description provided for @uiEnterAName.
  ///
  /// In en, this message translates to:
  /// **'Enter a name'**
  String get uiEnterAName;

  /// No description provided for @uiEnterANationalNumberItIsSavedInE.
  ///
  /// In en, this message translates to:
  /// **'Enter a national number; it is saved in E.164 format.'**
  String get uiEnterANationalNumberItIsSavedInE;

  /// No description provided for @uiEnterAPositiveMeasurement.
  ///
  /// In en, this message translates to:
  /// **'Enter a positive measurement.'**
  String get uiEnterAPositiveMeasurement;

  /// No description provided for @uiEnterAValidAisleWidthAndTierCount.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid aisle width and tier count.'**
  String get uiEnterAValidAisleWidthAndTierCount;

  /// No description provided for @uiEnterAValidAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid amount'**
  String get uiEnterAValidAmount;

  /// No description provided for @uiEnterAValidPlanNameCropAndMeasurements.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid plan name, crop and measurements.'**
  String get uiEnterAValidPlanNameCropAndMeasurements;

  /// No description provided for @uiEnterPositiveValuesAboveToCalculateYourMix.
  ///
  /// In en, this message translates to:
  /// **'Enter positive values above to calculate your mix.'**
  String get uiEnterPositiveValuesAboveToCalculateYourMix;

  /// No description provided for @uiEnterTheActualMeasurementsOfYourLandOrCurrent.
  ///
  /// In en, this message translates to:
  /// **'Enter the actual measurements of your land or current greenhouse.'**
  String get uiEnterTheActualMeasurementsOfYourLandOrCurrent;

  /// No description provided for @uiEnterTheKeyDetailsOfYourGreenhousePlanAnd.
  ///
  /// In en, this message translates to:
  /// **'Enter the key details of your greenhouse plan and crop.'**
  String get uiEnterTheKeyDetailsOfYourGreenhousePlanAnd;

  /// No description provided for @uiEnterTheValuesForThisMix.
  ///
  /// In en, this message translates to:
  /// **'Enter the values for this mix.'**
  String get uiEnterTheValuesForThisMix;

  /// No description provided for @uiEnterValidLayoutCountsAndSpacing.
  ///
  /// In en, this message translates to:
  /// **'Enter valid layout counts and spacing.'**
  String get uiEnterValidLayoutCountsAndSpacing;

  /// No description provided for @uiEnterYourOwnQuantitiesNoFertilizerDoseIsRecommended.
  ///
  /// In en, this message translates to:
  /// **'Enter your own quantities. No fertilizer dose is recommended here.'**
  String get uiEnterYourOwnQuantitiesNoFertilizerDoseIsRecommended;

  /// No description provided for @uiEst.
  ///
  /// In en, this message translates to:
  /// **'Est.'**
  String get uiEst;

  /// No description provided for @uiEstKg.
  ///
  /// In en, this message translates to:
  /// **'Est. {value0} kg'**
  String uiEstKg(String value0);

  /// No description provided for @uiEstimatedMarketAverageTapThePriceToEdit.
  ///
  /// In en, this message translates to:
  /// **'Estimated market average. Tap the price to edit.'**
  String get uiEstimatedMarketAverageTapThePriceToEdit;

  /// No description provided for @uiEstimatedPrice.
  ///
  /// In en, this message translates to:
  /// **'Estimated price'**
  String get uiEstimatedPrice;

  /// No description provided for @uiExampleRangeOnlyThisIsAUserEnteredRate.
  ///
  /// In en, this message translates to:
  /// **'Example range only. This is a user-entered rate, not a recommendation. Confirm the dose on the product label.'**
  String get uiExampleRangeOnlyThisIsAUserEnteredRate;

  /// No description provided for @uiExpectedEventsCouldNotBeLoadedCheckYourConnection.
  ///
  /// In en, this message translates to:
  /// **'Expected events could not be loaded. Check your connection and try again.'**
  String get uiExpectedEventsCouldNotBeLoadedCheckYourConnection;

  /// No description provided for @uiExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get uiExpense;

  /// No description provided for @uiExploreCropsPlanTasksCheckWeatherRecordIncomeAnd.
  ///
  /// In en, this message translates to:
  /// **'Explore crops, plan tasks, check weather, record income and expenses, and review your farm performance.'**
  String get uiExploreCropsPlanTasksCheckWeatherRecordIncomeAnd;

  /// No description provided for @uiExploreDemo.
  ///
  /// In en, this message translates to:
  /// **'Explore demo'**
  String get uiExploreDemo;

  /// No description provided for @uiExportAnalyticsPDF.
  ///
  /// In en, this message translates to:
  /// **'Export analytics PDF'**
  String get uiExportAnalyticsPDF;

  /// No description provided for @uiExportBillOfMaterials.
  ///
  /// In en, this message translates to:
  /// **'Export bill of materials'**
  String get uiExportBillOfMaterials;

  /// No description provided for @uiExportIsReadyToConnectToYourPDFWorkflow.
  ///
  /// In en, this message translates to:
  /// **'Export is ready to connect to your PDF workflow.'**
  String get uiExportIsReadyToConnectToYourPDFWorkflow;

  /// No description provided for @uiFARMHEALTHSCORE.
  ///
  /// In en, this message translates to:
  /// **'FARM HEALTH SCORE'**
  String get uiFARMHEALTHSCORE;

  /// No description provided for @uiFERTILIZER.
  ///
  /// In en, this message translates to:
  /// **'FERTILIZER'**
  String get uiFERTILIZER;

  /// No description provided for @uiFailedToInitializeAIPleaseCheckYourConnection.
  ///
  /// In en, this message translates to:
  /// **'Failed to initialize AI. Please check your connection.'**
  String get uiFailedToInitializeAIPleaseCheckYourConnection;

  /// No description provided for @uiFailedToStoreDataDueToAnErrorPlease.
  ///
  /// In en, this message translates to:
  /// **'Failed to store data due to an error. Please try again later.\nError: {value0}'**
  String uiFailedToStoreDataDueToAnErrorPlease(String value0);

  /// No description provided for @uiFarmInsight.
  ///
  /// In en, this message translates to:
  /// **'Farm insight'**
  String get uiFarmInsight;

  /// No description provided for @uiFarmInsights.
  ///
  /// In en, this message translates to:
  /// **'Farm insights'**
  String get uiFarmInsights;

  /// No description provided for @uiFarmLocation.
  ///
  /// In en, this message translates to:
  /// **'Farm location'**
  String get uiFarmLocation;

  /// No description provided for @uiFarmLocationConditions.
  ///
  /// In en, this message translates to:
  /// **'Farm location & conditions'**
  String get uiFarmLocationConditions;

  /// No description provided for @uiFarmPlan.
  ///
  /// In en, this message translates to:
  /// **'Farm plan'**
  String get uiFarmPlan;

  /// No description provided for @uiFeedingDeleted.
  ///
  /// In en, this message translates to:
  /// **'Feeding deleted.'**
  String get uiFeedingDeleted;

  /// No description provided for @uiFeedingSavedShowingAllStatusesForItsCropPlan.
  ///
  /// In en, this message translates to:
  /// **'Feeding saved. Showing all statuses for its crop plan.'**
  String get uiFeedingSavedShowingAllStatusesForItsCropPlan;

  /// No description provided for @uiFertilizerSchedule.
  ///
  /// In en, this message translates to:
  /// **'Fertilizer Schedule'**
  String get uiFertilizerSchedule;

  /// No description provided for @uiFertilizerAdded.
  ///
  /// In en, this message translates to:
  /// **'Fertilizer added.'**
  String get uiFertilizerAdded;

  /// No description provided for @uiFertilizerApplicationLogged.
  ///
  /// In en, this message translates to:
  /// **'Fertilizer application logged'**
  String get uiFertilizerApplicationLogged;

  /// No description provided for @uiFertilizerDeleted.
  ///
  /// In en, this message translates to:
  /// **'Fertilizer deleted.'**
  String get uiFertilizerDeleted;

  /// No description provided for @uiFertilizerProduct.
  ///
  /// In en, this message translates to:
  /// **'Fertilizer product'**
  String get uiFertilizerProduct;

  /// No description provided for @uiFertilizerUpdated.
  ///
  /// In en, this message translates to:
  /// **'Fertilizer updated.'**
  String get uiFertilizerUpdated;

  /// No description provided for @uiFillInTheDetailsBelowToSaveThisCollection.
  ///
  /// In en, this message translates to:
  /// **'Fill in the details below to save this collection.'**
  String get uiFillInTheDetailsBelowToSaveThisCollection;

  /// No description provided for @uiFilterRecipes.
  ///
  /// In en, this message translates to:
  /// **'Filter recipes'**
  String get uiFilterRecipes;

  /// No description provided for @uiFinalPartialBatch.
  ///
  /// In en, this message translates to:
  /// **'Final partial batch: {value0}.'**
  String uiFinalPartialBatch(String value0);

  /// No description provided for @uiFirebaseStartupIsCurrentlyConfiguredForAndroidAndWeb.
  ///
  /// In en, this message translates to:
  /// **'Firebase startup is currently configured for Android and Web.'**
  String get uiFirebaseStartupIsCurrentlyConfiguredForAndroidAndWeb;

  /// No description provided for @uiFollowTheGuidedTimerToMixEachBatchAccurately.
  ///
  /// In en, this message translates to:
  /// **'Follow the guided timer to mix each batch accurately.'**
  String get uiFollowTheGuidedTimerToMixEachBatchAccurately;

  /// No description provided for @uiFollowTheStepsBelowToPrepareYourFertilizerMix.
  ///
  /// In en, this message translates to:
  /// **'Follow the steps below to prepare your fertilizer mix.'**
  String get uiFollowTheStepsBelowToPrepareYourFertilizerMix;

  /// No description provided for @uiFollowTheseStepsWhileTheTimerIsRunning.
  ///
  /// In en, this message translates to:
  /// **'Follow these steps while the timer is running.'**
  String get uiFollowTheseStepsWhileTheTimerIsRunning;

  /// No description provided for @uiForYourLedgerRecordsInSalesAndInCosts.
  ///
  /// In en, this message translates to:
  /// **'For {value0}, your ledger records {value1} in sales and {value2} in costs. '**
  String uiForYourLedgerRecordsInSalesAndInCosts(
      String value0, String value1, String value2);

  /// No description provided for @uiForecastBasedOnYourHarvestHistory.
  ///
  /// In en, this message translates to:
  /// **'Forecast based on your harvest history'**
  String get uiForecastBasedOnYourHarvestHistory;

  /// No description provided for @uiForecastDate.
  ///
  /// In en, this message translates to:
  /// **'Forecast date'**
  String get uiForecastDate;

  /// No description provided for @uiFromYourPlanOrProductLabel.
  ///
  /// In en, this message translates to:
  /// **'From your plan or product label'**
  String get uiFromYourPlanOrProductLabel;

  /// No description provided for @uiGenerateBillOfMaterials.
  ///
  /// In en, this message translates to:
  /// **'Generate Bill of Materials'**
  String get uiGenerateBillOfMaterials;

  /// No description provided for @uiGenerateEditablePlan.
  ///
  /// In en, this message translates to:
  /// **'Generate Editable Plan'**
  String get uiGenerateEditablePlan;

  /// No description provided for @uiGenerateAnEditablePlanFromYourLand.
  ///
  /// In en, this message translates to:
  /// **'Generate an editable plan from your land.'**
  String get uiGenerateAnEditablePlanFromYourLand;

  /// No description provided for @uiGoBack.
  ///
  /// In en, this message translates to:
  /// **'Go back'**
  String get uiGoBack;

  /// No description provided for @uiGramsLitresPerPlantDoses.
  ///
  /// In en, this message translates to:
  /// **'Grams, litres & per-plant doses'**
  String get uiGramsLitresPerPlantDoses;

  /// No description provided for @uiGreen.
  ///
  /// In en, this message translates to:
  /// **'Green'**
  String get uiGreen;

  /// No description provided for @uiGreenPlanAnalyticsPreview.
  ///
  /// In en, this message translates to:
  /// **'GreenPlan Analytics Preview'**
  String get uiGreenPlanAnalyticsPreview;

  /// No description provided for @uiGreenPlanFinance.
  ///
  /// In en, this message translates to:
  /// **'GreenPlan Finance'**
  String get uiGreenPlanFinance;

  /// No description provided for @uiGreenPlanUIPreview.
  ///
  /// In en, this message translates to:
  /// **'GreenPlan UI Preview'**
  String get uiGreenPlanUIPreview;

  /// No description provided for @uiGreenPlanBringsEverydayFarmPlanningIntoOnePlaceHelping.
  ///
  /// In en, this message translates to:
  /// **'GreenPlan brings everyday farm planning into one place, helping growers organise their work and make informed decisions.'**
  String get uiGreenPlanBringsEverydayFarmPlanningIntoOnePlaceHelping;

  /// No description provided for @uiGreenPlanCouldNotStart.
  ///
  /// In en, this message translates to:
  /// **'GreenPlan could not start'**
  String get uiGreenPlanCouldNotStart;

  /// No description provided for @uiGreenPlanDoesNotCurrentlyHaveANotificationInboxOr.
  ///
  /// In en, this message translates to:
  /// **'GreenPlan does not currently have a notification inbox or unread-notification service.'**
  String get uiGreenPlanDoesNotCurrentlyHaveANotificationInboxOr;

  /// No description provided for @uiGreenPlanLogo.
  ///
  /// In en, this message translates to:
  /// **'GreenPlan logo'**
  String get uiGreenPlanLogo;

  /// No description provided for @uiGreenPlanPlatformNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'GreenPlan platform not configured'**
  String get uiGreenPlanPlatformNotConfigured;

  /// No description provided for @uiGreenPlanStartupError.
  ///
  /// In en, this message translates to:
  /// **'GreenPlan startup error'**
  String get uiGreenPlanStartupError;

  /// No description provided for @uiGreenPlanFertilizerCalculatorDEMO.
  ///
  /// In en, this message translates to:
  /// **'GreenPlan · Fertilizer Calculator DEMO'**
  String get uiGreenPlanFertilizerCalculatorDEMO;

  /// No description provided for @uiGreenhousePlot.
  ///
  /// In en, this message translates to:
  /// **'Greenhouse / plot'**
  String get uiGreenhousePlot;

  /// No description provided for @uiGreenhouseDesigner.
  ///
  /// In en, this message translates to:
  /// **'Greenhouse Designer'**
  String get uiGreenhouseDesigner;

  /// No description provided for @uiGreenhousePlanCreated.
  ///
  /// In en, this message translates to:
  /// **'Greenhouse Plan Created!'**
  String get uiGreenhousePlanCreated;

  /// No description provided for @uiGreenhouseActions.
  ///
  /// In en, this message translates to:
  /// **'Greenhouse actions'**
  String get uiGreenhouseActions;

  /// No description provided for @uiGreenhouseDashboard.
  ///
  /// In en, this message translates to:
  /// **'Greenhouse dashboard'**
  String get uiGreenhouseDashboard;

  /// No description provided for @uiGreenhouseMeasurementsCropCyclesAndFarmRecordsAreKept.
  ///
  /// In en, this message translates to:
  /// **'Greenhouse measurements, crop cycles and farm records are kept in a user-scoped plan.'**
  String get uiGreenhouseMeasurementsCropCyclesAndFarmRecordsAreKept;

  /// No description provided for @uiGrowingDetails.
  ///
  /// In en, this message translates to:
  /// **'Growing details'**
  String get uiGrowingDetails;

  /// No description provided for @uiGrowingGuide.
  ///
  /// In en, this message translates to:
  /// **'Growing guide'**
  String get uiGrowingGuide;

  /// No description provided for @uiGrowingSetup.
  ///
  /// In en, this message translates to:
  /// **'Growing setup'**
  String get uiGrowingSetup;

  /// No description provided for @uiGrowingSystem.
  ///
  /// In en, this message translates to:
  /// **'Growing system'**
  String get uiGrowingSystem;

  /// No description provided for @uiGrowthCalendar.
  ///
  /// In en, this message translates to:
  /// **'Growth Calendar'**
  String get uiGrowthCalendar;

  /// No description provided for @uiHARVESTWEIGHT.
  ///
  /// In en, this message translates to:
  /// **'HARVEST WEIGHT'**
  String get uiHARVESTWEIGHT;

  /// No description provided for @uiHarvestDetail.
  ///
  /// In en, this message translates to:
  /// **'Harvest Detail'**
  String get uiHarvestDetail;

  /// No description provided for @uiHarvestPrediction.
  ///
  /// In en, this message translates to:
  /// **'Harvest Prediction'**
  String get uiHarvestPrediction;

  /// No description provided for @uiHarvestActions.
  ///
  /// In en, this message translates to:
  /// **'Harvest actions'**
  String get uiHarvestActions;

  /// No description provided for @uiHarvestHistory.
  ///
  /// In en, this message translates to:
  /// **'Harvest history'**
  String get uiHarvestHistory;

  /// No description provided for @uiHarvestLogged.
  ///
  /// In en, this message translates to:
  /// **'Harvest logged'**
  String get uiHarvestLogged;

  /// No description provided for @uiHarvestReminders.
  ///
  /// In en, this message translates to:
  /// **'Harvest reminders'**
  String get uiHarvestReminders;

  /// No description provided for @uiHeavyRainfallExpectedMm.
  ///
  /// In en, this message translates to:
  /// **'Heavy rainfall expected ({value0} mm)'**
  String uiHeavyRainfallExpectedMm(String value0);

  /// No description provided for @uiHeightM.
  ///
  /// In en, this message translates to:
  /// **'Height (m) *'**
  String get uiHeightM;

  /// No description provided for @uiHighTemperatureExpectedC.
  ///
  /// In en, this message translates to:
  /// **'High temperature expected ({value0}°C)'**
  String uiHighTemperatureExpectedC(String value0);

  /// No description provided for @uiHistoricalForecastAccuracy.
  ///
  /// In en, this message translates to:
  /// **'Historical forecast accuracy'**
  String get uiHistoricalForecastAccuracy;

  /// No description provided for @uiHowCanIHelpToday.
  ///
  /// In en, this message translates to:
  /// **'How can I help today?'**
  String get uiHowCanIHelpToday;

  /// No description provided for @uiHowCropMatchesWork.
  ///
  /// In en, this message translates to:
  /// **'How crop matches work'**
  String get uiHowCropMatchesWork;

  /// No description provided for @uiHumidityWindKmH.
  ///
  /// In en, this message translates to:
  /// **'Humidity {value0}% • Wind {value1} km/h'**
  String uiHumidityWindKmH(String value0, String value1);

  /// No description provided for @uiIVerifiedMyEmail.
  ///
  /// In en, this message translates to:
  /// **'I verified my email'**
  String get uiIVerifiedMyEmail;

  /// No description provided for @uiImportAnExportedVcfContactsFile.
  ///
  /// In en, this message translates to:
  /// **'Import an exported .vcf contacts file.'**
  String get uiImportAnExportedVcfContactsFile;

  /// No description provided for @uiImportFarmRecords.
  ///
  /// In en, this message translates to:
  /// **'Import farm records'**
  String get uiImportFarmRecords;

  /// No description provided for @uiInventory.
  ///
  /// In en, this message translates to:
  /// **'Inventory'**
  String get uiInventory;

  /// No description provided for @uiIrrigationMethod.
  ///
  /// In en, this message translates to:
  /// **'Irrigation method'**
  String get uiIrrigationMethod;

  /// No description provided for @uiIrrigationSystem.
  ///
  /// In en, this message translates to:
  /// **'Irrigation system'**
  String get uiIrrigationSystem;

  /// No description provided for @uiJustSaved.
  ///
  /// In en, this message translates to:
  /// **'Just saved'**
  String get uiJustSaved;

  /// No description provided for @uiJustSavedIsShownFirst.
  ///
  /// In en, this message translates to:
  /// **'Just saved is shown first.'**
  String get uiJustSavedIsShownFirst;

  /// No description provided for @uiKeepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get uiKeepEditing;

  /// No description provided for @uiKeepOrPrepareThisMix.
  ///
  /// In en, this message translates to:
  /// **'Keep or prepare this mix'**
  String get uiKeepOrPrepareThisMix;

  /// No description provided for @uiKeepYourAccountDetailsUpToDate.
  ///
  /// In en, this message translates to:
  /// **'Keep your account details up to date.'**
  String get uiKeepYourAccountDetailsUpToDate;

  /// No description provided for @uiKeepYourCropFeedingsInOnePlaceUseQuantities.
  ///
  /// In en, this message translates to:
  /// **'Keep your crop feedings in one place. Use quantities from your plan or product label.'**
  String get uiKeepYourCropFeedingsInOnePlaceUseQuantities;

  /// No description provided for @uiLandArea.
  ///
  /// In en, this message translates to:
  /// **'Land area'**
  String get uiLandArea;

  /// No description provided for @uiLandPhotoPreviewSavedOnThisDeviceOnlyNot.
  ///
  /// In en, this message translates to:
  /// **'Land photo preview\nSaved on this device only; not uploaded to Firestore.'**
  String get uiLandPhotoPreviewSavedOnThisDeviceOnlyNot;

  /// No description provided for @uiLastBatchL.
  ///
  /// In en, this message translates to:
  /// **'Last batch: {value0} L'**
  String uiLastBatchL(String value0);

  /// No description provided for @uiLatestCropScan.
  ///
  /// In en, this message translates to:
  /// **'Latest crop scan'**
  String get uiLatestCropScan;

  /// No description provided for @uiLatitude.
  ///
  /// In en, this message translates to:
  /// **'Latitude'**
  String get uiLatitude;

  /// No description provided for @uiLayoutConfig.
  ///
  /// In en, this message translates to:
  /// **'Layout &\nConfig'**
  String get uiLayoutConfig;

  /// No description provided for @uiLayoutConfiguration.
  ///
  /// In en, this message translates to:
  /// **'Layout & Configuration'**
  String get uiLayoutConfiguration;

  /// No description provided for @uiLayoutIrrigation.
  ///
  /// In en, this message translates to:
  /// **'Layout & irrigation'**
  String get uiLayoutIrrigation;

  /// No description provided for @uiLengthM.
  ///
  /// In en, this message translates to:
  /// **'Length (m)'**
  String get uiLengthM;

  /// No description provided for @uiLengthM21b92b.
  ///
  /// In en, this message translates to:
  /// **'Length (m) *'**
  String get uiLengthM21b92b;

  /// No description provided for @uiListening.
  ///
  /// In en, this message translates to:
  /// **'Listening?'**
  String get uiListening;

  /// No description provided for @uiLoadingFeedings.
  ///
  /// In en, this message translates to:
  /// **'Loading feedings'**
  String get uiLoadingFeedings;

  /// No description provided for @uiLoadingRecipes.
  ///
  /// In en, this message translates to:
  /// **'Loading recipes'**
  String get uiLoadingRecipes;

  /// No description provided for @uiLocalPhotoPreviewUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Local photo preview unavailable'**
  String get uiLocalPhotoPreviewUnavailable;

  /// No description provided for @uiLocationPermissionIsUnavailableYouCanEnterCoordinatesManually.
  ///
  /// In en, this message translates to:
  /// **'Location permission is unavailable. You can enter coordinates manually.'**
  String get uiLocationPermissionIsUnavailableYouCanEnterCoordinatesManually;

  /// No description provided for @uiLocationServicesAreTurnedOff.
  ///
  /// In en, this message translates to:
  /// **'Location services are turned off.'**
  String get uiLocationServicesAreTurnedOff;

  /// No description provided for @uiLogAHarvest.
  ///
  /// In en, this message translates to:
  /// **'Log a harvest'**
  String get uiLogAHarvest;

  /// No description provided for @uiLogASale.
  ///
  /// In en, this message translates to:
  /// **'Log a sale 💰'**
  String get uiLogASale;

  /// No description provided for @uiLogFertilizer.
  ///
  /// In en, this message translates to:
  /// **'Log fertilizer'**
  String get uiLogFertilizer;

  /// No description provided for @uiLogHarvest.
  ///
  /// In en, this message translates to:
  /// **'Log harvest'**
  String get uiLogHarvest;

  /// No description provided for @uiLogHarvestedYield.
  ///
  /// In en, this message translates to:
  /// **'Log harvested yield'**
  String get uiLogHarvestedYield;

  /// No description provided for @uiLogWatering.
  ///
  /// In en, this message translates to:
  /// **'Log watering'**
  String get uiLogWatering;

  /// No description provided for @uiLogsAndTaskDatesAreGrowerEnteredAIScan.
  ///
  /// In en, this message translates to:
  /// **'Logs and task dates are grower-entered. AI scan output is a screening aid, not a diagnosis.'**
  String get uiLogsAndTaskDatesAreGrowerEnteredAIScan;

  /// No description provided for @uiLongitude.
  ///
  /// In en, this message translates to:
  /// **'Longitude'**
  String get uiLongitude;

  /// No description provided for @uiLowTemperatureExpectedC.
  ///
  /// In en, this message translates to:
  /// **'Low temperature expected ({value0}°C)'**
  String uiLowTemperatureExpectedC(String value0);

  /// No description provided for @uiManageReminders.
  ///
  /// In en, this message translates to:
  /// **'Manage reminders'**
  String get uiManageReminders;

  /// No description provided for @uiManageYourGreenhouseMonitorCropsAndGrowSmarterWith.
  ///
  /// In en, this message translates to:
  /// **'Manage your greenhouse, monitor crops,\nand grow smarter with AI-powered support.'**
  String get uiManageYourGreenhouseMonitorCropsAndGrowSmarterWith;

  /// No description provided for @uiManageYourPersonalInformationAndProfilePhoto.
  ///
  /// In en, this message translates to:
  /// **'Manage your personal information and profile photo.'**
  String get uiManageYourPersonalInformationAndProfilePhoto;

  /// No description provided for @uiMarkAsCompleted.
  ///
  /// In en, this message translates to:
  /// **'Mark as completed'**
  String get uiMarkAsCompleted;

  /// No description provided for @uiMarkPaid.
  ///
  /// In en, this message translates to:
  /// **'Mark paid'**
  String get uiMarkPaid;

  /// No description provided for @uiMatchScoresAreStarterEstimatesBasedOnCropGrowing.
  ///
  /// In en, this message translates to:
  /// **'Match scores are starter estimates based on crop growing needs. Tap any crop to see its growing guide.'**
  String get uiMatchScoresAreStarterEstimatesBasedOnCropGrowing;

  /// No description provided for @uiMaterialsIrrigation.
  ///
  /// In en, this message translates to:
  /// **'Materials & irrigation'**
  String get uiMaterialsIrrigation;

  /// No description provided for @uiMeetGreenPlanAndOurPurpose.
  ///
  /// In en, this message translates to:
  /// **'Meet GreenPlan and our purpose'**
  String get uiMeetGreenPlanAndOurPurpose;

  /// No description provided for @uiMethod.
  ///
  /// In en, this message translates to:
  /// **'Method: {value0}'**
  String uiMethod(String value0);

  /// No description provided for @uiMicrophoneUnavailablePleaseTypeYourQuestion.
  ///
  /// In en, this message translates to:
  /// **'Microphone unavailable. Please type your question.'**
  String get uiMicrophoneUnavailablePleaseTypeYourQuestion;

  /// No description provided for @uiMixDetails.
  ///
  /// In en, this message translates to:
  /// **'Mix Details'**
  String get uiMixDetails;

  /// No description provided for @uiMixAndTimeDetails.
  ///
  /// In en, this message translates to:
  /// **'Mix and time details'**
  String get uiMixAndTimeDetails;

  /// No description provided for @uiMixQuantities.
  ///
  /// In en, this message translates to:
  /// **'Mix quantities'**
  String get uiMixQuantities;

  /// No description provided for @uiMixRate.
  ///
  /// In en, this message translates to:
  /// **'Mix rate'**
  String get uiMixRate;

  /// No description provided for @uiMixingSteps.
  ///
  /// In en, this message translates to:
  /// **'Mixing Steps'**
  String get uiMixingSteps;

  /// No description provided for @uiMixingChecklist.
  ///
  /// In en, this message translates to:
  /// **'Mixing checklist'**
  String get uiMixingChecklist;

  /// No description provided for @uiMonthlyYieldForecast.
  ///
  /// In en, this message translates to:
  /// **'Monthly yield forecast'**
  String get uiMonthlyYieldForecast;

  /// No description provided for @uiMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get uiMore;

  /// No description provided for @uiMoreCrops.
  ///
  /// In en, this message translates to:
  /// **'More crops'**
  String get uiMoreCrops;

  /// No description provided for @uiMyPlans.
  ///
  /// In en, this message translates to:
  /// **'My Plans'**
  String get uiMyPlans;

  /// No description provided for @uiNeverMissAFarmActivity.
  ///
  /// In en, this message translates to:
  /// **'Never miss a farm activity'**
  String get uiNeverMissAFarmActivity;

  /// No description provided for @uiNewCropPlan.
  ///
  /// In en, this message translates to:
  /// **'New Crop Plan'**
  String get uiNewCropPlan;

  /// No description provided for @uiNewGreenhousePlan.
  ///
  /// In en, this message translates to:
  /// **'New Greenhouse Plan'**
  String get uiNewGreenhousePlan;

  /// No description provided for @uiNewPlan.
  ///
  /// In en, this message translates to:
  /// **'New Plan'**
  String get uiNewPlan;

  /// No description provided for @uiNewConversation.
  ///
  /// In en, this message translates to:
  /// **'New conversation'**
  String get uiNewConversation;

  /// No description provided for @uiNewGreenhouseOf.
  ///
  /// In en, this message translates to:
  /// **'New greenhouse · 2 of 3'**
  String get uiNewGreenhouseOf;

  /// No description provided for @uiNewHarvestEntry.
  ///
  /// In en, this message translates to:
  /// **'New harvest entry'**
  String get uiNewHarvestEntry;

  /// No description provided for @uiNewPhotoSelected.
  ///
  /// In en, this message translates to:
  /// **'New photo selected'**
  String get uiNewPhotoSelected;

  /// No description provided for @uiNewProfilePhotoPreview.
  ///
  /// In en, this message translates to:
  /// **'New profile photo preview'**
  String get uiNewProfilePhotoPreview;

  /// No description provided for @uiNextSave.
  ///
  /// In en, this message translates to:
  /// **'Next: Save'**
  String get uiNextSave;

  /// No description provided for @uiNoActiveCropHasBeenEntered.
  ///
  /// In en, this message translates to:
  /// **'No active crop has been entered.'**
  String get uiNoActiveCropHasBeenEntered;

  /// No description provided for @uiNoAuthenticatedUserFoundPleaseLogInAndTry.
  ///
  /// In en, this message translates to:
  /// **'No authenticated user found. Please log in and try again.'**
  String get uiNoAuthenticatedUserFoundPleaseLogInAndTry;

  /// No description provided for @uiNoBuyersYetTapToAddOne.
  ///
  /// In en, this message translates to:
  /// **'No buyers yet. Tap + to add one.'**
  String get uiNoBuyersYetTapToAddOne;

  /// No description provided for @uiNoCachedRecipesAvailable.
  ///
  /// In en, this message translates to:
  /// **'No cached recipes available.'**
  String get uiNoCachedRecipesAvailable;

  /// No description provided for @uiNoCloudSavedActiveCropsYetSaveAPlan.
  ///
  /// In en, this message translates to:
  /// **'No cloud-saved active crops yet. Save a plan with an active crop in Designer, then return. Device-only plans must finish cloud sync first.'**
  String get uiNoCloudSavedActiveCropsYetSaveAPlan;

  /// No description provided for @uiNoCropSelected.
  ///
  /// In en, this message translates to:
  /// **'No crop selected'**
  String get uiNoCropSelected;

  /// No description provided for @uiNoCropsFound.
  ///
  /// In en, this message translates to:
  /// **'No crops found'**
  String get uiNoCropsFound;

  /// No description provided for @uiNoCropsFoundTryAnotherSearch.
  ///
  /// In en, this message translates to:
  /// **'No crops found. Try another search.'**
  String get uiNoCropsFoundTryAnotherSearch;

  /// No description provided for @uiNoFeedingEntriesForThisSelection.
  ///
  /// In en, this message translates to:
  /// **'No feeding entries for this selection.'**
  String get uiNoFeedingEntriesForThisSelection;

  /// No description provided for @uiNoGreenhousePlansYet.
  ///
  /// In en, this message translates to:
  /// **'No greenhouse plans yet'**
  String get uiNoGreenhousePlansYet;

  /// No description provided for @uiNoHarvestRecordsYet.
  ///
  /// In en, this message translates to:
  /// **'No harvest records yet.'**
  String get uiNoHarvestRecordsYet;

  /// No description provided for @uiNoHarvestsOrPredictionsForThisMonth.
  ///
  /// In en, this message translates to:
  /// **'No harvests or predictions for this month.'**
  String get uiNoHarvestsOrPredictionsForThisMonth;

  /// No description provided for @uiNoIrrigationRunTimeIsEstimatedUseVerifiedEmitter.
  ///
  /// In en, this message translates to:
  /// **'No irrigation run time is estimated. Use verified emitter flow data and your existing schedule.'**
  String get uiNoIrrigationRunTimeIsEstimatedUseVerifiedEmitter;

  /// No description provided for @uiNoOutstandingPayments.
  ///
  /// In en, this message translates to:
  /// **'No outstanding payments.'**
  String get uiNoOutstandingPayments;

  /// No description provided for @uiNoPhotosAttachedToThisHarvest.
  ///
  /// In en, this message translates to:
  /// **'No photos attached to this harvest.'**
  String get uiNoPhotosAttachedToThisHarvest;

  /// No description provided for @uiNoPreviousCropCyclesRecorded.
  ///
  /// In en, this message translates to:
  /// **'No previous crop cycles recorded.'**
  String get uiNoPreviousCropCyclesRecorded;

  /// No description provided for @uiNoRecipesMatchYourSearch.
  ///
  /// In en, this message translates to:
  /// **'No recipes match your search.'**
  String get uiNoRecipesMatchYourSearch;

  /// No description provided for @uiNoRecordsHaveBeenEntered.
  ///
  /// In en, this message translates to:
  /// **'No records have been entered.'**
  String get uiNoRecordsHaveBeenEntered;

  /// No description provided for @uiNoRemindersHaveBeenScheduled.
  ///
  /// In en, this message translates to:
  /// **'No reminders have been scheduled.'**
  String get uiNoRemindersHaveBeenScheduled;

  /// No description provided for @uiNoSalesRecordedForThisHarvest.
  ///
  /// In en, this message translates to:
  /// **'No sales recorded for this harvest.'**
  String get uiNoSalesRecordedForThisHarvest;

  /// No description provided for @uiNoSavedGreenhousePlansYetCreateAPlanTo.
  ///
  /// In en, this message translates to:
  /// **'No saved greenhouse plans yet. Create a plan to see it here.'**
  String get uiNoSavedGreenhousePlansYetCreateAPlanTo;

  /// No description provided for @uiNoSavedRecipesYet.
  ///
  /// In en, this message translates to:
  /// **'No saved recipes yet.'**
  String get uiNoSavedRecipesYet;

  /// No description provided for @uiNoSupplierCostOrConstructionSuitabilityHasBeenInferred.
  ///
  /// In en, this message translates to:
  /// **'No supplier cost or construction suitability has been inferred.'**
  String get uiNoSupplierCostOrConstructionSuitabilityHasBeenInferred;

  /// No description provided for @uiNoTransactionsForThisMonth.
  ///
  /// In en, this message translates to:
  /// **'No transactions for this month.'**
  String get uiNoTransactionsForThisMonth;

  /// No description provided for @uiNoUpcomingPredictionsRecordAtLeastTwoHarvestsOf.
  ///
  /// In en, this message translates to:
  /// **'No upcoming predictions. Record at least two harvests of the '**
  String get uiNoUpcomingPredictionsRecordAtLeastTwoHarvestsOf;

  /// No description provided for @uiNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Not configured'**
  String get uiNotConfigured;

  /// No description provided for @uiNotEnoughHarvestHistoryYet.
  ///
  /// In en, this message translates to:
  /// **'Not enough harvest history yet'**
  String get uiNotEnoughHarvestHistoryYet;

  /// No description provided for @uiNotSelected.
  ///
  /// In en, this message translates to:
  /// **'Not selected'**
  String get uiNotSelected;

  /// No description provided for @uiNotStarted.
  ///
  /// In en, this message translates to:
  /// **'Not started'**
  String get uiNotStarted;

  /// No description provided for @uiNotificationsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Notifications unavailable'**
  String get uiNotificationsUnavailable;

  /// No description provided for @uiNumberOfPlantsToFeed.
  ///
  /// In en, this message translates to:
  /// **'Number of plants to feed'**
  String get uiNumberOfPlantsToFeed;

  /// No description provided for @uiObservedHealthScoreOptional.
  ///
  /// In en, this message translates to:
  /// **'Observed health score (0–10, optional)'**
  String get uiObservedHealthScoreOptional;

  /// No description provided for @uiObservedScoreEditInFarmPlanRecordedByYou.
  ///
  /// In en, this message translates to:
  /// **'Observed score • edit in Farm plan. Recorded by you, not an automated diagnosis.'**
  String get uiObservedScoreEditInFarmPlanRecordedByYou;

  /// No description provided for @uiOneTankFillNoAdditionalRefillsNeeded.
  ///
  /// In en, this message translates to:
  /// **'One tank fill. No additional refills needed.'**
  String get uiOneTankFillNoAdditionalRefillsNeeded;

  /// No description provided for @uiOpenMixCalculator.
  ///
  /// In en, this message translates to:
  /// **'Open mix calculator'**
  String get uiOpenMixCalculator;

  /// No description provided for @uiOpenTheVerificationLinkInYourEmailThenReturn.
  ///
  /// In en, this message translates to:
  /// **'Open the verification link in your email, then return here.'**
  String get uiOpenTheVerificationLinkInYourEmailThenReturn;

  /// No description provided for @uiOpenMeteoCurrentReadingAtTheseCoordinatesNotA.
  ///
  /// In en, this message translates to:
  /// **'Open-Meteo current reading at these coordinates; not a climate average.'**
  String get uiOpenMeteoCurrentReadingAtTheseCoordinatesNotA;

  /// No description provided for @uiOrientation.
  ///
  /// In en, this message translates to:
  /// **'Orientation'**
  String get uiOrientation;

  /// No description provided for @uiOrientationf30e2a.
  ///
  /// In en, this message translates to:
  /// **'Orientation: {value0}'**
  String uiOrientationf30e2a(String value0);

  /// No description provided for @uiOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get uiOther;

  /// No description provided for @uiOurPurpose.
  ///
  /// In en, this message translates to:
  /// **'Our purpose'**
  String get uiOurPurpose;

  /// No description provided for @uiPERPLANT.
  ///
  /// In en, this message translates to:
  /// **'PER PLANT'**
  String get uiPERPLANT;

  /// No description provided for @uiPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get uiPaid;

  /// No description provided for @uiPaymentMethod.
  ///
  /// In en, this message translates to:
  /// **'Payment method'**
  String get uiPaymentMethod;

  /// No description provided for @uiPaymentReminders.
  ///
  /// In en, this message translates to:
  /// **'Payment reminders'**
  String get uiPaymentReminders;

  /// No description provided for @uiPaymentStatus.
  ///
  /// In en, this message translates to:
  /// **'Payment status'**
  String get uiPaymentStatus;

  /// No description provided for @uiPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get uiPending;

  /// No description provided for @uiPendingChangesNotYetConfirmedByTheServer.
  ///
  /// In en, this message translates to:
  /// **'Pending changes — not yet confirmed by the server.'**
  String get uiPendingChangesNotYetConfirmedByTheServer;

  /// No description provided for @uiPersonalInformation.
  ///
  /// In en, this message translates to:
  /// **'Personal information'**
  String get uiPersonalInformation;

  /// No description provided for @uiPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get uiPhoneNumber;

  /// No description provided for @uiPhoneNumberIsRequiredToReplaceTheSavedNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone number is required to replace the saved number.'**
  String get uiPhoneNumberIsRequiredToReplaceTheSavedNumber;

  /// No description provided for @uiPhotoUpload.
  ///
  /// In en, this message translates to:
  /// **'Photo /\nUpload'**
  String get uiPhotoUpload;

  /// No description provided for @uiPhotoRemovedStorageCleanupWillBeRetriedSafelyLater.
  ///
  /// In en, this message translates to:
  /// **'Photo removed. Storage cleanup will be retried safely later.'**
  String get uiPhotoRemovedStorageCleanupWillBeRetriedSafelyLater;

  /// No description provided for @uiPhotos.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get uiPhotos;

  /// No description provided for @uiPlan.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get uiPlan;

  /// No description provided for @uiPlanAFeedingUsingQuantitiesFromYourApprovedPlan.
  ///
  /// In en, this message translates to:
  /// **'Plan a feeding using quantities from your approved plan or product label.'**
  String get uiPlanAFeedingUsingQuantitiesFromYourApprovedPlan;

  /// No description provided for @uiPlanActions.
  ///
  /// In en, this message translates to:
  /// **'Plan actions'**
  String get uiPlanActions;

  /// No description provided for @uiPlanBetterGrowWithConfidence.
  ///
  /// In en, this message translates to:
  /// **'Plan better. Grow with confidence.'**
  String get uiPlanBetterGrowWithConfidence;

  /// No description provided for @uiPlanFromMeasurement.
  ///
  /// In en, this message translates to:
  /// **'Plan from Measurement'**
  String get uiPlanFromMeasurement;

  /// No description provided for @uiPlanHealthyGrowthOneFeedingAtATime.
  ///
  /// In en, this message translates to:
  /// **'Plan healthy growth, one feeding at a time'**
  String get uiPlanHealthyGrowthOneFeedingAtATime;

  /// No description provided for @uiPlanSavedOnThisDeviceCloudSyncFailed.
  ///
  /// In en, this message translates to:
  /// **'Plan saved on this device; cloud sync failed ({value0}).'**
  String uiPlanSavedOnThisDeviceCloudSyncFailed(String value0);

  /// No description provided for @uiPlanYourCollectionWindows.
  ///
  /// In en, this message translates to:
  /// **'Plan your collection windows'**
  String get uiPlanYourCollectionWindows;

  /// No description provided for @uiPlanYourGreenhouse.
  ///
  /// In en, this message translates to:
  /// **'Plan your greenhouse'**
  String get uiPlanYourGreenhouse;

  /// No description provided for @uiPlanYourNextFeeding.
  ///
  /// In en, this message translates to:
  /// **'Plan your next feeding'**
  String get uiPlanYourNextFeeding;

  /// No description provided for @uiPlanDesignAndGetAReadyToUseGreenhouse.
  ///
  /// In en, this message translates to:
  /// **'Plan, design and get a ready-to-use greenhouse plan with layout, plant count and cost estimation.'**
  String get uiPlanDesignAndGetAReadyToUseGreenhouse;

  /// No description provided for @uiPlanDesignAndTrackProduction.
  ///
  /// In en, this message translates to:
  /// **'Plan, design and track production'**
  String get uiPlanDesignAndTrackProduction;

  /// No description provided for @uiPlannedDuration.
  ///
  /// In en, this message translates to:
  /// **'Planned duration'**
  String get uiPlannedDuration;

  /// No description provided for @uiPlannedDurationDaysPlantingDateWasSelectedByThe.
  ///
  /// In en, this message translates to:
  /// **'Planned duration: {value0} days. Planting date was selected by the grower.'**
  String uiPlannedDurationDaysPlantingDateWasSelectedByThe(String value0);

  /// No description provided for @uiPlannedFeeding.
  ///
  /// In en, this message translates to:
  /// **'Planned feeding'**
  String get uiPlannedFeeding;

  /// No description provided for @uiPlanningAssumptions.
  ///
  /// In en, this message translates to:
  /// **'Planning assumptions'**
  String get uiPlanningAssumptions;

  /// No description provided for @uiPlanningBudgetThousandsOfLKR.
  ///
  /// In en, this message translates to:
  /// **'Planning budget (thousands of LKR)'**
  String get uiPlanningBudgetThousandsOfLKR;

  /// No description provided for @uiPlantSpacingM.
  ///
  /// In en, this message translates to:
  /// **'Plant Spacing (m)'**
  String get uiPlantSpacingM;

  /// No description provided for @uiPlantCount.
  ///
  /// In en, this message translates to:
  /// **'Plant count'**
  String get uiPlantCount;

  /// No description provided for @uiPlantPositions.
  ///
  /// In en, this message translates to:
  /// **'Plant positions'**
  String get uiPlantPositions;

  /// No description provided for @uiPlanted.
  ///
  /// In en, this message translates to:
  /// **'Planted: {value0}'**
  String uiPlanted(String value0);

  /// No description provided for @uiPlantingLog.
  ///
  /// In en, this message translates to:
  /// **'Planting Log'**
  String get uiPlantingLog;

  /// No description provided for @uiPlantingLayoutPositionsAcrossTiers.
  ///
  /// In en, this message translates to:
  /// **'Planting layout: {value0} positions across {value1} tiers'**
  String uiPlantingLayoutPositionsAcrossTiers(String value0, String value1);

  /// No description provided for @uiPlants.
  ///
  /// In en, this message translates to:
  /// **'Plants'**
  String get uiPlants;

  /// No description provided for @uiPlatformNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Platform not configured'**
  String get uiPlatformNotConfigured;

  /// No description provided for @uiPlotName.
  ///
  /// In en, this message translates to:
  /// **'Plot name'**
  String get uiPlotName;

  /// No description provided for @uiPoints.
  ///
  /// In en, this message translates to:
  /// **'Points'**
  String get uiPoints;

  /// No description provided for @uiPredictionTimeline.
  ///
  /// In en, this message translates to:
  /// **'Prediction timeline'**
  String get uiPredictionTimeline;

  /// No description provided for @uiPreferredTemperatureCurrentLocalTemperatureC.
  ///
  /// In en, this message translates to:
  /// **'Preferred temperature: {value0}. Current local temperature: {value1}°C.'**
  String uiPreferredTemperatureCurrentLocalTemperatureC(
      String value0, String value1);

  /// No description provided for @uiPreparationChecklist.
  ///
  /// In en, this message translates to:
  /// **'Preparation Checklist'**
  String get uiPreparationChecklist;

  /// No description provided for @uiPreparationTimer.
  ///
  /// In en, this message translates to:
  /// **'Preparation Timer'**
  String get uiPreparationTimer;

  /// No description provided for @uiPreparationProgress.
  ///
  /// In en, this message translates to:
  /// **'Preparation progress'**
  String get uiPreparationProgress;

  /// No description provided for @uiPrepareForTheNextHarvest.
  ///
  /// In en, this message translates to:
  /// **'Prepare for the next harvest'**
  String get uiPrepareForTheNextHarvest;

  /// No description provided for @uiPrepareYourFertilizerMix.
  ///
  /// In en, this message translates to:
  /// **'Prepare your fertilizer mix'**
  String get uiPrepareYourFertilizerMix;

  /// No description provided for @uiPreviewEditProfile.
  ///
  /// In en, this message translates to:
  /// **'Preview Edit Profile'**
  String get uiPreviewEditProfile;

  /// No description provided for @uiPreviewSignup.
  ///
  /// In en, this message translates to:
  /// **'Preview Signup'**
  String get uiPreviewSignup;

  /// No description provided for @uiPreviewOnlyNoFirebaseFirestoreStorageOTPOrNetwork.
  ///
  /// In en, this message translates to:
  /// **'Preview only — no Firebase, Firestore, Storage, OTP, or network operations are used.'**
  String get uiPreviewOnlyNoFirebaseFirestoreStorageOTPOrNetwork;

  /// No description provided for @uiPreviewShowsOneTierLargeGridsAreSimplified.
  ///
  /// In en, this message translates to:
  /// **'Preview shows one tier; large grids are simplified.'**
  String get uiPreviewShowsOneTierLargeGridsAreSimplified;

  /// No description provided for @uiPricePerKg.
  ///
  /// In en, this message translates to:
  /// **'Price per kg'**
  String get uiPricePerKg;

  /// No description provided for @uiPricesAndChartTrendsAreIllustrativeEstimatesNotA.
  ///
  /// In en, this message translates to:
  /// **'Prices and chart trends are illustrative estimates, not a live market feed. Verify prices locally before selling.'**
  String get uiPricesAndChartTrendsAreIllustrativeEstimatesNotA;

  /// No description provided for @uiProduct.
  ///
  /// In en, this message translates to:
  /// **'Product: {value0}'**
  String uiProduct(String value0);

  /// No description provided for @uiProductionActions.
  ///
  /// In en, this message translates to:
  /// **'Production actions'**
  String get uiProductionActions;

  /// No description provided for @uiProfilePhoto.
  ///
  /// In en, this message translates to:
  /// **'Profile photo'**
  String get uiProfilePhoto;

  /// No description provided for @uiProjectedRevenueLKR.
  ///
  /// In en, this message translates to:
  /// **'Projected revenue (LKR)'**
  String get uiProjectedRevenueLKR;

  /// No description provided for @uiQUALITYGRADE.
  ///
  /// In en, this message translates to:
  /// **'QUALITY GRADE'**
  String get uiQUALITYGRADE;

  /// No description provided for @uiQualityCondition.
  ///
  /// In en, this message translates to:
  /// **'Quality & condition'**
  String get uiQualityCondition;

  /// No description provided for @uiQuantityOptional.
  ///
  /// In en, this message translates to:
  /// **'Quantity (optional)'**
  String get uiQuantityOptional;

  /// No description provided for @uiReadFullNotes.
  ///
  /// In en, this message translates to:
  /// **'Read full notes'**
  String get uiReadFullNotes;

  /// No description provided for @uiReceiveAVerificationCodeOnYourRegisteredMobileNumber.
  ///
  /// In en, this message translates to:
  /// **'Receive a verification code on your registered mobile number.'**
  String get uiReceiveAVerificationCodeOnYourRegisteredMobileNumber;

  /// No description provided for @uiRecentCollections.
  ///
  /// In en, this message translates to:
  /// **'Recent collections'**
  String get uiRecentCollections;

  /// No description provided for @uiRecentFarmRecords.
  ///
  /// In en, this message translates to:
  /// **'Recent farm records'**
  String get uiRecentFarmRecords;

  /// No description provided for @uiRecipeSavedInThisDemoSession.
  ///
  /// In en, this message translates to:
  /// **'Recipe saved in this demo session.'**
  String get uiRecipeSavedInThisDemoSession;

  /// No description provided for @uiRecipeSavedToCloud.
  ///
  /// In en, this message translates to:
  /// **'Recipe saved to cloud.'**
  String get uiRecipeSavedToCloud;

  /// No description provided for @uiRecipeSavingIsUnavailableUntilPersistentStorageIsConfigured.
  ///
  /// In en, this message translates to:
  /// **'Recipe saving is unavailable until persistent storage is configured.'**
  String get uiRecipeSavingIsUnavailableUntilPersistentStorageIsConfigured;

  /// No description provided for @uiRecommendedForYou.
  ///
  /// In en, this message translates to:
  /// **'Recommended for you'**
  String get uiRecommendedForYou;

  /// No description provided for @uiRecordAnotherHarvestInThisPlotBeforeACycle.
  ///
  /// In en, this message translates to:
  /// **'Record another {value0} harvest in this plot before a cycle-based prediction is available.'**
  String uiRecordAnotherHarvestInThisPlotBeforeACycle(String value0);

  /// No description provided for @uiRecordAtLeastTwoHarvestsOfTheSameCrop.
  ///
  /// In en, this message translates to:
  /// **'Record at least two harvests of the same crop in a plot to '**
  String get uiRecordAtLeastTwoHarvestsOfTheSameCrop;

  /// No description provided for @uiRecordCropSalesToTrackYourFarmIncome.
  ///
  /// In en, this message translates to:
  /// **'Record crop sales to track your farm income.'**
  String get uiRecordCropSalesToTrackYourFarmIncome;

  /// No description provided for @uiRecordSale.
  ///
  /// In en, this message translates to:
  /// **'Record sale'**
  String get uiRecordSale;

  /// No description provided for @uiRecordSaved.
  ///
  /// In en, this message translates to:
  /// **'Record saved.'**
  String get uiRecordSaved;

  /// No description provided for @uiRecordTodaySCollection.
  ///
  /// In en, this message translates to:
  /// **'Record today\'\'s collection'**
  String get uiRecordTodaySCollection;

  /// No description provided for @uiRecordedByTheGrower.
  ///
  /// In en, this message translates to:
  /// **'Recorded by the grower.'**
  String get uiRecordedByTheGrower;

  /// No description provided for @uiRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get uiRefresh;

  /// No description provided for @uiRefreshPlansAndEntries.
  ///
  /// In en, this message translates to:
  /// **'Refresh plans and entries'**
  String get uiRefreshPlansAndEntries;

  /// No description provided for @uiRefreshingCropPlans.
  ///
  /// In en, this message translates to:
  /// **'Refreshing crop plans'**
  String get uiRefreshingCropPlans;

  /// No description provided for @uiReminderLeadTime.
  ///
  /// In en, this message translates to:
  /// **'Reminder lead time'**
  String get uiReminderLeadTime;

  /// No description provided for @uiReminderOn.
  ///
  /// In en, this message translates to:
  /// **'Reminder on'**
  String get uiReminderOn;

  /// No description provided for @uiRemovePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove Photo'**
  String get uiRemovePhoto;

  /// No description provided for @uiReopenRecipe.
  ///
  /// In en, this message translates to:
  /// **'Reopen recipe'**
  String get uiReopenRecipe;

  /// No description provided for @uiResultsUpdateWhenAllSetupValuesAreValid.
  ///
  /// In en, this message translates to:
  /// **'Results update when all setup values are valid.'**
  String get uiResultsUpdateWhenAllSetupValuesAreValid;

  /// No description provided for @uiReturnToSchedule.
  ///
  /// In en, this message translates to:
  /// **'Return to Schedule'**
  String get uiReturnToSchedule;

  /// No description provided for @uiReviewCost.
  ///
  /// In en, this message translates to:
  /// **'Review\n& Cost'**
  String get uiReviewCost;

  /// No description provided for @uiReviewCost13ff8e.
  ///
  /// In en, this message translates to:
  /// **'Review & Cost'**
  String get uiReviewCost13ff8e;

  /// No description provided for @uiReviewQuantitiesAndIrrigationDetails.
  ///
  /// In en, this message translates to:
  /// **'Review quantities and irrigation details'**
  String get uiReviewQuantitiesAndIrrigationDetails;

  /// No description provided for @uiReviewYourGreenhousePlanResultsAndEstimatedCostBOM.
  ///
  /// In en, this message translates to:
  /// **'Review your greenhouse plan, results and estimated cost (BOM).'**
  String get uiReviewYourGreenhousePlanResultsAndEstimatedCostBOM;

  /// No description provided for @uiReviewYourLandDetailsAndChooseASetupThat.
  ///
  /// In en, this message translates to:
  /// **'Review your land details and choose a setup that works for your farm.'**
  String get uiReviewYourLandDetailsAndChooseASetupThat;

  /// No description provided for @uiReviewYourMixBeforeOpeningTheChecklist.
  ///
  /// In en, this message translates to:
  /// **'Review your mix before opening the checklist.'**
  String get uiReviewYourMixBeforeOpeningTheChecklist;

  /// No description provided for @uiReviewYourMixSetATimerAndFollowThe.
  ///
  /// In en, this message translates to:
  /// **'Review your mix, set a timer, and follow the step-by-step preparation.'**
  String get uiReviewYourMixSetATimerAndFollowThe;

  /// No description provided for @uiReviewYourQuantitiesBeforePreparingEachBatch.
  ///
  /// In en, this message translates to:
  /// **'Review your quantities before preparing each batch.'**
  String get uiReviewYourQuantitiesBeforePreparingEachBatch;

  /// No description provided for @uiRowSpacingM.
  ///
  /// In en, this message translates to:
  /// **'Row spacing (m)'**
  String get uiRowSpacingM;

  /// No description provided for @uiRows.
  ///
  /// In en, this message translates to:
  /// **'Rows'**
  String get uiRows;

  /// No description provided for @uiRs.
  ///
  /// In en, this message translates to:
  /// **'Rs. '**
  String get uiRs;

  /// No description provided for @uiSAMPLES.
  ///
  /// In en, this message translates to:
  /// **'SAMPLES'**
  String get uiSAMPLES;

  /// No description provided for @uiSOLD.
  ///
  /// In en, this message translates to:
  /// **'SOLD'**
  String get uiSOLD;

  /// No description provided for @uiSTEPOFACCOUNTVERIFICATION.
  ///
  /// In en, this message translates to:
  /// **'STEP 2 OF 2 — ACCOUNT VERIFICATION'**
  String get uiSTEPOFACCOUNTVERIFICATION;

  /// No description provided for @uiSalesPayments.
  ///
  /// In en, this message translates to:
  /// **'Sales & payments'**
  String get uiSalesPayments;

  /// No description provided for @uiSaveManage.
  ///
  /// In en, this message translates to:
  /// **'Save &\nManage'**
  String get uiSaveManage;

  /// No description provided for @uiSaveAMixFromTheCalculatorToFindIt.
  ///
  /// In en, this message translates to:
  /// **'Save a mix from the calculator to find it here.'**
  String get uiSaveAMixFromTheCalculatorToFindIt;

  /// No description provided for @uiSaveAsPDF.
  ///
  /// In en, this message translates to:
  /// **'Save as PDF'**
  String get uiSaveAsPDF;

  /// No description provided for @uiSaveBuyer.
  ///
  /// In en, this message translates to:
  /// **'Save buyer'**
  String get uiSaveBuyer;

  /// No description provided for @uiSaveBuyerDetailsToSpeedUpFutureSales.
  ///
  /// In en, this message translates to:
  /// **'Save buyer details to speed up future sales.'**
  String get uiSaveBuyerDetailsToSpeedUpFutureSales;

  /// No description provided for @uiSaveHarvest.
  ///
  /// In en, this message translates to:
  /// **'Save harvest'**
  String get uiSaveHarvest;

  /// No description provided for @uiSavePlot.
  ///
  /// In en, this message translates to:
  /// **'Save plot'**
  String get uiSavePlot;

  /// No description provided for @uiSavePrice.
  ///
  /// In en, this message translates to:
  /// **'Save price'**
  String get uiSavePrice;

  /// No description provided for @uiSaveSale.
  ///
  /// In en, this message translates to:
  /// **'Save sale'**
  String get uiSaveSale;

  /// No description provided for @uiSaveYourInputsForNextTimeOrOpenThe.
  ///
  /// In en, this message translates to:
  /// **'Save your inputs for next time, or open the preparation checklist.'**
  String get uiSaveYourInputsForNextTimeOrOpenThe;

  /// No description provided for @uiSavedRecipes.
  ///
  /// In en, this message translates to:
  /// **'Saved recipes'**
  String get uiSavedRecipes;

  /// No description provided for @uiSavingARecipeOrOpeningTheChecklistDoesNot.
  ///
  /// In en, this message translates to:
  /// **'Saving a recipe or opening the checklist does not deduct inventory.'**
  String get uiSavingARecipeOrOpeningTheChecklistDoesNot;

  /// No description provided for @uiSavingHarvest.
  ///
  /// In en, this message translates to:
  /// **'Saving harvest?'**
  String get uiSavingHarvest;

  /// No description provided for @uiSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving...'**
  String get uiSaving;

  /// No description provided for @uiScanDisease.
  ///
  /// In en, this message translates to:
  /// **'Scan disease'**
  String get uiScanDisease;

  /// No description provided for @uiSchedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get uiSchedule;

  /// No description provided for @uiScheduleGreenhouseTask.
  ///
  /// In en, this message translates to:
  /// **'Schedule greenhouse task'**
  String get uiScheduleGreenhouseTask;

  /// No description provided for @uiScheduleTask.
  ///
  /// In en, this message translates to:
  /// **'Schedule task'**
  String get uiScheduleTask;

  /// No description provided for @uiScheduledByTheGrower.
  ///
  /// In en, this message translates to:
  /// **'Scheduled by the grower.'**
  String get uiScheduledByTheGrower;

  /// No description provided for @uiScoresCompareTheCurrentLocalTemperatureAndHumidityWith.
  ///
  /// In en, this message translates to:
  /// **'Scores compare the current local temperature and humidity with each crop’s preferred growing range. They are a quick guide; soil, season, water access and greenhouse conditions also affect results.'**
  String get uiScoresCompareTheCurrentLocalTemperatureAndHumidityWith;

  /// No description provided for @uiSearchCropName.
  ///
  /// In en, this message translates to:
  /// **'Search crop name...'**
  String get uiSearchCropName;

  /// No description provided for @uiSearchCrops.
  ///
  /// In en, this message translates to:
  /// **'Search crops'**
  String get uiSearchCrops;

  /// No description provided for @uiSearchRecipes.
  ///
  /// In en, this message translates to:
  /// **'Search recipes...'**
  String get uiSearchRecipes;

  /// No description provided for @uiSeasonClimateCompatibility.
  ///
  /// In en, this message translates to:
  /// **'Season + climate compatibility'**
  String get uiSeasonClimateCompatibility;

  /// No description provided for @uiSeedRequirement.
  ///
  /// In en, this message translates to:
  /// **'Seed Requirement'**
  String get uiSeedRequirement;

  /// No description provided for @uiSelectACountryBeforeUpdatingThePhone.
  ///
  /// In en, this message translates to:
  /// **'Select a country before updating the phone.'**
  String get uiSelectACountryBeforeUpdatingThePhone;

  /// No description provided for @uiSelectACropBeforeSaving.
  ///
  /// In en, this message translates to:
  /// **'Select a crop before saving.'**
  String get uiSelectACropBeforeSaving;

  /// No description provided for @uiSelectOrAddAGreenhouseOrPlot.
  ///
  /// In en, this message translates to:
  /// **'Select or add a greenhouse or plot.'**
  String get uiSelectOrAddAGreenhouseOrPlot;

  /// No description provided for @uiSelectTheProductYouArePreparing.
  ///
  /// In en, this message translates to:
  /// **'Select the product you are preparing.'**
  String get uiSelectTheProductYouArePreparing;

  /// No description provided for @uiSendQuestion.
  ///
  /// In en, this message translates to:
  /// **'Send question'**
  String get uiSendQuestion;

  /// No description provided for @uiSetAPerBatchTimerUsingTheProductLabel.
  ///
  /// In en, this message translates to:
  /// **'Set a per-batch timer using the product label, or check each step manually.'**
  String get uiSetAPerBatchTimerUsingTheProductLabel;

  /// No description provided for @uiSetAReminderForThisPredictionAndChooseWhen.
  ///
  /// In en, this message translates to:
  /// **'Set a reminder for this prediction and choose when to be notified.'**
  String get uiSetAReminderForThisPredictionAndChooseWhen;

  /// No description provided for @uiShareList.
  ///
  /// In en, this message translates to:
  /// **'Share list'**
  String get uiShareList;

  /// No description provided for @uiSignInToManageGreenhousePlans.
  ///
  /// In en, this message translates to:
  /// **'Sign in to manage greenhouse plans.'**
  String get uiSignInToManageGreenhousePlans;

  /// No description provided for @uiSignInToSaveACropPlan.
  ///
  /// In en, this message translates to:
  /// **'Sign in to save a crop plan.'**
  String get uiSignInToSaveACropPlan;

  /// No description provided for @uiSlideToAdjustGramsPerLitre.
  ///
  /// In en, this message translates to:
  /// **'Slide to adjust grams per litre.'**
  String get uiSlideToAdjustGramsPerLitre;

  /// No description provided for @uiStagesAppearHereWhenYourCropGrowthPlanHas.
  ///
  /// In en, this message translates to:
  /// **'Stages appear here when your crop growth plan has a saved schedule.'**
  String get uiStagesAppearHereWhenYourCropGrowthPlanHas;

  /// No description provided for @uiStartCrop.
  ///
  /// In en, this message translates to:
  /// **'Start crop'**
  String get uiStartCrop;

  /// No description provided for @uiStartMixing.
  ///
  /// In en, this message translates to:
  /// **'Start mixing'**
  String get uiStartMixing;

  /// No description provided for @uiStartWithAReadyMadeCropLayout.
  ///
  /// In en, this message translates to:
  /// **'Start with a ready-made crop layout.'**
  String get uiStartWithAReadyMadeCropLayout;

  /// No description provided for @uiStartCycle.
  ///
  /// In en, this message translates to:
  /// **'Start {value0} cycle'**
  String uiStartCycle(String value0);

  /// No description provided for @uiStepByStepMixing.
  ///
  /// In en, this message translates to:
  /// **'Step-by-step mixing'**
  String get uiStepByStepMixing;

  /// No description provided for @uiStopListening.
  ///
  /// In en, this message translates to:
  /// **'Stop listening'**
  String get uiStopListening;

  /// No description provided for @uiStrongWindsExpectedKmH.
  ///
  /// In en, this message translates to:
  /// **'Strong winds expected ({value0} km/h)'**
  String uiStrongWindsExpectedKmH(String value0);

  /// No description provided for @uiStructureCovering.
  ///
  /// In en, this message translates to:
  /// **'Structure & covering'**
  String get uiStructureCovering;

  /// No description provided for @uiStructurePreview.
  ///
  /// In en, this message translates to:
  /// **'Structure preview'**
  String get uiStructurePreview;

  /// No description provided for @uiSuggestedSuppliers.
  ///
  /// In en, this message translates to:
  /// **'Suggested suppliers'**
  String get uiSuggestedSuppliers;

  /// No description provided for @uiSupplierContactsAndPricesWillAppearHere.
  ///
  /// In en, this message translates to:
  /// **'Supplier contacts and prices will appear here.'**
  String get uiSupplierContactsAndPricesWillAppearHere;

  /// No description provided for @uiSupportAsYouGrow.
  ///
  /// In en, this message translates to:
  /// **'Support as you grow'**
  String get uiSupportAsYouGrow;

  /// No description provided for @uiSync.
  ///
  /// In en, this message translates to:
  /// **'Sync'**
  String get uiSync;

  /// No description provided for @uiTOPMATCHINTHISLIST.
  ///
  /// In en, this message translates to:
  /// **'TOP MATCH IN THIS LIST'**
  String get uiTOPMATCHINTHISLIST;

  /// No description provided for @uiTOTALAMOUNT.
  ///
  /// In en, this message translates to:
  /// **'TOTAL AMOUNT'**
  String get uiTOTALAMOUNT;

  /// No description provided for @uiTOTALEARNINGS.
  ///
  /// In en, this message translates to:
  /// **'TOTAL EARNINGS • {value0}'**
  String uiTOTALEARNINGS(String value0);

  /// No description provided for @uiTankCapacity.
  ///
  /// In en, this message translates to:
  /// **'Tank capacity'**
  String get uiTankCapacity;

  /// No description provided for @uiTankCapacityL.
  ///
  /// In en, this message translates to:
  /// **'Tank capacity (L)'**
  String get uiTankCapacityL;

  /// No description provided for @uiTask.
  ///
  /// In en, this message translates to:
  /// **'Task'**
  String get uiTask;

  /// No description provided for @uiTemplates.
  ///
  /// In en, this message translates to:
  /// **'Templates'**
  String get uiTemplates;

  /// No description provided for @uiThankYouForGrowingWithGreenPlan.
  ///
  /// In en, this message translates to:
  /// **'Thank you for growing with GreenPlan.'**
  String get uiThankYouForGrowingWithGreenPlan;

  /// No description provided for @uiTheEstimateUsesTheRecentCollectionIntervalsAnd.
  ///
  /// In en, this message translates to:
  /// **'The estimate uses the recent collection intervals and '**
  String get uiTheEstimateUsesTheRecentCollectionIntervalsAnd;

  /// No description provided for @uiTheExistingInternationalNumberIsPreservedUpdateItExplicitly.
  ///
  /// In en, this message translates to:
  /// **'The existing international number is preserved. Update it explicitly if it belongs to the new country.'**
  String get uiTheExistingInternationalNumberIsPreservedUpdateItExplicitly;

  /// No description provided for @uiTheTeamBehindGreenPlan.
  ///
  /// In en, this message translates to:
  /// **'The team behind GreenPlan'**
  String get uiTheTeamBehindGreenPlan;

  /// No description provided for @uiThisActivityWillBeRemovedFromYourCalendarAnd.
  ///
  /// In en, this message translates to:
  /// **'This activity will be removed from your calendar and reminders.'**
  String get uiThisActivityWillBeRemovedFromYourCalendarAnd;

  /// No description provided for @uiThisAlsoRemovesItsLinkedSalesFromHarvestAnalytics.
  ///
  /// In en, this message translates to:
  /// **'This also removes its linked sales from harvest analytics.'**
  String get uiThisAlsoRemovesItsLinkedSalesFromHarvestAnalytics;

  /// No description provided for @uiThisCropOrPlotHasChangedSelectACurrent.
  ///
  /// In en, this message translates to:
  /// **'This crop or plot has changed. Select a current plot.'**
  String get uiThisCropOrPlotHasChangedSelectACurrent;

  /// No description provided for @uiThisHarvestIsNoLongerAvailable.
  ///
  /// In en, this message translates to:
  /// **'This harvest is no longer available.'**
  String get uiThisHarvestIsNoLongerAvailable;

  /// No description provided for @uiThisIsYourEnteredRateNotAnAgriculturalRecommendation.
  ///
  /// In en, this message translates to:
  /// **'This is your entered rate, not an agricultural recommendation.'**
  String get uiThisIsYourEnteredRateNotAnAgriculturalRecommendation;

  /// No description provided for @uiThisRemovesTheDemoLedgerIncludingChangesMadeWhile.
  ///
  /// In en, this message translates to:
  /// **'This removes the demo ledger, including changes made while exploring it.'**
  String get uiThisRemovesTheDemoLedgerIncludingChangesMadeWhile;

  /// No description provided for @uiThisSaleWillAddToYour.
  ///
  /// In en, this message translates to:
  /// **'This sale will add {value0} to your {value1} '**
  String uiThisSaleWillAddToYour(String value0, String value1);

  /// No description provided for @uiTiers.
  ///
  /// In en, this message translates to:
  /// **'Tiers'**
  String get uiTiers;

  /// No description provided for @uiTiersLevels.
  ///
  /// In en, this message translates to:
  /// **'Tiers (Levels)'**
  String get uiTiersLevels;

  /// No description provided for @uiTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get uiTime;

  /// No description provided for @uiTimeRemaining.
  ///
  /// In en, this message translates to:
  /// **'Time Remaining'**
  String get uiTimeRemaining;

  /// No description provided for @uiTimeDetails.
  ///
  /// In en, this message translates to:
  /// **'Time details'**
  String get uiTimeDetails;

  /// No description provided for @uiTimesShownInYourDeviceSLocalTime.
  ///
  /// In en, this message translates to:
  /// **'Times shown in your device’s local time'**
  String get uiTimesShownInYourDeviceSLocalTime;

  /// No description provided for @uiTipMeasureTheUsableGrowingAreaInsideTheStructure.
  ///
  /// In en, this message translates to:
  /// **'Tip: Measure the usable growing area inside the structure or land boundary.'**
  String get uiTipMeasureTheUsableGrowingAreaInsideTheStructure;

  /// No description provided for @uiTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get uiTotal;

  /// No description provided for @uiTotalPlants.
  ///
  /// In en, this message translates to:
  /// **'Total Plants'**
  String get uiTotalPlants;

  /// No description provided for @uiTotalFertilizer.
  ///
  /// In en, this message translates to:
  /// **'Total fertilizer'**
  String get uiTotalFertilizer;

  /// No description provided for @uiTotalWater.
  ///
  /// In en, this message translates to:
  /// **'Total water'**
  String get uiTotalWater;

  /// No description provided for @uiTryAnotherSearchOrFilterToSeeMoreRecipes.
  ///
  /// In en, this message translates to:
  /// **'Try another search or filter to see more recipes.'**
  String get uiTryAnotherSearchOrFilterToSeeMoreRecipes;

  /// No description provided for @uiUTCInstant.
  ///
  /// In en, this message translates to:
  /// **'UTC instant: {value0}'**
  String uiUTCInstant(String value0);

  /// No description provided for @uiUnableToAttachPhoto.
  ///
  /// In en, this message translates to:
  /// **'Unable to attach photo: {value0}'**
  String uiUnableToAttachPhoto(String value0);

  /// No description provided for @uiUnableToOpenThisImagePleaseChooseAJPG.
  ///
  /// In en, this message translates to:
  /// **'Unable to open this image. Please choose a JPG or PNG file.'**
  String get uiUnableToOpenThisImagePleaseChooseAJPG;

  /// No description provided for @uiUnableToSaveHarvest.
  ///
  /// In en, this message translates to:
  /// **'Unable to save harvest: {value0}'**
  String uiUnableToSaveHarvest(String value0);

  /// No description provided for @uiUnableToSavePlot.
  ///
  /// In en, this message translates to:
  /// **'Unable to save plot: {value0}'**
  String uiUnableToSavePlot(String value0);

  /// No description provided for @uiUpcomingHarvests.
  ///
  /// In en, this message translates to:
  /// **'Upcoming harvests'**
  String get uiUpcomingHarvests;

  /// No description provided for @uiUpcomingTasks.
  ///
  /// In en, this message translates to:
  /// **'Upcoming tasks'**
  String get uiUpcomingTasks;

  /// No description provided for @uiUsableArea.
  ///
  /// In en, this message translates to:
  /// **'Usable Area'**
  String get uiUsableArea;

  /// No description provided for @uiUsableVolumePerTankFill.
  ///
  /// In en, this message translates to:
  /// **'Usable volume per tank fill'**
  String get uiUsableVolumePerTankFill;

  /// No description provided for @uiUseTemplate.
  ///
  /// In en, this message translates to:
  /// **'Use Template'**
  String get uiUseTemplate;

  /// No description provided for @uiUseDeviceLocationOptional.
  ///
  /// In en, this message translates to:
  /// **'Use device location (optional)'**
  String get uiUseDeviceLocationOptional;

  /// No description provided for @uiVALUE.
  ///
  /// In en, this message translates to:
  /// **'VALUE'**
  String get uiVALUE;

  /// No description provided for @uiVerifyWithEmail.
  ///
  /// In en, this message translates to:
  /// **'Verify with Email'**
  String get uiVerifyWithEmail;

  /// No description provided for @uiVerifyWithSMS.
  ///
  /// In en, this message translates to:
  /// **'Verify with SMS'**
  String get uiVerifyWithSMS;

  /// No description provided for @uiVerifyYourAccount.
  ///
  /// In en, this message translates to:
  /// **'Verify your account'**
  String get uiVerifyYourAccount;

  /// No description provided for @uiViewFullGrowthPlan.
  ///
  /// In en, this message translates to:
  /// **'View Full Growth Plan'**
  String get uiViewFullGrowthPlan;

  /// No description provided for @uiViewMyGreenhouses.
  ///
  /// In en, this message translates to:
  /// **'View My Greenhouses'**
  String get uiViewMyGreenhouses;

  /// No description provided for @uiViewPlanDetails.
  ///
  /// In en, this message translates to:
  /// **'View Plan Details'**
  String get uiViewPlanDetails;

  /// No description provided for @uiViewBatchDetails.
  ///
  /// In en, this message translates to:
  /// **'View batch details'**
  String get uiViewBatchDetails;

  /// No description provided for @uiViewEditAndManageYourSavedPlans.
  ///
  /// In en, this message translates to:
  /// **'View, edit and manage your saved plans.'**
  String get uiViewEditAndManageYourSavedPlans;

  /// No description provided for @uiVoiceInputCouldNotStartCheckMicrophonePermissionOr.
  ///
  /// In en, this message translates to:
  /// **'Voice input could not start. Check microphone permission or type your question.'**
  String get uiVoiceInputCouldNotStartCheckMicrophonePermissionOr;

  /// No description provided for @uiVoiceInputIsUnavailableOnThisDeviceYouCan.
  ///
  /// In en, this message translates to:
  /// **'Voice input is unavailable on this device. You can type or upload a photo.'**
  String get uiVoiceInputIsUnavailableOnThisDeviceYouCan;

  /// No description provided for @uiWATER.
  ///
  /// In en, this message translates to:
  /// **'WATER'**
  String get uiWATER;

  /// No description provided for @uiWaitingForServerAcknowledgement.
  ///
  /// In en, this message translates to:
  /// **'Waiting for server acknowledgement'**
  String get uiWaitingForServerAcknowledgement;

  /// No description provided for @uiWaterForEachPlant.
  ///
  /// In en, this message translates to:
  /// **'Water for each plant'**
  String get uiWaterForEachPlant;

  /// No description provided for @uiWaterPerPlant.
  ///
  /// In en, this message translates to:
  /// **'Water per plant'**
  String get uiWaterPerPlant;

  /// No description provided for @uiWaterPerPlantMl.
  ///
  /// In en, this message translates to:
  /// **'Water per plant (ml)'**
  String get uiWaterPerPlantMl;

  /// No description provided for @uiWaterSource.
  ///
  /// In en, this message translates to:
  /// **'Water source'**
  String get uiWaterSource;

  /// No description provided for @uiWateringLogged.
  ///
  /// In en, this message translates to:
  /// **'Watering logged'**
  String get uiWateringLogged;

  /// No description provided for @uiWeLlSendASecureVerificationLinkToYour.
  ///
  /// In en, this message translates to:
  /// **'We\'\'ll send a secure verification link to your email address.'**
  String get uiWeLlSendASecureVerificationLinkToYour;

  /// No description provided for @uiWeatherAlertDetails.
  ///
  /// In en, this message translates to:
  /// **'Weather alert details'**
  String get uiWeatherAlertDetails;

  /// No description provided for @uiWeatherAlertsWillAppearHereWhenTheLocalForecast.
  ///
  /// In en, this message translates to:
  /// **'Weather alerts will appear here when the local forecast may affect planting or greenhouse work.'**
  String get uiWeatherAlertsWillAppearHereWhenTheLocalForecast;

  /// No description provided for @uiWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get uiWeight;

  /// No description provided for @uiWeightKg.
  ///
  /// In en, this message translates to:
  /// **'Weight (kg)'**
  String get uiWeightKg;

  /// No description provided for @uiWhichCrop.
  ///
  /// In en, this message translates to:
  /// **'Which crop?'**
  String get uiWhichCrop;

  /// No description provided for @uiWhyThisDate.
  ///
  /// In en, this message translates to:
  /// **'Why this date?'**
  String get uiWhyThisDate;

  /// No description provided for @uiWhy.
  ///
  /// In en, this message translates to:
  /// **'Why?'**
  String get uiWhy;

  /// No description provided for @uiWidthM.
  ///
  /// In en, this message translates to:
  /// **'Width (m)'**
  String get uiWidthM;

  /// No description provided for @uiWidthM59902b.
  ///
  /// In en, this message translates to:
  /// **'Width (m) *'**
  String get uiWidthM59902b;

  /// No description provided for @uiYOURLOCATIONPROFILE.
  ///
  /// In en, this message translates to:
  /// **'YOUR LOCATION PROFILE'**
  String get uiYOURLOCATIONPROFILE;

  /// No description provided for @uiYieldPredictionUpdate.
  ///
  /// In en, this message translates to:
  /// **'Yield prediction update'**
  String get uiYieldPredictionUpdate;

  /// No description provided for @uiYouCanAddUpToPhotos.
  ///
  /// In en, this message translates to:
  /// **'You can add up to 3 photos.'**
  String get uiYouCanAddUpToPhotos;

  /// No description provided for @uiYourFeedingPlan.
  ///
  /// In en, this message translates to:
  /// **'Your Feeding Plan'**
  String get uiYourFeedingPlan;

  /// No description provided for @uiYourMix.
  ///
  /// In en, this message translates to:
  /// **'Your Mix'**
  String get uiYourMix;

  /// No description provided for @uiYourAccountChangedReturnHomeToReopenYourSchedule.
  ///
  /// In en, this message translates to:
  /// **'Your account changed. Return Home to reopen your schedule.'**
  String get uiYourAccountChangedReturnHomeToReopenYourSchedule;

  /// No description provided for @uiYourAccountChangedReturnToHomeAndOpenThe.
  ///
  /// In en, this message translates to:
  /// **'Your account changed. Return to Home and open the calculator again.'**
  String get uiYourAccountChangedReturnToHomeAndOpenThe;

  /// No description provided for @uiYourAccountMustBeVerifiedBeforeYouCanSign.
  ///
  /// In en, this message translates to:
  /// **'Your account must be verified before you can sign in.'**
  String get uiYourAccountMustBeVerifiedBeforeYouCanSign;

  /// No description provided for @uiYourCompletedHarvestsWillAppearHere.
  ///
  /// In en, this message translates to:
  /// **'Your completed harvests will appear here.'**
  String get uiYourCompletedHarvestsWillAppearHere;

  /// No description provided for @uiYourFarmLedgerIsReady.
  ///
  /// In en, this message translates to:
  /// **'Your farm ledger is ready'**
  String get uiYourFarmLedgerIsReady;

  /// No description provided for @uiYourGreenhouseCropHealthAssistant.
  ///
  /// In en, this message translates to:
  /// **'Your greenhouse & crop health assistant'**
  String get uiYourGreenhouseCropHealthAssistant;

  /// No description provided for @uiYourGreenhousePlanHasBeenSuccessfullyCreatedAndSaved.
  ///
  /// In en, this message translates to:
  /// **'Your greenhouse plan has been successfully created and saved.'**
  String get uiYourGreenhousePlanHasBeenSuccessfullyCreatedAndSaved;

  /// No description provided for @uiYourGreenhouses.
  ///
  /// In en, this message translates to:
  /// **'Your greenhouses'**
  String get uiYourGreenhouses;

  /// No description provided for @uiYourHarvestChangesHaveNotBeenSaved.
  ///
  /// In en, this message translates to:
  /// **'Your harvest changes have not been saved.'**
  String get uiYourHarvestChangesHaveNotBeenSaved;

  /// No description provided for @uiYourMix2a37e3.
  ///
  /// In en, this message translates to:
  /// **'Your mix'**
  String get uiYourMix2a37e3;

  /// No description provided for @uiYourSavedFertilizerMixRecipesReopenToUseAdjust.
  ///
  /// In en, this message translates to:
  /// **'Your saved fertilizer mix recipes. Reopen to use, adjust, or start mixing.'**
  String get uiYourSavedFertilizerMixRecipesReopenToUseAdjust;

  /// No description provided for @uiYourSetup.
  ///
  /// In en, this message translates to:
  /// **'Your setup'**
  String get uiYourSetup;

  /// No description provided for @uiClimateMatchToGrow.
  ///
  /// In en, this message translates to:
  /// **'climate match · {value0} to grow'**
  String uiClimateMatchToGrow(String value0);

  /// No description provided for @uiKgHarvested.
  ///
  /// In en, this message translates to:
  /// **'kg harvested'**
  String get uiKgHarvested;

  /// No description provided for @uiLTank.
  ///
  /// In en, this message translates to:
  /// **'{value0} L tank'**
  String uiLTank(String value0);

  /// No description provided for @uiPlantsc06efd.
  ///
  /// In en, this message translates to:
  /// **'{value0} Plants'**
  String uiPlantsc06efd(String value0);

  /// No description provided for @uiClimateWater.
  ///
  /// In en, this message translates to:
  /// **'{value0} climate · {value1} water · {value2}, {value3}'**
  String uiClimateWater(
      String value0, String value1, String value2, String value3);

  /// No description provided for @uiCompletedOrReplacedCycles.
  ///
  /// In en, this message translates to:
  /// **'{value0} completed or replaced cycles'**
  String uiCompletedOrReplacedCycles(String value0);

  /// No description provided for @uiCropCycleStarted.
  ///
  /// In en, this message translates to:
  /// **'{value0} crop cycle started'**
  String uiCropCycleStarted(String value0);

  /// No description provided for @uiCropsToExplore.
  ///
  /// In en, this message translates to:
  /// **'{value0} crops to explore'**
  String uiCropsToExplore(String value0);

  /// No description provided for @uiDays.
  ///
  /// In en, this message translates to:
  /// **'{value0} days'**
  String uiDays(String value0);

  /// No description provided for @uiDaysd8740f.
  ///
  /// In en, this message translates to:
  /// **'{value0} days • {value1}'**
  String uiDaysd8740f(String value0, String value1);

  /// No description provided for @uiDaysMatch.
  ///
  /// In en, this message translates to:
  /// **'{value0} days • {value1}% match'**
  String uiDaysMatch(String value0, String value1);

  /// No description provided for @uiFullBatchesEach.
  ///
  /// In en, this message translates to:
  /// **'{value0} full batches: {value1} each.'**
  String uiFullBatchesEach(String value0, String value1);

  /// No description provided for @uiHarvestReport.
  ///
  /// In en, this message translates to:
  /// **'{value0} harvest report'**
  String uiHarvestReport(String value0);

  /// No description provided for @uiKg.
  ///
  /// In en, this message translates to:
  /// **'{value0} kg'**
  String uiKg(String value0);

  /// No description provided for @uiKgd39e93.
  ///
  /// In en, this message translates to:
  /// **'{value0} kg • '**
  String uiKgd39e93(String value0);

  /// No description provided for @uiLanguage.
  ///
  /// In en, this message translates to:
  /// **'{value0} language'**
  String uiLanguage(String value0);

  /// No description provided for @uiLateralsMEmitters.
  ///
  /// In en, this message translates to:
  /// **'{value0} laterals · {value1} m · {value2} emitters'**
  String uiLateralsMEmitters(String value0, String value1, String value2);

  /// No description provided for @uiMlPlant.
  ///
  /// In en, this message translates to:
  /// **'{value0} ml / plant'**
  String uiMlPlant(String value0);

  /// No description provided for @uiMConfiguredPositions.
  ///
  /// In en, this message translates to:
  /// **'{value0} m² · {value1} configured positions · {value2}'**
  String uiMConfiguredPositions(String value0, String value1, String value2);

  /// No description provided for @uiOfStepsChecked.
  ///
  /// In en, this message translates to:
  /// **'{value0} of {value1} steps checked'**
  String uiOfStepsChecked(String value0, String value1);

  /// No description provided for @uiPlants83183f.
  ///
  /// In en, this message translates to:
  /// **'{value0} plants'**
  String uiPlants83183f(String value0);

  /// No description provided for @uiPlantsMlPlantGLLTank.
  ///
  /// In en, this message translates to:
  /// **'{value0} plants · {value1} ml/plant · {value2} g/L · {value3} L tank'**
  String uiPlantsMlPlantGLLTank(
      String value0, String value1, String value2, String value3);

  /// No description provided for @uiRecipeDeletedFromCloud.
  ///
  /// In en, this message translates to:
  /// **'{value0} recipe deleted from cloud.'**
  String uiRecipeDeletedFromCloud(String value0);

  /// No description provided for @uiRecords.
  ///
  /// In en, this message translates to:
  /// **'{value0} records'**
  String uiRecords(String value0);

  /// No description provided for @uiRowsPositionsPerRowTiersMPlantSpacingM.
  ///
  /// In en, this message translates to:
  /// **'{value0} rows · {value1} positions per row · {value2} tiers · {value3} m plant spacing · {value4} m row spacing'**
  String uiRowsPositionsPerRowTiersMPlantSpacingM(String value0, String value1,
      String value2, String value3, String value4);

  /// No description provided for @uiSale.
  ///
  /// In en, this message translates to:
  /// **'{value0} sale'**
  String uiSale(String value0);

  /// No description provided for @uiSalesHarvestEntries.
  ///
  /// In en, this message translates to:
  /// **'{value0} sales • {value1}\n{value2} harvest entries'**
  String uiSalesHarvestEntries(String value0, String value1, String value2);

  /// No description provided for @uiAdditionalRefills.
  ///
  /// In en, this message translates to:
  /// **'{value0} {value1} · {value2} additional refills'**
  String uiAdditionalRefills(String value0, String value1, String value2);

  /// No description provided for @uiGrade.
  ///
  /// In en, this message translates to:
  /// **'{value0} {value1} • Grade {value2}'**
  String uiGrade(String value0, String value1, String value2);

  /// No description provided for @uiKgAvailable.
  ///
  /// In en, this message translates to:
  /// **'{value0} {value1} • {value2} kg available • {value3}'**
  String uiKgAvailable(
      String value0, String value1, String value2, String value3);

  /// No description provided for @uiPlannedDays.
  ///
  /// In en, this message translates to:
  /// **'{value0} · planned {value1} days'**
  String uiPlannedDays(String value0, String value1);

  /// No description provided for @uiDayCycle.
  ///
  /// In en, this message translates to:
  /// **'{value0} · {value1}-day cycle'**
  String uiDayCycle(String value0, String value1);

  /// No description provided for @uiKgKg.
  ///
  /// In en, this message translates to:
  /// **'{value0} • {value1} kg @ {value2}/kg • {value3}'**
  String uiKgKg(String value0, String value1, String value2, String value3);

  /// No description provided for @uiMatchDayCycle.
  ///
  /// In en, this message translates to:
  /// **'{value0}% match • {value1}-day cycle'**
  String uiMatchDayCycle(String value0, String value1);

  /// No description provided for @uiOfPlannedDaysExpectedHarvest.
  ///
  /// In en, this message translates to:
  /// **'{value0}% of {value1} planned days · expected harvest {value2}'**
  String uiOfPlannedDaysExpectedHarvest(
      String value0, String value1, String value2);

  /// No description provided for @uiGramsPerLitre.
  ///
  /// In en, this message translates to:
  /// **'{value0}, {value1}, {value2} grams per litre'**
  String uiGramsPerLitre(String value0, String value1, String value2);

  /// No description provided for @uiDone.
  ///
  /// In en, this message translates to:
  /// **'{value0}/{value1} done'**
  String uiDone(String value0, String value1);

  /// No description provided for @uiKgeea411.
  ///
  /// In en, this message translates to:
  /// **'~{value0} kg'**
  String uiKgeea411(String value0);

  /// No description provided for @uiFeatured.
  ///
  /// In en, this message translates to:
  /// **'★ Featured'**
  String get uiFeatured;

  /// No description provided for @uiAIServiceUnavailablePleaseTryAgainLater.
  ///
  /// In en, this message translates to:
  /// **'❌ AI service unavailable. Please try again later.'**
  String get uiAIServiceUnavailablePleaseTryAgainLater;

  /// No description provided for @uiReconnectedToAIServicePleaseTryYourQuestionAgain.
  ///
  /// In en, this message translates to:
  /// **'🔄 Reconnected to AI service. Please try your question again.'**
  String get uiReconnectedToAIServicePleaseTryYourQuestionAgain;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @fcStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get fcStatus;

  /// No description provided for @uiDayBefore.
  ///
  /// In en, this message translates to:
  /// **'1 day before'**
  String get uiDayBefore;

  /// No description provided for @uiWidth.
  ///
  /// In en, this message translates to:
  /// **'?  Width  ?'**
  String get uiWidth;

  /// No description provided for @uiAccuracyWillBeCalculatedAfterAForecastCanBe.
  ///
  /// In en, this message translates to:
  /// **'Accuracy will be calculated after a forecast can be compared with a later harvest.'**
  String get uiAccuracyWillBeCalculatedAfterAForecastCanBe;

  /// No description provided for @uiAddFertilizer.
  ///
  /// In en, this message translates to:
  /// **'Add Fertilizer'**
  String get uiAddFertilizer;

  /// No description provided for @uiAddGreenhouseRecord.
  ///
  /// In en, this message translates to:
  /// **'Add Greenhouse Record'**
  String get uiAddGreenhouseRecord;

  /// No description provided for @uiAddAHarvestRecordOrChooseAPredictedDate.
  ///
  /// In en, this message translates to:
  /// **'Add a harvest record or choose a predicted date.'**
  String get uiAddAHarvestRecordOrChooseAPredictedDate;

  /// No description provided for @uiAddAPhotoOrSitePlanToGuideYour.
  ///
  /// In en, this message translates to:
  /// **'Add a photo or site plan to guide your design'**
  String get uiAddAPhotoOrSitePlanToGuideYour;

  /// No description provided for @uiAdd660727.
  ///
  /// In en, this message translates to:
  /// **'Add {value0}'**
  String uiAdd660727(String value0);

  /// No description provided for @uiAisleM.
  ///
  /// In en, this message translates to:
  /// **'Aisle ({value0} m)'**
  String uiAisleM(String value0);

  /// No description provided for @uiAllCropsAndPlans.
  ///
  /// In en, this message translates to:
  /// **'All crops and plans'**
  String get uiAllCropsAndPlans;

  /// No description provided for @uiAllRecipes.
  ///
  /// In en, this message translates to:
  /// **'All recipes'**
  String get uiAllRecipes;

  /// No description provided for @uiAllSalesEarnings.
  ///
  /// In en, this message translates to:
  /// **'All sales & earnings'**
  String get uiAllSalesEarnings;

  /// No description provided for @uiAskInEnglishOrILlHelpYouWith.
  ///
  /// In en, this message translates to:
  /// **'Ask in English, සිංහල or தமிழ் — I’ll help you with your greenhouse and crop needs.'**
  String get uiAskInEnglishOrILlHelpYouWith;

  /// No description provided for @uiAtActivityTime.
  ///
  /// In en, this message translates to:
  /// **'At activity time'**
  String get uiAtActivityTime;

  /// No description provided for @uiBackTestedDateAndYieldEstimatesMatchedAcrossAvailable.
  ///
  /// In en, this message translates to:
  /// **'Back-tested date and yield estimates matched {value0}% across available cycles.'**
  String uiBackTestedDateAndYieldEstimatesMatchedAcrossAvailable(String value0);

  /// No description provided for @uiBatchProgress350ba2.
  ///
  /// In en, this message translates to:
  /// **'Batch Progress'**
  String get uiBatchProgress350ba2;

  /// No description provided for @uiBatchesAndRefillsAppearWhenValuesAreValid.
  ///
  /// In en, this message translates to:
  /// **'Batches and refills appear when values are valid.'**
  String get uiBatchesAndRefillsAppearWhenValuesAreValid;

  /// No description provided for @uiChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get uiChange;

  /// No description provided for @uiChangeCrop.
  ///
  /// In en, this message translates to:
  /// **'Change crop'**
  String get uiChangeCrop;

  /// No description provided for @uiChooseACropOrPlan.
  ///
  /// In en, this message translates to:
  /// **'Choose a crop or plan'**
  String get uiChooseACropOrPlan;

  /// No description provided for @uiChooseDateAndTime.
  ///
  /// In en, this message translates to:
  /// **'Choose date and time'**
  String get uiChooseDateAndTime;

  /// No description provided for @uiCloudConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Cloud confirmed'**
  String get uiCloudConfirmed;

  /// No description provided for @uiCouldNotSaveSalePleaseRetry.
  ///
  /// In en, this message translates to:
  /// **'Could not save sale. Please retry.'**
  String get uiCouldNotSaveSalePleaseRetry;

  /// No description provided for @uiDayOfInTheSavedSchedule.
  ///
  /// In en, this message translates to:
  /// **'Day {value0} of {value1} in the saved schedule'**
  String uiDayOfInTheSavedSchedule(String value0, String value1);

  /// No description provided for @uiDeleteFeedingf30754.
  ///
  /// In en, this message translates to:
  /// **'Delete feeding'**
  String get uiDeleteFeedingf30754;

  /// No description provided for @uiDeleteRecipe.
  ///
  /// In en, this message translates to:
  /// **'Delete recipe'**
  String get uiDeleteRecipe;

  /// No description provided for @uiDeleteSavedRecipesWillKeepTheirExistingSnapshot.
  ///
  /// In en, this message translates to:
  /// **'Delete {value0}? Saved recipes will keep their existing snapshot.'**
  String uiDeleteSavedRecipesWillKeepTheirExistingSnapshot(String value0);

  /// No description provided for @uiDeletingFeeding.
  ///
  /// In en, this message translates to:
  /// **'Deleting feeding…'**
  String get uiDeletingFeeding;

  /// No description provided for @uiDueNow.
  ///
  /// In en, this message translates to:
  /// **'Due now'**
  String get uiDueNow;

  /// No description provided for @uiEditFertilizer.
  ///
  /// In en, this message translates to:
  /// **'Edit Fertilizer'**
  String get uiEditFertilizer;

  /// No description provided for @uiEditGreenhouseRecord.
  ///
  /// In en, this message translates to:
  /// **'Edit Greenhouse Record'**
  String get uiEditGreenhouseRecord;

  /// No description provided for @uiEditPlanAssumptions.
  ///
  /// In en, this message translates to:
  /// **'Edit plan assumptions'**
  String get uiEditPlanAssumptions;

  /// No description provided for @uiEmailNotVerified.
  ///
  /// In en, this message translates to:
  /// **'Email not verified'**
  String get uiEmailNotVerified;

  /// No description provided for @uiEmailVerified.
  ///
  /// In en, this message translates to:
  /// **'Email verified'**
  String get uiEmailVerified;

  /// No description provided for @uiEnterYourSetupToCalculateFertilizerWaterAndTank.
  ///
  /// In en, this message translates to:
  /// **'Enter your setup to calculate fertilizer, water and tank batches.'**
  String get uiEnterYourSetupToCalculateFertilizerWaterAndTank;

  /// No description provided for @uiEstimatePlanProfitability.
  ///
  /// In en, this message translates to:
  /// **'Estimate plan profitability'**
  String get uiEstimatePlanProfitability;

  /// No description provided for @uiEstimatedCostBOM.
  ///
  /// In en, this message translates to:
  /// **'Estimated Cost (BOM)'**
  String get uiEstimatedCostBOM;

  /// No description provided for @uiEstimatedTotal.
  ///
  /// In en, this message translates to:
  /// **'Estimated total: {value0}'**
  String uiEstimatedTotal(String value0);

  /// No description provided for @uiEstimatedKgConfidence.
  ///
  /// In en, this message translates to:
  /// **'Estimated {value0} kg • Confidence {value1}%'**
  String uiEstimatedKgConfidence(String value0, String value1);

  /// No description provided for @uiExampleQuestions.
  ///
  /// In en, this message translates to:
  /// **'Example Questions'**
  String get uiExampleQuestions;

  /// No description provided for @uiFarmTools.
  ///
  /// In en, this message translates to:
  /// **'Farm tools'**
  String get uiFarmTools;

  /// No description provided for @uiFinishAccountVerificationToContinue.
  ///
  /// In en, this message translates to:
  /// **'Finish account verification to continue.'**
  String get uiFinishAccountVerificationToContinue;

  /// No description provided for @uiFinishingOnlyClosesThisPreparationChecklistItDoesNot.
  ///
  /// In en, this message translates to:
  /// **'Finishing only closes this preparation checklist. It does not record application, change stock or complete a task. Going back leaves the checklist unfinished.'**
  String get uiFinishingOnlyClosesThisPreparationChecklistItDoesNot;

  /// No description provided for @uiGotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get uiGotIt;

  /// No description provided for @uiGreenPlanGreenhouseAdvisor.
  ///
  /// In en, this message translates to:
  /// **'GreenPlan Greenhouse Advisor. 🌱'**
  String get uiGreenPlanGreenhouseAdvisor;

  /// No description provided for @uiGreenPlanBillOfMaterials.
  ///
  /// In en, this message translates to:
  /// **'GreenPlan — Bill of Materials'**
  String get uiGreenPlanBillOfMaterials;

  /// No description provided for @uiHarvestSavedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Harvest saved successfully.'**
  String get uiHarvestSavedSuccessfully;

  /// No description provided for @uiHarvestSavedButThePhotoCouldNotBeUploaded.
  ///
  /// In en, this message translates to:
  /// **'Harvest saved, but the photo could not be uploaded'**
  String get uiHarvestSavedButThePhotoCouldNotBeUploaded;

  /// No description provided for @uiHarvestUpdated.
  ///
  /// In en, this message translates to:
  /// **'Harvest updated.'**
  String get uiHarvestUpdated;

  /// No description provided for @uiHelloIMYour.
  ///
  /// In en, this message translates to:
  /// **'Hello! I’m your'**
  String get uiHelloIMYour;

  /// No description provided for @uiICanHelpYouDiagnoseCropProblemsPlanGreenhouse.
  ///
  /// In en, this message translates to:
  /// **'I can help you diagnose crop problems, plan greenhouse crops, get irrigation & fertilizer advice, and identify plant diseases.'**
  String get uiICanHelpYouDiagnoseCropProblemsPlanGreenhouse;

  /// No description provided for @uiIllustrativeTrendForNotHistoricalData.
  ///
  /// In en, this message translates to:
  /// **'Illustrative trend for {value0} (not historical data)'**
  String uiIllustrativeTrendForNotHistoricalData(String value0);

  /// No description provided for @uiLength.
  ///
  /// In en, this message translates to:
  /// **'Length'**
  String get uiLength;

  /// No description provided for @uiLengthM07719a.
  ///
  /// In en, this message translates to:
  /// **'Length: {value0} m'**
  String uiLengthM07719a(String value0);

  /// No description provided for @uiLogHarvestsAndSalesToDiscoverYourBestPerforming.
  ///
  /// In en, this message translates to:
  /// **'Log harvests and sales to discover your best performing crops.'**
  String get uiLogHarvestsAndSalesToDiscoverYourBestPerforming;

  /// No description provided for @uiMoreTemplatesComingSoon.
  ///
  /// In en, this message translates to:
  /// **'More templates coming soon.'**
  String get uiMoreTemplatesComingSoon;

  /// No description provided for @uiNextReminder.
  ///
  /// In en, this message translates to:
  /// **'Next reminder • {value0}'**
  String uiNextReminder(String value0);

  /// No description provided for @uiNoCollectionReminders.
  ///
  /// In en, this message translates to:
  /// **'No collection reminders'**
  String get uiNoCollectionReminders;

  /// No description provided for @uiNoCustomFertilizersSavedYet.
  ///
  /// In en, this message translates to:
  /// **'No custom fertilizers saved yet.'**
  String get uiNoCustomFertilizersSavedYet;

  /// No description provided for @uiNoFeedingsInThisView.
  ///
  /// In en, this message translates to:
  /// **'No feedings in this view'**
  String get uiNoFeedingsInThisView;

  /// No description provided for @uiNoGrowthStagesSaved.
  ///
  /// In en, this message translates to:
  /// **'No growth stages saved'**
  String get uiNoGrowthStagesSaved;

  /// No description provided for @uiNoHarvestPlanned.
  ///
  /// In en, this message translates to:
  /// **'No harvest planned\n{value0}'**
  String uiNoHarvestPlanned(String value0);

  /// No description provided for @uiNoMarketPriceEstimatesAvailableCheckYourConnectionOr.
  ///
  /// In en, this message translates to:
  /// **'No market price estimates available. Check your connection or AI configuration and retry.'**
  String get uiNoMarketPriceEstimatesAvailableCheckYourConnectionOr;

  /// No description provided for @uiNoNotesAdded.
  ///
  /// In en, this message translates to:
  /// **'No notes added.'**
  String get uiNoNotesAdded;

  /// No description provided for @uiNoPaidIncomeInPreviousMonth.
  ///
  /// In en, this message translates to:
  /// **'No paid income in previous month'**
  String get uiNoPaidIncomeInPreviousMonth;

  /// No description provided for @uiNotLoaded.
  ///
  /// In en, this message translates to:
  /// **'Not loaded'**
  String get uiNotLoaded;

  /// No description provided for @uiNotSignedIn.
  ///
  /// In en, this message translates to:
  /// **'Not signed in'**
  String get uiNotSignedIn;

  /// No description provided for @uiOnHarvestDay.
  ///
  /// In en, this message translates to:
  /// **'On harvest day'**
  String get uiOnHarvestDay;

  /// No description provided for @uiPaidNow.
  ///
  /// In en, this message translates to:
  /// **'Paid now'**
  String get uiPaidNow;

  /// No description provided for @uiPendingCloudConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Pending cloud confirmation'**
  String get uiPendingCloudConfirmation;

  /// No description provided for @uiPendingConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Pending confirmation'**
  String get uiPendingConfirmation;

  /// No description provided for @uiPhotoDiagnosisTips.
  ///
  /// In en, this message translates to:
  /// **'Photo diagnosis tips'**
  String get uiPhotoDiagnosisTips;

  /// No description provided for @uiPlantPosition.
  ///
  /// In en, this message translates to:
  /// **'Plant position'**
  String get uiPlantPosition;

  /// No description provided for @uiPlantedDays.
  ///
  /// In en, this message translates to:
  /// **'Planted {value0} · {value1} days'**
  String uiPlantedDays(String value0, String value1);

  /// No description provided for @uiPricesAreEstimatedMarketAverages.
  ///
  /// In en, this message translates to:
  /// **'Prices are estimated market averages.'**
  String get uiPricesAreEstimatedMarketAverages;

  /// No description provided for @uiPricingNeeded.
  ///
  /// In en, this message translates to:
  /// **'Pricing needed'**
  String get uiPricingNeeded;

  /// No description provided for @uiROI.
  ///
  /// In en, this message translates to:
  /// **'ROI —'**
  String get uiROI;

  /// No description provided for @uiRecipesFromYourAccountReopenToReviewOrAdjust.
  ///
  /// In en, this message translates to:
  /// **'Recipes from your account. Reopen to review or adjust the mix.'**
  String get uiRecipesFromYourAccountReopenToReviewOrAdjust;

  /// No description provided for @uiRecordedCostsExceedRevenueThisPeriod.
  ///
  /// In en, this message translates to:
  /// **'Recorded costs exceed revenue this period.'**
  String get uiRecordedCostsExceedRevenueThisPeriod;

  /// No description provided for @uiRecordedRevenueCoversRecordedCosts.
  ///
  /// In en, this message translates to:
  /// **'Recorded revenue covers recorded costs.'**
  String get uiRecordedRevenueCoversRecordedCosts;

  /// No description provided for @uiReplyInEnglish.
  ///
  /// In en, this message translates to:
  /// **'Reply in English'**
  String get uiReplyInEnglish;

  /// No description provided for @uiReplyInSinhala.
  ///
  /// In en, this message translates to:
  /// **'Reply in Sinhala'**
  String get uiReplyInSinhala;

  /// No description provided for @uiReplyInTamil.
  ///
  /// In en, this message translates to:
  /// **'Reply in Tamil'**
  String get uiReplyInTamil;

  /// No description provided for @uiRetryDelete.
  ///
  /// In en, this message translates to:
  /// **'Retry delete'**
  String get uiRetryDelete;

  /// No description provided for @uiRetryDeleteFeeding.
  ///
  /// In en, this message translates to:
  /// **'Retry delete feeding'**
  String get uiRetryDeleteFeeding;

  /// No description provided for @uiRetrySave.
  ///
  /// In en, this message translates to:
  /// **'Retry save'**
  String get uiRetrySave;

  /// No description provided for @uiSaveCrop.
  ///
  /// In en, this message translates to:
  /// **'Save crop'**
  String get uiSaveCrop;

  /// No description provided for @uiSaveFeeding.
  ///
  /// In en, this message translates to:
  /// **'Save feeding'**
  String get uiSaveFeeding;

  /// No description provided for @uiSaveRecipe.
  ///
  /// In en, this message translates to:
  /// **'Save recipe'**
  String get uiSaveRecipe;

  /// No description provided for @uiSavedGrowthScheduleEnded.
  ///
  /// In en, this message translates to:
  /// **'Saved growth schedule ended {value0}'**
  String uiSavedGrowthScheduleEnded(String value0);

  /// No description provided for @uiSavedLocallyForThisAccountOnThisDevice.
  ///
  /// In en, this message translates to:
  /// **'Saved locally for this account on this device.'**
  String get uiSavedLocallyForThisAccountOnThisDevice;

  /// No description provided for @uiSavedLocallyOnThisDevice.
  ///
  /// In en, this message translates to:
  /// **'Saved locally on this device.'**
  String get uiSavedLocallyOnThisDevice;

  /// No description provided for @uiSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved {value0}'**
  String uiSaved(String value0);

  /// No description provided for @uiSavingRecipe.
  ///
  /// In en, this message translates to:
  /// **'Saving recipe...'**
  String get uiSavingRecipe;

  /// No description provided for @uiSelectACropAndEnterItsDates.
  ///
  /// In en, this message translates to:
  /// **'Select a crop and enter its dates.'**
  String get uiSelectACropAndEnterItsDates;

  /// No description provided for @uiSelectCrop.
  ///
  /// In en, this message translates to:
  /// **'Select crop'**
  String get uiSelectCrop;

  /// No description provided for @uiSelectOrAddAPlot.
  ///
  /// In en, this message translates to:
  /// **'Select or add a plot'**
  String get uiSelectOrAddAPlot;

  /// No description provided for @uiSetAReminderForAPredictedHarvest.
  ///
  /// In en, this message translates to:
  /// **'Set a reminder for a predicted harvest.'**
  String get uiSetAReminderForAPredictedHarvest;

  /// No description provided for @uiSetUpYourFarmProfileForBetterMatches.
  ///
  /// In en, this message translates to:
  /// **'Set up your farm profile for better matches'**
  String get uiSetUpYourFarmProfileForBetterMatches;

  /// No description provided for @uiShowRecentOnly.
  ///
  /// In en, this message translates to:
  /// **'Show recent only'**
  String get uiShowRecentOnly;

  /// No description provided for @uiShowingCachedRecipesThisListMayBeIncompleteUntil.
  ///
  /// In en, this message translates to:
  /// **'Showing cached recipes. This list may be incomplete until you reconnect.'**
  String get uiShowingCachedRecipesThisListMayBeIncompleteUntil;

  /// No description provided for @uiSomeActivitiesCouldNotBeLoaded.
  ///
  /// In en, this message translates to:
  /// **'Some activities could not be loaded.'**
  String get uiSomeActivitiesCouldNotBeLoaded;

  /// No description provided for @uiStarts.
  ///
  /// In en, this message translates to:
  /// **'Starts {value0}'**
  String uiStarts(String value0);

  /// No description provided for @uiSupplierUnitPricesAreNeededToCalculateAMonetary.
  ///
  /// In en, this message translates to:
  /// **'Supplier unit prices are needed to calculate a monetary estimate.'**
  String get uiSupplierUnitPricesAreNeededToCalculateAMonetary;

  /// No description provided for @uiTapToChooseADifferentImage.
  ///
  /// In en, this message translates to:
  /// **'Tap to choose a different image'**
  String get uiTapToChooseADifferentImage;

  /// No description provided for @uiThisIsAnExplicitScheduleStatusChangeItDoes.
  ///
  /// In en, this message translates to:
  /// **'This is an explicit schedule status change. It does not change inventory or crop task progress.'**
  String get uiThisIsAnExplicitScheduleStatusChangeItDoes;

  /// No description provided for @uiThisScheduleRecordWillBePermanentlyDeletedYourCrop.
  ///
  /// In en, this message translates to:
  /// **'This schedule record will be permanently deleted. Your crop, saved recipes, inventory and other records will stay unchanged.'**
  String get uiThisScheduleRecordWillBePermanentlyDeletedYourCrop;

  /// No description provided for @uiTotalBatches.
  ///
  /// In en, this message translates to:
  /// **'Total Batches: {value0}'**
  String uiTotalBatches(String value0);

  /// No description provided for @uiTryAsking.
  ///
  /// In en, this message translates to:
  /// **'Try asking:'**
  String get uiTryAsking;

  /// No description provided for @uiUnableToCheckAuthenticationStatus.
  ///
  /// In en, this message translates to:
  /// **'Unable to check authentication status.'**
  String get uiUnableToCheckAuthenticationStatus;

  /// No description provided for @uiUploadLandReference.
  ///
  /// In en, this message translates to:
  /// **'Upload land reference'**
  String get uiUploadLandReference;

  /// No description provided for @uiUseCropInThisGreenhouse.
  ///
  /// In en, this message translates to:
  /// **'Use crop in this greenhouse'**
  String get uiUseCropInThisGreenhouse;

  /// No description provided for @uiViewAllTransactions.
  ///
  /// In en, this message translates to:
  /// **'View all {value0} transactions'**
  String uiViewAllTransactions(String value0);

  /// No description provided for @uiWaitingForCloudConfirmationIfOfflineFirestoreQueuesThis.
  ///
  /// In en, this message translates to:
  /// **'Waiting for cloud confirmation. If offline, Firestore queues this write. Keep this page open to see the result; Saved recipes shows pending writes.'**
  String get uiWaitingForCloudConfirmationIfOfflineFirestoreQueuesThis;

  /// No description provided for @uiWaitingForCloudConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Waiting for cloud confirmation…'**
  String get uiWaitingForCloudConfirmation;

  /// No description provided for @uiWaitingForConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Waiting for confirmation…'**
  String get uiWaitingForConfirmation;

  /// No description provided for @uiWidthMa0b650.
  ///
  /// In en, this message translates to:
  /// **'Width:\n{value0} m'**
  String uiWidthMa0b650(String value0);

  /// No description provided for @uiYouAreAllCaughtUp.
  ///
  /// In en, this message translates to:
  /// **'You are all caught up'**
  String get uiYouAreAllCaughtUp;

  /// No description provided for @uiYourGreenPlanTools.
  ///
  /// In en, this message translates to:
  /// **'Your GreenPlan tools'**
  String get uiYourGreenPlanTools;

  /// No description provided for @uiYourLandOrExistingStructure.
  ///
  /// In en, this message translates to:
  /// **'Your Land or Existing Structure'**
  String get uiYourLandOrExistingStructure;

  /// No description provided for @uiYourFarmPerformance.
  ///
  /// In en, this message translates to:
  /// **'Your farm performance'**
  String get uiYourFarmPerformance;

  /// No description provided for @uiYourPlanningBudgetRs.
  ///
  /// In en, this message translates to:
  /// **'Your planning budget: Rs. {value0}'**
  String uiYourPlanningBudgetRs(String value0);

  /// No description provided for @uiAverageYieldForInConfidenceReflectsTheNumberAnd.
  ///
  /// In en, this message translates to:
  /// **'average yield for {value0} in {value1}. Confidence reflects the number and consistency of saved harvests; new records recalculate the forecast.'**
  String uiAverageYieldForInConfidenceReflectsTheNumberAnd(
      String value0, String value1);

  /// No description provided for @uiCalculateACycleIntervalAndEstimatedYieldPredictionsWill.
  ///
  /// In en, this message translates to:
  /// **'calculate a cycle interval and estimated yield. Predictions will update as your records change.'**
  String get uiCalculateACycleIntervalAndEstimatedYieldPredictionsWill;

  /// No description provided for @uiPaidIncome.
  ///
  /// In en, this message translates to:
  /// **'paid income'**
  String get uiPaidIncome;

  /// No description provided for @uiSameCropInOnePlotToCalculateACycle.
  ///
  /// In en, this message translates to:
  /// **'same crop in one plot to calculate a cycle.'**
  String get uiSameCropInOnePlotToCalculateACycle;

  /// No description provided for @uiPlantsMlPerPlantGLLTank.
  ///
  /// In en, this message translates to:
  /// **'{value0}\n{value1} plants, {value2} ml per plant\n{value3} g/L, {value4} L tank\n{value5}'**
  String uiPlantsMlPerPlantGLLTank(String value0, String value1, String value2,
      String value3, String value4, String value5);

  /// No description provided for @uiAndUpdateYourAnalyticsDashboardDraftsAreExcluded.
  ///
  /// In en, this message translates to:
  /// **'{value0} and update your analytics dashboard. Drafts are excluded.'**
  String uiAndUpdateYourAnalyticsDashboardDraftsAreExcluded(String value0);

  /// No description provided for @uiDaySBefore.
  ///
  /// In en, this message translates to:
  /// **'{value0} day(s) before'**
  String uiDaySBefore(String value0);

  /// No description provided for @uiGFertilizerInLWater.
  ///
  /// In en, this message translates to:
  /// **'{value0} g fertilizer in {value1} L water'**
  String uiGFertilizerInLWater(String value0, String value1);

  /// No description provided for @uiIsStillOutstandingReviewPendingPaymentsAndCompareCrop.
  ///
  /// In en, this message translates to:
  /// **'{value0} is still outstanding. Review pending payments and compare crop yields before planning the next cycle.'**
  String uiIsStillOutstandingReviewPendingPaymentsAndCompareCrop(String value0);

  /// No description provided for @uiKgRecordedCollectionS.
  ///
  /// In en, this message translates to:
  /// **'{value0} kg recorded • {value1} collection(s)'**
  String uiKgRecordedCollectionS(String value0, String value1);

  /// No description provided for @uiKgCrates.
  ///
  /// In en, this message translates to:
  /// **'{value0} kg • {value1} crates'**
  String uiKgCrates(String value0, String value1);

  /// No description provided for @uiLateralsMTotalEmitters.
  ///
  /// In en, this message translates to:
  /// **'{value0} laterals · {value1} m total · {value2} emitters'**
  String uiLateralsMTotalEmitters(String value0, String value1, String value2);

  /// No description provided for @uiLeadsThisPeriodWithKgHarvested.
  ///
  /// In en, this message translates to:
  /// **'{value0} leads this period with {value1} kg harvested. {value2}'**
  String uiLeadsThisPeriodWithKgHarvested(
      String value0, String value1, String value2);

  /// No description provided for @uiMinutesBefore.
  ///
  /// In en, this message translates to:
  /// **'{value0} minutes before'**
  String uiMinutesBefore(String value0);

  /// No description provided for @uiOfFeedings.
  ///
  /// In en, this message translates to:
  /// **'{value0} of {value1} feedings'**
  String uiOfFeedings(String value0, String value1);

  /// No description provided for @uiTotalPlantPositions.
  ///
  /// In en, this message translates to:
  /// **'{value0} total plant positions'**
  String uiTotalPlantPositions(String value0);

  /// No description provided for @uiROI9c5c6c.
  ///
  /// In en, this message translates to:
  /// **'{value0}% ROI'**
  String uiROI9c5c6c(String value0);

  /// No description provided for @uiConfidence.
  ///
  /// In en, this message translates to:
  /// **'{value0}% confidence'**
  String uiConfidence(String value0);

  /// No description provided for @uiVsLastMonth.
  ///
  /// In en, this message translates to:
  /// **'{value0}% vs last month'**
  String uiVsLastMonth(String value0);

  /// No description provided for @uiNoEquipmentCountEstimated.
  ///
  /// In en, this message translates to:
  /// **'{value0}: no equipment count estimated'**
  String uiNoEquipmentCountEstimated(String value0);

  /// No description provided for @uiCash1b392d.
  ///
  /// In en, this message translates to:
  /// **'💵 Cash'**
  String get uiCash1b392d;

  /// No description provided for @uiAIAccessWasRejectedCheckTheAPIKeyAnd.
  ///
  /// In en, this message translates to:
  /// **'AI access was rejected. Check the API key and its project permissions.'**
  String get uiAIAccessWasRejectedCheckTheAPIKeyAnd;

  /// No description provided for @uiCheckTheHighlightedFieldsBeforeSaving.
  ///
  /// In en, this message translates to:
  /// **'Check the highlighted fields before saving.'**
  String get uiCheckTheHighlightedFieldsBeforeSaving;

  /// No description provided for @uiChooseAFutureReminderTime.
  ///
  /// In en, this message translates to:
  /// **'Choose a future reminder time.'**
  String get uiChooseAFutureReminderTime;

  /// No description provided for @uiChooseAScheduledDateAndTime.
  ///
  /// In en, this message translates to:
  /// **'Choose a scheduled date and time.'**
  String get uiChooseAScheduledDateAndTime;

  /// No description provided for @uiCloudDataIsUnavailableShowingSavedDeviceData.
  ///
  /// In en, this message translates to:
  /// **'Cloud data is unavailable. Showing saved device data ({value0}).'**
  String uiCloudDataIsUnavailableShowingSavedDeviceData(String value0);

  /// No description provided for @uiConnectToTheInternetAndConfigureAIToGet.
  ///
  /// In en, this message translates to:
  /// **'Connect to the internet and configure AI to get a recommendation.'**
  String get uiConnectToTheInternetAndConfigureAIToGet;

  /// No description provided for @uiCouldNotLoadARecommendationPleaseRetry.
  ///
  /// In en, this message translates to:
  /// **'Could not load a recommendation. Please retry.'**
  String get uiCouldNotLoadARecommendationPleaseRetry;

  /// No description provided for @uiCouldNotLoadGreenhouseRecords.
  ///
  /// In en, this message translates to:
  /// **'Could not load greenhouse records.'**
  String get uiCouldNotLoadGreenhouseRecords;

  /// No description provided for @uiCouldNotReadThatImageTryAnotherFile.
  ///
  /// In en, this message translates to:
  /// **'Could not read that image. Try another file.'**
  String get uiCouldNotReadThatImageTryAnotherFile;

  /// No description provided for @uiCouldNotReadTheSavedLedgerRetryBeforeAdding.
  ///
  /// In en, this message translates to:
  /// **'Could not read the saved ledger. Retry before adding records.'**
  String get uiCouldNotReadTheSavedLedgerRetryBeforeAdding;

  /// No description provided for @uiCouldNotSaveCrop.
  ///
  /// In en, this message translates to:
  /// **'Could not save crop: {value0}'**
  String uiCouldNotSaveCrop(String value0);

  /// No description provided for @uiErrorFetchingData.
  ///
  /// In en, this message translates to:
  /// **'Error fetching data: {value0}'**
  String uiErrorFetchingData(String value0);

  /// No description provided for @uiGreenhouseDataCouldNotBeLoaded.
  ///
  /// In en, this message translates to:
  /// **'Greenhouse data could not be loaded ({value0}).'**
  String uiGreenhouseDataCouldNotBeLoaded(String value0);

  /// No description provided for @uiPhotoSelectionTimedOutCheckYourConnectionAndTry.
  ///
  /// In en, this message translates to:
  /// **'Photo selection timed out. Check your connection and try again.'**
  String get uiPhotoSelectionTimedOutCheckYourConnectionAndTry;

  /// No description provided for @uiReminderSavedButItsDeviceNotificationCouldNotBe.
  ///
  /// In en, this message translates to:
  /// **'Reminder saved, but its device notification could not be updated: {value0}'**
  String uiReminderSavedButItsDeviceNotificationCouldNotBe(String value0);

  /// No description provided for @uiSavedGreenhouseDataCouldNotBeRead.
  ///
  /// In en, this message translates to:
  /// **'Saved greenhouse data could not be read.'**
  String get uiSavedGreenhouseDataCouldNotBeRead;

  /// No description provided for @uiSelectACrop.
  ///
  /// In en, this message translates to:
  /// **'Select a crop.'**
  String get uiSelectACrop;

  /// No description provided for @uiSignInToManageGreenhouseRecords.
  ///
  /// In en, this message translates to:
  /// **'Sign in to manage greenhouse records.'**
  String get uiSignInToManageGreenhouseRecords;

  /// No description provided for @uiSomeChangesStillNeedCloudSync.
  ///
  /// In en, this message translates to:
  /// **'Some changes still need cloud sync ({value0}).'**
  String uiSomeChangesStillNeedCloudSync(String value0);

  /// No description provided for @uiStoredGreenhouseDataCouldNotBeRead.
  ///
  /// In en, this message translates to:
  /// **'Stored greenhouse data could not be read.'**
  String get uiStoredGreenhouseDataCouldNotBeRead;

  /// No description provided for @uiTheAIProviderIsBusyRetriesWereUnsuccessfulPlease.
  ///
  /// In en, this message translates to:
  /// **'The AI provider is busy. Retries were unsuccessful. Please try again shortly.'**
  String get uiTheAIProviderIsBusyRetriesWereUnsuccessfulPlease;

  /// No description provided for @uiTheAIReplyIsTakingTooLongPleaseTry.
  ///
  /// In en, this message translates to:
  /// **'The AI reply is taking too long. Please try again.'**
  String get uiTheAIReplyIsTakingTooLongPleaseTry;

  /// No description provided for @uiThisGreenhouseIsNoLongerAvailable.
  ///
  /// In en, this message translates to:
  /// **'This greenhouse is no longer available.'**
  String get uiThisGreenhouseIsNoLongerAvailable;

  /// No description provided for @uiUnableToDeleteReminder.
  ///
  /// In en, this message translates to:
  /// **'Unable to delete reminder: {value0}'**
  String uiUnableToDeleteReminder(String value0);

  /// No description provided for @uiUnableToLoadGreenhouseData.
  ///
  /// In en, this message translates to:
  /// **'Unable to load greenhouse data ({value0}).'**
  String uiUnableToLoadGreenhouseData(String value0);

  /// No description provided for @uiUnableToSaveReminder.
  ///
  /// In en, this message translates to:
  /// **'Unable to save reminder: {value0}'**
  String uiUnableToSaveReminder(String value0);

  /// No description provided for @uiYourAccountChangedReturnToScheduleAndSignIn.
  ///
  /// In en, this message translates to:
  /// **'Your account changed. Return to Schedule and sign in again.'**
  String get uiYourAccountChangedReturnToScheduleAndSignIn;

  /// No description provided for @uiServiceTemporarilyUnavailablePleaseTryAgainLater.
  ///
  /// In en, this message translates to:
  /// **'⚠️ Service temporarily unavailable. Please try again later.'**
  String get uiServiceTemporarilyUnavailablePleaseTryAgainLater;

  /// No description provided for @uiSomethingWentWrongPleaseTryAgainOrRephraseYour.
  ///
  /// In en, this message translates to:
  /// **'❌ Something went wrong. Please try again or rephrase your question.'**
  String get uiSomethingWentWrongPleaseTryAgainOrRephraseYour;

  /// No description provided for @uiNoInternetConnectionPleaseCheckYourNetworkAndTry.
  ///
  /// In en, this message translates to:
  /// **'📶 No internet connection. Please check your network and try again.'**
  String get uiNoInternetConnectionPleaseCheckYourNetworkAndTry;

  /// No description provided for @uiTropical.
  ///
  /// In en, this message translates to:
  /// **'Tropical'**
  String get uiTropical;

  /// No description provided for @uiHighland.
  ///
  /// In en, this message translates to:
  /// **'Highland'**
  String get uiHighland;

  /// No description provided for @uiDryZone.
  ///
  /// In en, this message translates to:
  /// **'Dry zone'**
  String get uiDryZone;

  /// No description provided for @uiWell.
  ///
  /// In en, this message translates to:
  /// **'Well'**
  String get uiWell;

  /// No description provided for @uiRainwater.
  ///
  /// In en, this message translates to:
  /// **'Rainwater'**
  String get uiRainwater;

  /// No description provided for @uiMunicipal.
  ///
  /// In en, this message translates to:
  /// **'Municipal'**
  String get uiMunicipal;

  /// No description provided for @uiNorthSouth.
  ///
  /// In en, this message translates to:
  /// **'North-South'**
  String get uiNorthSouth;

  /// No description provided for @uiEastWest.
  ///
  /// In en, this message translates to:
  /// **'East-West'**
  String get uiEastWest;

  /// No description provided for @uiRemindersForPredictedCollectionDates.
  ///
  /// In en, this message translates to:
  /// **'Reminders for predicted collection dates'**
  String get uiRemindersForPredictedCollectionDates;

  /// No description provided for @uiMonday.
  ///
  /// In en, this message translates to:
  /// **'Monday'**
  String get uiMonday;

  /// No description provided for @uiTuesday.
  ///
  /// In en, this message translates to:
  /// **'Tuesday'**
  String get uiTuesday;

  /// No description provided for @uiWednesday.
  ///
  /// In en, this message translates to:
  /// **'Wednesday'**
  String get uiWednesday;

  /// No description provided for @uiThursday.
  ///
  /// In en, this message translates to:
  /// **'Thursday'**
  String get uiThursday;

  /// No description provided for @uiFriday.
  ///
  /// In en, this message translates to:
  /// **'Friday'**
  String get uiFriday;

  /// No description provided for @uiSaturday.
  ///
  /// In en, this message translates to:
  /// **'Saturday'**
  String get uiSaturday;

  /// No description provided for @uiSunday.
  ///
  /// In en, this message translates to:
  /// **'Sunday'**
  String get uiSunday;

  /// No description provided for @uiHighYield.
  ///
  /// In en, this message translates to:
  /// **'High yield'**
  String get uiHighYield;

  /// No description provided for @uiClimbing.
  ///
  /// In en, this message translates to:
  /// **'Climbing'**
  String get uiClimbing;

  /// No description provided for @uiPremium.
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get uiPremium;

  /// No description provided for @uiFast.
  ///
  /// In en, this message translates to:
  /// **'Fast'**
  String get uiFast;

  /// No description provided for @uiWarmSeason.
  ///
  /// In en, this message translates to:
  /// **'Warm season'**
  String get uiWarmSeason;

  /// No description provided for @uiHeatTolerant.
  ///
  /// In en, this message translates to:
  /// **'Heat tolerant'**
  String get uiHeatTolerant;

  /// No description provided for @uiCoolSeason.
  ///
  /// In en, this message translates to:
  /// **'Cool season'**
  String get uiCoolSeason;

  /// No description provided for @uiAromatic.
  ///
  /// In en, this message translates to:
  /// **'Aromatic'**
  String get uiAromatic;

  /// No description provided for @uiPerennial.
  ///
  /// In en, this message translates to:
  /// **'Perennial'**
  String get uiPerennial;

  /// No description provided for @uiQuickGrowing.
  ///
  /// In en, this message translates to:
  /// **'Quick growing'**
  String get uiQuickGrowing;

  /// No description provided for @uiShadeTolerant.
  ///
  /// In en, this message translates to:
  /// **'Shade tolerant'**
  String get uiShadeTolerant;

  /// No description provided for @uiCustomCrop.
  ///
  /// In en, this message translates to:
  /// **'Custom crop'**
  String get uiCustomCrop;

  /// No description provided for @uiThisCropWasAddedToYourPersonalCropLibrary.
  ///
  /// In en, this message translates to:
  /// **'This crop was added to your personal Crop Library.'**
  String get uiThisCropWasAddedToYourPersonalCropLibrary;

  /// No description provided for @uiStartSeedsIndoorsOrInANurseryTransplantAfter.
  ///
  /// In en, this message translates to:
  /// **'Start seeds indoors or in a nursery. Transplant after 4–6 weeks into rich, well-drained soil. Stake plants and water consistently at the base.'**
  String get uiStartSeedsIndoorsOrInANurseryTransplantAfter;

  /// No description provided for @uiSowDirectlyInWarmSoilNearATrellisKeep.
  ///
  /// In en, this message translates to:
  /// **'Sow directly in warm soil near a trellis. Keep soil evenly moist and harvest regularly to encourage new fruit.'**
  String get uiSowDirectlyInWarmSoilNearATrellisKeep;

  /// No description provided for @uiRaiseSeedlingsInAWarmNurseryAndTransplantTo.
  ///
  /// In en, this message translates to:
  /// **'Raise seedlings in a warm nursery and transplant to a sunny bed. Keep plants evenly watered during flowering and fruit set.'**
  String get uiRaiseSeedlingsInAWarmNurseryAndTransplantTo;

  /// No description provided for @uiSowShallowlyInFertileSoilProvidePartialShadeIn.
  ///
  /// In en, this message translates to:
  /// **'Sow shallowly in fertile soil. Provide partial shade in hot weather and harvest outer leaves as they mature.'**
  String get uiSowShallowlyInFertileSoilProvidePartialShadeIn;

  /// No description provided for @uiStartInANurseryAndTransplantToASunny.
  ///
  /// In en, this message translates to:
  /// **'Start in a nursery and transplant to a sunny, sheltered bed. Avoid waterlogging and pick regularly.'**
  String get uiStartInANurseryAndTransplantToASunny;

  /// No description provided for @uiTransplantSturdySeedlingsIntoWarmFertileSoilMulchTo.
  ///
  /// In en, this message translates to:
  /// **'Transplant sturdy seedlings into warm, fertile soil. Mulch to conserve moisture and monitor for pests.'**
  String get uiTransplantSturdySeedlingsIntoWarmFertileSoilMulchTo;

  /// No description provided for @uiSowInANurseryOrDirectlyIntoPreparedBeds.
  ///
  /// In en, this message translates to:
  /// **'Sow in a nursery or directly into prepared beds. Keep moist and harvest the lower leaves first.'**
  String get uiSowInANurseryOrDirectlyIntoPreparedBeds;

  /// No description provided for @uiSowInAWarmSunnySpotWithGoodDrainage.
  ///
  /// In en, this message translates to:
  /// **'Sow in a warm, sunny spot with good drainage. Pinch growing tips often to encourage bushy growth.'**
  String get uiSowInAWarmSunnySpotWithGoodDrainage;

  /// No description provided for @uiPlantHealthyRunnersInLooseCompostRichSoilMulch.
  ///
  /// In en, this message translates to:
  /// **'Plant healthy runners in loose, compost-rich soil. Mulch beneath fruit and water consistently without wetting leaves.'**
  String get uiPlantHealthyRunnersInLooseCompostRichSoilMulch;

  /// No description provided for @uiSowInRowsInFertileSoilKeepEvenlyMoist.
  ///
  /// In en, this message translates to:
  /// **'Sow in rows in fertile soil. Keep evenly moist and harvest young leaves frequently.'**
  String get uiSowInRowsInFertileSoilKeepEvenlyMoist;

  /// No description provided for @uiSowSeedsDirectlyInASunnyBedThinSeedlings.
  ///
  /// In en, this message translates to:
  /// **'Sow seeds directly in a sunny bed. Thin seedlings and harvest leaves before flowering.'**
  String get uiSowSeedsDirectlyInASunnyBedThinSeedlings;

  /// No description provided for @uiPlantHealthyRhizomesInLooseRichSoilWithPartial.
  ///
  /// In en, this message translates to:
  /// **'Plant healthy rhizomes in loose, rich soil with partial shade. Keep moist and well mulched.'**
  String get uiPlantHealthyRhizomesInLooseRichSoilWithPartial;

  /// No description provided for @uiAddSale.
  ///
  /// In en, this message translates to:
  /// **'Add sale'**
  String get uiAddSale;

  /// No description provided for @uiAddressMustBeCharactersOrFewer.
  ///
  /// In en, this message translates to:
  /// **'Address must be 180 characters or fewer'**
  String get uiAddressMustBeCharactersOrFewer;

  /// No description provided for @uiBuyerAskedForGradeANextTime.
  ///
  /// In en, this message translates to:
  /// **'Buyer asked for Grade A next time...'**
  String get uiBuyerAskedForGradeANextTime;

  /// No description provided for @uiChooseAHarvest.
  ///
  /// In en, this message translates to:
  /// **'Choose a harvest'**
  String get uiChooseAHarvest;

  /// No description provided for @uiCityMustBeCharactersOrFewer.
  ///
  /// In en, this message translates to:
  /// **'City must be 80 characters or fewer'**
  String get uiCityMustBeCharactersOrFewer;

  /// No description provided for @uiContactPerson.
  ///
  /// In en, this message translates to:
  /// **'Contact person'**
  String get uiContactPerson;

  /// No description provided for @uiCostBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Cost breakdown'**
  String get uiCostBreakdown;

  /// No description provided for @uiCostVsRevenue.
  ///
  /// In en, this message translates to:
  /// **'Cost vs revenue'**
  String get uiCostVsRevenue;

  /// No description provided for @uiDistrictMustBeCharactersOrFewer.
  ///
  /// In en, this message translates to:
  /// **'District must be 80 characters or fewer'**
  String get uiDistrictMustBeCharactersOrFewer;

  /// No description provided for @uiEnterABuyerName.
  ///
  /// In en, this message translates to:
  /// **'Enter a buyer name'**
  String get uiEnterABuyerName;

  /// No description provided for @uiEnterAConcentrationFromToGL.
  ///
  /// In en, this message translates to:
  /// **'Enter a concentration from 0.5 to 4 g/L.'**
  String get uiEnterAConcentrationFromToGL;

  /// No description provided for @uiEnterADescription.
  ///
  /// In en, this message translates to:
  /// **'Enter a description'**
  String get uiEnterADescription;

  /// No description provided for @uiEnterANameForThisGreenhouse.
  ///
  /// In en, this message translates to:
  /// **'Enter a name for this greenhouse.'**
  String get uiEnterANameForThisGreenhouse;

  /// No description provided for @uiEnterANumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a number.'**
  String get uiEnterANumber;

  /// No description provided for @uiEnterAPositiveNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a positive number.'**
  String get uiEnterAPositiveNumber;

  /// No description provided for @uiEnterARateFromToGLToMatch.
  ///
  /// In en, this message translates to:
  /// **'Enter a rate from 0.5 to 4 g/L to match the calculator range.'**
  String get uiEnterARateFromToGLToMatch;

  /// No description provided for @uiEnterATitle.
  ///
  /// In en, this message translates to:
  /// **'Enter a title'**
  String get uiEnterATitle;

  /// No description provided for @uiEnterAValid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid {value0}.'**
  String uiEnterAValid(String value0);

  /// No description provided for @uiEnterAValueFromTo.
  ///
  /// In en, this message translates to:
  /// **'Enter a value from {value0} to {value1}.'**
  String uiEnterAValueFromTo(String value0, String value1);

  /// No description provided for @uiEnterAWholeNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a whole number'**
  String get uiEnterAWholeNumber;

  /// No description provided for @uiExportPDFPlan.
  ///
  /// In en, this message translates to:
  /// **'Export PDF Plan'**
  String get uiExportPDFPlan;

  /// No description provided for @uiExportReport.
  ///
  /// In en, this message translates to:
  /// **'Export report'**
  String get uiExportReport;

  /// No description provided for @uiHarvestEntry.
  ///
  /// In en, this message translates to:
  /// **'Harvest entry'**
  String get uiHarvestEntry;

  /// No description provided for @uiImportFromContacts.
  ///
  /// In en, this message translates to:
  /// **'Import from contacts'**
  String get uiImportFromContacts;

  /// No description provided for @uiPaymentTerms.
  ///
  /// In en, this message translates to:
  /// **'Payment terms'**
  String get uiPaymentTerms;

  /// No description provided for @uiPreferredCrops.
  ///
  /// In en, this message translates to:
  /// **'Preferred crops'**
  String get uiPreferredCrops;

  /// No description provided for @uiPrefersGradeATomatoesPickupOnWednesdays.
  ///
  /// In en, this message translates to:
  /// **'Prefers Grade A tomatoes, pickup on Wednesdays...'**
  String get uiPrefersGradeATomatoesPickupOnWednesdays;

  /// No description provided for @uiProfitForecast.
  ///
  /// In en, this message translates to:
  /// **'Profit forecast'**
  String get uiProfitForecast;

  /// No description provided for @uiProvinceMustBeCharactersOrFewer.
  ///
  /// In en, this message translates to:
  /// **'Province must be 80 characters or fewer'**
  String get uiProvinceMustBeCharactersOrFewer;

  /// No description provided for @uiRate.
  ///
  /// In en, this message translates to:
  /// **'Rate'**
  String get uiRate;

  /// No description provided for @uiRecentSales.
  ///
  /// In en, this message translates to:
  /// **'Recent sales'**
  String get uiRecentSales;

  /// No description provided for @uiRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get uiRequired;

  /// No description provided for @uiSaveAsDraft.
  ///
  /// In en, this message translates to:
  /// **'Save as draft'**
  String get uiSaveAsDraft;

  /// No description provided for @uiSelectABuyer.
  ///
  /// In en, this message translates to:
  /// **'Select a buyer'**
  String get uiSelectABuyer;

  /// No description provided for @uiSelectAClimateZone.
  ///
  /// In en, this message translates to:
  /// **'Select a climate zone.'**
  String get uiSelectAClimateZone;

  /// No description provided for @uiSelectAHarvest.
  ///
  /// In en, this message translates to:
  /// **'Select a harvest'**
  String get uiSelectAHarvest;

  /// No description provided for @uiSelectAWaterSource.
  ///
  /// In en, this message translates to:
  /// **'Select a water source.'**
  String get uiSelectAWaterSource;

  /// No description provided for @uiSelectTheCountryForThisProfile.
  ///
  /// In en, this message translates to:
  /// **'Select the country for this profile'**
  String get uiSelectTheCountryForThisProfile;

  /// No description provided for @uiTopBuyers.
  ///
  /// In en, this message translates to:
  /// **'Top buyers'**
  String get uiTopBuyers;

  /// No description provided for @uiTopPerformingCrops.
  ///
  /// In en, this message translates to:
  /// **'Top performing crops'**
  String get uiTopPerformingCrops;

  /// No description provided for @uiUseCharactersOrFewer.
  ///
  /// In en, this message translates to:
  /// **'Use 80 characters or fewer.'**
  String get uiUseCharactersOrFewer;

  /// No description provided for @uiUseAScoreFromTo.
  ///
  /// In en, this message translates to:
  /// **'Use a score from 0 to 10'**
  String get uiUseAScoreFromTo;

  /// No description provided for @uiUseAtMostCharacters.
  ///
  /// In en, this message translates to:
  /// **'Use at most 2000 characters.'**
  String get uiUseAtMostCharacters;

  /// No description provided for @uiWeeklyEarnings.
  ///
  /// In en, this message translates to:
  /// **'Weekly earnings'**
  String get uiWeeklyEarnings;

  /// No description provided for @uiWeightSold.
  ///
  /// In en, this message translates to:
  /// **'Weight sold'**
  String get uiWeightSold;

  /// No description provided for @uiYieldTrend.
  ///
  /// In en, this message translates to:
  /// **'Yield trend'**
  String get uiYieldTrend;

  /// No description provided for @uiQuantity.
  ///
  /// In en, this message translates to:
  /// **'quantity'**
  String get uiQuantity;

  /// No description provided for @uiTankCapacity650cb8.
  ///
  /// In en, this message translates to:
  /// **'tank capacity'**
  String get uiTankCapacity650cb8;

  /// No description provided for @uiWaterPerPlant48cc7d.
  ///
  /// In en, this message translates to:
  /// **'water per plant'**
  String get uiWaterPerPlant48cc7d;

  /// No description provided for @uiEGKandyMarket.
  ///
  /// In en, this message translates to:
  /// **'🏪  e.g. Kandy Market'**
  String get uiEGKandyMarket;

  /// No description provided for @uiEGMrSilva.
  ///
  /// In en, this message translates to:
  /// **'👤  e.g. Mr. Silva'**
  String get uiEGMrSilva;

  /// No description provided for @uiKandyCentralMarket.
  ///
  /// In en, this message translates to:
  /// **'📍  Kandy Central Market'**
  String get uiKandyCentralMarket;

  /// No description provided for @uiTomatoCultivationInSriLanka.
  ///
  /// In en, this message translates to:
  /// **'Tomato Cultivation in Sri Lanka'**
  String get uiTomatoCultivationInSriLanka;

  /// No description provided for @uiChooseALocallySuitableVarietyKeepBedsWellDrained.
  ///
  /// In en, this message translates to:
  /// **'Choose a locally suitable variety, keep beds well drained, and manage water evenly through flowering and fruiting.'**
  String get uiChooseALocallySuitableVarietyKeepBedsWellDrained;

  /// No description provided for @uiBeforePlantingTomatoIsGrownAcrossManySriLankan.
  ///
  /// In en, this message translates to:
  /// **'## Before planting\nTomato is grown across many Sri Lankan farming areas, though suitability varies by elevation and climate. Select a variety recommended for your area and season through the Department of Agriculture (DOA) or a local agriculture instructor. Use healthy seedlings and a sunny site with well-drained soil.\n\n## Crop care\nPrepare raised beds or drains where heavy rain can leave water standing. Add mature compost or other well-decomposed organic matter. Water near the root zone and keep moisture reasonably even; a sudden change from dry soil to excess water can contribute to fruit cracking. Support plants and remove weeds without damaging shallow roots.\n\nInspect leaves, stems and fruit regularly. Remove diseased plant material and avoid handling healthy plants after working with affected plants. Ask a local extension officer to confirm unusual symptoms. Follow current DOA guidance for variety, fertilizer and any crop-protection product.\n\nSource: [DOA HORDI Tomato Guide](https://doa.gov.lk/hordi-crop-tomato/).'**
  String get uiBeforePlantingTomatoIsGrownAcrossManySriLankan;

  /// No description provided for @uiManagingFallArmywormInMaizeInSriLanka.
  ///
  /// In en, this message translates to:
  /// **'Managing Fall Armyworm in Maize in Sri Lanka'**
  String get uiManagingFallArmywormInMaizeInSriLanka;

  /// No description provided for @uiScoutMaizeEarlyRecognizeFreshWhorlDamageAndCombine.
  ///
  /// In en, this message translates to:
  /// **'Scout maize early, recognize fresh whorl damage, and combine field hygiene with locally recommended integrated pest management.'**
  String get uiScoutMaizeEarlyRecognizeFreshWhorlDamageAndCombine;

  /// No description provided for @uiScoutAndIdentifyCheckMaizeRegularlyEspeciallyYoungPlants.
  ///
  /// In en, this message translates to:
  /// **'## Scout and identify\nCheck maize regularly, especially young plants. Look for ragged leaf holes, fresh frass in the whorl and larvae sheltered between tightly rolled leaves. Similar damage can have other causes, so confirm the pest before taking action.\n\n## Reduce crop risk\nKeep a regular scouting record, remove volunteer maize and manage crop residues after harvest. Encourage beneficial organisms and use locally suitable cultural and biological controls as part of integrated pest management (IPM). Avoid unnecessary broad-spectrum spraying, which can harm beneficial insects.\n\nIf damage is increasing, contact the nearest DOA extension officer for current local advice. Use a pesticide only when it is registered for the crop and pest, and follow its label, protective-equipment instructions and pre-harvest interval.\n\nSource: [DOA guidance and crop services](https://doa.gov.lk/).'**
  String get uiScoutAndIdentifyCheckMaizeRegularlyEspeciallyYoungPlants;

  /// No description provided for @uiCapsicumCultivationUnderProtectedConditions.
  ///
  /// In en, this message translates to:
  /// **'Capsicum Cultivation Under Protected Conditions'**
  String get uiCapsicumCultivationUnderProtectedConditions;

  /// No description provided for @uiUseCleanPlantingMaterialAirflowDrainageAndRegularScouting.
  ///
  /// In en, this message translates to:
  /// **'Use clean planting material, airflow, drainage and regular scouting to manage capsicum in a greenhouse or rain shelter.'**
  String get uiUseCleanPlantingMaterialAirflowDrainageAndRegularScouting;

  /// No description provided for @uiSetUpTheCropCapsicumIsAnEstablishedSri.
  ///
  /// In en, this message translates to:
  /// **'## Set up the crop\nCapsicum is an established Sri Lankan vegetable crop. Choose a variety recommended for the intended area and production system. Start with healthy seedlings and a clean, well-drained growing bed or suitable growing medium. Protected cultivation can reduce direct rain exposure, but it does not remove the need to manage heat, humidity and pests.\n\n## Daily management\nVentilate the structure when conditions allow, avoid waterlogging and direct irrigation toward the root zone. Train and support plants without constricting stems. Check the undersides of leaves for whiteflies, mites and aphids, and remove weeds and old crop material that can host pests.\n\nUse soil-test and local DOA recommendations for nutrition. Consult an extension officer for area-specific varieties and pest advice; do not rely on a generic fertilizer schedule.\n\nSource: [DOA HORDI Capsicum Guide](https://doa.gov.lk/hordi-crop-capsicum/).'**
  String get uiSetUpTheCropCapsicumIsAnEstablishedSri;

  /// No description provided for @uiCucumberGrowingGuideForGreenhouseFarmers.
  ///
  /// In en, this message translates to:
  /// **'Cucumber Growing Guide for Greenhouse Farmers'**
  String get uiCucumberGrowingGuideForGreenhouseFarmers;

  /// No description provided for @uiPlanTrellisingAirflowAndSteadyRootZoneMoistureFor.
  ///
  /// In en, this message translates to:
  /// **'Plan trellising, airflow and steady root-zone moisture for cucumbers grown under protected cultivation.'**
  String get uiPlanTrellisingAirflowAndSteadyRootZoneMoistureFor;

  /// No description provided for @uiPlantingCucumberCanBeGrownInSeveralSriLankan.
  ///
  /// In en, this message translates to:
  /// **'## Planting\nCucumber can be grown in several Sri Lankan zones, with suitable timing varying by area and rainfall. Select a locally recommended variety and use healthy seed. Prepare a fertile, well-drained bed; cucumber is sensitive to prolonged waterlogging.\n\n## Protected crop care\nTrain vines on clean supports to improve access for inspection and harvest. Provide ventilation to reduce excessive humidity around leaves. Water consistently at the base of plants and check that drains remain clear, especially during wet weather. Mulch can reduce soil splash and weeds when used appropriately.\n\nInspect plants for whiteflies, aphids, leaf damage and powdery or downy mildew symptoms. Remove affected crop debris and seek DOA advice before applying any crop-protection product.\n\nSource: [DOA HORDI Cucumber Guide](https://doa.gov.lk/hordi-crop-cucumber/).'**
  String get uiPlantingCucumberCanBeGrownInSeveralSriLankan;

  /// No description provided for @uiLettuceCultivationBasicsForSriLankanGrowers.
  ///
  /// In en, this message translates to:
  /// **'Lettuce Cultivation Basics for Sri Lankan Growers'**
  String get uiLettuceCultivationBasicsForSriLankanGrowers;

  /// No description provided for @uiChooseALocallySuitableLettuceVarietyAndProtectTender.
  ///
  /// In en, this message translates to:
  /// **'Choose a locally suitable lettuce variety and protect tender leaves from heat, standing water and contamination.'**
  String get uiChooseALocallySuitableLettuceVarietyAndProtectTender;

  /// No description provided for @uiChooseASuitableSiteLettuceQualityIsSensitiveTo.
  ///
  /// In en, this message translates to:
  /// **'## Choose a suitable site\nLettuce quality is sensitive to heat and moisture stress. Ask a local agriculture instructor which varieties and planting periods suit your elevation and season. Use clean seed or seedlings and a growing bed with reliable drainage.\n\n## Crop care\nKeep the root zone evenly moist without leaving beds saturated. In warmer locations, use appropriate shade or protected cultivation and maintain airflow. Keep leaves away from muddy splash, remove weeds and inspect plants for chewing pests and soft rot.\n\nHarvest with clean tools and clean hands. Cool and shade harvested leaves promptly, and keep them separate from soil, chemicals and animal areas. For local variety and nutrition advice, consult DOA horticultural guidance.\n\nSource: [DOA HORDI crop resources](https://doa.gov.lk/hordi-crops/).'**
  String get uiChooseASuitableSiteLettuceQualityIsSensitiveTo;

  /// No description provided for @uiChilliCultivationGuideForSriLanka.
  ///
  /// In en, this message translates to:
  /// **'Chilli Cultivation Guide for Sri Lanka'**
  String get uiChilliCultivationGuideForSriLanka;

  /// No description provided for @uiMatchChilliVarietyAndPlantingTimeToLocalConditions.
  ///
  /// In en, this message translates to:
  /// **'Match chilli variety and planting time to local conditions, with attention to drainage, weeds and early pest scouting.'**
  String get uiMatchChilliVarietyAndPlantingTimeToLocalConditions;

  /// No description provided for @uiStartWithLocalRecommendationsChilliIsGrownInSri.
  ///
  /// In en, this message translates to:
  /// **'## Start with local recommendations\nChilli is grown in Sri Lanka under different rainfall and irrigation conditions. Select a DOA-recommended variety for your area and season, and begin with healthy planting material. A sunny site with fertile, well-drained soil helps avoid prolonged root stress.\n\n## Manage the crop\nKeep the crop free of weeds while plants establish. Provide water according to soil moisture and rainfall rather than a fixed calendar. Scout frequently for aphids, thrips and leaf-curl symptoms. Remove badly affected plants when advised and avoid moving pests between plots on tools or hands.\n\nUse current local fertilizer and plant-protection advice. Follow product labels and do not apply pesticides near harvest unless the label permits it.\n\nSource: [DOA chilli cultivation resources](https://doa.gov.lk/naicc-publications-agriculture-leaflets/).'**
  String get uiStartWithLocalRecommendationsChilliIsGrownInSri;

  /// No description provided for @uiBrinjalCultivationGuideForSriLanka.
  ///
  /// In en, this message translates to:
  /// **'Brinjal Cultivation Guide for Sri Lanka'**
  String get uiBrinjalCultivationGuideForSriLanka;

  /// No description provided for @uiSelectLocallyRecommendedBrinjalVarietiesAndUseRotationDrainage.
  ///
  /// In en, this message translates to:
  /// **'Select locally recommended brinjal varieties and use rotation, drainage and regular pest checks to keep plants healthy.'**
  String get uiSelectLocallyRecommendedBrinjalVarietiesAndUseRotationDrainage;

  /// No description provided for @uiEstablishmentChooseAVarietySuitedToTheLocalArea.
  ///
  /// In en, this message translates to:
  /// **'## Establishment\nChoose a variety suited to the local area and market. Use healthy seedlings and prepare a bed that drains freely during heavy rain. Avoid planting brinjal repeatedly in the same ground where related crops have recently had serious disease problems.\n\n## Crop care\nKeep the plot weed-managed and inspect new growth, leaves and fruit for damage. Remove fallen or badly damaged fruit and dispose of diseased material safely. Use clean tools and avoid moving from affected plants to healthy plants without cleaning hands and equipment.\n\nFor pest identification and locally approved controls, consult the DOA or a local agriculture instructor. Follow label directions for any crop-protection product.\n\nSource: [DOA HORDI crop resources](https://doa.gov.lk/hordi-crops/).'**
  String get uiEstablishmentChooseAVarietySuitedToTheLocalArea;

  /// No description provided for @uiWhiteflyControlInGreenhouseCrops.
  ///
  /// In en, this message translates to:
  /// **'Whitefly Control in Greenhouse Crops'**
  String get uiWhiteflyControlInGreenhouseCrops;

  /// No description provided for @uiMonitorLeafUndersidesAndUseExclusionSanitationAndBeneficial.
  ///
  /// In en, this message translates to:
  /// **'Monitor leaf undersides and use exclusion, sanitation and beneficial-insect-aware IPM before considering pesticides.'**
  String get uiMonitorLeafUndersidesAndUseExclusionSanitationAndBeneficial;

  /// No description provided for @uiEarlyDetectionInspectTheUndersidesOfYoungLeavesOn.
  ///
  /// In en, this message translates to:
  /// **'## Early detection\nInspect the undersides of young leaves on capsicum, tomato and other susceptible crops. Whiteflies may fly up when plants are disturbed; their immature stages remain attached to leaves. Yellow sticky cards can help monitor flying adults, but traps also catch beneficial insects and should be used thoughtfully.\n\n## Integrated management\nKeep doors, vents and screens maintained where practical. Remove heavily infested crop residues and weeds, and inspect incoming seedlings. Preserve beneficial insects and avoid routine broad-spectrum sprays.\n\nIf the problem persists, confirm identification and seek current DOA advice. Use only a registered product for the crop and pest, following the label and harvest restrictions.\n\nSource: [DOA/Safe and Appropriate Use project](https://safe.doa.gov.lk/).'**
  String get uiEarlyDetectionInspectTheUndersidesOfYoungLeavesOn;

  /// No description provided for @uiAphidManagementForVegetableCrops.
  ///
  /// In en, this message translates to:
  /// **'Aphid Management for Vegetable Crops'**
  String get uiAphidManagementForVegetableCrops;

  /// No description provided for @uiCheckTenderGrowthForAphidsProtectBeneficialInsectsAnd.
  ///
  /// In en, this message translates to:
  /// **'Check tender growth for aphids, protect beneficial insects and respond early with locally appropriate IPM.'**
  String get uiCheckTenderGrowthForAphidsProtectBeneficialInsectsAnd;

  /// No description provided for @uiWhatToInspectAphidsGatherOnTenderShootsAnd.
  ///
  /// In en, this message translates to:
  /// **'## What to inspect\nAphids gather on tender shoots and the undersides of leaves. Look for clusters of small soft-bodied insects, curled growth and sticky honeydew. Some aphids can spread plant viruses, so monitor young crops regularly.\n\n## Practical prevention\nManage weeds around the crop, inspect new seedlings and avoid excessive nitrogen that produces very soft growth. Encourage natural enemies such as ladybird beetles and lacewings. On small infestations, remove affected parts or use a gentle water spray if appropriate for the crop.\n\nAsk an extension officer to confirm the pest and next steps if it spreads. Follow current registered product labels and protect pollinators and beneficial insects.\n\nSource: [DOA/Safe and Appropriate Use project](https://safe.doa.gov.lk/).'**
  String get uiWhatToInspectAphidsGatherOnTenderShootsAnd;

  /// No description provided for @uiPreventingCaterpillarDamageInVegetableCrops.
  ///
  /// In en, this message translates to:
  /// **'Preventing Caterpillar Damage in Vegetable Crops'**
  String get uiPreventingCaterpillarDamageInVegetableCrops;

  /// No description provided for @uiScoutLeavesAndFruitForEggsFeedingHolesAnd.
  ///
  /// In en, this message translates to:
  /// **'Scout leaves and fruit for eggs, feeding holes and fresh frass, then remove crop refuges and identify the caterpillar.'**
  String get uiScoutLeavesAndFruitForEggsFeedingHolesAnd;

  /// No description provided for @uiScoutBeforeDamageSpreadsCheckTheTopsAndUndersides.
  ///
  /// In en, this message translates to:
  /// **'## Scout before damage spreads\nCheck the tops and undersides of leaves, growing points and young fruit. Note fresh chewing, droppings and eggs. Different caterpillars attack different crops, so photograph or collect a sample safely for identification before choosing a control.\n\n## Reduce pest pressure\nRemove weeds and old crop residues that can shelter pests. Hand-pick eggs or larvae in small plots where safe and practical. Use crop covers or traps only when they suit the crop and do not interfere with pollination or beneficial insects.\n\nFor severe damage, contact DOA extension services. Use a registered product only when recommended for the identified pest and crop, and follow its label exactly.\n\nSource: [DOA agriculture services](https://doa.gov.lk/).'**
  String get uiScoutBeforeDamageSpreadsCheckTheTopsAndUndersides;

  /// No description provided for @uiManagingTomatoLeafCurlDisease.
  ///
  /// In en, this message translates to:
  /// **'Managing Tomato Leaf Curl Disease'**
  String get uiManagingTomatoLeafCurlDisease;

  /// No description provided for @uiLeafCurlCanHaveViralOrNonViralCauses.
  ///
  /// In en, this message translates to:
  /// **'Leaf curl can have viral or non-viral causes; inspect for whiteflies and get a diagnosis before deciding on control.'**
  String get uiLeafCurlCanHaveViralOrNonViralCauses;

  /// No description provided for @uiRecognizeAndConfirmTomatoYellowLeafCurlVirusMay.
  ///
  /// In en, this message translates to:
  /// **'## Recognize and confirm\nTomato yellow leaf curl virus may cause upward curling, yellow leaf margins, smaller leaves, stunting and flower drop. Whiteflies can transmit the virus. Similar symptoms may also result from other stresses, so do not diagnose from leaf shape alone.\n\n## Reduce spread\nStart with healthy seedlings, remove volunteer tomato plants and manage weeds that can host pests. Inspect plants for whiteflies and remove severely affected plants when advised. Clean tools and hands between affected and healthy areas.\n\nThere is no curative spray for a virus inside a plant. Ask a local DOA officer to confirm the cause and recommend locally appropriate vector management. Use only registered products according to their labels.\n\nSource: [DOA HORDI Tomato Guide](https://doa.gov.lk/hordi-crop-tomato/).'**
  String get uiRecognizeAndConfirmTomatoYellowLeafCurlVirusMay;

  /// No description provided for @uiPreventingPowderyMildewInGreenhouseCrops.
  ///
  /// In en, this message translates to:
  /// **'Preventing Powdery Mildew in Greenhouse Crops'**
  String get uiPreventingPowderyMildewInGreenhouseCrops;

  /// No description provided for @uiImproveAirflowKeepPlantsInspectedAndRemoveInfectedLeaves.
  ///
  /// In en, this message translates to:
  /// **'Improve airflow, keep plants inspected and remove infected leaves to limit powdery mildew in protected crops.'**
  String get uiImproveAirflowKeepPlantsInspectedAndRemoveInfectedLeaves;

  /// No description provided for @uiSpotSymptomsEarlyPowderyMildewOftenAppearsAsPale.
  ///
  /// In en, this message translates to:
  /// **'## Spot symptoms early\nPowdery mildew often appears as pale patches followed by white, powdery growth on leaf surfaces. It can spread quickly in a dense crop. Confirm the diagnosis, since other leaf disorders can look similar.\n\n## Reduce favorable conditions\nMaintain suitable spacing, remove weeds and avoid allowing the canopy to become crowded. Ventilate a greenhouse when safe to do so and remove affected plant material without carrying it through healthy rows. Keep irrigation focused near roots rather than routinely wetting foliage.\n\nIf disease progresses, seek current DOA guidance for the crop and location. Use a registered fungicide only as directed on its label and observe harvest restrictions.\n\nSource: [DOA HORDI Capsicum Guide](https://doa.gov.lk/hordi-crop-capsicum/).'**
  String get uiSpotSymptomsEarlyPowderyMildewOftenAppearsAsPale;

  /// No description provided for @uiCommonFungalDiseasesInVegetableCultivation.
  ///
  /// In en, this message translates to:
  /// **'Common Fungal Diseases in Vegetable Cultivation'**
  String get uiCommonFungalDiseasesInVegetableCultivation;

  /// No description provided for @uiReduceLeafWetnessImproveAirflowAndRemoveInfectedDebris.
  ///
  /// In en, this message translates to:
  /// **'Reduce leaf wetness, improve airflow and remove infected debris while confirming disease before treatment.'**
  String get uiReduceLeafWetnessImproveAirflowAndRemoveInfectedDebris;

  /// No description provided for @uiCheckThePatternFungalDiseasesCanCauseLeafSpots.
  ///
  /// In en, this message translates to:
  /// **'## Check the pattern\nFungal diseases can cause leaf spots, mildew, blights, stem lesions and fruit rots. Photograph symptoms and note which plants are affected, recent rainfall and irrigation practices. Diagnosis matters because nutrient stress, bacteria and viruses can produce similar symptoms.\n\n## General prevention\nUse healthy planting material, allow air to move through the crop, avoid unnecessary overhead irrigation and clear diseased crop debris. Rotate crops where possible and keep tools clean. Do not compost heavily diseased material unless the composting process is known to destroy the pathogen.\n\nAsk DOA extension staff to identify the disease. If a pesticide is recommended, follow the current registered label and harvest interval.\n\nSource: [DOA HORDI crop resources](https://doa.gov.lk/hordi-crops/).'**
  String get uiCheckThePatternFungalDiseasesCanCauseLeafSpots;

  /// No description provided for @uiRootRotPreventionInVegetableBeds.
  ///
  /// In en, this message translates to:
  /// **'Root Rot Prevention in Vegetable Beds'**
  String get uiRootRotPreventionInVegetableBeds;

  /// No description provided for @uiPreventWaterloggedRootsWithRaisedBedsClearDrainsAnd.
  ///
  /// In en, this message translates to:
  /// **'Prevent waterlogged roots with raised beds, clear drains and careful irrigation; isolate suspect plants for diagnosis.'**
  String get uiPreventWaterloggedRootsWithRaisedBedsClearDrainsAnd;

  /// No description provided for @uiKeepRootsAeratedRootAndCollarRotsAreMore.
  ///
  /// In en, this message translates to:
  /// **'## Keep roots aerated\nRoot and collar rots are more likely to become severe where water remains around roots. In Sri Lanka’s rainy periods, clear field drains and use raised beds where the site needs them. Avoid over-irrigation and do not move runoff from a diseased plot into a healthy one.\n\n## Respond carefully\nWilting despite wet soil, darkened collars and declining plants need diagnosis. Remove badly affected plants and nearby contaminated material only after seeking advice on safe disposal. Clean tools and footwear before moving between plots.\n\nImprove drainage and use crop rotation based on local recommendations. Fungicide or soil treatment choices depend on the confirmed cause; seek DOA advice and follow registered labels.\n\nSource: [DOA HORDI Cucumber Guide](https://doa.gov.lk/hordi-crop-cucumber/).'**
  String get uiKeepRootsAeratedRootAndCollarRotsAreMore;

  /// No description provided for @uiImprovingSoilFertilityNaturallyInSriLanka.
  ///
  /// In en, this message translates to:
  /// **'Improving Soil Fertility Naturally in Sri Lanka'**
  String get uiImprovingSoilFertilityNaturallyInSriLanka;

  /// No description provided for @uiBuildSoilOrganicMatterWithMatureCompostKeepSoil.
  ///
  /// In en, this message translates to:
  /// **'Build soil organic matter with mature compost, keep soil covered and use soil testing to guide nutrient decisions.'**
  String get uiBuildSoilOrganicMatterWithMatureCompostKeepSoil;

  /// No description provided for @uiBuildSoilStructureAddCleanMatureCompostOrOther.
  ///
  /// In en, this message translates to:
  /// **'## Build soil structure\nAdd clean, mature compost or other well-decomposed organic matter to improve soil structure and support soil life. Keep soil covered with suitable mulch or a planned cover crop where it will not harbor pests or compete with vegetables.\n\n## Match inputs to the field\nAvoid assuming that every bed needs the same fertilizer. Soil properties differ across Sri Lanka’s wet, intermediate and dry zones and even within a farm. Submit representative soil samples for analysis and follow the resulting crop-specific advice. Prevent erosion and avoid leaving beds bare during heavy rain.\n\nUse manure only when well managed and suitable for food crops. Keep records of amendments and observe crop response over time.\n\nSource: [DOA Soil and Plant Nutrition Division](https://doa.gov.lk/hordi-division5-soil-and-plant-nutrition/).'**
  String get uiBuildSoilStructureAddCleanMatureCompostOrOther;

  /// No description provided for @uiUsingCompostOnVegetableFarms.
  ///
  /// In en, this message translates to:
  /// **'Using Compost on Vegetable Farms'**
  String get uiUsingCompostOnVegetableFarms;

  /// No description provided for @uiUseWellDecomposedCleanCompostAndConsiderItsQuality.
  ///
  /// In en, this message translates to:
  /// **'Use well-decomposed, clean compost and consider its quality and crop needs before applying it to beds.'**
  String get uiUseWellDecomposedCleanCompostAndConsiderItsQuality;

  /// No description provided for @uiChooseAndPrepareCompostUseMatureCompostThatIs.
  ///
  /// In en, this message translates to:
  /// **'## Choose and prepare compost\nUse mature compost that is cool, crumbly and earthy-smelling rather than fresh manure or partly decomposed waste. Keep plastics, treated timber, diseased plant material and other contaminants out of the pile. Protect the pile from leaching during heavy rain while allowing appropriate aeration.\n\n## Apply thoughtfully\nMix compost into beds before planting where appropriate, and keep it away from direct contact with edible produce. Compost quality and nutrient content vary, so it is not a fixed replacement for every fertilizer need. Soil and compost testing can help with decisions on larger or repeated applications.\n\nFor production-scale guidance, consult the DOA Soil and Plant Nutrition Division.\n\nSource: [DOA Soil and Plant Nutrition Division](https://doa.gov.lk/hordi-division5-soil-and-plant-nutrition/).'**
  String get uiChooseAndPrepareCompostUseMatureCompostThatIs;

  /// No description provided for @uiSoilPHManagementForGreenhouseCrops.
  ///
  /// In en, this message translates to:
  /// **'Soil pH Management for Greenhouse Crops'**
  String get uiSoilPHManagementForGreenhouseCrops;

  /// No description provided for @uiTestSoilOrGrowingMediaBeforeCorrectingPHThe.
  ///
  /// In en, this message translates to:
  /// **'Test soil or growing media before correcting pH; the suitable range depends on crop, soil and production system.'**
  String get uiTestSoilOrGrowingMediaBeforeCorrectingPHThe;

  /// No description provided for @uiTestBeforeAdjustingSoilPHAffectsNutrientAvailabilityBut.
  ///
  /// In en, this message translates to:
  /// **'## Test before adjusting\nSoil pH affects nutrient availability, but there is no single correction suitable for every crop or greenhouse bed. Collect a representative sample and use an accredited or recognized soil-testing service. Keep separate samples for areas with different crop history or visible growth problems.\n\n## Make gradual, informed changes\nDiscuss the laboratory result with an agriculture officer before adding lime, sulfur or other amendments. Mix approved amendments evenly and allow time for them to react before planting. In substrate systems, test irrigation water and growing media where appropriate.\n\nRecord the test date, crop and any amendments so future results can be compared.\n\nSource: [DOA soil and fertilizer testing services](https://doa.gov.lk/hordi-division5-soil-and-plant-nutrition/).'**
  String get uiTestBeforeAdjustingSoilPHAffectsNutrientAvailabilityBut;

  /// No description provided for @uiImprovingDrainageInRaisedVegetableBeds.
  ///
  /// In en, this message translates to:
  /// **'Improving Drainage in Raised Vegetable Beds'**
  String get uiImprovingDrainageInRaisedVegetableBeds;

  /// No description provided for @uiShapeBedsToShedExcessRainAndKeepOutlets.
  ///
  /// In en, this message translates to:
  /// **'Shape beds to shed excess rain and keep outlets clear, especially in wet-zone and monsoon conditions.'**
  String get uiShapeBedsToShedExcessRainAndKeepOutlets;

  /// No description provided for @uiPlanForHeavyRainRaisedBedsCanHelpProtect.
  ///
  /// In en, this message translates to:
  /// **'## Plan for heavy rain\nRaised beds can help protect vegetable roots from prolonged saturation. Set beds and paths according to the site’s slope and natural water flow, and provide a safe outlet for drains. Do not divert water onto neighboring plots or into unsafe areas.\n\n## Maintain structure\nUse stable bed edges and avoid working saturated soil, which can compact easily. Add mature organic matter where suitable and keep paths clear of debris. Inspect drains before and during periods of heavy rainfall.\n\nIf a site remains waterlogged, ask a local agriculture officer about crop choice, bed design and drainage options before investing in changes.\n\nSource: [DOA HORDI Tomato Guide](https://doa.gov.lk/hordi-crop-tomato/).'**
  String get uiPlanForHeavyRainRaisedBedsCanHelpProtect;

  /// No description provided for @uiDripIrrigationBestPracticesForVegetableFarms.
  ///
  /// In en, this message translates to:
  /// **'Drip Irrigation Best Practices for Vegetable Farms'**
  String get uiDripIrrigationBestPracticesForVegetableFarms;

  /// No description provided for @uiCheckFiltersAndEmittersWaterNearTheRootZone.
  ///
  /// In en, this message translates to:
  /// **'Check filters and emitters, water near the root zone and adjust irrigation for rain, soil and crop stage.'**
  String get uiCheckFiltersAndEmittersWaterNearTheRootZone;

  /// No description provided for @uiKeepTheSystemWorkingInspectFiltersConnectorsAndEmitters.
  ///
  /// In en, this message translates to:
  /// **'## Keep the system working\nInspect filters, connectors and emitters routinely. Flush lines as recommended by the equipment supplier and repair leaks promptly. Uneven flow can leave parts of a bed too dry while other areas stay wet.\n\n## Schedule by conditions\nCheck soil moisture near the active roots and account for recent rainfall, soil texture, crop size and greenhouse conditions. Avoid using a fixed schedule when weather or crop demand changes. Water slowly enough for the root zone to absorb it without runoff or ponding.\n\nKeep water sources protected from contamination and consult local irrigation services for system design and water-quality questions.\n\nSource: [DOA crop production resources](https://doa.gov.lk/agriculture-production/).'**
  String get uiKeepTheSystemWorkingInspectFiltersConnectorsAndEmitters;

  /// No description provided for @uiWaterManagementForTomatoAndCapsicum.
  ///
  /// In en, this message translates to:
  /// **'Water Management for Tomato and Capsicum'**
  String get uiWaterManagementForTomatoAndCapsicum;

  /// No description provided for @uiMaintainEvenRootZoneMoistureAndAdjustWateringTo.
  ///
  /// In en, this message translates to:
  /// **'Maintain even root-zone moisture and adjust watering to rainfall, crop stage and soil drainage.'**
  String get uiMaintainEvenRootZoneMoistureAndAdjustWateringTo;

  /// No description provided for @uiAvoidExtremesTomatoAndCapsicumNeedReliableMoistureBut.
  ///
  /// In en, this message translates to:
  /// **'## Avoid extremes\nTomato and capsicum need reliable moisture, but saturated roots are vulnerable to decline and disease. Water at the base of plants and check the soil rather than relying only on a calendar. During dry spells, increase monitoring; after rain, reduce irrigation and clear drains.\n\n## Protect fruit quality\nLarge swings between dry soil and excess water can affect fruit quality, including cracking in tomato. Mulch may help buffer soil moisture when used appropriately. In protected structures, inspect beds because rainfall does not directly reach them.\n\nUse local DOA recommendations for your variety, soil and production system.\n\nSources: [DOA Tomato](https://doa.gov.lk/hordi-crop-tomato/) and [Capsicum](https://doa.gov.lk/hordi-crop-capsicum/).'**
  String get uiAvoidExtremesTomatoAndCapsicumNeedReliableMoistureBut;

  /// No description provided for @uiAvoidingOverwateringInProtectedCultivation.
  ///
  /// In en, this message translates to:
  /// **'Avoiding Overwatering in Protected Cultivation'**
  String get uiAvoidingOverwateringInProtectedCultivation;

  /// No description provided for @uiMonitorRootZoneMoistureInspectDrainageAndAdjustIrrigation.
  ///
  /// In en, this message translates to:
  /// **'Monitor root-zone moisture, inspect drainage and adjust irrigation because covered crops receive less direct rainfall.'**
  String get uiMonitorRootZoneMoistureInspectDrainageAndAdjustIrrigation;

  /// No description provided for @uiReadTheCropAndSoilWiltingCanResultFrom.
  ///
  /// In en, this message translates to:
  /// **'## Read the crop and soil\nWilting can result from heat, root damage or disease as well as lack of water. Check soil moisture and roots before adding more water. Constantly wet media can reduce root oxygen and encourage root and collar rots.\n\n## Improve control\nCheck emitters and irrigation timers, and account for rain entering through sides or vents. Water the root zone and allow excess water to drain away. Track irrigation adjustments alongside weather and crop symptoms to learn how a particular structure behaves.\n\nFor persistent wilting or disease symptoms, get a local diagnosis before changing irrigation or applying treatments.\n\nSource: [DOA HORDI Cucumber Guide](https://doa.gov.lk/hordi-crop-cucumber/).'**
  String get uiReadTheCropAndSoilWiltingCanResultFrom;

  /// No description provided for @uiSafeFertilizerStorageOnTheFarm.
  ///
  /// In en, this message translates to:
  /// **'Safe Fertilizer Storage on the Farm'**
  String get uiSafeFertilizerStorageOnTheFarm;

  /// No description provided for @uiKeepFertilizersLabeledDryAndSecuredAwayFromFood.
  ///
  /// In en, this message translates to:
  /// **'Keep fertilizers labeled, dry and secured away from food, seed, children, animals and waterways.'**
  String get uiKeepFertilizersLabeledDryAndSecuredAwayFromFood;

  /// No description provided for @uiStoreFertilizerInItsOriginalClearlyLabeledPackagingIn.
  ///
  /// In en, this message translates to:
  /// **'Store fertilizer in its original, clearly labeled packaging in a dry, secure and ventilated place. Keep bags off damp floors and protect them from rain, direct heat and physical damage. Do not store fertilizer with food, animal feed, seed, pesticides or household items.\n\nKeep the store locked and inaccessible to children and animals. Follow the product label and supplier safety information. Clean up spills using the instructions for that product; do not wash spills into drains, wells or waterways. Keep an inventory and use older stock first when it remains in good condition.\n\nFor a damaged or unidentified product, contact the supplier or local agriculture office for safe handling advice.'**
  String get uiStoreFertilizerInItsOriginalClearlyLabeledPackagingIn;

  /// No description provided for @uiBasicFertilizerPlanningForVegetableFarmers.
  ///
  /// In en, this message translates to:
  /// **'Basic Fertilizer Planning for Vegetable Farmers'**
  String get uiBasicFertilizerPlanningForVegetableFarmers;

  /// No description provided for @uiBaseNutrientDecisionsOnCropNeedsSoilTestsAnd.
  ///
  /// In en, this message translates to:
  /// **'Base nutrient decisions on crop needs, soil tests and current DOA guidance rather than a one-size-fits-all schedule.'**
  String get uiBaseNutrientDecisionsOnCropNeedsSoilTestsAnd;

  /// No description provided for @uiPlanFromEvidenceCropNutrientNeedsVaryWithSpecies.
  ///
  /// In en, this message translates to:
  /// **'## Plan from evidence\nCrop nutrient needs vary with species, variety, soil, previous crops and production system. Test soil where possible and use current DOA recommendations for the crop and district. Keep a record of what was applied and when.\n\n## Apply safely\nUse a calibrated method, keep fertilizer away from stems and waterways, and avoid application immediately before heavy rain. Follow product instructions and protect workers during handling. Do not increase rates to compensate for unexplained poor growth; first check water, roots, pests and disease.\n\nThe DOA Soil and Plant Nutrition Division offers soil and nutrient analysis and advice.\n\nSource: [DOA Soil and Plant Nutrition Division](https://doa.gov.lk/hordi-division5-soil-and-plant-nutrition/).'**
  String get uiPlanFromEvidenceCropNutrientNeedsVaryWithSpecies;

  /// No description provided for @uiUnderstandingNPKForGreenhouseCrops.
  ///
  /// In en, this message translates to:
  /// **'Understanding NPK for Greenhouse Crops'**
  String get uiUnderstandingNPKForGreenhouseCrops;

  /// No description provided for @uiNPKLabelsDescribeKeyNutrientsButCropSpecificNeeds.
  ///
  /// In en, this message translates to:
  /// **'NPK labels describe key nutrients, but crop-specific needs and soil or water tests should guide greenhouse use.'**
  String get uiNPKLabelsDescribeKeyNutrientsButCropSpecificNeeds;

  /// No description provided for @uiNPKRefersToNitrogenPhosphorusAndPotassiumTheseNutrients.
  ///
  /// In en, this message translates to:
  /// **'NPK refers to nitrogen, phosphorus and potassium. These nutrients have different roles in plant growth, but a label ratio does not tell you the correct amount for every crop or growing medium. Over-application can waste money, harm plants and contribute to nutrient loss in water.\n\nUse a soil or growing-media test and follow current DOA crop-specific advice. In fertigation systems, consider the quality of irrigation water and keep records of the products and changes made. Never mix fertilizers unless the product guidance confirms they are compatible.\n\nSource: [DOA Soil and Plant Nutrition Division](https://doa.gov.lk/hordi-division5-soil-and-plant-nutrition/).'**
  String get uiNPKRefersToNitrogenPhosphorusAndPotassiumTheseNutrients;

  /// No description provided for @uiCalciumAndPotassiumManagementInVegetables.
  ///
  /// In en, this message translates to:
  /// **'Calcium and Potassium Management in Vegetables'**
  String get uiCalciumAndPotassiumManagementInVegetables;

  /// No description provided for @uiDiagnoseFruitAndLeafDisordersWithSoilWaterAnd.
  ///
  /// In en, this message translates to:
  /// **'Diagnose fruit and leaf disorders with soil, water and crop checks before changing calcium or potassium inputs.'**
  String get uiDiagnoseFruitAndLeafDisordersWithSoilWaterAnd;

  /// No description provided for @uiCalciumAndPotassiumSupportImportantPlantProcessesButSymptoms.
  ///
  /// In en, this message translates to:
  /// **'Calcium and potassium support important plant processes, but symptoms that resemble nutrient disorders may also be caused by irregular watering, damaged roots, salinity or disease. Do not diagnose a deficiency from a single symptom photo.\n\nMaintain steady root-zone moisture and inspect drainage, roots and irrigation water. Use soil, plant or water testing where appropriate, then follow advice for the specific crop and production system. Avoid adding nutrients without evidence because excess salts can damage roots and disrupt uptake of other nutrients.\n\nThe DOA Soil and Plant Nutrition Division provides analysis and advice for soil, plants, water and fertilizers.\n\nSource: [DOA Soil and Plant Nutrition Division](https://doa.gov.lk/hordi-division5-soil-and-plant-nutrition/).'**
  String get uiCalciumAndPotassiumSupportImportantPlantProcessesButSymptoms;

  /// No description provided for @uiHarvestingTomatoesAtTheRightStage.
  ///
  /// In en, this message translates to:
  /// **'Harvesting Tomatoes at the Right Stage'**
  String get uiHarvestingTomatoesAtTheRightStage;

  /// No description provided for @uiHarvestAccordingToMarketDistanceAndRipenessUsingClean.
  ///
  /// In en, this message translates to:
  /// **'Harvest according to market distance and ripeness, using clean hands and gentle handling to prevent bruising.'**
  String get uiHarvestAccordingToMarketDistanceAndRipenessUsingClean;

  /// No description provided for @uiTomatoHarvestStageDependsOnTheVarietyIntendedMarket.
  ///
  /// In en, this message translates to:
  /// **'Tomato harvest stage depends on the variety, intended market and time to transport. Pick mature fruit carefully, avoiding squeezing or pulling that damages the plant. Use clean hands and clean containers; keep picked fruit out of direct sun.\n\nSeparate cracked, diseased or bruised fruit from sound produce. Sort consistently by maturity and quality, and move harvested fruit promptly to a shaded, clean area. Handle fruit gently during field packing and transport.\n\nFor crop-specific maturity guidance, consult the local buyer and DOA crop recommendations.\n\nSource: [DOA HORDI Tomato Guide](https://doa.gov.lk/hordi-crop-tomato/).'**
  String get uiTomatoHarvestStageDependsOnTheVarietyIntendedMarket;

  /// No description provided for @uiPostHarvestHandlingOfVegetables.
  ///
  /// In en, this message translates to:
  /// **'Post-Harvest Handling of Vegetables'**
  String get uiPostHarvestHandlingOfVegetables;

  /// No description provided for @uiShadeSortAndHandleProduceGentlyUsingCleanContainers.
  ///
  /// In en, this message translates to:
  /// **'Shade, sort and handle produce gently, using clean containers and keeping harvested vegetables away from contaminants.'**
  String get uiShadeSortAndHandleProduceGentlyUsingCleanContainers;

  /// No description provided for @uiKeepProduceCleanHarvestWithCleanHandsAndTools.
  ///
  /// In en, this message translates to:
  /// **'## Keep produce clean\nHarvest with clean hands and tools. Use clean, smooth-sided crates rather than containers that crush or puncture vegetables. Keep produce off the soil and away from fuel, chemicals, animals and dirty water.\n\n## Reduce heat and damage\nMove produce to shade as soon as practical. Sort out bruised, diseased or contaminated items and avoid overfilling containers. Stack crates to allow air movement without putting excess weight on delicate produce. Keep different quality grades separate and plan transport to limit delays and rough handling.\n\nFollow any buyer or food-safety requirements for washing, packing and temperature management.'**
  String get uiKeepProduceCleanHarvestWithCleanHandsAndTools;

  /// No description provided for @uiReducingCropDamageDuringHarvest.
  ///
  /// In en, this message translates to:
  /// **'Reducing Crop Damage During Harvest'**
  String get uiReducingCropDamageDuringHarvest;

  /// No description provided for @uiPlanHarvestRoutesUseCleanToolsAndContainersAnd.
  ///
  /// In en, this message translates to:
  /// **'Plan harvest routes, use clean tools and containers, and avoid harvesting wet or overheated produce where practical.'**
  String get uiPlanHarvestRoutesUseCleanToolsAndContainersAnd;

  /// No description provided for @uiPrepareCleanCratesShadeAndTransportBeforePickingBegins.
  ///
  /// In en, this message translates to:
  /// **'Prepare clean crates, shade and transport before picking begins. Harvest at a suitable time for the crop and weather, avoiding unnecessary handling of wet produce. Use tools designed for the crop and keep blades clean and sharp.\n\nDo not throw, compress or overfill produce. Separate damaged or diseased items quickly so they do not injure or contaminate good produce. Train workers on the buyer’s quality requirements and keep a record of harvest date and field.\n\nReview losses after each harvest and adjust picking, container size or transport arrangements where damage is occurring.'**
  String get uiPrepareCleanCratesShadeAndTransportBeforePickingBegins;

  /// No description provided for @uiSafeStorageOfSeedsAndFarmInputs.
  ///
  /// In en, this message translates to:
  /// **'Safe Storage of Seeds and Farm Inputs'**
  String get uiSafeStorageOfSeedsAndFarmInputs;

  /// No description provided for @uiKeepSeedDrySealedAndLabeledAndSeparateIt.
  ///
  /// In en, this message translates to:
  /// **'Keep seed dry, sealed and labeled, and separate it from fertilizers, pesticides, food and moisture.'**
  String get uiKeepSeedDrySealedAndLabeledAndSeparateIt;

  /// No description provided for @uiStoreSeedInItsOriginalPacketOrAClean.
  ///
  /// In en, this message translates to:
  /// **'Store seed in its original packet or a clean, sealed container with the crop, variety and date clearly recorded. Keep it cool and dry, away from direct sunlight, damp floors, pests and strong temperature changes. Use first-in, first-out stock rotation and check packets for damage before planting.\n\nStore pesticides and fertilizers in separate, locked areas in their original labeled containers. Keep all inputs away from food, animal feed, children and waterways. Follow each product’s storage instructions and dispose of empty packages according to local guidance.'**
  String get uiStoreSeedInItsOriginalPacketOrAClean;

  /// No description provided for @uiBasicFarmInputStorageTips.
  ///
  /// In en, this message translates to:
  /// **'Basic Farm Input Storage Tips'**
  String get uiBasicFarmInputStorageTips;

  /// No description provided for @uiOrganizeInputsByTypeRetainLabelsAndSafetyData.
  ///
  /// In en, this message translates to:
  /// **'Organize inputs by type, retain labels and safety data, and maintain a secure store protected from rain and heat.'**
  String get uiOrganizeInputsByTypeRetainLabelsAndSafetyData;

  /// No description provided for @uiKeepAnOrganizedLockedStorageAreaWithADry.
  ///
  /// In en, this message translates to:
  /// **'Keep an organized, locked storage area with a dry floor, ventilation and protection from rain and direct sun. Retain original labels and safety instructions. Separate seeds, fertilizers, crop-protection products, tools, fuel and food; never transfer chemicals into drink or food containers.\n\nKeep a simple inventory with purchase and opening dates. Inspect containers for leaks or damage and follow supplier instructions for cleanup. Keep emergency contact details and appropriate protective equipment accessible, but outside children’s reach.\n\nUse local authority guidance for disposal of expired products and empty containers.'**
  String get uiKeepAnOrganizedLockedStorageAreaWithADry;

  /// No description provided for @uiPreparingVegetablesForMarket.
  ///
  /// In en, this message translates to:
  /// **'Preparing Vegetables for Market'**
  String get uiPreparingVegetablesForMarket;

  /// No description provided for @uiAgreeOnBuyerSpecificationsGradeConsistentlyAndPackProduce.
  ///
  /// In en, this message translates to:
  /// **'Agree on buyer specifications, grade consistently and pack produce in clean crates that protect it during transport.'**
  String get uiAgreeOnBuyerSpecificationsGradeConsistentlyAndPackProduce;

  /// No description provided for @uiBeforeHarvestConfirmTheBuyerSVarietySizeMaturity.
  ///
  /// In en, this message translates to:
  /// **'Before harvest, confirm the buyer’s variety, size, maturity, packaging and delivery requirements. Harvest carefully and sort produce under shade. Remove soil and damaged items using methods appropriate for the crop and buyer; use only clean water if washing is required.\n\nPack similar grades together in clean, ventilated crates. Label the crop, grade, quantity and harvest date if the buyer requests it. Keep a record of input use and harvest lots to help answer quality questions.\n\nCompare transport cost, expected price and likely time to sale before choosing a market route.'**
  String get uiBeforeHarvestConfirmTheBuyerSVarietySizeMaturity;

  /// No description provided for @uiReducingPostHarvestLossesBeforeSale.
  ///
  /// In en, this message translates to:
  /// **'Reducing Post-Harvest Losses Before Sale'**
  String get uiReducingPostHarvestLossesBeforeSale;

  /// No description provided for @uiCoordinateHarvestWithBuyersReduceWaitingTimeAndProtect.
  ///
  /// In en, this message translates to:
  /// **'Coordinate harvest with buyers, reduce waiting time and protect produce from sun, impact and contamination.'**
  String get uiCoordinateHarvestWithBuyersReduceWaitingTimeAndProtect;

  /// No description provided for @uiManyLossesHappenBetweenPickingAndSaleConfirmDemand.
  ///
  /// In en, this message translates to:
  /// **'Many losses happen between picking and sale. Confirm demand and delivery arrangements before harvesting large quantities. Pick at a suitable maturity, move produce into shade quickly and use crates that prevent compression and bruising.\n\nKeep harvested produce clean and separate from chemicals, animals and waste. Sort promptly and sell or process sound produce before quality declines. Track the quantity harvested, rejected, sold and lost to identify where changes could help.\n\nDiscuss packaging and quality standards with buyers and local farmer organizations.'**
  String get uiManyLossesHappenBetweenPickingAndSaleConfirmDemand;

  /// No description provided for @uiGreenhouseVentilationBasicsForSriLanka.
  ///
  /// In en, this message translates to:
  /// **'Greenhouse Ventilation Basics for Sri Lanka'**
  String get uiGreenhouseVentilationBasicsForSriLanka;

  /// No description provided for @uiUseAdjustableOpeningsAndRegularChecksToLimitExcessive.
  ///
  /// In en, this message translates to:
  /// **'Use adjustable openings and regular checks to limit excessive heat and humidity while protecting crops from heavy rain.'**
  String get uiUseAdjustableOpeningsAndRegularChecksToLimitExcessive;

  /// No description provided for @uiProtectedStructuresCanBecomeHotAndHumidEspeciallyIn.
  ///
  /// In en, this message translates to:
  /// **'Protected structures can become hot and humid, especially in calm weather. Use doors, vents or roll-up sides to exchange air when conditions allow, while maintaining any screens needed to exclude pests. Check temperature and humidity at crop height rather than relying on outside conditions alone.\n\nOpenings and ventilation practices should match the structure, crop and weather. Secure doors and covers before strong winds and heavy rain. Keep vents and gutters clear and inspect frames for damage.\n\nAsk local extension services or a qualified greenhouse supplier for design advice suited to the site and crop.'**
  String get uiProtectedStructuresCanBecomeHotAndHumidEspeciallyIn;

  /// No description provided for @uiProtectingVegetableCropsDuringHeavyRain.
  ///
  /// In en, this message translates to:
  /// **'Protecting Vegetable Crops During Heavy Rain'**
  String get uiProtectingVegetableCropsDuringHeavyRain;

  /// No description provided for @uiClearDrainsSecureProtectedStructuresAndInspectCropsFor.
  ///
  /// In en, this message translates to:
  /// **'Clear drains, secure protected structures and inspect crops for waterlogging and disease after intense rainfall.'**
  String get uiClearDrainsSecureProtectedStructuresAndInspectCropsFor;

  /// No description provided for @uiBeforeHeavyRainClearFieldDrainsAndCheckThat.
  ///
  /// In en, this message translates to:
  /// **'Before heavy rain, clear field drains and check that runoff has a safe outlet. Secure greenhouse covers, doors and equipment, and move seed and fertilizer stocks to dry storage. Do not enter flooded areas where electrical or structural hazards may exist.\n\nAfter rainfall, check beds for standing water, erosion, damaged supports and exposed roots. Allow wet soil to drain before working it. Inspect crops for new leaf spots, rots or wilting and record affected areas.\n\nFollow official weather and local disaster-management instructions, and seek DOA advice if crop damage or contamination is suspected.'**
  String get uiBeforeHeavyRainClearFieldDrainsAndCheckThat;

  /// No description provided for @uiStartingASmallGreenhouseInSriLanka.
  ///
  /// In en, this message translates to:
  /// **'Starting a Small Greenhouse in Sri Lanka'**
  String get uiStartingASmallGreenhouseInSriLanka;

  /// No description provided for @uiStartWithAMarketableCropAndAWellDrained.
  ///
  /// In en, this message translates to:
  /// **'Start with a marketable crop and a well-drained site, then budget for ventilation, water, maintenance and training.'**
  String get uiStartWithAMarketableCropAndAWellDrained;

  /// No description provided for @uiPlanBeforeBuildingChooseACropBasedOnLocal.
  ///
  /// In en, this message translates to:
  /// **'## Plan before building\nChoose a crop based on local buyer demand, your experience and the site’s temperature, elevation and water supply. Visit nearby protected farms and speak with DOA extension staff before selecting a structure. Check drainage, access, wind exposure and reliable water quality.\n\n## Budget for operation\nInclude seed or seedlings, growing media, irrigation, ventilation, pest exclusion, labor, repairs and transport—not only the structure. Start at a manageable scale and keep records of costs, harvest and rejects. Protected cultivation still needs monitoring for heat, disease and pests.\n\nCompare quotations and seek local technical advice before construction or financing decisions.\n\nSource: [DOA HORDI crop resources](https://doa.gov.lk/hordi-crops/).'**
  String get uiPlanBeforeBuildingChooseACropBasedOnLocal;

  /// No description provided for @uiFarmHygieneAndSafetyBasics.
  ///
  /// In en, this message translates to:
  /// **'Farm Hygiene and Safety Basics'**
  String get uiFarmHygieneAndSafetyBasics;

  /// No description provided for @uiKeepToolsAndHarvestContainersCleanSeparateChemicalsFrom.
  ///
  /// In en, this message translates to:
  /// **'Keep tools and harvest containers clean, separate chemicals from food and use protective equipment as directed.'**
  String get uiKeepToolsAndHarvestContainersCleanSeparateChemicalsFrom;

  /// No description provided for @uiProvideHandwashingFacilitiesAndCleanDrinkingWaterForWorkers.
  ///
  /// In en, this message translates to:
  /// **'Provide handwashing facilities and clean drinking water for workers. Keep harvest containers, tools and packing areas clean, and separate produce from chemicals, fuel, animals and waste. Remove crop debris and clean tools between fields, especially after working among diseased plants.\n\nStore pesticides and fertilizers securely in their labeled containers. Use protective equipment required by the product label and wash after handling. Do not eat, drink or smoke while applying crop-protection products, and keep people and animals away from treated areas as instructed.\n\nFollow current local occupational, food-safety and product-label requirements.'**
  String get uiProvideHandwashingFacilitiesAndCleanDrinkingWaterForWorkers;

  /// No description provided for @uiCropGuide.
  ///
  /// In en, this message translates to:
  /// **'Crop Guide'**
  String get uiCropGuide;

  /// No description provided for @uiPestControl.
  ///
  /// In en, this message translates to:
  /// **'Pest Control'**
  String get uiPestControl;

  /// No description provided for @uiDiseaseManagement.
  ///
  /// In en, this message translates to:
  /// **'Disease Management'**
  String get uiDiseaseManagement;

  /// No description provided for @uiSoilHealth.
  ///
  /// In en, this message translates to:
  /// **'Soil Health'**
  String get uiSoilHealth;

  /// No description provided for @uiStorage.
  ///
  /// In en, this message translates to:
  /// **'Storage'**
  String get uiStorage;

  /// No description provided for @uiMarketing.
  ///
  /// In en, this message translates to:
  /// **'Marketing'**
  String get uiMarketing;

  /// No description provided for @uiGeneral.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get uiGeneral;

  /// No description provided for @uiInput.
  ///
  /// In en, this message translates to:
  /// **'Input'**
  String get uiInput;

  /// No description provided for @uiLabor.
  ///
  /// In en, this message translates to:
  /// **'Labor'**
  String get uiLabor;

  /// No description provided for @uiObservation.
  ///
  /// In en, this message translates to:
  /// **'Observation'**
  String get uiObservation;

  /// No description provided for @uiCashOnDelivery.
  ///
  /// In en, this message translates to:
  /// **'Cash on delivery'**
  String get uiCashOnDelivery;

  /// No description provided for @uiWeeklySettlement.
  ///
  /// In en, this message translates to:
  /// **'Weekly settlement'**
  String get uiWeeklySettlement;

  /// No description provided for @uiDaysCredit.
  ///
  /// In en, this message translates to:
  /// **'30 days credit'**
  String get uiDaysCredit;

  /// No description provided for @uiCard.
  ///
  /// In en, this message translates to:
  /// **'Card'**
  String get uiCard;

  /// No description provided for @uiMobilePayment.
  ///
  /// In en, this message translates to:
  /// **'Mobile payment'**
  String get uiMobilePayment;

  /// No description provided for @uiCredit.
  ///
  /// In en, this message translates to:
  /// **'Credit'**
  String get uiCredit;

  /// No description provided for @uiMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get uiMonthly;

  /// No description provided for @uiEnterTheNumberOfPlants.
  ///
  /// In en, this message translates to:
  /// **'Enter the number of plants.'**
  String get uiEnterTheNumberOfPlants;

  /// No description provided for @uiEnterAWholeNumberOfPlants.
  ///
  /// In en, this message translates to:
  /// **'Enter a whole number of plants.'**
  String get uiEnterAWholeNumberOfPlants;

  /// No description provided for @uiEnterAtLeastPlant.
  ///
  /// In en, this message translates to:
  /// **'Enter at least 1 plant.'**
  String get uiEnterAtLeastPlant;

  /// No description provided for @uiEnterAnAmountGreaterThan.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount greater than 0.'**
  String get uiEnterAnAmountGreaterThan;

  /// No description provided for @uiEnter.
  ///
  /// In en, this message translates to:
  /// **'Enter {field}.'**
  String uiEnter(String field);

  /// No description provided for @uiEnterAValidNumberFor.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid number for {field}.'**
  String uiEnterAValidNumberFor(String field);

  /// No description provided for @uiEnterPositiveGreenhouseDimensionsWithinSupportedLimits.
  ///
  /// In en, this message translates to:
  /// **'Enter positive greenhouse dimensions within supported limits.'**
  String get uiEnterPositiveGreenhouseDimensionsWithinSupportedLimits;

  /// No description provided for @uiEnterAValidBudgetInThousandsOfLKR.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid budget in thousands of LKR.'**
  String get uiEnterAValidBudgetInThousandsOfLKR;

  /// No description provided for @uiEnterValidLatitudeAndLongitudeCoordinates.
  ///
  /// In en, this message translates to:
  /// **'Enter valid latitude and longitude coordinates.'**
  String get uiEnterValidLatitudeAndLongitudeCoordinates;

  /// No description provided for @uiKeepLayoutCountsAndSpacingWithinSupportedLimits.
  ///
  /// In en, this message translates to:
  /// **'Keep layout counts and spacing within supported limits.'**
  String get uiKeepLayoutCountsAndSpacingWithinSupportedLimits;

  /// No description provided for @uiEnterAnAisleWidthSmallerThanTheGreenhouseWidth.
  ///
  /// In en, this message translates to:
  /// **'Enter an aisle width smaller than the greenhouse width.'**
  String get uiEnterAnAisleWidthSmallerThanTheGreenhouseWidth;

  /// No description provided for @uiHarvestCycle.
  ///
  /// In en, this message translates to:
  /// **'1 harvest cycle'**
  String get uiHarvestCycle;

  /// No description provided for @uiYears.
  ///
  /// In en, this message translates to:
  /// **'1-5 years'**
  String get uiYears;

  /// No description provided for @uiYears151488.
  ///
  /// In en, this message translates to:
  /// **'5-10 years'**
  String get uiYears151488;

  /// No description provided for @uiYear.
  ///
  /// In en, this message translates to:
  /// **'< 1 year'**
  String get uiYear;

  /// No description provided for @uiYearsbab4af.
  ///
  /// In en, this message translates to:
  /// **'> 10 years'**
  String get uiYearsbab4af;

  /// No description provided for @uiACTIVEPLANTS.
  ///
  /// In en, this message translates to:
  /// **'ACTIVE PLANTS'**
  String get uiACTIVEPLANTS;

  /// No description provided for @uiAccountCreated.
  ///
  /// In en, this message translates to:
  /// **'Account created'**
  String get uiAccountCreated;

  /// No description provided for @uiAddAHarvestAndBuyerThenLogYourFirst.
  ///
  /// In en, this message translates to:
  /// **'Add a harvest and buyer, then log your first sale. You can also explore the design with sample data.'**
  String get uiAddAHarvestAndBuyerThenLogYourFirst;

  /// No description provided for @uiAdditionalRefills9d1991.
  ///
  /// In en, this message translates to:
  /// **'Additional refills: {value0}'**
  String uiAdditionalRefills9d1991(String value0);

  /// No description provided for @uiAnalyticsPDFExported.
  ///
  /// In en, this message translates to:
  /// **'Analytics PDF exported.'**
  String get uiAnalyticsPDFExported;

  /// No description provided for @uiAssumptionRevenueEqualMonthlyCosts.
  ///
  /// In en, this message translates to:
  /// **'Assumption: 12%, 8%, 19%, 27%, 34% revenue; equal monthly costs.'**
  String get uiAssumptionRevenueEqualMonthlyCosts;

  /// No description provided for @uiAvg.
  ///
  /// In en, this message translates to:
  /// **'Avg: {value0}'**
  String uiAvg(String value0);

  /// No description provided for @uiAvgKg.
  ///
  /// In en, this message translates to:
  /// **'Avg: {value0} kg'**
  String uiAvgKg(String value0);

  /// No description provided for @uiBestWeekW.
  ///
  /// In en, this message translates to:
  /// **'Best week: W{value0} • {value1}'**
  String uiBestWeekW(String value0, String value1);

  /// No description provided for @uiBestKg.
  ///
  /// In en, this message translates to:
  /// **'Best: {value0} • {value1} kg'**
  String uiBestKg(String value0, String value1);

  /// No description provided for @uiByPeriod.
  ///
  /// In en, this message translates to:
  /// **'By period'**
  String get uiByPeriod;

  /// No description provided for @uiCOST.
  ///
  /// In en, this message translates to:
  /// **'COST'**
  String get uiCOST;

  /// No description provided for @uiChooseAWateringSystem.
  ///
  /// In en, this message translates to:
  /// **'Choose a watering system'**
  String get uiChooseAWateringSystem;

  /// No description provided for @uiClearTheDemoBeforeImportingYourFarmRecords.
  ///
  /// In en, this message translates to:
  /// **'Clear the demo before importing your farm records.'**
  String get uiClearTheDemoBeforeImportingYourFarmRecords;

  /// No description provided for @uiCosts.
  ///
  /// In en, this message translates to:
  /// **'Costs'**
  String get uiCosts;

  /// No description provided for @uiCostsThisPeriod.
  ///
  /// In en, this message translates to:
  /// **'Costs this period'**
  String get uiCostsThisPeriod;

  /// No description provided for @uiCouldNotCompleteTheActionPleaseRetry.
  ///
  /// In en, this message translates to:
  /// **'Could not complete the action. Please retry.'**
  String get uiCouldNotCompleteTheActionPleaseRetry;

  /// No description provided for @uiCouldNotUpdatePayment.
  ///
  /// In en, this message translates to:
  /// **'Could not update payment.'**
  String get uiCouldNotUpdatePayment;

  /// No description provided for @uiCropInputs.
  ///
  /// In en, this message translates to:
  /// **'Crop inputs'**
  String get uiCropInputs;

  /// No description provided for @uiCurrentCycleRecordedLoss.
  ///
  /// In en, this message translates to:
  /// **'Current cycle - recorded loss'**
  String get uiCurrentCycleRecordedLoss;

  /// No description provided for @uiCurrentPlanAllPeriods.
  ///
  /// In en, this message translates to:
  /// **'Current plan - all periods'**
  String get uiCurrentPlanAllPeriods;

  /// No description provided for @uiDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get uiDaily;

  /// No description provided for @uiDataProtection.
  ///
  /// In en, this message translates to:
  /// **'Data protection'**
  String get uiDataProtection;

  /// No description provided for @uiESTIMATEDCOST.
  ///
  /// In en, this message translates to:
  /// **'ESTIMATED COST'**
  String get uiESTIMATEDCOST;

  /// No description provided for @uiEnterYourFirstName.
  ///
  /// In en, this message translates to:
  /// **'Enter your first name'**
  String get uiEnterYourFirstName;

  /// No description provided for @uiEnterYourLastName.
  ///
  /// In en, this message translates to:
  /// **'Enter your last name'**
  String get uiEnterYourLastName;

  /// No description provided for @uiExportCancelled.
  ///
  /// In en, this message translates to:
  /// **'Export cancelled.'**
  String get uiExportCancelled;

  /// No description provided for @uiFertilizerName.
  ///
  /// In en, this message translates to:
  /// **'Fertilizer name'**
  String get uiFertilizerName;

  /// No description provided for @uiFormTypeOptional.
  ///
  /// In en, this message translates to:
  /// **'Form / type (optional)'**
  String get uiFormTypeOptional;

  /// No description provided for @uiImportedRecordsOnlyKgHarvestsAndLKRCostsAre.
  ///
  /// In en, this message translates to:
  /// **'Imported {value0} records. Only kg harvests and LKR costs are included.'**
  String uiImportedRecordsOnlyKgHarvestsAndLKRCostsAre(String value0);

  /// No description provided for @uiIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get uiIncome;

  /// No description provided for @uiIrrigation.
  ///
  /// In en, this message translates to:
  /// **'Irrigation'**
  String get uiIrrigation;

  /// No description provided for @uiLOSSES.
  ///
  /// In en, this message translates to:
  /// **'LOSSES'**
  String get uiLOSSES;

  /// No description provided for @uiMaterialsCropInputs.
  ///
  /// In en, this message translates to:
  /// **'Materials + crop inputs'**
  String get uiMaterialsCropInputs;

  /// No description provided for @uiMaterialsList.
  ///
  /// In en, this message translates to:
  /// **'Materials list'**
  String get uiMaterialsList;

  /// No description provided for @uiNETPROFIT.
  ///
  /// In en, this message translates to:
  /// **'NET PROFIT'**
  String get uiNETPROFIT;

  /// No description provided for @uiNPKCompositionOptional.
  ///
  /// In en, this message translates to:
  /// **'NPK composition (optional)'**
  String get uiNPKCompositionOptional;

  /// No description provided for @uiNoHarvestsInThisPeriod.
  ///
  /// In en, this message translates to:
  /// **'No harvests in this period'**
  String get uiNoHarvestsInThisPeriod;

  /// No description provided for @uiNoPaidSales.
  ///
  /// In en, this message translates to:
  /// **'No paid sales'**
  String get uiNoPaidSales;

  /// No description provided for @uiPAID.
  ///
  /// In en, this message translates to:
  /// **'PAID'**
  String get uiPAID;

  /// No description provided for @uiPDFExported.
  ///
  /// In en, this message translates to:
  /// **'PDF exported.'**
  String get uiPDFExported;

  /// No description provided for @uiPROJECTEDPROFIT.
  ///
  /// In en, this message translates to:
  /// **'PROJECTED PROFIT'**
  String get uiPROJECTEDPROFIT;

  /// No description provided for @uiPROJECTEDREVENUE.
  ///
  /// In en, this message translates to:
  /// **'PROJECTED REVENUE'**
  String get uiPROJECTEDREVENUE;

  /// No description provided for @uiPreferredLanguageCountry.
  ///
  /// In en, this message translates to:
  /// **'Preferred language / country'**
  String get uiPreferredLanguageCountry;

  /// No description provided for @uiPrivacySecurity.
  ///
  /// In en, this message translates to:
  /// **'Privacy & Security'**
  String get uiPrivacySecurity;

  /// No description provided for @uiProjectedRevenueDistributionMonthCycle.
  ///
  /// In en, this message translates to:
  /// **'Projected revenue distribution • 5 month cycle'**
  String get uiProjectedRevenueDistributionMonthCycle;

  /// No description provided for @uiREVENUE.
  ///
  /// In en, this message translates to:
  /// **'REVENUE'**
  String get uiREVENUE;

  /// No description provided for @uiRedBarsShowProjectedLosses.
  ///
  /// In en, this message translates to:
  /// **'Red bars show projected losses: {value0}.'**
  String uiRedBarsShowProjectedLosses(String value0);

  /// No description provided for @uiReportExported.
  ///
  /// In en, this message translates to:
  /// **'Report exported.'**
  String get uiReportExported;

  /// No description provided for @uiRevenueThisPeriod.
  ///
  /// In en, this message translates to:
  /// **'Revenue this period'**
  String get uiRevenueThisPeriod;

  /// No description provided for @uiScheduleCouldNotBeLoaded.
  ///
  /// In en, this message translates to:
  /// **'Schedule could not be loaded.'**
  String get uiScheduleCouldNotBeLoaded;

  /// No description provided for @uiSeason.
  ///
  /// In en, this message translates to:
  /// **'Season'**
  String get uiSeason;

  /// No description provided for @uiStructure.
  ///
  /// In en, this message translates to:
  /// **'Structure'**
  String get uiStructure;

  /// No description provided for @uiSuggestedForYourDesign.
  ///
  /// In en, this message translates to:
  /// **'Suggested for your design'**
  String get uiSuggestedForYourDesign;

  /// No description provided for @uiTOTALYIELD.
  ///
  /// In en, this message translates to:
  /// **'TOTAL YIELD'**
  String get uiTOTALYIELD;

  /// No description provided for @uiTapToResumeDraft.
  ///
  /// In en, this message translates to:
  /// **'Tap to resume draft'**
  String get uiTapToResumeDraft;

  /// No description provided for @uiThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get uiThisMonth;

  /// No description provided for @uiThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get uiThisWeek;

  /// No description provided for @uiTotalBatchesac1648.
  ///
  /// In en, this message translates to:
  /// **'Total batches: {value0}'**
  String uiTotalBatchesac1648(String value0);

  /// No description provided for @uiTotalFertilizerG.
  ///
  /// In en, this message translates to:
  /// **'Total fertilizer: {value0} g'**
  String uiTotalFertilizerG(String value0);

  /// No description provided for @uiTotalRecords.
  ///
  /// In en, this message translates to:
  /// **'Total records'**
  String get uiTotalRecords;

  /// No description provided for @uiTotalWaterL.
  ///
  /// In en, this message translates to:
  /// **'Total water: {value0} L'**
  String uiTotalWaterL(String value0);

  /// No description provided for @uiUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get uiUnavailable;

  /// No description provided for @uiUserEnteredMixingRateGL.
  ///
  /// In en, this message translates to:
  /// **'User-entered mixing rate (g/L)'**
  String get uiUserEnteredMixingRateGL;

  /// No description provided for @uiWithinBudget.
  ///
  /// In en, this message translates to:
  /// **'Within budget ✓'**
  String get uiWithinBudget;

  /// No description provided for @uiYear879e32.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get uiYear879e32;

  /// No description provided for @uiEGColombo.
  ///
  /// In en, this message translates to:
  /// **'e.g. Colombo'**
  String get uiEGColombo;

  /// No description provided for @uiEGWesternProvince.
  ///
  /// In en, this message translates to:
  /// **'e.g. Western Province'**
  String get uiEGWesternProvince;

  /// No description provided for @uiOfTotal.
  ///
  /// In en, this message translates to:
  /// **'of total'**
  String get uiOfTotal;

  /// No description provided for @uiKgRevenue.
  ///
  /// In en, this message translates to:
  /// **'{value0} kg • {value1} revenue'**
  String uiKgRevenue(String value0, String value1);

  /// No description provided for @uiPurchasesKg.
  ///
  /// In en, this message translates to:
  /// **'{value0} purchases • {value1} kg'**
  String uiPurchasesKg(String value0, String value1);

  /// No description provided for @uiRecordedSales.
  ///
  /// In en, this message translates to:
  /// **'{value0} recorded sales'**
  String uiRecordedSales(String value0);

  /// No description provided for @uiTimerReady.
  ///
  /// In en, this message translates to:
  /// **'Timer Ready'**
  String get uiTimerReady;

  /// No description provided for @uiMixingInProgress.
  ///
  /// In en, this message translates to:
  /// **'Mixing in Progress'**
  String get uiMixingInProgress;

  /// No description provided for @uiOfBatches.
  ///
  /// In en, this message translates to:
  /// **'{value0} of {value1} batches'**
  String uiOfBatches(String value0, String value1);

  /// No description provided for @uiDayCredit.
  ///
  /// In en, this message translates to:
  /// **'30-day credit'**
  String get uiDayCredit;

  /// No description provided for @uiFrameCoverShade.
  ///
  /// In en, this message translates to:
  /// **'Frame, cover, shade'**
  String get uiFrameCoverShade;

  /// No description provided for @uiPipesEmitters.
  ///
  /// In en, this message translates to:
  /// **'Pipes + emitters'**
  String get uiPipesEmitters;

  /// No description provided for @uiSeedsSubstrateFertilizer.
  ///
  /// In en, this message translates to:
  /// **'Seeds, substrate, fertilizer'**
  String get uiSeedsSubstrateFertilizer;

  /// No description provided for @harvestCalendarRecordedTitle.
  ///
  /// In en, this message translates to:
  /// **'{emoji} {crop} harvest\n{plot}'**
  String harvestCalendarRecordedTitle(String emoji, String crop, String plot);

  /// No description provided for @harvestCalendarExpectedTitle.
  ///
  /// In en, this message translates to:
  /// **'{emoji} {crop} expected\n{plot}'**
  String harvestCalendarExpectedTitle(String emoji, String crop, String plot);

  /// No description provided for @harvestForecastConfidence.
  ///
  /// In en, this message translates to:
  /// **'Confidence {confidence}% • based on {count} harvests'**
  String harvestForecastConfidence(String confidence, String count);

  /// No description provided for @harvestCalendarToday.
  ///
  /// In en, this message translates to:
  /// **'TODAY'**
  String get harvestCalendarToday;

  /// No description provided for @harvestCalendarSelectedDate.
  ///
  /// In en, this message translates to:
  /// **'SELECTED DATE'**
  String get harvestCalendarSelectedDate;

  /// No description provided for @countrySearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get countrySearch;

  /// No description provided for @uiGalvanizedIronPipe.
  ///
  /// In en, this message translates to:
  /// **'Galvanized iron pipe'**
  String get uiGalvanizedIronPipe;

  /// No description provided for @uiMLengthsFrameSpacingAssumedAtM.
  ///
  /// In en, this message translates to:
  /// **'6 m lengths; frame spacing assumed at 2 m'**
  String get uiMLengthsFrameSpacingAssumedAtM;

  /// No description provided for @uiUVPolythene.
  ///
  /// In en, this message translates to:
  /// **'UV polythene'**
  String get uiUVPolythene;

  /// No description provided for @uiSurfaceAreaEstimateWithOverlapAllowance.
  ///
  /// In en, this message translates to:
  /// **'Surface-area estimate with 10% overlap allowance'**
  String get uiSurfaceAreaEstimateWithOverlapAllowance;

  /// No description provided for @uiShadeNet.
  ///
  /// In en, this message translates to:
  /// **'Shade net'**
  String get uiShadeNet;

  /// No description provided for @uiOneLongSideEstimateWithOverlapAllowance.
  ///
  /// In en, this message translates to:
  /// **'One long-side estimate with 10% overlap allowance'**
  String get uiOneLongSideEstimateWithOverlapAllowance;

  /// No description provided for @uiOneEmitterPerConfiguredPlantPosition.
  ///
  /// In en, this message translates to:
  /// **'One emitter per configured plant position'**
  String get uiOneEmitterPerConfiguredPlantPosition;

  /// No description provided for @uiLengths.
  ///
  /// In en, this message translates to:
  /// **'lengths'**
  String get uiLengths;

  /// No description provided for @uiUnits.
  ///
  /// In en, this message translates to:
  /// **'units'**
  String get uiUnits;

  /// No description provided for @uiGIFramePipes.
  ///
  /// In en, this message translates to:
  /// **'GI frame pipes'**
  String get uiGIFramePipes;

  /// No description provided for @uiMmMLengths.
  ///
  /// In en, this message translates to:
  /// **'32 mm • 6 m • 16 lengths'**
  String get uiMmMLengths;

  /// No description provided for @uiUVPolythenec51852.
  ///
  /// In en, this message translates to:
  /// **'UV polythene 200μ'**
  String get uiUVPolythenec51852;

  /// No description provided for @uiMRollMM.
  ///
  /// In en, this message translates to:
  /// **'96 m² • 1 roll (12m × 8m)'**
  String get uiMRollMM;

  /// No description provided for @uiShadeNet7af3af.
  ///
  /// In en, this message translates to:
  /// **'Shade net 50%'**
  String get uiShadeNet7af3af;

  /// No description provided for @uiMRollMM78207e.
  ///
  /// In en, this message translates to:
  /// **'42 m² • 1 roll (6m × 8m)'**
  String get uiMRollMM78207e;

  /// No description provided for @uiFittingsClips.
  ///
  /// In en, this message translates to:
  /// **'Fittings & clips'**
  String get uiFittingsClips;

  /// No description provided for @uiBracketsBoltsTensionWire.
  ///
  /// In en, this message translates to:
  /// **'Brackets, bolts, tension wire'**
  String get uiBracketsBoltsTensionWire;

  /// No description provided for @uiMainPVCPipes.
  ///
  /// In en, this message translates to:
  /// **'Main PVC pipes'**
  String get uiMainPVCPipes;

  /// No description provided for @uiMmMLines.
  ///
  /// In en, this message translates to:
  /// **'25 mm • 18 m • 2 lines'**
  String get uiMmMLines;

  /// No description provided for @uiDripLaterals.
  ///
  /// In en, this message translates to:
  /// **'Drip laterals'**
  String get uiDripLaterals;

  /// No description provided for @uiMmRows.
  ///
  /// In en, this message translates to:
  /// **'16 mm × 12 rows'**
  String get uiMmRows;

  /// No description provided for @uiEmittersLH.
  ///
  /// In en, this message translates to:
  /// **'Emitters (2 L/h)'**
  String get uiEmittersLH;

  /// No description provided for @uiUnitsSpares.
  ///
  /// In en, this message translates to:
  /// **'288 units + spares'**
  String get uiUnitsSpares;

  /// No description provided for @uiFittingsValves.
  ///
  /// In en, this message translates to:
  /// **'Fittings & valves'**
  String get uiFittingsValves;

  /// No description provided for @uiElbowsTeesTapsFilter.
  ///
  /// In en, this message translates to:
  /// **'Elbows, tees, taps, filter'**
  String get uiElbowsTeesTapsFilter;

  /// No description provided for @uiGrowBagsCm.
  ///
  /// In en, this message translates to:
  /// **'Grow bags (30 cm)'**
  String get uiGrowBagsCm;

  /// No description provided for @uiUnitsBuffer.
  ///
  /// In en, this message translates to:
  /// **'288 units • 10% buffer'**
  String get uiUnitsBuffer;

  /// No description provided for @uiCocoPeatSubstrate.
  ///
  /// In en, this message translates to:
  /// **'Coco peat substrate'**
  String get uiCocoPeatSubstrate;

  /// No description provided for @uiMBlocks.
  ///
  /// In en, this message translates to:
  /// **'1.4 m³ • 5 blocks'**
  String get uiMBlocks;

  /// No description provided for @uiTomatoSeedlings.
  ///
  /// In en, this message translates to:
  /// **'Tomato seedlings'**
  String get uiTomatoSeedlings;

  /// No description provided for @uiPlantsInclLoss.
  ///
  /// In en, this message translates to:
  /// **'336 plants (incl. 10% loss)'**
  String get uiPlantsInclLoss;

  /// No description provided for @homeUnavailableActionSemantics.
  ///
  /// In en, this message translates to:
  /// **'{label}. Coming soon. {reason}'**
  String homeUnavailableActionSemantics(String label, String reason);

  /// No description provided for @startupPlatformDetails.
  ///
  /// In en, this message translates to:
  /// **'Firebase options are not configured for {platform}. Add this platform with FlutterFire before running GreenPlan.'**
  String startupPlatformDetails(String platform);

  /// No description provided for @startupLogDetails.
  ///
  /// In en, this message translates to:
  /// **'See the Flutter startup error log for details.'**
  String get startupLogDetails;

  /// No description provided for @uiTomatoStandard.
  ///
  /// In en, this message translates to:
  /// **'Tomato (Standard)'**
  String get uiTomatoStandard;

  /// No description provided for @uiCucumberStandard.
  ///
  /// In en, this message translates to:
  /// **'Cucumber (Standard)'**
  String get uiCucumberStandard;

  /// No description provided for @uiPepperStandard.
  ///
  /// In en, this message translates to:
  /// **'Pepper (Standard)'**
  String get uiPepperStandard;

  /// No description provided for @uiConfigurableStartingPointForProtectedTomatoProduction.
  ///
  /// In en, this message translates to:
  /// **'Configurable starting point for protected tomato production.'**
  String get uiConfigurableStartingPointForProtectedTomatoProduction;

  /// No description provided for @uiConfigurableStartingPointForCucumberCultivation.
  ///
  /// In en, this message translates to:
  /// **'Configurable starting point for cucumber cultivation.'**
  String get uiConfigurableStartingPointForCucumberCultivation;

  /// No description provided for @uiConfigurableStartingPointForPepperCultivation.
  ///
  /// In en, this message translates to:
  /// **'Configurable starting point for pepper cultivation.'**
  String get uiConfigurableStartingPointForPepperCultivation;

  /// No description provided for @uiTomato.
  ///
  /// In en, this message translates to:
  /// **'Tomato'**
  String get uiTomato;

  /// No description provided for @uiCucumber.
  ///
  /// In en, this message translates to:
  /// **'Cucumber'**
  String get uiCucumber;

  /// No description provided for @uiBellPepper.
  ///
  /// In en, this message translates to:
  /// **'Bell Pepper'**
  String get uiBellPepper;

  /// No description provided for @uiLettuce.
  ///
  /// In en, this message translates to:
  /// **'Lettuce'**
  String get uiLettuce;

  /// No description provided for @uiGreenChili.
  ///
  /// In en, this message translates to:
  /// **'Green Chili'**
  String get uiGreenChili;

  /// No description provided for @uiBrinjal.
  ///
  /// In en, this message translates to:
  /// **'Brinjal'**
  String get uiBrinjal;

  /// No description provided for @uiKale.
  ///
  /// In en, this message translates to:
  /// **'Kale'**
  String get uiKale;

  /// No description provided for @uiBasil.
  ///
  /// In en, this message translates to:
  /// **'Basil'**
  String get uiBasil;

  /// No description provided for @uiStrawberry.
  ///
  /// In en, this message translates to:
  /// **'Strawberry'**
  String get uiStrawberry;

  /// No description provided for @uiSpinach.
  ///
  /// In en, this message translates to:
  /// **'Spinach'**
  String get uiSpinach;

  /// No description provided for @uiCoriander.
  ///
  /// In en, this message translates to:
  /// **'Coriander'**
  String get uiCoriander;

  /// No description provided for @uiGinger.
  ///
  /// In en, this message translates to:
  /// **'Ginger'**
  String get uiGinger;

  /// No description provided for @uiGreenhouseSetupIsNotAvailableYet.
  ///
  /// In en, this message translates to:
  /// **'Greenhouse setup is not available yet.'**
  String get uiGreenhouseSetupIsNotAvailableYet;

  /// No description provided for @uiPlantingHistoryIsNotAvailableYet.
  ///
  /// In en, this message translates to:
  /// **'Planting history is not available yet.'**
  String get uiPlantingHistoryIsNotAvailableYet;

  /// No description provided for @uiACropCareCalendarIsNotAvailableYet.
  ///
  /// In en, this message translates to:
  /// **'A crop care calendar is not available yet.'**
  String get uiACropCareCalendarIsNotAvailableYet;

  /// No description provided for @uiHARVEST.
  ///
  /// In en, this message translates to:
  /// **'HARVEST'**
  String get uiHARVEST;

  /// No description provided for @uiHARVESTWINDOW.
  ///
  /// In en, this message translates to:
  /// **'HARVEST WINDOW'**
  String get uiHARVESTWINDOW;

  /// No description provided for @uiNEXTHARVESTPREDICTED.
  ///
  /// In en, this message translates to:
  /// **'NEXT HARVEST PREDICTED'**
  String get uiNEXTHARVESTPREDICTED;

  /// No description provided for @uiTODAY.
  ///
  /// In en, this message translates to:
  /// **'TODAY'**
  String get uiTODAY;

  /// No description provided for @uiTODAYSCHECKLIST.
  ///
  /// In en, this message translates to:
  /// **'TODAY\'\'S CHECKLIST'**
  String get uiTODAYSCHECKLIST;

  /// No description provided for @uiCropPlanSavedAndSelected.
  ///
  /// In en, this message translates to:
  /// **'Crop plan saved and selected.'**
  String get uiCropPlanSavedAndSelected;

  /// No description provided for @uiPlanSavedPullToRefreshIfItIsnT.
  ///
  /// In en, this message translates to:
  /// **'Plan saved. Pull to refresh if it isn\'\'t listed yet'**
  String get uiPlanSavedPullToRefreshIfItIsnT;

  /// No description provided for @uiCouldNotOpenOrReloadCropPlansCheckYour.
  ///
  /// In en, this message translates to:
  /// **'Could not open or reload crop plans. Check your connection and retry.'**
  String get uiCouldNotOpenOrReloadCropPlansCheckYour;

  /// No description provided for @uiSavedCropDataCouldNotBeReadThePlan.
  ///
  /// In en, this message translates to:
  /// **'Saved crop data could not be read. The plan format or ownership is invalid.'**
  String get uiSavedCropDataCouldNotBeReadThePlan;

  /// No description provided for @uiPermissionDeniedWhileLoadingCropPlans.
  ///
  /// In en, this message translates to:
  /// **'Permission denied while loading crop plans.'**
  String get uiPermissionDeniedWhileLoadingCropPlans;

  /// No description provided for @uiCropPlansCouldNotBeLoadedCheckYourConnection.
  ///
  /// In en, this message translates to:
  /// **'Crop plans could not be loaded. Check your connection and retry.'**
  String get uiCropPlansCouldNotBeLoadedCheckYourConnection;

  /// No description provided for @uiCropPlansCouldNotBeLoadedAConnectionIs.
  ///
  /// In en, this message translates to:
  /// **'Crop plans could not be loaded. A connection is required.'**
  String get uiCropPlansCouldNotBeLoadedAConnectionIs;

  /// No description provided for @feedingCountOne.
  ///
  /// In en, this message translates to:
  /// **'{count} feeding'**
  String feedingCountOne(String count);

  /// No description provided for @feedingCountMany.
  ///
  /// In en, this message translates to:
  /// **'{count} feedings'**
  String feedingCountMany(String count);

  /// No description provided for @exportDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Export GreenPlan report'**
  String get exportDialogTitle;

  /// No description provided for @exportCostAnalysis.
  ///
  /// In en, this message translates to:
  /// **'GREENPLAN - COST ANALYSIS'**
  String get exportCostAnalysis;

  /// No description provided for @exportFarmAnalytics.
  ///
  /// In en, this message translates to:
  /// **'GREENPLAN - FARM ANALYTICS'**
  String get exportFarmAnalytics;

  /// No description provided for @exportGenerated.
  ///
  /// In en, this message translates to:
  /// **'Generated: {date}'**
  String exportGenerated(String date);

  /// No description provided for @exportHarvestReport.
  ///
  /// In en, this message translates to:
  /// **'Harvest report'**
  String get exportHarvestReport;

  /// No description provided for @exportHarvestSummary.
  ///
  /// In en, this message translates to:
  /// **'{count} harvests • {weight} kg{value}'**
  String exportHarvestSummary(String count, String weight, String value);

  /// No description provided for @exportLabelValue.
  ///
  /// In en, this message translates to:
  /// **'{label}: {value}'**
  String exportLabelValue(String label, String value);

  /// No description provided for @exportFromTo.
  ///
  /// In en, this message translates to:
  /// **'{start} to {end}'**
  String exportFromTo(String start, String end);

  /// No description provided for @exportDemoData.
  ///
  /// In en, this message translates to:
  /// **'DEMO SAMPLE DATA'**
  String get exportDemoData;

  /// No description provided for @exportRoiUnavailable.
  ///
  /// In en, this message translates to:
  /// **'ROI: unavailable (zero cost)'**
  String get exportRoiUnavailable;

  /// No description provided for @exportForecastAssumptions.
  ///
  /// In en, this message translates to:
  /// **'Forecast assumptions: 12%, 8%, 19%, 27%, 34% of revenue; equal monthly costs.'**
  String get exportForecastAssumptions;

  /// No description provided for @exportPlanningDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'These are editable planning estimates, not guaranteed future income.'**
  String get exportPlanningDisclaimer;

  /// No description provided for @exportBomTitle.
  ///
  /// In en, this message translates to:
  /// **'GreenPlan — Bill of Materials'**
  String get exportBomTitle;

  /// No description provided for @exportBomSize.
  ///
  /// In en, this message translates to:
  /// **'12 × 6 m tunnel • 90 m²'**
  String get exportBomSize;

  /// No description provided for @exportEstimatedTotal.
  ///
  /// In en, this message translates to:
  /// **'Estimated total: {value}'**
  String exportEstimatedTotal(String value);

  /// No description provided for @exportEstimatedPrices.
  ///
  /// In en, this message translates to:
  /// **'Prices are estimated market averages.'**
  String get exportEstimatedPrices;

  /// No description provided for @exportCropDescription.
  ///
  /// In en, this message translates to:
  /// **'Crop / Description'**
  String get exportCropDescription;

  /// No description provided for @exportBuyerCategory.
  ///
  /// In en, this message translates to:
  /// **'Buyer / Category'**
  String get exportBuyerCategory;

  /// No description provided for @exportWeightKg.
  ///
  /// In en, this message translates to:
  /// **'Weight kg'**
  String get exportWeightKg;

  /// No description provided for @exportRateLkr.
  ///
  /// In en, this message translates to:
  /// **'Rate LKR'**
  String get exportRateLkr;

  /// No description provided for @exportTotalLkr.
  ///
  /// In en, this message translates to:
  /// **'Total LKR'**
  String get exportTotalLkr;

  /// No description provided for @exportPaymentMethod.
  ///
  /// In en, this message translates to:
  /// **'Payment method'**
  String get exportPaymentMethod;

  /// No description provided for @exportType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get exportType;

  /// No description provided for @exportSale.
  ///
  /// In en, this message translates to:
  /// **'Sale'**
  String get exportSale;

  /// No description provided for @exportPlot.
  ///
  /// In en, this message translates to:
  /// **'Plot'**
  String get exportPlot;

  /// No description provided for @exportMaterial.
  ///
  /// In en, this message translates to:
  /// **'Material'**
  String get exportMaterial;

  /// No description provided for @exportSpecification.
  ///
  /// In en, this message translates to:
  /// **'Specification'**
  String get exportSpecification;

  /// No description provided for @exportEstimatedCost.
  ///
  /// In en, this message translates to:
  /// **'Estimated cost'**
  String get exportEstimatedCost;

  /// No description provided for @exportProjectedRevenue.
  ///
  /// In en, this message translates to:
  /// **'Projected revenue'**
  String get exportProjectedRevenue;

  /// No description provided for @exportProjectedProfit.
  ///
  /// In en, this message translates to:
  /// **'Projected profit'**
  String get exportProjectedProfit;

  /// No description provided for @exportRevenue.
  ///
  /// In en, this message translates to:
  /// **'Revenue'**
  String get exportRevenue;

  /// No description provided for @exportPaidIncome.
  ///
  /// In en, this message translates to:
  /// **'Paid income'**
  String get exportPaidIncome;

  /// No description provided for @exportOutstanding.
  ///
  /// In en, this message translates to:
  /// **'Outstanding'**
  String get exportOutstanding;

  /// No description provided for @exportProfit.
  ///
  /// In en, this message translates to:
  /// **'Profit'**
  String get exportProfit;

  /// No description provided for @exportHarvestedYield.
  ///
  /// In en, this message translates to:
  /// **'Harvested yield'**
  String get exportHarvestedYield;

  /// No description provided for @countryAF.
  ///
  /// In en, this message translates to:
  /// **'Afghanistan'**
  String get countryAF;

  /// No description provided for @countryAX.
  ///
  /// In en, this message translates to:
  /// **'Åland Islands'**
  String get countryAX;

  /// No description provided for @countryAL.
  ///
  /// In en, this message translates to:
  /// **'Albania'**
  String get countryAL;

  /// No description provided for @countryDZ.
  ///
  /// In en, this message translates to:
  /// **'Algeria'**
  String get countryDZ;

  /// No description provided for @countryAS.
  ///
  /// In en, this message translates to:
  /// **'American Samoa'**
  String get countryAS;

  /// No description provided for @countryAD.
  ///
  /// In en, this message translates to:
  /// **'Andorra'**
  String get countryAD;

  /// No description provided for @countryAO.
  ///
  /// In en, this message translates to:
  /// **'Angola'**
  String get countryAO;

  /// No description provided for @countryAI.
  ///
  /// In en, this message translates to:
  /// **'Anguilla'**
  String get countryAI;

  /// No description provided for @countryAG.
  ///
  /// In en, this message translates to:
  /// **'Antigua and Barbuda'**
  String get countryAG;

  /// No description provided for @countryAR.
  ///
  /// In en, this message translates to:
  /// **'Argentina'**
  String get countryAR;

  /// No description provided for @countryAM.
  ///
  /// In en, this message translates to:
  /// **'Armenia'**
  String get countryAM;

  /// No description provided for @countryAW.
  ///
  /// In en, this message translates to:
  /// **'Aruba'**
  String get countryAW;

  /// No description provided for @countryAC.
  ///
  /// In en, this message translates to:
  /// **'Ascension Island'**
  String get countryAC;

  /// No description provided for @countryAU.
  ///
  /// In en, this message translates to:
  /// **'Australia'**
  String get countryAU;

  /// No description provided for @countryAT.
  ///
  /// In en, this message translates to:
  /// **'Austria'**
  String get countryAT;

  /// No description provided for @countryAZ.
  ///
  /// In en, this message translates to:
  /// **'Azerbaijan'**
  String get countryAZ;

  /// No description provided for @countryBS.
  ///
  /// In en, this message translates to:
  /// **'Bahamas'**
  String get countryBS;

  /// No description provided for @countryBH.
  ///
  /// In en, this message translates to:
  /// **'Bahrain'**
  String get countryBH;

  /// No description provided for @countryBD.
  ///
  /// In en, this message translates to:
  /// **'Bangladesh'**
  String get countryBD;

  /// No description provided for @countryBB.
  ///
  /// In en, this message translates to:
  /// **'Barbados'**
  String get countryBB;

  /// No description provided for @countryBY.
  ///
  /// In en, this message translates to:
  /// **'Belarus'**
  String get countryBY;

  /// No description provided for @countryBE.
  ///
  /// In en, this message translates to:
  /// **'Belgium'**
  String get countryBE;

  /// No description provided for @countryBZ.
  ///
  /// In en, this message translates to:
  /// **'Belize'**
  String get countryBZ;

  /// No description provided for @countryBJ.
  ///
  /// In en, this message translates to:
  /// **'Benin'**
  String get countryBJ;

  /// No description provided for @countryBM.
  ///
  /// In en, this message translates to:
  /// **'Bermuda'**
  String get countryBM;

  /// No description provided for @countryBT.
  ///
  /// In en, this message translates to:
  /// **'Bhutan'**
  String get countryBT;

  /// No description provided for @countryBO.
  ///
  /// In en, this message translates to:
  /// **'Bolivia'**
  String get countryBO;

  /// No description provided for @countryBA.
  ///
  /// In en, this message translates to:
  /// **'Bosnia and Herzegovina'**
  String get countryBA;

  /// No description provided for @countryBW.
  ///
  /// In en, this message translates to:
  /// **'Botswana'**
  String get countryBW;

  /// No description provided for @countryBR.
  ///
  /// In en, this message translates to:
  /// **'Brazil'**
  String get countryBR;

  /// No description provided for @countryIO.
  ///
  /// In en, this message translates to:
  /// **'British Indian Ocean Territory'**
  String get countryIO;

  /// No description provided for @countryVG.
  ///
  /// In en, this message translates to:
  /// **'British Virgin Islands'**
  String get countryVG;

  /// No description provided for @countryBN.
  ///
  /// In en, this message translates to:
  /// **'Brunei'**
  String get countryBN;

  /// No description provided for @countryBG.
  ///
  /// In en, this message translates to:
  /// **'Bulgaria'**
  String get countryBG;

  /// No description provided for @countryBF.
  ///
  /// In en, this message translates to:
  /// **'Burkina Faso'**
  String get countryBF;

  /// No description provided for @countryBI.
  ///
  /// In en, this message translates to:
  /// **'Burundi'**
  String get countryBI;

  /// No description provided for @countryKH.
  ///
  /// In en, this message translates to:
  /// **'Cambodia'**
  String get countryKH;

  /// No description provided for @countryCM.
  ///
  /// In en, this message translates to:
  /// **'Cameroon'**
  String get countryCM;

  /// No description provided for @countryCA.
  ///
  /// In en, this message translates to:
  /// **'Canada'**
  String get countryCA;

  /// No description provided for @countryCV.
  ///
  /// In en, this message translates to:
  /// **'Cape Verde'**
  String get countryCV;

  /// No description provided for @countryBQ.
  ///
  /// In en, this message translates to:
  /// **'Caribbean Netherlands'**
  String get countryBQ;

  /// No description provided for @countryKY.
  ///
  /// In en, this message translates to:
  /// **'Cayman Islands'**
  String get countryKY;

  /// No description provided for @countryCF.
  ///
  /// In en, this message translates to:
  /// **'Central African Republic'**
  String get countryCF;

  /// No description provided for @countryTD.
  ///
  /// In en, this message translates to:
  /// **'Chad'**
  String get countryTD;

  /// No description provided for @countryCL.
  ///
  /// In en, this message translates to:
  /// **'Chile'**
  String get countryCL;

  /// No description provided for @countryCN.
  ///
  /// In en, this message translates to:
  /// **'China'**
  String get countryCN;

  /// No description provided for @countryCX.
  ///
  /// In en, this message translates to:
  /// **'Christmas Island'**
  String get countryCX;

  /// No description provided for @countryCC.
  ///
  /// In en, this message translates to:
  /// **'Cocos [Keeling] Islands'**
  String get countryCC;

  /// No description provided for @countryCO.
  ///
  /// In en, this message translates to:
  /// **'Colombia'**
  String get countryCO;

  /// No description provided for @countryKM.
  ///
  /// In en, this message translates to:
  /// **'Comoros'**
  String get countryKM;

  /// No description provided for @countryCD.
  ///
  /// In en, this message translates to:
  /// **'Democratic Republic Congo'**
  String get countryCD;

  /// No description provided for @countryCG.
  ///
  /// In en, this message translates to:
  /// **'Republic of Congo'**
  String get countryCG;

  /// No description provided for @countryCK.
  ///
  /// In en, this message translates to:
  /// **'Cook Islands'**
  String get countryCK;

  /// No description provided for @countryCR.
  ///
  /// In en, this message translates to:
  /// **'Costa Rica'**
  String get countryCR;

  /// No description provided for @countryCI.
  ///
  /// In en, this message translates to:
  /// **'Côte d\'\'Ivoire'**
  String get countryCI;

  /// No description provided for @countryHR.
  ///
  /// In en, this message translates to:
  /// **'Croatia'**
  String get countryHR;

  /// No description provided for @countryCU.
  ///
  /// In en, this message translates to:
  /// **'Cuba'**
  String get countryCU;

  /// No description provided for @countryCW.
  ///
  /// In en, this message translates to:
  /// **'Curaçao'**
  String get countryCW;

  /// No description provided for @countryCY.
  ///
  /// In en, this message translates to:
  /// **'Cyprus'**
  String get countryCY;

  /// No description provided for @countryCZ.
  ///
  /// In en, this message translates to:
  /// **'Czech Republic'**
  String get countryCZ;

  /// No description provided for @countryDK.
  ///
  /// In en, this message translates to:
  /// **'Denmark'**
  String get countryDK;

  /// No description provided for @countryDJ.
  ///
  /// In en, this message translates to:
  /// **'Djibouti'**
  String get countryDJ;

  /// No description provided for @countryDM.
  ///
  /// In en, this message translates to:
  /// **'Dominica'**
  String get countryDM;

  /// No description provided for @countryDO.
  ///
  /// In en, this message translates to:
  /// **'Dominican Republic'**
  String get countryDO;

  /// No description provided for @countryTL.
  ///
  /// In en, this message translates to:
  /// **'East Timor'**
  String get countryTL;

  /// No description provided for @countryEC.
  ///
  /// In en, this message translates to:
  /// **'Ecuador'**
  String get countryEC;

  /// No description provided for @countryEG.
  ///
  /// In en, this message translates to:
  /// **'Egypt'**
  String get countryEG;

  /// No description provided for @countrySV.
  ///
  /// In en, this message translates to:
  /// **'El Salvador'**
  String get countrySV;

  /// No description provided for @countryGQ.
  ///
  /// In en, this message translates to:
  /// **'Equatorial Guinea'**
  String get countryGQ;

  /// No description provided for @countryER.
  ///
  /// In en, this message translates to:
  /// **'Eritrea'**
  String get countryER;

  /// No description provided for @countryEE.
  ///
  /// In en, this message translates to:
  /// **'Estonia'**
  String get countryEE;

  /// No description provided for @countrySZ.
  ///
  /// In en, this message translates to:
  /// **'Eswatini'**
  String get countrySZ;

  /// No description provided for @countryET.
  ///
  /// In en, this message translates to:
  /// **'Ethiopia'**
  String get countryET;

  /// No description provided for @countryFK.
  ///
  /// In en, this message translates to:
  /// **'Falkland Islands [Islas Malvinas]'**
  String get countryFK;

  /// No description provided for @countryFO.
  ///
  /// In en, this message translates to:
  /// **'Faroe Islands'**
  String get countryFO;

  /// No description provided for @countryFJ.
  ///
  /// In en, this message translates to:
  /// **'Fiji'**
  String get countryFJ;

  /// No description provided for @countryFI.
  ///
  /// In en, this message translates to:
  /// **'Finland'**
  String get countryFI;

  /// No description provided for @countryFR.
  ///
  /// In en, this message translates to:
  /// **'France'**
  String get countryFR;

  /// No description provided for @countryGF.
  ///
  /// In en, this message translates to:
  /// **'French Guiana'**
  String get countryGF;

  /// No description provided for @countryPF.
  ///
  /// In en, this message translates to:
  /// **'French Polynesia'**
  String get countryPF;

  /// No description provided for @countryGA.
  ///
  /// In en, this message translates to:
  /// **'Gabon'**
  String get countryGA;

  /// No description provided for @countryGM.
  ///
  /// In en, this message translates to:
  /// **'Gambia'**
  String get countryGM;

  /// No description provided for @countryGE.
  ///
  /// In en, this message translates to:
  /// **'Georgia'**
  String get countryGE;

  /// No description provided for @countryDE.
  ///
  /// In en, this message translates to:
  /// **'Germany'**
  String get countryDE;

  /// No description provided for @countryGH.
  ///
  /// In en, this message translates to:
  /// **'Ghana'**
  String get countryGH;

  /// No description provided for @countryGI.
  ///
  /// In en, this message translates to:
  /// **'Gibraltar'**
  String get countryGI;

  /// No description provided for @countryGR.
  ///
  /// In en, this message translates to:
  /// **'Greece'**
  String get countryGR;

  /// No description provided for @countryGL.
  ///
  /// In en, this message translates to:
  /// **'Greenland'**
  String get countryGL;

  /// No description provided for @countryGD.
  ///
  /// In en, this message translates to:
  /// **'Grenada'**
  String get countryGD;

  /// No description provided for @countryGP.
  ///
  /// In en, this message translates to:
  /// **'Guadeloupe'**
  String get countryGP;

  /// No description provided for @countryGU.
  ///
  /// In en, this message translates to:
  /// **'Guam'**
  String get countryGU;

  /// No description provided for @countryGT.
  ///
  /// In en, this message translates to:
  /// **'Guatemala'**
  String get countryGT;

  /// No description provided for @countryGG.
  ///
  /// In en, this message translates to:
  /// **'Guernsey'**
  String get countryGG;

  /// No description provided for @countryGN.
  ///
  /// In en, this message translates to:
  /// **'Guinea Conakry'**
  String get countryGN;

  /// No description provided for @countryGW.
  ///
  /// In en, this message translates to:
  /// **'Guinea-Bissau'**
  String get countryGW;

  /// No description provided for @countryGY.
  ///
  /// In en, this message translates to:
  /// **'Guyana'**
  String get countryGY;

  /// No description provided for @countryHT.
  ///
  /// In en, this message translates to:
  /// **'Haiti'**
  String get countryHT;

  /// No description provided for @countryHM.
  ///
  /// In en, this message translates to:
  /// **'Heard Island and McDonald Islands'**
  String get countryHM;

  /// No description provided for @countryHN.
  ///
  /// In en, this message translates to:
  /// **'Honduras'**
  String get countryHN;

  /// No description provided for @countryHK.
  ///
  /// In en, this message translates to:
  /// **'Hong Kong'**
  String get countryHK;

  /// No description provided for @countryHU.
  ///
  /// In en, this message translates to:
  /// **'Hungary'**
  String get countryHU;

  /// No description provided for @countryIS.
  ///
  /// In en, this message translates to:
  /// **'Iceland'**
  String get countryIS;

  /// No description provided for @countryIN.
  ///
  /// In en, this message translates to:
  /// **'India'**
  String get countryIN;

  /// No description provided for @countryID.
  ///
  /// In en, this message translates to:
  /// **'Indonesia'**
  String get countryID;

  /// No description provided for @countryIR.
  ///
  /// In en, this message translates to:
  /// **'Iran'**
  String get countryIR;

  /// No description provided for @countryIQ.
  ///
  /// In en, this message translates to:
  /// **'Iraq'**
  String get countryIQ;

  /// No description provided for @countryIE.
  ///
  /// In en, this message translates to:
  /// **'Ireland'**
  String get countryIE;

  /// No description provided for @countryIM.
  ///
  /// In en, this message translates to:
  /// **'Isle of Man'**
  String get countryIM;

  /// No description provided for @countryIL.
  ///
  /// In en, this message translates to:
  /// **'Israel'**
  String get countryIL;

  /// No description provided for @countryIT.
  ///
  /// In en, this message translates to:
  /// **'Italy'**
  String get countryIT;

  /// No description provided for @countryJM.
  ///
  /// In en, this message translates to:
  /// **'Jamaica'**
  String get countryJM;

  /// No description provided for @countryJP.
  ///
  /// In en, this message translates to:
  /// **'Japan'**
  String get countryJP;

  /// No description provided for @countryJE.
  ///
  /// In en, this message translates to:
  /// **'Jersey'**
  String get countryJE;

  /// No description provided for @countryJO.
  ///
  /// In en, this message translates to:
  /// **'Jordan'**
  String get countryJO;

  /// No description provided for @countryKZ.
  ///
  /// In en, this message translates to:
  /// **'Kazakhstan'**
  String get countryKZ;

  /// No description provided for @countryKE.
  ///
  /// In en, this message translates to:
  /// **'Kenya'**
  String get countryKE;

  /// No description provided for @countryKI.
  ///
  /// In en, this message translates to:
  /// **'Kiribati'**
  String get countryKI;

  /// No description provided for @countryXK.
  ///
  /// In en, this message translates to:
  /// **'Kosovo'**
  String get countryXK;

  /// No description provided for @countryKW.
  ///
  /// In en, this message translates to:
  /// **'Kuwait'**
  String get countryKW;

  /// No description provided for @countryKG.
  ///
  /// In en, this message translates to:
  /// **'Kyrgyzstan'**
  String get countryKG;

  /// No description provided for @countryLA.
  ///
  /// In en, this message translates to:
  /// **'Laos'**
  String get countryLA;

  /// No description provided for @countryLV.
  ///
  /// In en, this message translates to:
  /// **'Latvia'**
  String get countryLV;

  /// No description provided for @countryLB.
  ///
  /// In en, this message translates to:
  /// **'Lebanon'**
  String get countryLB;

  /// No description provided for @countryLS.
  ///
  /// In en, this message translates to:
  /// **'Lesotho'**
  String get countryLS;

  /// No description provided for @countryLR.
  ///
  /// In en, this message translates to:
  /// **'Liberia'**
  String get countryLR;

  /// No description provided for @countryLY.
  ///
  /// In en, this message translates to:
  /// **'Libya'**
  String get countryLY;

  /// No description provided for @countryLI.
  ///
  /// In en, this message translates to:
  /// **'Liechtenstein'**
  String get countryLI;

  /// No description provided for @countryLT.
  ///
  /// In en, this message translates to:
  /// **'Lithuania'**
  String get countryLT;

  /// No description provided for @countryLU.
  ///
  /// In en, this message translates to:
  /// **'Luxembourg'**
  String get countryLU;

  /// No description provided for @countryMO.
  ///
  /// In en, this message translates to:
  /// **'Macau'**
  String get countryMO;

  /// No description provided for @countryMK.
  ///
  /// In en, this message translates to:
  /// **'North Macedonia'**
  String get countryMK;

  /// No description provided for @countryMG.
  ///
  /// In en, this message translates to:
  /// **'Madagascar'**
  String get countryMG;

  /// No description provided for @countryMW.
  ///
  /// In en, this message translates to:
  /// **'Malawi'**
  String get countryMW;

  /// No description provided for @countryMY.
  ///
  /// In en, this message translates to:
  /// **'Malaysia'**
  String get countryMY;

  /// No description provided for @countryMV.
  ///
  /// In en, this message translates to:
  /// **'Maldives'**
  String get countryMV;

  /// No description provided for @countryML.
  ///
  /// In en, this message translates to:
  /// **'Mali'**
  String get countryML;

  /// No description provided for @countryMT.
  ///
  /// In en, this message translates to:
  /// **'Malta'**
  String get countryMT;

  /// No description provided for @countryMH.
  ///
  /// In en, this message translates to:
  /// **'Marshall Islands'**
  String get countryMH;

  /// No description provided for @countryMQ.
  ///
  /// In en, this message translates to:
  /// **'Martinique'**
  String get countryMQ;

  /// No description provided for @countryMR.
  ///
  /// In en, this message translates to:
  /// **'Mauritania'**
  String get countryMR;

  /// No description provided for @countryMU.
  ///
  /// In en, this message translates to:
  /// **'Mauritius'**
  String get countryMU;

  /// No description provided for @countryYT.
  ///
  /// In en, this message translates to:
  /// **'Mayotte'**
  String get countryYT;

  /// No description provided for @countryMX.
  ///
  /// In en, this message translates to:
  /// **'Mexico'**
  String get countryMX;

  /// No description provided for @countryFM.
  ///
  /// In en, this message translates to:
  /// **'Micronesia'**
  String get countryFM;

  /// No description provided for @countryMD.
  ///
  /// In en, this message translates to:
  /// **'Moldova'**
  String get countryMD;

  /// No description provided for @countryMC.
  ///
  /// In en, this message translates to:
  /// **'Monaco'**
  String get countryMC;

  /// No description provided for @countryMN.
  ///
  /// In en, this message translates to:
  /// **'Mongolia'**
  String get countryMN;

  /// No description provided for @countryME.
  ///
  /// In en, this message translates to:
  /// **'Montenegro'**
  String get countryME;

  /// No description provided for @countryMS.
  ///
  /// In en, this message translates to:
  /// **'Montserrat'**
  String get countryMS;

  /// No description provided for @countryMA.
  ///
  /// In en, this message translates to:
  /// **'Morocco'**
  String get countryMA;

  /// No description provided for @countryMZ.
  ///
  /// In en, this message translates to:
  /// **'Mozambique'**
  String get countryMZ;

  /// No description provided for @countryMM.
  ///
  /// In en, this message translates to:
  /// **'Myanmar [Burma]'**
  String get countryMM;

  /// No description provided for @countryNA.
  ///
  /// In en, this message translates to:
  /// **'Namibia'**
  String get countryNA;

  /// No description provided for @countryNR.
  ///
  /// In en, this message translates to:
  /// **'Nauru'**
  String get countryNR;

  /// No description provided for @countryNP.
  ///
  /// In en, this message translates to:
  /// **'Nepal'**
  String get countryNP;

  /// No description provided for @countryNL.
  ///
  /// In en, this message translates to:
  /// **'Netherlands'**
  String get countryNL;

  /// No description provided for @countryNC.
  ///
  /// In en, this message translates to:
  /// **'New Caledonia'**
  String get countryNC;

  /// No description provided for @countryNZ.
  ///
  /// In en, this message translates to:
  /// **'New Zealand'**
  String get countryNZ;

  /// No description provided for @countryNI.
  ///
  /// In en, this message translates to:
  /// **'Nicaragua'**
  String get countryNI;

  /// No description provided for @countryNE.
  ///
  /// In en, this message translates to:
  /// **'Niger'**
  String get countryNE;

  /// No description provided for @countryNG.
  ///
  /// In en, this message translates to:
  /// **'Nigeria'**
  String get countryNG;

  /// No description provided for @countryNU.
  ///
  /// In en, this message translates to:
  /// **'Niue'**
  String get countryNU;

  /// No description provided for @countryNF.
  ///
  /// In en, this message translates to:
  /// **'Norfolk Island'**
  String get countryNF;

  /// No description provided for @countryKP.
  ///
  /// In en, this message translates to:
  /// **'North Korea'**
  String get countryKP;

  /// No description provided for @countryMP.
  ///
  /// In en, this message translates to:
  /// **'Northern Mariana Islands'**
  String get countryMP;

  /// No description provided for @countryNO.
  ///
  /// In en, this message translates to:
  /// **'Norway'**
  String get countryNO;

  /// No description provided for @countryOM.
  ///
  /// In en, this message translates to:
  /// **'Oman'**
  String get countryOM;

  /// No description provided for @countryPK.
  ///
  /// In en, this message translates to:
  /// **'Pakistan'**
  String get countryPK;

  /// No description provided for @countryPW.
  ///
  /// In en, this message translates to:
  /// **'Palau'**
  String get countryPW;

  /// No description provided for @countryPS.
  ///
  /// In en, this message translates to:
  /// **'Palestinian Territories'**
  String get countryPS;

  /// No description provided for @countryPA.
  ///
  /// In en, this message translates to:
  /// **'Panama'**
  String get countryPA;

  /// No description provided for @countryPG.
  ///
  /// In en, this message translates to:
  /// **'Papua New Guinea'**
  String get countryPG;

  /// No description provided for @countryPY.
  ///
  /// In en, this message translates to:
  /// **'Paraguay'**
  String get countryPY;

  /// No description provided for @countryPE.
  ///
  /// In en, this message translates to:
  /// **'Peru'**
  String get countryPE;

  /// No description provided for @countryPH.
  ///
  /// In en, this message translates to:
  /// **'Philippines'**
  String get countryPH;

  /// No description provided for @countryPL.
  ///
  /// In en, this message translates to:
  /// **'Poland'**
  String get countryPL;

  /// No description provided for @countryPT.
  ///
  /// In en, this message translates to:
  /// **'Portugal'**
  String get countryPT;

  /// No description provided for @countryPR.
  ///
  /// In en, this message translates to:
  /// **'Puerto Rico'**
  String get countryPR;

  /// No description provided for @countryQA.
  ///
  /// In en, this message translates to:
  /// **'Qatar'**
  String get countryQA;

  /// No description provided for @countryRE.
  ///
  /// In en, this message translates to:
  /// **'Réunion'**
  String get countryRE;

  /// No description provided for @countryRO.
  ///
  /// In en, this message translates to:
  /// **'Romania'**
  String get countryRO;

  /// No description provided for @countryRU.
  ///
  /// In en, this message translates to:
  /// **'Russia'**
  String get countryRU;

  /// No description provided for @countryRW.
  ///
  /// In en, this message translates to:
  /// **'Rwanda'**
  String get countryRW;

  /// No description provided for @countryBL.
  ///
  /// In en, this message translates to:
  /// **'Saint Barthélemy'**
  String get countryBL;

  /// No description provided for @countrySH.
  ///
  /// In en, this message translates to:
  /// **'Saint Helena'**
  String get countrySH;

  /// No description provided for @countryKN.
  ///
  /// In en, this message translates to:
  /// **'St. Kitts'**
  String get countryKN;

  /// No description provided for @countryLC.
  ///
  /// In en, this message translates to:
  /// **'St. Lucia'**
  String get countryLC;

  /// No description provided for @countryMF.
  ///
  /// In en, this message translates to:
  /// **'Saint Martin'**
  String get countryMF;

  /// No description provided for @countryPM.
  ///
  /// In en, this message translates to:
  /// **'Saint Pierre and Miquelon'**
  String get countryPM;

  /// No description provided for @countryVC.
  ///
  /// In en, this message translates to:
  /// **'St. Vincent'**
  String get countryVC;

  /// No description provided for @countryWS.
  ///
  /// In en, this message translates to:
  /// **'Samoa'**
  String get countryWS;

  /// No description provided for @countrySM.
  ///
  /// In en, this message translates to:
  /// **'San Marino'**
  String get countrySM;

  /// No description provided for @countryST.
  ///
  /// In en, this message translates to:
  /// **'São Tomé and Príncipe'**
  String get countryST;

  /// No description provided for @countrySA.
  ///
  /// In en, this message translates to:
  /// **'Saudi Arabia'**
  String get countrySA;

  /// No description provided for @countrySN.
  ///
  /// In en, this message translates to:
  /// **'Senegal'**
  String get countrySN;

  /// No description provided for @countryRS.
  ///
  /// In en, this message translates to:
  /// **'Serbia'**
  String get countryRS;

  /// No description provided for @countrySC.
  ///
  /// In en, this message translates to:
  /// **'Seychelles'**
  String get countrySC;

  /// No description provided for @countrySL.
  ///
  /// In en, this message translates to:
  /// **'Sierra Leone'**
  String get countrySL;

  /// No description provided for @countrySG.
  ///
  /// In en, this message translates to:
  /// **'Singapore'**
  String get countrySG;

  /// No description provided for @countrySX.
  ///
  /// In en, this message translates to:
  /// **'Sint Maarten'**
  String get countrySX;

  /// No description provided for @countrySK.
  ///
  /// In en, this message translates to:
  /// **'Slovakia'**
  String get countrySK;

  /// No description provided for @countrySI.
  ///
  /// In en, this message translates to:
  /// **'Slovenia'**
  String get countrySI;

  /// No description provided for @countrySB.
  ///
  /// In en, this message translates to:
  /// **'Solomon Islands'**
  String get countrySB;

  /// No description provided for @countrySO.
  ///
  /// In en, this message translates to:
  /// **'Somalia'**
  String get countrySO;

  /// No description provided for @countryZA.
  ///
  /// In en, this message translates to:
  /// **'South Africa'**
  String get countryZA;

  /// No description provided for @countryGS.
  ///
  /// In en, this message translates to:
  /// **'South Georgia and the South Sandwich Islands'**
  String get countryGS;

  /// No description provided for @countryKR.
  ///
  /// In en, this message translates to:
  /// **'South Korea'**
  String get countryKR;

  /// No description provided for @countrySS.
  ///
  /// In en, this message translates to:
  /// **'South Sudan'**
  String get countrySS;

  /// No description provided for @countryES.
  ///
  /// In en, this message translates to:
  /// **'Spain'**
  String get countryES;

  /// No description provided for @countryLK.
  ///
  /// In en, this message translates to:
  /// **'Sri Lanka'**
  String get countryLK;

  /// No description provided for @countrySD.
  ///
  /// In en, this message translates to:
  /// **'Sudan'**
  String get countrySD;

  /// No description provided for @countrySR.
  ///
  /// In en, this message translates to:
  /// **'Suriname'**
  String get countrySR;

  /// No description provided for @countrySJ.
  ///
  /// In en, this message translates to:
  /// **'Svalbard and Jan Mayen'**
  String get countrySJ;

  /// No description provided for @countrySE.
  ///
  /// In en, this message translates to:
  /// **'Sweden'**
  String get countrySE;

  /// No description provided for @countryCH.
  ///
  /// In en, this message translates to:
  /// **'Switzerland'**
  String get countryCH;

  /// No description provided for @countrySY.
  ///
  /// In en, this message translates to:
  /// **'Syria'**
  String get countrySY;

  /// No description provided for @countryTW.
  ///
  /// In en, this message translates to:
  /// **'Taiwan'**
  String get countryTW;

  /// No description provided for @countryTJ.
  ///
  /// In en, this message translates to:
  /// **'Tajikistan'**
  String get countryTJ;

  /// No description provided for @countryTZ.
  ///
  /// In en, this message translates to:
  /// **'Tanzania'**
  String get countryTZ;

  /// No description provided for @countryTH.
  ///
  /// In en, this message translates to:
  /// **'Thailand'**
  String get countryTH;

  /// No description provided for @countryTG.
  ///
  /// In en, this message translates to:
  /// **'Togo'**
  String get countryTG;

  /// No description provided for @countryTK.
  ///
  /// In en, this message translates to:
  /// **'Tokelau'**
  String get countryTK;

  /// No description provided for @countryTO.
  ///
  /// In en, this message translates to:
  /// **'Tonga'**
  String get countryTO;

  /// No description provided for @countryTT.
  ///
  /// In en, this message translates to:
  /// **'Trinidad/Tobago'**
  String get countryTT;

  /// No description provided for @countryTN.
  ///
  /// In en, this message translates to:
  /// **'Tunisia'**
  String get countryTN;

  /// No description provided for @countryTR.
  ///
  /// In en, this message translates to:
  /// **'Turkey'**
  String get countryTR;

  /// No description provided for @countryTM.
  ///
  /// In en, this message translates to:
  /// **'Turkmenistan'**
  String get countryTM;

  /// No description provided for @countryTC.
  ///
  /// In en, this message translates to:
  /// **'Turks and Caicos Islands'**
  String get countryTC;

  /// No description provided for @countryTV.
  ///
  /// In en, this message translates to:
  /// **'Tuvalu'**
  String get countryTV;

  /// No description provided for @countryVI.
  ///
  /// In en, this message translates to:
  /// **'U.S. Virgin Islands'**
  String get countryVI;

  /// No description provided for @countryUG.
  ///
  /// In en, this message translates to:
  /// **'Uganda'**
  String get countryUG;

  /// No description provided for @countryUA.
  ///
  /// In en, this message translates to:
  /// **'Ukraine'**
  String get countryUA;

  /// No description provided for @countryAE.
  ///
  /// In en, this message translates to:
  /// **'United Arab Emirates'**
  String get countryAE;

  /// No description provided for @countryGB.
  ///
  /// In en, this message translates to:
  /// **'United Kingdom'**
  String get countryGB;

  /// No description provided for @countryUS.
  ///
  /// In en, this message translates to:
  /// **'United States'**
  String get countryUS;

  /// No description provided for @countryUY.
  ///
  /// In en, this message translates to:
  /// **'Uruguay'**
  String get countryUY;

  /// No description provided for @countryUZ.
  ///
  /// In en, this message translates to:
  /// **'Uzbekistan'**
  String get countryUZ;

  /// No description provided for @countryVU.
  ///
  /// In en, this message translates to:
  /// **'Vanuatu'**
  String get countryVU;

  /// No description provided for @countryVA.
  ///
  /// In en, this message translates to:
  /// **'Vatican City'**
  String get countryVA;

  /// No description provided for @countryVE.
  ///
  /// In en, this message translates to:
  /// **'Venezuela'**
  String get countryVE;

  /// No description provided for @countryVN.
  ///
  /// In en, this message translates to:
  /// **'Vietnam'**
  String get countryVN;

  /// No description provided for @countryWF.
  ///
  /// In en, this message translates to:
  /// **'Wallis and Futuna'**
  String get countryWF;

  /// No description provided for @countryEH.
  ///
  /// In en, this message translates to:
  /// **'Western Sahara'**
  String get countryEH;

  /// No description provided for @countryYE.
  ///
  /// In en, this message translates to:
  /// **'Yemen'**
  String get countryYE;

  /// No description provided for @countryZM.
  ///
  /// In en, this message translates to:
  /// **'Zambia'**
  String get countryZM;

  /// No description provided for @countryZW.
  ///
  /// In en, this message translates to:
  /// **'Zimbabwe'**
  String get countryZW;

  /// No description provided for @exportBomStructure.
  ///
  /// In en, this message translates to:
  /// **'Structure & Covering'**
  String get exportBomStructure;

  /// No description provided for @exportBomIrrigation.
  ///
  /// In en, this message translates to:
  /// **'Irrigation System'**
  String get exportBomIrrigation;

  /// No description provided for @exportBomGrowing.
  ///
  /// In en, this message translates to:
  /// **'Growing Setup'**
  String get exportBomGrowing;

  /// No description provided for @deepFruitscb05f9.
  ///
  /// In en, this message translates to:
  /// **'Fruits'**
  String get deepFruitscb05f9;

  /// No description provided for @deepLeafy4d8327.
  ///
  /// In en, this message translates to:
  /// **'Leafy'**
  String get deepLeafy4d8327;

  /// No description provided for @deepHerbsbd629b.
  ///
  /// In en, this message translates to:
  /// **'Herbs'**
  String get deepHerbsbd629b;

  /// No description provided for @deepSpicesd4dcbb.
  ///
  /// In en, this message translates to:
  /// **'Spices'**
  String get deepSpicesd4dcbb;

  /// No description provided for @deepDays5548ae.
  ///
  /// In en, this message translates to:
  /// **'days'**
  String get deepDays5548ae;

  /// No description provided for @deepProgress5aaf89.
  ///
  /// In en, this message translates to:
  /// **'progress'**
  String get deepProgress5aaf89;

  /// No description provided for @deepPlantsf17ded.
  ///
  /// In en, this message translates to:
  /// **'plants'**
  String get deepPlantsf17ded;

  /// No description provided for @deepBatch7f01fe.
  ///
  /// In en, this message translates to:
  /// **'batch'**
  String get deepBatch7f01fe;

  /// No description provided for @deepBatchese65971.
  ///
  /// In en, this message translates to:
  /// **'batches'**
  String get deepBatchese65971;

  /// No description provided for @deepThisweek4e68dc.
  ///
  /// In en, this message translates to:
  /// **'This Week'**
  String get deepThisweek4e68dc;

  /// No description provided for @deepCurrentstage9f5c51.
  ///
  /// In en, this message translates to:
  /// **'Current Stage'**
  String get deepCurrentstage9f5c51;

  /// No description provided for @deepNextstage8d911e.
  ///
  /// In en, this message translates to:
  /// **'Next Stage'**
  String get deepNextstage8d911e;

  /// No description provided for @deepLastsavedstagedeb6f7.
  ///
  /// In en, this message translates to:
  /// **'Last Saved Stage'**
  String get deepLastsavedstagedeb6f7;

  /// No description provided for @deepGrowthstagesa68541.
  ///
  /// In en, this message translates to:
  /// **'Growth Stages'**
  String get deepGrowthstagesa68541;

  /// No description provided for @deepTodayvalue99951a.
  ///
  /// In en, this message translates to:
  /// **'Today {value0}'**
  String deepTodayvalue99951a(String value0);

  /// No description provided for @deepStepof0b5d80.
  ///
  /// In en, this message translates to:
  /// **'Step 1 of 2'**
  String get deepStepof0b5d80;

  /// No description provided for @deepNewsale66d89d.
  ///
  /// In en, this message translates to:
  /// **'New Sale'**
  String get deepNewsale66d89d;

  /// No description provided for @deepEditsaleef14a9.
  ///
  /// In en, this message translates to:
  /// **'Edit Sale'**
  String get deepEditsaleef14a9;

  /// No description provided for @deepTodissolve8f67b5.
  ///
  /// In en, this message translates to:
  /// **'to dissolve'**
  String get deepTodissolve8f67b5;

  /// No description provided for @deepFortheenteredplants80169c.
  ///
  /// In en, this message translates to:
  /// **'for the entered plants'**
  String get deepFortheenteredplants80169c;

  /// No description provided for @deepOfsolution7c36f7.
  ///
  /// In en, this message translates to:
  /// **'of solution'**
  String get deepOfsolution7c36f7;

  /// No description provided for @deepValuegramsperlitred58b5e.
  ///
  /// In en, this message translates to:
  /// **'{value0} grams per litre'**
  String deepValuegramsperlitred58b5e(String value0);

  /// No description provided for @deepSavedratevaluegl9a48b2.
  ///
  /// In en, this message translates to:
  /// **'Saved rate {value0} g/L'**
  String deepSavedratevaluegl9a48b2(String value0);

  /// No description provided for @deepViewall931e1a.
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get deepViewall931e1a;

  /// No description provided for @deepNotset93039e.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get deepNotset93039e;

  /// No description provided for @deepRecordedd5383e.
  ///
  /// In en, this message translates to:
  /// **'Recorded'**
  String get deepRecordedd5383e;

  /// No description provided for @deepNotrecorded305cc3.
  ///
  /// In en, this message translates to:
  /// **'Not recorded'**
  String get deepNotrecorded305cc3;

  /// No description provided for @deepSeenotea1609e.
  ///
  /// In en, this message translates to:
  /// **'See note'**
  String get deepSeenotea1609e;

  /// No description provided for @deepGrowerenteredharvestrecords6055dd.
  ///
  /// In en, this message translates to:
  /// **'Grower-entered harvest records'**
  String get deepGrowerenteredharvestrecords6055dd;

  /// No description provided for @deepScheduledinthisgreenhouse469782.
  ///
  /// In en, this message translates to:
  /// **'Scheduled in this greenhouse'**
  String get deepScheduledinthisgreenhouse469782;

  /// No description provided for @deepNogreenhousescanrecorded1818ac.
  ///
  /// In en, this message translates to:
  /// **'No greenhouse scan recorded'**
  String get deepNogreenhousescanrecorded1818ac;

  /// No description provided for @deepValuerowsvaluevaluetiers89f81e.
  ///
  /// In en, this message translates to:
  /// **'{value0} rows × {value1} × {value2} tiers'**
  String deepValuerowsvaluevaluetiers89f81e(
      String value0, String value1, String value2);

  /// No description provided for @deepVerifywithemailatvalue94622d.
  ///
  /// In en, this message translates to:
  /// **'Verify with email at {value0}'**
  String deepVerifywithemailatvalue94622d(String value0);

  /// No description provided for @deepVerifywithsmsatvalue2eb8a4.
  ///
  /// In en, this message translates to:
  /// **'Verify with SMS at {value0}'**
  String deepVerifywithsmsatvalue2eb8a4(String value0);

  /// No description provided for @deepYouremailaddress13b99c.
  ///
  /// In en, this message translates to:
  /// **'your email address'**
  String get deepYouremailaddress13b99c;

  /// No description provided for @deepYourmobilenumber70ac1b.
  ///
  /// In en, this message translates to:
  /// **'your mobile number'**
  String get deepYourmobilenumber70ac1b;

  /// No description provided for @deepVerificationemailcouldnotbesentcd8937.
  ///
  /// In en, this message translates to:
  /// **'Verification email could not be sent. Check your connection and try again.'**
  String get deepVerificationemailcouldnotbesentcd8937;

  /// No description provided for @deepEmailverificationisnotcompleteyet68fc88.
  ///
  /// In en, this message translates to:
  /// **'Email verification is not complete yet. Open the Firebase link, then try again.'**
  String get deepEmailverificationisnotcompleteyet68fc88;

  /// No description provided for @deepUnabletoconfirmverificationtryagaincea368.
  ///
  /// In en, this message translates to:
  /// **'Unable to confirm verification. Try again.'**
  String get deepUnabletoconfirmverificationtryagaincea368;

  /// No description provided for @deepPhotohealthdiagnosis54f8ce.
  ///
  /// In en, this message translates to:
  /// **'Photo health diagnosis'**
  String get deepPhotohealthdiagnosis54f8ce;

  /// No description provided for @deepIcouldnotanalyzetheimage45c7eb.
  ///
  /// In en, this message translates to:
  /// **'I could not analyze the image. Please try again with a clearer photo.'**
  String get deepIcouldnotanalyzetheimage45c7eb;

  /// No description provided for @deepIcouldnotprocessyourrequest3d5645.
  ///
  /// In en, this message translates to:
  /// **'I could not process your request. Please try again.'**
  String get deepIcouldnotprocessyourrequest3d5645;

  /// No description provided for @deepExcellentfitefc275.
  ///
  /// In en, this message translates to:
  /// **'Excellent fit'**
  String get deepExcellentfitefc275;

  /// No description provided for @deepStrongfit616489.
  ///
  /// In en, this message translates to:
  /// **'Strong fit'**
  String get deepStrongfit616489;

  /// No description provided for @deepGoodfite5d42b.
  ///
  /// In en, this message translates to:
  /// **'Good fit'**
  String get deepGoodfite5d42b;

  /// No description provided for @deepIdealca0d5a4.
  ///
  /// In en, this message translates to:
  /// **'ideal 28-30 C'**
  String get deepIdealca0d5a4;

  /// No description provided for @deepIdealc2036a4.
  ///
  /// In en, this message translates to:
  /// **'ideal 26-29 C'**
  String get deepIdealc2036a4;

  /// No description provided for @deepIdealc61cd9a.
  ///
  /// In en, this message translates to:
  /// **'ideal 24-28 C'**
  String get deepIdealc61cd9a;

  /// No description provided for @deepIdealc144e36.
  ///
  /// In en, this message translates to:
  /// **'ideal 15-22 C'**
  String get deepIdealc144e36;

  /// No description provided for @deepWarm63e498.
  ///
  /// In en, this message translates to:
  /// **'Warm'**
  String get deepWarm63e498;

  /// No description provided for @deepMild17538a.
  ///
  /// In en, this message translates to:
  /// **'Mild'**
  String get deepMild17538a;

  /// No description provided for @deepCool13cf34.
  ///
  /// In en, this message translates to:
  /// **'Cool'**
  String get deepCool13cf34;

  /// No description provided for @deepHumidf98975.
  ///
  /// In en, this message translates to:
  /// **'humid'**
  String get deepHumidf98975;

  /// No description provided for @deepDryef926a.
  ///
  /// In en, this message translates to:
  /// **'dry'**
  String get deepDryef926a;

  /// No description provided for @deepValuehafarm0f951c.
  ///
  /// In en, this message translates to:
  /// **'{value0} ha farm'**
  String deepValuehafarm0f951c(String value0);

  /// No description provided for @deepPartlycloudyebf9b7.
  ///
  /// In en, this message translates to:
  /// **'Partly cloudy'**
  String get deepPartlycloudyebf9b7;

  /// No description provided for @deepOvercast139327.
  ///
  /// In en, this message translates to:
  /// **'Overcast'**
  String get deepOvercast139327;

  /// No description provided for @deepFoggy88957d.
  ///
  /// In en, this message translates to:
  /// **'Foggy'**
  String get deepFoggy88957d;

  /// No description provided for @deepThunderstormsb57d40.
  ///
  /// In en, this message translates to:
  /// **'Thunderstorms'**
  String get deepThunderstormsb57d40;

  /// No description provided for @deepVariable19de69.
  ///
  /// In en, this message translates to:
  /// **'Variable'**
  String get deepVariable19de69;

  /// No description provided for @deepLocalgreenchili844dca.
  ///
  /// In en, this message translates to:
  /// **'Local green chili'**
  String get deepLocalgreenchili844dca;

  /// No description provided for @deepCurlykale02ba62.
  ///
  /// In en, this message translates to:
  /// **'Curly kale'**
  String get deepCurlykale02ba62;

  /// No description provided for @deepSweetbasilf3bf36.
  ///
  /// In en, this message translates to:
  /// **'Sweet basil'**
  String get deepSweetbasilf3bf36;

  /// No description provided for @deepAfricanspinachce54a3.
  ///
  /// In en, this message translates to:
  /// **'African spinach'**
  String get deepAfricanspinachce54a3;

  /// No description provided for @deepLocalcoriandere6c46f.
  ///
  /// In en, this message translates to:
  /// **'Local coriander'**
  String get deepLocalcoriandere6c46f;

  /// No description provided for @deepLocalgingerd9158b.
  ///
  /// In en, this message translates to:
  /// **'Local ginger'**
  String get deepLocalgingerd9158b;

  /// No description provided for @deepNigerseede4ab82.
  ///
  /// In en, this message translates to:
  /// **'Niger Seed'**
  String get deepNigerseede4ab82;

  /// No description provided for @deepFababeana334cb.
  ///
  /// In en, this message translates to:
  /// **'Faba Bean'**
  String get deepFababeana334cb;

  /// No description provided for @deepFieldpeaea2186.
  ///
  /// In en, this message translates to:
  /// **'Field Pea'**
  String get deepFieldpeaea2186;

  /// No description provided for @deepHaricotbeaneb09ed.
  ///
  /// In en, this message translates to:
  /// **'Haricot Bean'**
  String get deepHaricotbeaneb09ed;

  /// No description provided for @deepSugarcane05d5de.
  ///
  /// In en, this message translates to:
  /// **'Sugar Cane'**
  String get deepSugarcane05d5de;

  /// No description provided for @deepHandhoe98456b.
  ///
  /// In en, this message translates to:
  /// **'Hand hoe'**
  String get deepHandhoe98456b;

  /// No description provided for @deepOxenplowab487e.
  ///
  /// In en, this message translates to:
  /// **'Oxen plow'**
  String get deepOxenplowab487e;

  /// No description provided for @deepStoragesilod8461a.
  ///
  /// In en, this message translates to:
  /// **'Storage silo'**
  String get deepStoragesilod8461a;

  /// No description provided for @deepSubsistence562c8b.
  ///
  /// In en, this message translates to:
  /// **'subsistence'**
  String get deepSubsistence562c8b;

  /// No description provided for @deepCommercialf8ef53.
  ///
  /// In en, this message translates to:
  /// **'commercial'**
  String get deepCommercialf8ef53;

  /// No description provided for @deepMixedb746d7.
  ///
  /// In en, this message translates to:
  /// **'mixed'**
  String get deepMixedb746d7;

  /// No description provided for @deepVertisolblackcotton4bb5de.
  ///
  /// In en, this message translates to:
  /// **'Vertisol (Black Cotton)'**
  String get deepVertisolblackcotton4bb5de;

  /// No description provided for @deepNitosolred52b8cd.
  ///
  /// In en, this message translates to:
  /// **'Nitosol (Red)'**
  String get deepNitosolred52b8cd;

  /// No description provided for @deepGreenplanuser3b9fd8.
  ///
  /// In en, this message translates to:
  /// **'GreenPlan user'**
  String get deepGreenplanuser3b9fd8;

  /// No description provided for @deepLegacyunlinkedrecordbf84fc.
  ///
  /// In en, this message translates to:
  /// **'Legacy / unlinked record'**
  String get deepLegacyunlinkedrecordbf84fc;

  /// No description provided for @deepLengthsmm5f3fb3.
  ///
  /// In en, this message translates to:
  /// **'16 lengths • 32 mm'**
  String get deepLengthsmm5f3fb3;

  /// No description provided for @deepUvpolythenecover5cdb7e.
  ///
  /// In en, this message translates to:
  /// **'UV polythene cover'**
  String get deepUvpolythenecover5cdb7e;

  /// No description provided for @deepCmunits45fc02.
  ///
  /// In en, this message translates to:
  /// **'30 cm • 288 units'**
  String get deepCmunits45fc02;

  /// No description provided for @deepWaterdirectlytoeachplant7e2ed2.
  ///
  /// In en, this message translates to:
  /// **'Water directly to each plant'**
  String get deepWaterdirectlytoeachplant7e2ed2;

  /// No description provided for @deepSprinklersystem66842e.
  ///
  /// In en, this message translates to:
  /// **'Sprinkler system'**
  String get deepSprinklersystem66842e;

  /// No description provided for @deepWaterdistributedoverthecropd77a1c.
  ///
  /// In en, this message translates to:
  /// **'Water distributed over the crop'**
  String get deepWaterdistributedoverthecropd77a1c;

  /// No description provided for @deepPotsgrowbagsdb0d39.
  ///
  /// In en, this message translates to:
  /// **'Pots / Grow Bags'**
  String get deepPotsgrowbagsdb0d39;

  /// No description provided for @deepRaisedbedse97ee1.
  ///
  /// In en, this message translates to:
  /// **'Raised beds'**
  String get deepRaisedbedse97ee1;

  /// No description provided for @deepHydroponicchannelsfb8337.
  ///
  /// In en, this message translates to:
  /// **'Hydroponic channels'**
  String get deepHydroponicchannelsfb8337;

  /// No description provided for @deepReadtheproductlabelandconfirm9ddf28.
  ///
  /// In en, this message translates to:
  /// **'Read the product label and confirm the user-entered rate for your crop and setup.'**
  String get deepReadtheproductlabelandconfirm9ddf28;

  /// No description provided for @deepMeasurethefertilizerquantityafterentering1c79e3.
  ///
  /// In en, this message translates to:
  /// **'Measure the fertilizer quantity after entering the plant count, water per plant and tank capacity.'**
  String get deepMeasurethefertilizerquantityafterentering1c79e3;

  /// No description provided for @deepFollowtheproductlabelfordissolving3e3d54.
  ///
  /// In en, this message translates to:
  /// **'Follow the product label for dissolving and handling the product.'**
  String get deepFollowtheproductlabelfordissolving3e3d54;

  /// No description provided for @deepReadtheproductlabelandconfirma7b89e.
  ///
  /// In en, this message translates to:
  /// **'Read the product label and confirm {value0} g/L is suitable for your crop and setup.'**
  String deepReadtheproductlabelandconfirma7b89e(String value0);

  /// No description provided for @deepMeasurevaluegofvaluefollowa3b48e.
  ///
  /// In en, this message translates to:
  /// **'Measure {value0} g of {value1}; follow the label for dissolving.'**
  String deepMeasurevaluegofvaluefollowa3b48e(String value0, String value1);

  /// No description provided for @deepPreparevaluelinvaluethe62905a.
  ///
  /// In en, this message translates to:
  /// **'Prepare {value0} L in {value1}. The last batch is {value2} L.'**
  String deepPreparevaluelinvaluethe62905a(
      String value0, String value1, String value2);

  /// No description provided for @deepReadthevalueproductlabelandaf4a3e.
  ///
  /// In en, this message translates to:
  /// **'Read the {value0} product label and confirm the entered concentration of {value1} g/L is suitable for your crop and setup.'**
  String deepReadthevalueproductlabelandaf4a3e(String value0, String value1);

  /// No description provided for @deepBatchvaluemeasurevaluelofa74ad9.
  ///
  /// In en, this message translates to:
  /// **'Batch {value0}: measure {value1} L of water and {value2} g of {value3}.'**
  String deepBatchvaluemeasurevaluelofa74ad9(
      String value0, String value1, String value2, String value3);

  /// No description provided for @deepFollowtheproductlabelforhandlinge234f3.
  ///
  /// In en, this message translates to:
  /// **'Follow the product label for handling and preparing each batch.'**
  String get deepFollowtheproductlabelforhandlinge234f3;

  /// No description provided for @deepMeasurevaluelofwaterfor70b913.
  ///
  /// In en, this message translates to:
  /// **'Measure {value0} L of water for Batch {value1}.'**
  String deepMeasurevaluelofwaterfor70b913(String value0, String value1);

  /// No description provided for @deepAddvaluegofvalue68e623.
  ///
  /// In en, this message translates to:
  /// **'Add {value0} g of {value1}.'**
  String deepAddvaluegofvalue68e623(String value0, String value1);

  /// No description provided for @deepValuelwatervaluegfertilizerecda85.
  ///
  /// In en, this message translates to:
  /// **'{value0} L water · {value1} g fertilizer'**
  String deepValuelwatervaluegfertilizerecda85(String value0, String value1);

  /// No description provided for @deepCropplanunavailable0e344f.
  ///
  /// In en, this message translates to:
  /// **'Crop plan unavailable'**
  String get deepCropplanunavailable0e344f;

  /// No description provided for @deepSignintocreateacrop667fdd.
  ///
  /// In en, this message translates to:
  /// **'Sign in to create a crop plan.'**
  String get deepSignintocreateacrop667fdd;

  /// No description provided for @deepSavewasnotconfirmedpermissiondenied33279d.
  ///
  /// In en, this message translates to:
  /// **'Save was not confirmed (permission-denied). Firebase rejected the operation. An authorized project maintainer must review the deployed schedule rules and crop-reference checks. Your values are preserved.'**
  String get deepSavewasnotconfirmedpermissiondenied33279d;

  /// No description provided for @deepSavewasnotconfirmedunauthenticatedsign862b7f.
  ///
  /// In en, this message translates to:
  /// **'Save was not confirmed (unauthenticated). Sign in again before retrying.'**
  String get deepSavewasnotconfirmedunauthenticatedsign862b7f;

  /// No description provided for @deepSavewasnotconfirmedvaluecheck6107d1.
  ///
  /// In en, this message translates to:
  /// **'Save was not confirmed ({value0}). Check your connection or ask the project maintainer to review this error. Your values are preserved.'**
  String deepSavewasnotconfirmedvaluecheck6107d1(String value0);

  /// No description provided for @deepSavewasnotconfirmedtimeoutthe353025.
  ///
  /// In en, this message translates to:
  /// **'Save was not confirmed (timeout). The request may still complete. Return to Schedule and refresh before retrying. Your values are preserved here.'**
  String get deepSavewasnotconfirmedtimeoutthe353025;

  /// No description provided for @deepSavewasnotconfirmedsavedcropbf6cbb.
  ///
  /// In en, this message translates to:
  /// **'Save was not confirmed. Saved crop data could not be read. Refresh the crop plans before retrying.'**
  String get deepSavewasnotconfirmedsavedcropbf6cbb;

  /// No description provided for @deepSavewasnotconfirmedthisfeeding8197e1.
  ///
  /// In en, this message translates to:
  /// **'Save was not confirmed. This feeding may already exist. Return to Schedule and refresh before retrying.'**
  String get deepSavewasnotconfirmedthisfeeding8197e1;

  /// No description provided for @deepSavewasnotconfirmedthecrop7c81ec.
  ///
  /// In en, this message translates to:
  /// **'Save was not confirmed. The crop reference changed or is unavailable. Refresh the crop plans before retrying.'**
  String get deepSavewasnotconfirmedthecrop7c81ec;

  /// No description provided for @deepSavewasnotconfirmedcheckyour462e42.
  ///
  /// In en, this message translates to:
  /// **'Save was not confirmed. Check your connection or refresh the plan, then retry.'**
  String get deepSavewasnotconfirmedcheckyour462e42;

  /// No description provided for @deepCheckharvestequipment67fc59.
  ///
  /// In en, this message translates to:
  /// **'Check harvest equipment'**
  String get deepCheckharvestequipment67fc59;

  /// No description provided for @deepPreparecleancrates616b4e.
  ///
  /// In en, this message translates to:
  /// **'Prepare clean crates'**
  String get deepPreparecleancrates616b4e;

  /// No description provided for @deepConfirmcollectionlocation7bc159.
  ///
  /// In en, this message translates to:
  /// **'Confirm collection location'**
  String get deepConfirmcollectionlocation7bc159;

  /// No description provided for @deepNotifythebuyerf8bc80.
  ///
  /// In en, this message translates to:
  /// **'Notify the buyer'**
  String get deepNotifythebuyerf8bc80;

  /// No description provided for @deepHarvestreportvalueae293f.
  ///
  /// In en, this message translates to:
  /// **'Harvest report • {value0}'**
  String deepHarvestreportvalueae293f(String value0);

  /// No description provided for @deepPhotosmustbemborsmaller54b685.
  ///
  /// In en, this message translates to:
  /// **'Photos must be 5 MB or smaller: {value0}'**
  String deepPhotosmustbemborsmaller54b685(String value0);

  /// No description provided for @deepPricesloadedbutcouldnotbe00a130.
  ///
  /// In en, this message translates to:
  /// **'Prices loaded, but could not be saved offline.'**
  String get deepPricesloadedbutcouldnotbe00a130;

  /// No description provided for @deepAipriceestimatesareunavailableconfigure618c0d.
  ///
  /// In en, this message translates to:
  /// **'AI price estimates are unavailable. Configure AI and retry.'**
  String get deepAipriceestimatesareunavailableconfigure618c0d;

  /// No description provided for @deepShowingsavedpriceestimatesaiisec8a37.
  ///
  /// In en, this message translates to:
  /// **'Showing saved price estimates; AI is not configured.'**
  String get deepShowingsavedpriceestimatesaiisec8a37;

  /// No description provided for @deepOfflinenosavedmarketpriceestimates4e0c13.
  ///
  /// In en, this message translates to:
  /// **'Offline. No saved market price estimates are available.'**
  String get deepOfflinenosavedmarketpriceestimates4e0c13;

  /// No description provided for @deepOfflineshowingsavedmarketpriceestimates299e4e.
  ///
  /// In en, this message translates to:
  /// **'Offline. Showing saved market price estimates.'**
  String get deepOfflineshowingsavedmarketpriceestimates299e4e;

  /// No description provided for @deepCouldnotloadmarketpriceestimatese0edfd.
  ///
  /// In en, this message translates to:
  /// **'Could not load market price estimates. Tap refresh to retry.'**
  String get deepCouldnotloadmarketpriceestimatese0edfd;

  /// No description provided for @deepCouldnotrefreshpriceskeepingthec0438e.
  ///
  /// In en, this message translates to:
  /// **'Could not refresh prices. Keeping the displayed estimates. Tap refresh to retry.'**
  String get deepCouldnotrefreshpriceskeepingthec0438e;

  /// No description provided for @deepEnsureproperfielddrainageb0f1e1.
  ///
  /// In en, this message translates to:
  /// **'Ensure proper field drainage'**
  String get deepEnsureproperfielddrainageb0f1e1;

  /// No description provided for @deepDelayfertilizerapplicatione0460c.
  ///
  /// In en, this message translates to:
  /// **'Delay fertilizer application'**
  String get deepDelayfertilizerapplicatione0460c;

  /// No description provided for @deepProtectyoungseedlings201939.
  ///
  /// In en, this message translates to:
  /// **'Protect young seedlings'**
  String get deepProtectyoungseedlings201939;

  /// No description provided for @deepCheckforwaterloggingrisk8ed948.
  ///
  /// In en, this message translates to:
  /// **'Check for waterlogging risk'**
  String get deepCheckforwaterloggingrisk8ed948;

  /// No description provided for @deepIrrigateearlymorningoreveningf055da.
  ///
  /// In en, this message translates to:
  /// **'Irrigate early morning or evening'**
  String get deepIrrigateearlymorningoreveningf055da;

  /// No description provided for @deepApplymulchtoreduceevaporation891eaf.
  ///
  /// In en, this message translates to:
  /// **'Apply mulch to reduce evaporation'**
  String get deepApplymulchtoreduceevaporation891eaf;

  /// No description provided for @deepProvideshadeforsensitivecropsd08e02.
  ///
  /// In en, this message translates to:
  /// **'Provide shade for sensitive crops'**
  String get deepProvideshadeforsensitivecropsd08e02;

  /// No description provided for @deepAvoidmiddayfieldworkb0d8f1.
  ///
  /// In en, this message translates to:
  /// **'Avoid midday field work'**
  String get deepAvoidmiddayfieldworkb0d8f1;

  /// No description provided for @deepCoversensitivecropsovernight8dd96e.
  ///
  /// In en, this message translates to:
  /// **'Cover sensitive crops overnight'**
  String get deepCoversensitivecropsovernight8dd96e;

  /// No description provided for @deepDelayplantingiffrostrisk041784.
  ///
  /// In en, this message translates to:
  /// **'Delay planting if frost risk'**
  String get deepDelayplantingiffrostrisk041784;

  /// No description provided for @deepProtectfloweringplants575191.
  ///
  /// In en, this message translates to:
  /// **'Protect flowering plants'**
  String get deepProtectfloweringplants575191;

  /// No description provided for @deepHarvestmaturecropsearlyda6fe8.
  ///
  /// In en, this message translates to:
  /// **'Harvest mature crops early'**
  String get deepHarvestmaturecropsearlyda6fe8;

  /// No description provided for @deepStaketallplants748978.
  ///
  /// In en, this message translates to:
  /// **'Stake tall plants'**
  String get deepStaketallplants748978;

  /// No description provided for @deepDelaysprayingoperations1dc309.
  ///
  /// In en, this message translates to:
  /// **'Delay spraying operations'**
  String get deepDelaysprayingoperations1dc309;

  /// No description provided for @deepSecureloosematerialsd948a0.
  ///
  /// In en, this message translates to:
  /// **'Secure loose materials'**
  String get deepSecureloosematerialsd948a0;

  /// No description provided for @deepCheckforlodgingrisk9b91b9.
  ///
  /// In en, this message translates to:
  /// **'Check for lodging risk'**
  String get deepCheckforlodgingrisk9b91b9;

  /// No description provided for @deepAtmaturity388599.
  ///
  /// In en, this message translates to:
  /// **'At maturity'**
  String get deepAtmaturity388599;

  /// No description provided for @deepWhencropreachesfullmaturity14557a.
  ///
  /// In en, this message translates to:
  /// **'When crop reaches full maturity'**
  String get deepWhencropreachesfullmaturity14557a;

  /// No description provided for @deepWeatherconditionsbbd40f.
  ///
  /// In en, this message translates to:
  /// **'Weather conditions'**
  String get deepWeatherconditionsbbd40f;

  /// No description provided for @deepSoilquality0a880e.
  ///
  /// In en, this message translates to:
  /// **'Soil quality'**
  String get deepSoilquality0a880e;

  /// No description provided for @deepPestmanagement91da85.
  ///
  /// In en, this message translates to:
  /// **'Pest management'**
  String get deepPestmanagement91da85;

  /// No description provided for @deepMonitorweatherforecastsfceb2f.
  ///
  /// In en, this message translates to:
  /// **'Monitor weather forecasts'**
  String get deepMonitorweatherforecastsfceb2f;

  /// No description provided for @deepApplyfertilizerasschedulede49b7e.
  ///
  /// In en, this message translates to:
  /// **'Apply fertilizer as scheduled'**
  String get deepApplyfertilizerasschedulede49b7e;

  /// No description provided for @deepCheckforpestsregularly051618.
  ///
  /// In en, this message translates to:
  /// **'Check for pests regularly'**
  String get deepCheckforpestsregularly051618;

  /// No description provided for @deepStagevalued7ed12.
  ///
  /// In en, this message translates to:
  /// **'Stage {value0}'**
  String deepStagevalued7ed12(String value0);

  /// No description provided for @deepDevelopmentstagebfcaac.
  ///
  /// In en, this message translates to:
  /// **'Development Stage'**
  String get deepDevelopmentstagebfcaac;

  /// No description provided for @deepTestsoilphlevelsbeforeplantingfe8e27.
  ///
  /// In en, this message translates to:
  /// **'Test soil pH levels before planting'**
  String get deepTestsoilphlevelsbeforeplantingfe8e27;

  /// No description provided for @deepRemoveweedsanddebrisfromthe836298.
  ///
  /// In en, this message translates to:
  /// **'Remove weeds and debris from the field'**
  String get deepRemoveweedsanddebrisfromthe836298;

  /// No description provided for @deepAddorganiccomposttoimprovesoil1e6f0a.
  ///
  /// In en, this message translates to:
  /// **'Add organic compost to improve soil fertility'**
  String get deepAddorganiccomposttoimprovesoil1e6f0a;

  /// No description provided for @deepEnsureproperdrainageinthefieldea0b7c.
  ///
  /// In en, this message translates to:
  /// **'Ensure proper drainage in the field'**
  String get deepEnsureproperdrainageinthefieldea0b7c;

  /// No description provided for @deepPlantseedsattherecommendeddepthfb11c9.
  ///
  /// In en, this message translates to:
  /// **'Plant seeds at the recommended depth'**
  String get deepPlantseedsattherecommendeddepthfb11c9;

  /// No description provided for @deepMaintainproperspacingbetweenplantsfd43b1.
  ///
  /// In en, this message translates to:
  /// **'Maintain proper spacing between plants'**
  String get deepMaintainproperspacingbetweenplantsfd43b1;

  /// No description provided for @deepWaterimmediatelyafterplantingbfb2f9.
  ///
  /// In en, this message translates to:
  /// **'Water immediately after planting'**
  String get deepWaterimmediatelyafterplantingbfb2f9;

  /// No description provided for @deepConsiderweatherconditionsbeforeplantingf597c3.
  ///
  /// In en, this message translates to:
  /// **'Consider weather conditions before planting'**
  String get deepConsiderweatherconditionsbeforeplantingf597c3;

  /// No description provided for @deepMonitorplanthealthregularly5bd5d1.
  ///
  /// In en, this message translates to:
  /// **'Monitor plant health regularly'**
  String get deepMonitorplanthealthregularly5bd5d1;

  /// No description provided for @deepApplyfertilizerasneededed2122.
  ///
  /// In en, this message translates to:
  /// **'Apply fertilizer as needed'**
  String get deepApplyfertilizerasneededed2122;

  /// No description provided for @deepWatchforpestinfestations9778d8.
  ///
  /// In en, this message translates to:
  /// **'Watch for pest infestations'**
  String get deepWatchforpestinfestations9778d8;

  /// No description provided for @deepEnsureadequatewatersupply074860.
  ///
  /// In en, this message translates to:
  /// **'Ensure adequate water supply'**
  String get deepEnsureadequatewatersupply074860;

  /// No description provided for @deepAvoidexcessivenitrogenduringflowering3fad48.
  ///
  /// In en, this message translates to:
  /// **'Avoid excessive nitrogen during flowering'**
  String get deepAvoidexcessivenitrogenduringflowering3fad48;

  /// No description provided for @deepEnsurepollinationisoccurring34e428.
  ///
  /// In en, this message translates to:
  /// **'Ensure pollination is occurring'**
  String get deepEnsurepollinationisoccurring34e428;

  /// No description provided for @deepProtectflowersfromharshweatherea5d42.
  ///
  /// In en, this message translates to:
  /// **'Protect flowers from harsh weather'**
  String get deepProtectflowersfromharshweatherea5d42;

  /// No description provided for @deepMonitorforflowereatingpests6c136b.
  ///
  /// In en, this message translates to:
  /// **'Monitor for flower-eating pests'**
  String get deepMonitorforflowereatingpests6c136b;

  /// No description provided for @deepHarvestattherightmaturitystage6d5e5f.
  ///
  /// In en, this message translates to:
  /// **'Harvest at the right maturity stage'**
  String get deepHarvestattherightmaturitystage6d5e5f;

  /// No description provided for @deepUseproperharvestingtechniques2a58b0.
  ///
  /// In en, this message translates to:
  /// **'Use proper harvesting techniques'**
  String get deepUseproperharvestingtechniques2a58b0;

  /// No description provided for @deepHandleproducecarefullytoavoiddamagebcf26f.
  ///
  /// In en, this message translates to:
  /// **'Handle produce carefully to avoid damage'**
  String get deepHandleproducecarefullytoavoiddamagebcf26f;

  /// No description provided for @deepStoreharvestedcropsproperly2cc58a.
  ///
  /// In en, this message translates to:
  /// **'Store harvested crops properly'**
  String get deepStoreharvestedcropsproperly2cc58a;

  /// No description provided for @deepMonitoryourcropsregularly473f4d.
  ///
  /// In en, this message translates to:
  /// **'Monitor your crops regularly'**
  String get deepMonitoryourcropsregularly473f4d;

  /// No description provided for @deepKeepthefieldfreeofweeds6c3727.
  ///
  /// In en, this message translates to:
  /// **'Keep the field free of weeds'**
  String get deepKeepthefieldfreeofweeds6c3727;

  /// No description provided for @deepEnsureproperirrigation001e34.
  ///
  /// In en, this message translates to:
  /// **'Ensure proper irrigation'**
  String get deepEnsureproperirrigation001e34;

  /// No description provided for @deepCheckforsignsofdiseaseor13b513.
  ///
  /// In en, this message translates to:
  /// **'Check for signs of disease or pests'**
  String get deepCheckforsignsofdiseaseor13b513;

  /// No description provided for @deepUnknownbuyer6d5146.
  ///
  /// In en, this message translates to:
  /// **'Unknown buyer'**
  String get deepUnknownbuyer6d5146;

  /// No description provided for @deepAm164499.
  ///
  /// In en, this message translates to:
  /// **'8:00 AM'**
  String get deepAm164499;

  /// No description provided for @deepGreenplanprivacypolicylastupdateddecembere8c356.
  ///
  /// In en, this message translates to:
  /// **'GreenPlan Privacy Policy\n\nLast updated: December 2024\n\n1. Information We Collect\n- Profile information (name, phone number)\n- Farm location and characteristics\n- Crop and farming activity data\n- Device information for app functionality\n\n2. How We Use Your Information\n- To provide personalized crop recommendations\n- To improve our AI models and services\n- To enable offline functionality\n- To sync your data across devices\n\n3. Data Storage\n- Your data is stored securely in Firebase\n- Local data is cached for offline access\n- You can delete your data at any time\n\n4. Your Rights\n- Access your personal data\n- Request data deletion\n- Export your data\n- Opt out of analytics\n\n5. Contact Us\nFor privacy concerns, contact: privacy@smartgebere.com\n'**
  String get deepGreenplanprivacypolicylastupdateddecembere8c356;

  /// No description provided for @deepGreenplantermsofservicelastupdatedecb799.
  ///
  /// In en, this message translates to:
  /// **'GreenPlan Terms of Service\n\nLast updated: December 2024\n\n1. Acceptance of Terms\nBy using GreenPlan, you agree to these terms.\n\n2. Use of Service\n- The app provides agricultural guidance only\n- AI recommendations are not guaranteed\n- Consult local experts for critical decisions\n\n3. User Responsibilities\n- Provide accurate farm information\n- Keep your account secure\n- Use the app responsibly\n\n4. Limitations\n- Service provided \"as is\"\n- No warranty of accuracy\n- Not liable for crop losses\n\n5. Modifications\nWe may update these terms at any time.\n\n6. Contact\nQuestions: support@smartgebere.com\n'**
  String get deepGreenplantermsofservicelastupdatedecb799;

  /// No description provided for @deepEnterapositivenumberb85d54.
  ///
  /// In en, this message translates to:
  /// **'Enter a positive number'**
  String get deepEnterapositivenumberb85d54;

  /// No description provided for @deepHarvest2721c7.
  ///
  /// In en, this message translates to:
  /// **'harvest'**
  String get deepHarvest2721c7;

  /// No description provided for @deepExpense3a85e3.
  ///
  /// In en, this message translates to:
  /// **'expense'**
  String get deepExpense3a85e3;

  /// No description provided for @deepLossc9279f.
  ///
  /// In en, this message translates to:
  /// **'loss'**
  String get deepLossc9279f;

  /// No description provided for @deepAdditionalrefillbf93d2.
  ///
  /// In en, this message translates to:
  /// **'additional refill'**
  String get deepAdditionalrefillbf93d2;

  /// No description provided for @deepAdditionalrefillsb4acf3.
  ///
  /// In en, this message translates to:
  /// **'additional refills'**
  String get deepAdditionalrefillsb4acf3;

  /// No description provided for @deepCountbatchc5648c.
  ///
  /// In en, this message translates to:
  /// **'{count} batch'**
  String deepCountbatchc5648c(String count);

  /// No description provided for @deepCountbatchesa4e363.
  ///
  /// In en, this message translates to:
  /// **'{count} batches'**
  String deepCountbatchesa4e363(String count);

  /// No description provided for @deepCountadditionalrefilla3ccba.
  ///
  /// In en, this message translates to:
  /// **'{count} additional refill'**
  String deepCountadditionalrefilla3ccba(String count);

  /// No description provided for @deepCountadditionalrefills45f790.
  ///
  /// In en, this message translates to:
  /// **'{count} additional refills'**
  String deepCountadditionalrefills45f790(String count);

  /// No description provided for @deepGrainee4ddd.
  ///
  /// In en, this message translates to:
  /// **'grain'**
  String get deepGrainee4ddd;

  /// No description provided for @deepVegetablef13a90.
  ///
  /// In en, this message translates to:
  /// **'vegetable'**
  String get deepVegetablef13a90;

  /// No description provided for @deepFruitf053b8.
  ///
  /// In en, this message translates to:
  /// **'fruit'**
  String get deepFruitf053b8;

  /// No description provided for @deepLegumec541c2.
  ///
  /// In en, this message translates to:
  /// **'legume'**
  String get deepLegumec541c2;

  /// No description provided for @deepVeryhigh679720.
  ///
  /// In en, this message translates to:
  /// **'Very High'**
  String get deepVeryhigh679720;

  /// No description provided for @deepVerylow5c660b.
  ///
  /// In en, this message translates to:
  /// **'Very Low'**
  String get deepVerylow5c660b;

  /// No description provided for @deepModerateea8b09.
  ///
  /// In en, this message translates to:
  /// **'Moderate'**
  String get deepModerateea8b09;

  /// No description provided for @deepUnknowncrop9b52e5.
  ///
  /// In en, this message translates to:
  /// **'Unknown Crop'**
  String get deepUnknowncrop9b52e5;

  /// No description provided for @deepSellnow38ef55.
  ///
  /// In en, this message translates to:
  /// **'Sell Now'**
  String get deepSellnow38ef55;

  /// No description provided for @deepHold3bd328.
  ///
  /// In en, this message translates to:
  /// **'Hold'**
  String get deepHold3bd328;

  /// No description provided for @deepWaitforbetterpricea93608.
  ///
  /// In en, this message translates to:
  /// **'Wait for Better Price'**
  String get deepWaitforbetterpricea93608;

  /// No description provided for @deepIrrigationmixcalculatord064c2.
  ///
  /// In en, this message translates to:
  /// **'Irrigation & Mix Calculator'**
  String get deepIrrigationmixcalculatord064c2;

  /// No description provided for @deepFarmrecords1c10f6.
  ///
  /// In en, this message translates to:
  /// **'Farm Records'**
  String get deepFarmrecords1c10f6;

  /// No description provided for @deepTeff4369f3.
  ///
  /// In en, this message translates to:
  /// **'Teff'**
  String get deepTeff4369f3;

  /// No description provided for @deepWheatea3580.
  ///
  /// In en, this message translates to:
  /// **'Wheat'**
  String get deepWheatea3580;

  /// No description provided for @deepBarley1f516a.
  ///
  /// In en, this message translates to:
  /// **'Barley'**
  String get deepBarley1f516a;

  /// No description provided for @deepMaize2bda38.
  ///
  /// In en, this message translates to:
  /// **'Maize'**
  String get deepMaize2bda38;

  /// No description provided for @deepSorghum81857c.
  ///
  /// In en, this message translates to:
  /// **'Sorghum'**
  String get deepSorghum81857c;

  /// No description provided for @deepMillet1bbf03.
  ///
  /// In en, this message translates to:
  /// **'Millet'**
  String get deepMillet1bbf03;

  /// No description provided for @deepCoffeebb4dd4.
  ///
  /// In en, this message translates to:
  /// **'Coffee'**
  String get deepCoffeebb4dd4;

  /// No description provided for @deepSesame4a371f.
  ///
  /// In en, this message translates to:
  /// **'Sesame'**
  String get deepSesame4a371f;

  /// No description provided for @deepFlaxd0178c.
  ///
  /// In en, this message translates to:
  /// **'Flax'**
  String get deepFlaxd0178c;

  /// No description provided for @deepSunflower3a1480.
  ///
  /// In en, this message translates to:
  /// **'Sunflower'**
  String get deepSunflower3a1480;

  /// No description provided for @deepChickpeaa053fa.
  ///
  /// In en, this message translates to:
  /// **'Chickpea'**
  String get deepChickpeaa053fa;

  /// No description provided for @deepLentil70e88a.
  ///
  /// In en, this message translates to:
  /// **'Lentil'**
  String get deepLentil70e88a;

  /// No description provided for @deepPotatocd9830.
  ///
  /// In en, this message translates to:
  /// **'Potato'**
  String get deepPotatocd9830;

  /// No description provided for @deepOnion6c06b2.
  ///
  /// In en, this message translates to:
  /// **'Onion'**
  String get deepOnion6c06b2;

  /// No description provided for @deepCabbage7fd14c.
  ///
  /// In en, this message translates to:
  /// **'Cabbage'**
  String get deepCabbage7fd14c;

  /// No description provided for @deepCarrot617fec.
  ///
  /// In en, this message translates to:
  /// **'Carrot'**
  String get deepCarrot617fec;

  /// No description provided for @deepEnset1c90db.
  ///
  /// In en, this message translates to:
  /// **'Enset'**
  String get deepEnset1c90db;

  /// No description provided for @deepBananafc6fae.
  ///
  /// In en, this message translates to:
  /// **'Banana'**
  String get deepBananafc6fae;

  /// No description provided for @deepMangofbc34d.
  ///
  /// In en, this message translates to:
  /// **'Mango'**
  String get deepMangofbc34d;

  /// No description provided for @deepPapaya3ded9b.
  ///
  /// In en, this message translates to:
  /// **'Papaya'**
  String get deepPapaya3ded9b;

  /// No description provided for @deepAvocadof6706e.
  ///
  /// In en, this message translates to:
  /// **'Avocado'**
  String get deepAvocadof6706e;

  /// No description provided for @deepOrange09fb6a.
  ///
  /// In en, this message translates to:
  /// **'Orange'**
  String get deepOrange09fb6a;

  /// No description provided for @deepChat2ced57.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get deepChat2ced57;

  /// No description provided for @deepCotton6e7f4c.
  ///
  /// In en, this message translates to:
  /// **'Cotton'**
  String get deepCotton6e7f4c;

  /// No description provided for @deepTobacco1ef1d5.
  ///
  /// In en, this message translates to:
  /// **'Tobacco'**
  String get deepTobacco1ef1d5;

  /// No description provided for @deepTractor38c333.
  ///
  /// In en, this message translates to:
  /// **'Tractor'**
  String get deepTractor38c333;

  /// No description provided for @deepThresher6b356b.
  ///
  /// In en, this message translates to:
  /// **'Thresher'**
  String get deepThresher6b356b;

  /// No description provided for @deepSprayerd3281d.
  ///
  /// In en, this message translates to:
  /// **'Sprayer'**
  String get deepSprayerd3281d;

  /// No description provided for @deepPumpe8bd82.
  ///
  /// In en, this message translates to:
  /// **'Pump'**
  String get deepPumpe8bd82;

  /// No description provided for @deepCart446568.
  ///
  /// In en, this message translates to:
  /// **'Cart'**
  String get deepCart446568;

  /// No description provided for @deepWheelbarrow39745e.
  ///
  /// In en, this message translates to:
  /// **'Wheelbarrow'**
  String get deepWheelbarrow39745e;

  /// No description provided for @deepLoame74457.
  ///
  /// In en, this message translates to:
  /// **'Loam'**
  String get deepLoame74457;

  /// No description provided for @deepClaye00d56.
  ///
  /// In en, this message translates to:
  /// **'Clay'**
  String get deepClaye00d56;

  /// No description provided for @deepSandyeb3a29.
  ///
  /// In en, this message translates to:
  /// **'Sandy'**
  String get deepSandyeb3a29;

  /// No description provided for @deepSilte0e7a2.
  ///
  /// In en, this message translates to:
  /// **'Silt'**
  String get deepSilte0e7a2;

  /// No description provided for @deepAndosol4696c9.
  ///
  /// In en, this message translates to:
  /// **'Andosol'**
  String get deepAndosol4696c9;

  /// No description provided for @deepGoodfc1931.
  ///
  /// In en, this message translates to:
  /// **'good'**
  String get deepGoodfc1931;

  /// No description provided for @deepExcellent8065c9.
  ///
  /// In en, this message translates to:
  /// **'excellent'**
  String get deepExcellent8065c9;

  /// No description provided for @deepAverage93a801.
  ///
  /// In en, this message translates to:
  /// **'average'**
  String get deepAverage93a801;

  /// No description provided for @deepBelowaverage6164c0.
  ///
  /// In en, this message translates to:
  /// **'below_average'**
  String get deepBelowaverage6164c0;

  /// No description provided for @deepPoweredbygreenhousegreenhouseaiis1bf92c.
  ///
  /// In en, this message translates to:
  /// **'Powered by Greenhouse. Greenhouse AI is the assistant for GreenPlan.'**
  String get deepPoweredbygreenhousegreenhouseaiis1bf92c;

  /// No description provided for @deepHellohowcanihelpwitha3822e.
  ///
  /// In en, this message translates to:
  /// **'Hello! How can I help with your greenhouse or crops today?'**
  String get deepHellohowcanihelpwitha3822e;

  /// No description provided for @deepSavependingcloudconfirmation2dc122.
  ///
  /// In en, this message translates to:
  /// **'Save pending cloud confirmation'**
  String get deepSavependingcloudconfirmation2dc122;

  /// No description provided for @deepReceivablesd300af.
  ///
  /// In en, this message translates to:
  /// **'receivables'**
  String get deepReceivablesd300af;

  /// No description provided for @deepPending0a7b38.
  ///
  /// In en, this message translates to:
  /// **'PENDING'**
  String get deepPending0a7b38;

  /// No description provided for @deepCosts24964e.
  ///
  /// In en, this message translates to:
  /// **'COSTS'**
  String get deepCosts24964e;

  /// No description provided for @deepCreditb33b53.
  ///
  /// In en, this message translates to:
  /// **'CREDIT'**
  String get deepCreditb33b53;

  /// No description provided for @deepOverdue12070c.
  ///
  /// In en, this message translates to:
  /// **'OVERDUE'**
  String get deepOverdue12070c;

  /// No description provided for @deepDraft6a38e7.
  ///
  /// In en, this message translates to:
  /// **'DRAFT'**
  String get deepDraft6a38e7;

  /// No description provided for @deepPartial0cd38b.
  ///
  /// In en, this message translates to:
  /// **'PARTIAL'**
  String get deepPartial0cd38b;

  /// No description provided for @deepWvalue60f695.
  ///
  /// In en, this message translates to:
  /// **'W{value0}'**
  String deepWvalue60f695(String value0);

  /// No description provided for @deepMonf61d4e.
  ///
  /// In en, this message translates to:
  /// **'MON'**
  String get deepMonf61d4e;

  /// No description provided for @deepTueb206a7.
  ///
  /// In en, this message translates to:
  /// **'TUE'**
  String get deepTueb206a7;

  /// No description provided for @deepWed6c4b87.
  ///
  /// In en, this message translates to:
  /// **'WED'**
  String get deepWed6c4b87;

  /// No description provided for @deepThu2c1631.
  ///
  /// In en, this message translates to:
  /// **'THU'**
  String get deepThu2c1631;

  /// No description provided for @deepFri4a31b5.
  ///
  /// In en, this message translates to:
  /// **'FRI'**
  String get deepFri4a31b5;

  /// No description provided for @deepSatd20602.
  ///
  /// In en, this message translates to:
  /// **'SAT'**
  String get deepSatd20602;

  /// No description provided for @deepSun392a0d.
  ///
  /// In en, this message translates to:
  /// **'SUN'**
  String get deepSun392a0d;

  /// No description provided for @deepHighd77d0b.
  ///
  /// In en, this message translates to:
  /// **'HIGH'**
  String get deepHighd77d0b;

  /// No description provided for @deepMediumf68525.
  ///
  /// In en, this message translates to:
  /// **'MEDIUM'**
  String get deepMediumf68525;

  /// No description provided for @deepLowd8b967.
  ///
  /// In en, this message translates to:
  /// **'LOW'**
  String get deepLowd8b967;

  /// No description provided for @deepMainlyclear58dd6d.
  ///
  /// In en, this message translates to:
  /// **'Mainly Clear'**
  String get deepMainlyclear58dd6d;

  /// No description provided for @deepPartlycloudyc525a4.
  ///
  /// In en, this message translates to:
  /// **'Partly Cloudy'**
  String get deepPartlycloudyc525a4;

  /// No description provided for @deepDrizzle74f0cd.
  ///
  /// In en, this message translates to:
  /// **'Drizzle'**
  String get deepDrizzle74f0cd;

  /// No description provided for @deepFreezingdrizzle358904.
  ///
  /// In en, this message translates to:
  /// **'Freezing Drizzle'**
  String get deepFreezingdrizzle358904;

  /// No description provided for @deepFreezingrain801394.
  ///
  /// In en, this message translates to:
  /// **'Freezing Rain'**
  String get deepFreezingrain801394;

  /// No description provided for @deepSnow9c8238.
  ///
  /// In en, this message translates to:
  /// **'Snow'**
  String get deepSnow9c8238;

  /// No description provided for @deepRainshowerse9960b.
  ///
  /// In en, this message translates to:
  /// **'Rain Showers'**
  String get deepRainshowerse9960b;

  /// No description provided for @deepSnowshowersac861a.
  ///
  /// In en, this message translates to:
  /// **'Snow Showers'**
  String get deepSnowshowersac861a;

  /// No description provided for @deepThunderstorm320002.
  ///
  /// In en, this message translates to:
  /// **'Thunderstorm'**
  String get deepThunderstorm320002;
}

class _GeneratedAppLocalizationsDelegate
    extends LocalizationsDelegate<GeneratedAppLocalizations> {
  const _GeneratedAppLocalizationsDelegate();

  @override
  Future<GeneratedAppLocalizations> load(Locale locale) {
    return SynchronousFuture<GeneratedAppLocalizations>(
        lookupGeneratedAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['am', 'en', 'om', 'si', 'ta'].contains(locale.languageCode);

  @override
  bool shouldReload(_GeneratedAppLocalizationsDelegate old) => false;
}

GeneratedAppLocalizations lookupGeneratedAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'am':
      return GeneratedAppLocalizationsAm();
    case 'en':
      return GeneratedAppLocalizationsEn();
    case 'om':
      return GeneratedAppLocalizationsOm();
    case 'si':
      return GeneratedAppLocalizationsSi();
    case 'ta':
      return GeneratedAppLocalizationsTa();
  }

  throw FlutterError(
      'GeneratedAppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
