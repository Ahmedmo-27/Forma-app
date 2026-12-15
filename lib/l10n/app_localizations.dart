import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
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
/// import 'l10n/app_localizations.dart';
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
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @platformTagline.
  ///
  /// In en, this message translates to:
  /// **'Gym & Fitness Management Platform'**
  String get platformTagline;

  /// No description provided for @memberSignIn.
  ///
  /// In en, this message translates to:
  /// **'Member sign in'**
  String get memberSignIn;

  /// No description provided for @signInHint.
  ///
  /// In en, this message translates to:
  /// **'Use the username and password your gym sent you on WhatsApp.'**
  String get signInHint;

  /// No description provided for @usernameLabel.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get usernameLabel;

  /// No description provided for @usernameRequired.
  ///
  /// In en, this message translates to:
  /// **'Username is required'**
  String get usernameRequired;

  /// No description provided for @usernameFormat.
  ///
  /// In en, this message translates to:
  /// **'Use the username from your WhatsApp message, like gym.1024 or gym.g512'**
  String get usernameFormat;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @passwordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get passwordHint;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @passwordRequired.
  ///
  /// In en, this message translates to:
  /// **'Password is required'**
  String get passwordRequired;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signIn;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot your password? Ask the gym reception to send a new one.'**
  String get forgotPassword;

  /// No description provided for @copyright.
  ///
  /// In en, this message translates to:
  /// **'© {year} Forma. All rights reserved.'**
  String copyright(int year);

  /// No description provided for @wrongCredentials.
  ///
  /// In en, this message translates to:
  /// **'Wrong username or password'**
  String get wrongCredentials;

  /// No description provided for @tabHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get tabHome;

  /// No description provided for @tabWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get tabWelcome;

  /// No description provided for @tabPackages.
  ///
  /// In en, this message translates to:
  /// **'Packages'**
  String get tabPackages;

  /// No description provided for @tabCheckIns.
  ///
  /// In en, this message translates to:
  /// **'Check-ins'**
  String get tabCheckIns;

  /// No description provided for @tabAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get tabAccount;

  /// No description provided for @greeting.
  ///
  /// In en, this message translates to:
  /// **'Hi, {name}'**
  String greeting(String name);

  /// No description provided for @membershipOnHold.
  ///
  /// In en, this message translates to:
  /// **'Your membership is on hold. Please talk to reception.'**
  String get membershipOnHold;

  /// No description provided for @suspendedUntil.
  ///
  /// In en, this message translates to:
  /// **'Suspended until {date}.'**
  String suspendedUntil(String date);

  /// No description provided for @frozenUntil.
  ///
  /// In en, this message translates to:
  /// **'Membership frozen until {date}.'**
  String frozenUntil(String date);

  /// No description provided for @frozen.
  ///
  /// In en, this message translates to:
  /// **'Membership frozen.'**
  String get frozen;

  /// No description provided for @showAtReception.
  ///
  /// In en, this message translates to:
  /// **'Show this at reception'**
  String get showAtReception;

  /// No description provided for @noMemberIdYet.
  ///
  /// In en, this message translates to:
  /// **'No member ID yet'**
  String get noMemberIdYet;

  /// No description provided for @memberNumber.
  ///
  /// In en, this message translates to:
  /// **'Member #{code}'**
  String memberNumber(String code);

  /// No description provided for @noActivePackage.
  ///
  /// In en, this message translates to:
  /// **'No active package. Ask reception about memberships.'**
  String get noActivePackage;

  /// No description provided for @sessionsLeftOf.
  ///
  /// In en, this message translates to:
  /// **'{left} of {total} sessions left'**
  String sessionsLeftOf(int left, int total);

  /// No description provided for @startsOn.
  ///
  /// In en, this message translates to:
  /// **'Starts {date}'**
  String startsOn(String date);

  /// No description provided for @endsOnDaysLeft.
  ///
  /// In en, this message translates to:
  /// **'Ends {date} · {days, plural, =0{last day} =1{1 day left} other{{days} days left}}'**
  String endsOnDaysLeft(String date, int days);

  /// No description provided for @personalTraining.
  ///
  /// In en, this message translates to:
  /// **'Personal training'**
  String get personalTraining;

  /// No description provided for @expiresOn.
  ///
  /// In en, this message translates to:
  /// **'Expires {date}'**
  String expiresOn(String date);

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @guestWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to {gym}'**
  String guestWelcomeTitle(String gym);

  /// No description provided for @guestBadge.
  ///
  /// In en, this message translates to:
  /// **'Guest account'**
  String get guestBadge;

  /// No description provided for @guestWelcomeBody.
  ///
  /// In en, this message translates to:
  /// **'You are registered with the gym as a guest. Visit reception to choose a package and become a member.'**
  String get guestWelcomeBody;

  /// No description provided for @messageGymWhatsapp.
  ///
  /// In en, this message translates to:
  /// **'Message the gym on WhatsApp'**
  String get messageGymWhatsapp;

  /// No description provided for @noPackages.
  ///
  /// In en, this message translates to:
  /// **'No packages yet.'**
  String get noPackages;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// No description provided for @end.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get end;

  /// No description provided for @sessions.
  ///
  /// In en, this message translates to:
  /// **'Sessions'**
  String get sessions;

  /// No description provided for @sessionsUsedLeft.
  ///
  /// In en, this message translates to:
  /// **'{used} used · {left} left'**
  String sessionsUsedLeft(int used, int left);

  /// No description provided for @sessionCredits.
  ///
  /// In en, this message translates to:
  /// **'Session credits'**
  String get sessionCredits;

  /// No description provided for @countOfTotal.
  ///
  /// In en, this message translates to:
  /// **'{count} of {total}'**
  String countOfTotal(int count, int total);

  /// No description provided for @freezeAllowance.
  ///
  /// In en, this message translates to:
  /// **'Freeze allowance'**
  String get freezeAllowance;

  /// No description provided for @daysCount.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{1 day} other{{days} days}}'**
  String daysCount(int days);

  /// No description provided for @invitations.
  ///
  /// In en, this message translates to:
  /// **'Invitations'**
  String get invitations;

  /// No description provided for @noCheckIns.
  ///
  /// In en, this message translates to:
  /// **'No check-ins yet.'**
  String get noCheckIns;

  /// No description provided for @checkInSession.
  ///
  /// In en, this message translates to:
  /// **'Session'**
  String get checkInSession;

  /// No description provided for @checkInGym.
  ///
  /// In en, this message translates to:
  /// **'Gym visit'**
  String get checkInGym;

  /// No description provided for @memberIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Member ID'**
  String get memberIdLabel;

  /// No description provided for @guestIdLabel.
  ///
  /// In en, this message translates to:
  /// **'System ID'**
  String get guestIdLabel;

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phone;

  /// No description provided for @birthdate.
  ///
  /// In en, this message translates to:
  /// **'Birthdate'**
  String get birthdate;

  /// No description provided for @branch.
  ///
  /// In en, this message translates to:
  /// **'Branch'**
  String get branch;

  /// No description provided for @coach.
  ///
  /// In en, this message translates to:
  /// **'Coach'**
  String get coach;

  /// No description provided for @changePassword.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get changePassword;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @poweredBy.
  ///
  /// In en, this message translates to:
  /// **'Powered by Forma'**
  String get poweredBy;

  /// No description provided for @signOutQuestion.
  ///
  /// In en, this message translates to:
  /// **'Sign out?'**
  String get signOutQuestion;

  /// No description provided for @signOutBody.
  ///
  /// In en, this message translates to:
  /// **'You will need your username and password to sign in again.'**
  String get signOutBody;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languagePhone.
  ///
  /// In en, this message translates to:
  /// **'Phone language'**
  String get languagePhone;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageArabic.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get languageArabic;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @appearancePhone.
  ///
  /// In en, this message translates to:
  /// **'Same as phone'**
  String get appearancePhone;

  /// No description provided for @appearanceLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get appearanceLight;

  /// No description provided for @appearanceDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get appearanceDark;

  /// No description provided for @useAtLeast8.
  ///
  /// In en, this message translates to:
  /// **'Use at least 8 characters'**
  String get useAtLeast8;

  /// No description provided for @useLetterAndNumber.
  ///
  /// In en, this message translates to:
  /// **'Use at least one letter and one number'**
  String get useLetterAndNumber;

  /// No description provided for @differentPassword.
  ///
  /// In en, this message translates to:
  /// **'Choose a password different from the current one'**
  String get differentPassword;

  /// No description provided for @passwordChanged.
  ///
  /// In en, this message translates to:
  /// **'Password changed'**
  String get passwordChanged;

  /// No description provided for @welcomeChoosePassword.
  ///
  /// In en, this message translates to:
  /// **'Welcome! Choose your own password to replace the one your gym sent you.'**
  String get welcomeChoosePassword;

  /// No description provided for @currentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get currentPassword;

  /// No description provided for @currentPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Current password is required'**
  String get currentPasswordRequired;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPassword;

  /// No description provided for @newPasswordHelper.
  ///
  /// In en, this message translates to:
  /// **'8+ characters, a letter and a number'**
  String get newPasswordHelper;

  /// No description provided for @confirmNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm new password'**
  String get confirmNewPassword;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get passwordsDoNotMatch;

  /// No description provided for @savePassword.
  ///
  /// In en, this message translates to:
  /// **'Save password'**
  String get savePassword;

  /// No description provided for @statusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get statusActive;

  /// No description provided for @statusUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get statusUpcoming;

  /// No description provided for @statusExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get statusExpired;

  /// No description provided for @statusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get statusCompleted;

  /// No description provided for @statusUsedUp.
  ///
  /// In en, this message translates to:
  /// **'Used up'**
  String get statusUsedUp;

  /// No description provided for @statusClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get statusClosed;

  /// No description provided for @statusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get statusCancelled;

  /// No description provided for @statusRefunded.
  ///
  /// In en, this message translates to:
  /// **'Refunded'**
  String get statusRefunded;

  /// No description provided for @statusTransferred.
  ///
  /// In en, this message translates to:
  /// **'Transferred'**
  String get statusTransferred;

  /// No description provided for @tabShop.
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get tabShop;

  /// No description provided for @tabSchedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get tabSchedule;

  /// No description provided for @tabActivity.
  ///
  /// In en, this message translates to:
  /// **'My activity'**
  String get tabActivity;

  /// No description provided for @visitReception.
  ///
  /// In en, this message translates to:
  /// **'To subscribe or book, visit reception.'**
  String get visitReception;

  /// No description provided for @priceEgp.
  ///
  /// In en, this message translates to:
  /// **'{amount} EGP'**
  String priceEgp(String amount);

  /// No description provided for @durationMonths.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 month} other{{count} months}}'**
  String durationMonths(int count);

  /// No description provided for @gymVisits.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 gym visit} other{{count} gym visits}}'**
  String gymVisits(int count);

  /// No description provided for @unlimitedGym.
  ///
  /// In en, this message translates to:
  /// **'Unlimited gym access'**
  String get unlimitedGym;

  /// No description provided for @allClasses.
  ///
  /// In en, this message translates to:
  /// **'All classes'**
  String get allClasses;

  /// No description provided for @classesList.
  ///
  /// In en, this message translates to:
  /// **'Classes: {names}'**
  String classesList(String names);

  /// No description provided for @classCredits.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 class credit} other{{count} class credits}}'**
  String classCredits(int count);

  /// No description provided for @freePtSessions.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 free PT session} other{{count} free PT sessions}}'**
  String freePtSessions(int count);

  /// No description provided for @freezeUpTo.
  ///
  /// In en, this message translates to:
  /// **'Freeze up to {count} days'**
  String freezeUpTo(int count);

  /// No description provided for @guestInvitations.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 guest invitation} other{{count} guest invitations}}'**
  String guestInvitations(int count);

  /// No description provided for @sharedBy.
  ///
  /// In en, this message translates to:
  /// **'Shared by {count} people'**
  String sharedBy(int count);

  /// No description provided for @giftFreezeDays.
  ///
  /// In en, this message translates to:
  /// **'Gift: {count} extra freeze days'**
  String giftFreezeDays(int count);

  /// No description provided for @giftInvitations.
  ///
  /// In en, this message translates to:
  /// **'Gift: {count} extra invitations'**
  String giftInvitations(int count);

  /// No description provided for @giftPtSessions.
  ///
  /// In en, this message translates to:
  /// **'Gift: {count} PT sessions'**
  String giftPtSessions(int count);

  /// No description provided for @giftClassCredits.
  ///
  /// In en, this message translates to:
  /// **'Gift: {count} class credits'**
  String giftClassCredits(int count);

  /// No description provided for @giftItem.
  ///
  /// In en, this message translates to:
  /// **'Gift: {name}'**
  String giftItem(String name);

  /// No description provided for @branchesList.
  ///
  /// In en, this message translates to:
  /// **'Branches: {names}'**
  String branchesList(String names);

  /// No description provided for @dropInsTitle.
  ///
  /// In en, this message translates to:
  /// **'Drop-ins'**
  String get dropInsTitle;

  /// No description provided for @dropInsHint.
  ///
  /// In en, this message translates to:
  /// **'Pay for one visit, no membership needed.'**
  String get dropInsHint;

  /// No description provided for @gymDayPass.
  ///
  /// In en, this message translates to:
  /// **'Gym day pass'**
  String get gymDayPass;

  /// No description provided for @gymDayPassBranch.
  ///
  /// In en, this message translates to:
  /// **'Gym day pass · {branch}'**
  String gymDayPassBranch(String branch);

  /// No description provided for @catalogLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the gym\'s offers. Pull to try again.'**
  String get catalogLoadFailed;

  /// No description provided for @noPackagesYet.
  ///
  /// In en, this message translates to:
  /// **'No packages to show yet.'**
  String get noPackagesYet;

  /// No description provided for @youreIn.
  ///
  /// In en, this message translates to:
  /// **'You\'re in'**
  String get youreIn;

  /// No description provided for @seatsLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 seat left} other{{count} seats left}}'**
  String seatsLeft(int count);

  /// No description provided for @classFull.
  ///
  /// In en, this message translates to:
  /// **'Full'**
  String get classFull;

  /// No description provided for @joinWaitlist.
  ///
  /// In en, this message translates to:
  /// **'Join waitlist'**
  String get joinWaitlist;

  /// No description provided for @leaveWaitlist.
  ///
  /// In en, this message translates to:
  /// **'Leave waitlist'**
  String get leaveWaitlist;

  /// No description provided for @waitlistPosition.
  ///
  /// In en, this message translates to:
  /// **'#{position} on waitlist'**
  String waitlistPosition(int position);

  /// No description provided for @waitlistWaiting.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 waiting} other{{count} waiting}}'**
  String waitlistWaiting(int count);

  /// No description provided for @claimSpot.
  ///
  /// In en, this message translates to:
  /// **'Claim spot'**
  String get claimSpot;

  /// No description provided for @spotHeldFor.
  ///
  /// In en, this message translates to:
  /// **'Held for you · {time}'**
  String spotHeldFor(String time);

  /// No description provided for @waitlistJoinTitle.
  ///
  /// In en, this message translates to:
  /// **'Join the waitlist?'**
  String get waitlistJoinTitle;

  /// No description provided for @waitlistJoinBody.
  ///
  /// In en, this message translates to:
  /// **'If a spot opens, we hold it for you for a short time and send you a notification. Claim it in the app before the hold ends. The waitlist closes an hour before the class.'**
  String get waitlistJoinBody;

  /// No description provided for @waitlistJoined.
  ///
  /// In en, this message translates to:
  /// **'You\'re on the waitlist'**
  String get waitlistJoined;

  /// No description provided for @waitlistLeft.
  ///
  /// In en, this message translates to:
  /// **'You left the waitlist'**
  String get waitlistLeft;

  /// No description provided for @waitlistLeaveConfirm.
  ///
  /// In en, this message translates to:
  /// **'Leave the waitlist?'**
  String get waitlistLeaveConfirm;

  /// No description provided for @waitlistLeaveHeldBody.
  ///
  /// In en, this message translates to:
  /// **'The spot held for you goes to the next person in line.'**
  String get waitlistLeaveHeldBody;

  /// No description provided for @spotClaimed.
  ///
  /// In en, this message translates to:
  /// **'Spot claimed. You\'re booked.'**
  String get spotClaimed;

  /// No description provided for @dropInPrice.
  ///
  /// In en, this message translates to:
  /// **'Drop-in {amount} EGP'**
  String dropInPrice(String amount);

  /// No description provided for @scheduleLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the class schedule. Pull to try again.'**
  String get scheduleLoadFailed;

  /// No description provided for @noClassesNextDays.
  ///
  /// In en, this message translates to:
  /// **'No classes in the next {count} days.'**
  String noClassesNextDays(int count);

  /// No description provided for @allBranches.
  ///
  /// In en, this message translates to:
  /// **'All branches'**
  String get allBranches;

  /// No description provided for @bookClass.
  ///
  /// In en, this message translates to:
  /// **'Book'**
  String get bookClass;

  /// No description provided for @bookDropIn.
  ///
  /// In en, this message translates to:
  /// **'Book · pay at the gym'**
  String get bookDropIn;

  /// No description provided for @bookingConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Book this class?'**
  String get bookingConfirmTitle;

  /// No description provided for @bookingIncluded.
  ///
  /// In en, this message translates to:
  /// **'Included in your package. Show your check-in code when you arrive.'**
  String get bookingIncluded;

  /// No description provided for @bookingDropInBody.
  ///
  /// In en, this message translates to:
  /// **'This class is not in your package. Pay {amount} EGP at reception when you arrive.'**
  String bookingDropInBody(String amount);

  /// No description provided for @bookingDropInBodyNoPrice.
  ///
  /// In en, this message translates to:
  /// **'This class is not in your package. Pay at reception when you arrive.'**
  String get bookingDropInBodyNoPrice;

  /// No description provided for @confirmBooking.
  ///
  /// In en, this message translates to:
  /// **'Book it'**
  String get confirmBooking;

  /// No description provided for @bookingDone.
  ///
  /// In en, this message translates to:
  /// **'You\'re booked. See you there!'**
  String get bookingDone;

  /// No description provided for @cancelBooking.
  ///
  /// In en, this message translates to:
  /// **'Cancel booking'**
  String get cancelBooking;

  /// No description provided for @cancelBookingConfirm.
  ///
  /// In en, this message translates to:
  /// **'Cancel your place in this class?'**
  String get cancelBookingConfirm;

  /// No description provided for @bookingCancelled.
  ///
  /// In en, this message translates to:
  /// **'Booking cancelled.'**
  String get bookingCancelled;

  /// No description provided for @cancelUntil.
  ///
  /// In en, this message translates to:
  /// **'You can cancel up to {hours} hours before the class.'**
  String cancelUntil(int hours);

  /// No description provided for @keepIt.
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get keepIt;

  /// No description provided for @bookedLabel.
  ///
  /// In en, this message translates to:
  /// **'Booked'**
  String get bookedLabel;

  /// No description provided for @bookedPayAtGym.
  ///
  /// In en, this message translates to:
  /// **'Booked · pay at the gym'**
  String get bookedPayAtGym;

  /// No description provided for @inYourPackage.
  ///
  /// In en, this message translates to:
  /// **'In your package'**
  String get inYourPackage;

  /// No description provided for @orderPayAtGym.
  ///
  /// In en, this message translates to:
  /// **'Order, pay at the gym'**
  String get orderPayAtGym;

  /// No description provided for @payAtGymHint.
  ///
  /// In en, this message translates to:
  /// **'Order here, then pay at reception.'**
  String get payAtGymHint;

  /// No description provided for @orderConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Order {name}?'**
  String orderConfirmTitle(String name);

  /// No description provided for @orderConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Reception will have it ready. Pay {amount} EGP at the gym within {hours} hours.'**
  String orderConfirmBody(String amount, int hours);

  /// No description provided for @orderConfirmBodyNoPrice.
  ///
  /// In en, this message translates to:
  /// **'Reception will have it ready. Pay at the gym within {hours} hours.'**
  String orderConfirmBodyNoPrice(int hours);

  /// No description provided for @placeOrder.
  ///
  /// In en, this message translates to:
  /// **'Place order'**
  String get placeOrder;

  /// No description provided for @orderPlacedTitle.
  ///
  /// In en, this message translates to:
  /// **'Order placed'**
  String get orderPlacedTitle;

  /// No description provided for @orderPlacedBody.
  ///
  /// In en, this message translates to:
  /// **'Show this number at reception to pay:'**
  String get orderPlacedBody;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @tabBookings.
  ///
  /// In en, this message translates to:
  /// **'Bookings'**
  String get tabBookings;

  /// No description provided for @tabOrders.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get tabOrders;

  /// No description provided for @tabRequests.
  ///
  /// In en, this message translates to:
  /// **'Requests'**
  String get tabRequests;

  /// No description provided for @upcomingLabel.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get upcomingLabel;

  /// No description provided for @pastLabel.
  ///
  /// In en, this message translates to:
  /// **'Past'**
  String get pastLabel;

  /// No description provided for @noBookings.
  ///
  /// In en, this message translates to:
  /// **'No bookings yet. Book a class from the schedule.'**
  String get noBookings;

  /// No description provided for @noOrders.
  ///
  /// In en, this message translates to:
  /// **'No orders yet.'**
  String get noOrders;

  /// No description provided for @loadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load this. Pull to try again.'**
  String get loadFailed;

  /// No description provided for @bookingAttended.
  ///
  /// In en, this message translates to:
  /// **'Attended'**
  String get bookingAttended;

  /// No description provided for @bookingCancelledStatus.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get bookingCancelledStatus;

  /// No description provided for @bookingMissed.
  ///
  /// In en, this message translates to:
  /// **'Missed'**
  String get bookingMissed;

  /// No description provided for @orderStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Pay at reception'**
  String get orderStatusPending;

  /// No description provided for @orderStatusDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get orderStatusDone;

  /// No description provided for @orderStatusExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get orderStatusExpired;

  /// No description provided for @orderStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get orderStatusCancelled;

  /// No description provided for @orderHeldUntil.
  ///
  /// In en, this message translates to:
  /// **'Held until {when}'**
  String orderHeldUntil(String when);

  /// No description provided for @orderNumber.
  ///
  /// In en, this message translates to:
  /// **'Order {number}'**
  String orderNumber(String number);

  /// No description provided for @classDropIn.
  ///
  /// In en, this message translates to:
  /// **'Class drop-in · {name}'**
  String classDropIn(String name);

  /// No description provided for @cancelOrder.
  ///
  /// In en, this message translates to:
  /// **'Cancel order'**
  String get cancelOrder;

  /// No description provided for @cancelOrderConfirm.
  ///
  /// In en, this message translates to:
  /// **'Cancel this order?'**
  String get cancelOrderConfirm;

  /// No description provided for @orderCancelled.
  ///
  /// In en, this message translates to:
  /// **'Order cancelled.'**
  String get orderCancelled;

  /// No description provided for @askFreeze.
  ///
  /// In en, this message translates to:
  /// **'Ask for a freeze'**
  String get askFreeze;

  /// No description provided for @askPt.
  ///
  /// In en, this message translates to:
  /// **'Ask for a PT session'**
  String get askPt;

  /// No description provided for @freezeDaysLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No freeze days left} =1{1 freeze day left} other{{count} freeze days left}}'**
  String freezeDaysLeft(int count);

  /// No description provided for @needPackageToFreeze.
  ///
  /// In en, this message translates to:
  /// **'You need an active package to ask for a freeze.'**
  String get needPackageToFreeze;

  /// No description provided for @freezeStartLabel.
  ///
  /// In en, this message translates to:
  /// **'Start date'**
  String get freezeStartLabel;

  /// No description provided for @freezeDaysLabel.
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get freezeDaysLabel;

  /// No description provided for @noteOptional.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get noteOptional;

  /// No description provided for @sendRequest.
  ///
  /// In en, this message translates to:
  /// **'Send request'**
  String get sendRequest;

  /// No description provided for @ptPreferredTime.
  ///
  /// In en, this message translates to:
  /// **'When suits you?'**
  String get ptPreferredTime;

  /// No description provided for @ptPreferredHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. weekday evenings'**
  String get ptPreferredHint;

  /// No description provided for @ptDetailsRequired.
  ///
  /// In en, this message translates to:
  /// **'Tell the gym when suits you.'**
  String get ptDetailsRequired;

  /// No description provided for @requestSent.
  ///
  /// In en, this message translates to:
  /// **'Request sent. The gym will answer here.'**
  String get requestSent;

  /// No description provided for @requestFreezeTitle.
  ///
  /// In en, this message translates to:
  /// **'Freeze {days} days from {date}'**
  String requestFreezeTitle(int days, String date);

  /// No description provided for @requestPtTitle.
  ///
  /// In en, this message translates to:
  /// **'PT session'**
  String get requestPtTitle;

  /// No description provided for @requestPending.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get requestPending;

  /// No description provided for @requestApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get requestApproved;

  /// No description provided for @requestDeclined.
  ///
  /// In en, this message translates to:
  /// **'Declined'**
  String get requestDeclined;

  /// No description provided for @requestCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get requestCancelled;

  /// No description provided for @gymReply.
  ///
  /// In en, this message translates to:
  /// **'Gym: {note}'**
  String gymReply(String note);

  /// No description provided for @cancelRequest.
  ///
  /// In en, this message translates to:
  /// **'Cancel request'**
  String get cancelRequest;

  /// No description provided for @noRequests.
  ///
  /// In en, this message translates to:
  /// **'No requests yet.'**
  String get noRequests;

  /// No description provided for @requestWaiting.
  ///
  /// In en, this message translates to:
  /// **'You already have a request like this waiting.'**
  String get requestWaiting;

  /// No description provided for @errSlotFull.
  ///
  /// In en, this message translates to:
  /// **'This class is full.'**
  String get errSlotFull;

  /// No description provided for @errAlreadyBooked.
  ///
  /// In en, this message translates to:
  /// **'You\'re already on this class.'**
  String get errAlreadyBooked;

  /// No description provided for @errBookingLimit.
  ///
  /// In en, this message translates to:
  /// **'You can hold up to {count} upcoming bookings.'**
  String errBookingLimit(int count);

  /// No description provided for @errNotCovered.
  ///
  /// In en, this message translates to:
  /// **'Your package doesn\'t include this class. Please ask reception.'**
  String get errNotCovered;

  /// No description provided for @errTooLateToCancel.
  ///
  /// In en, this message translates to:
  /// **'It\'s too late to cancel in the app. Please contact the gym.'**
  String get errTooLateToCancel;

  /// No description provided for @errSlotStarted.
  ///
  /// In en, this message translates to:
  /// **'This class has already started.'**
  String get errSlotStarted;

  /// No description provided for @errOutsideWindow.
  ///
  /// In en, this message translates to:
  /// **'You can book up to {count} days ahead.'**
  String errOutsideWindow(int count);

  /// No description provided for @errOrderOpen.
  ///
  /// In en, this message translates to:
  /// **'You already have a package order in progress. Finish or cancel it first.'**
  String get errOrderOpen;

  /// No description provided for @errPackageGone.
  ///
  /// In en, this message translates to:
  /// **'This package is no longer offered.'**
  String get errPackageGone;

  /// No description provided for @errFreezeLimit.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have enough freeze days left.'**
  String get errFreezeLimit;

  /// No description provided for @errAccountOnHold.
  ///
  /// In en, this message translates to:
  /// **'Your account is on hold. Please ask reception.'**
  String get errAccountOnHold;

  /// No description provided for @errNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'This is not available at your gym right now.'**
  String get errNotAvailable;

  /// No description provided for @payByInstapay.
  ///
  /// In en, this message translates to:
  /// **'Pay by InstaPay'**
  String get payByInstapay;

  /// No description provided for @buyWithInstapay.
  ///
  /// In en, this message translates to:
  /// **'Buy with InstaPay'**
  String get buyWithInstapay;

  /// No description provided for @buyPackage.
  ///
  /// In en, this message translates to:
  /// **'Buy'**
  String get buyPackage;

  /// No description provided for @payInstapayHint.
  ///
  /// In en, this message translates to:
  /// **'Buy here and pay by InstaPay.'**
  String get payInstapayHint;

  /// No description provided for @payBothHint.
  ///
  /// In en, this message translates to:
  /// **'Buy here, then pay at reception or by InstaPay.'**
  String get payBothHint;

  /// No description provided for @choosePaymentTitle.
  ///
  /// In en, this message translates to:
  /// **'How do you want to pay?'**
  String get choosePaymentTitle;

  /// No description provided for @payAtGymOption.
  ///
  /// In en, this message translates to:
  /// **'Pay at the gym'**
  String get payAtGymOption;

  /// No description provided for @payAtGymOptionHint.
  ///
  /// In en, this message translates to:
  /// **'Reception holds it for {hours} hours.'**
  String payAtGymOptionHint(int hours);

  /// No description provided for @payInstapayOptionHint.
  ///
  /// In en, this message translates to:
  /// **'Transfer now and send the screenshot here.'**
  String get payInstapayOptionHint;

  /// No description provided for @instapayConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'You\'ll transfer {amount} EGP by InstaPay, then send the screenshot within {hours} hours.'**
  String instapayConfirmBody(String amount, int hours);

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @instapayAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount to transfer'**
  String get instapayAmount;

  /// No description provided for @instapayReference.
  ///
  /// In en, this message translates to:
  /// **'Reference'**
  String get instapayReference;

  /// No description provided for @instapayReferenceHint.
  ///
  /// In en, this message translates to:
  /// **'Write this in the transfer note so the gym can find your payment.'**
  String get instapayReferenceHint;

  /// No description provided for @instapaySendTo.
  ///
  /// In en, this message translates to:
  /// **'Send to'**
  String get instapaySendTo;

  /// No description provided for @instapayAddress.
  ///
  /// In en, this message translates to:
  /// **'InstaPay address'**
  String get instapayAddress;

  /// No description provided for @instapayMobile.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get instapayMobile;

  /// No description provided for @instapayAccountName.
  ///
  /// In en, this message translates to:
  /// **'Account name'**
  String get instapayAccountName;

  /// No description provided for @openInstapay.
  ///
  /// In en, this message translates to:
  /// **'Open InstaPay'**
  String get openInstapay;

  /// No description provided for @copyLabel.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copyLabel;

  /// No description provided for @copiedLabel.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get copiedLabel;

  /// No description provided for @instapaySteps.
  ///
  /// In en, this message translates to:
  /// **'Transfer the exact amount, take a screenshot of the confirmation, then send it here.'**
  String get instapaySteps;

  /// No description provided for @sendScreenshot.
  ///
  /// In en, this message translates to:
  /// **'Send screenshot'**
  String get sendScreenshot;

  /// No description provided for @sendNewScreenshot.
  ///
  /// In en, this message translates to:
  /// **'Send a new screenshot'**
  String get sendNewScreenshot;

  /// No description provided for @sendingScreenshot.
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get sendingScreenshot;

  /// No description provided for @proofDueBy.
  ///
  /// In en, this message translates to:
  /// **'Send the screenshot by {when}'**
  String proofDueBy(String when);

  /// No description provided for @proofRejected.
  ///
  /// In en, this message translates to:
  /// **'The gym could not accept your screenshot: {reason}'**
  String proofRejected(String reason);

  /// No description provided for @proofSent.
  ///
  /// In en, this message translates to:
  /// **'Screenshot sent. The gym is checking your payment.'**
  String get proofSent;

  /// No description provided for @paymentConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Payment confirmed. Reception is adding your package.'**
  String get paymentConfirmed;

  /// No description provided for @orderClosedNote.
  ///
  /// In en, this message translates to:
  /// **'This order is closed.'**
  String get orderClosedNote;

  /// No description provided for @orderStatusSendProof.
  ///
  /// In en, this message translates to:
  /// **'Send screenshot'**
  String get orderStatusSendProof;

  /// No description provided for @orderStatusChecking.
  ///
  /// In en, this message translates to:
  /// **'Being checked'**
  String get orderStatusChecking;

  /// No description provided for @orderStatusPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get orderStatusPaid;

  /// No description provided for @viewPayment.
  ///
  /// In en, this message translates to:
  /// **'Payment details'**
  String get viewPayment;

  /// No description provided for @errProofLimit.
  ///
  /// In en, this message translates to:
  /// **'Please contact the gym about this payment.'**
  String get errProofLimit;

  /// No description provided for @errProofClosed.
  ///
  /// In en, this message translates to:
  /// **'This order can no longer take a screenshot.'**
  String get errProofClosed;

  /// No description provided for @errImageUnreadable.
  ///
  /// In en, this message translates to:
  /// **'Could not open that image. Try another screenshot.'**
  String get errImageUnreadable;

  /// No description provided for @payByCard.
  ///
  /// In en, this message translates to:
  /// **'Pay by card'**
  String get payByCard;

  /// No description provided for @payByCardOption.
  ///
  /// In en, this message translates to:
  /// **'Pay by card now'**
  String get payByCardOption;

  /// No description provided for @payByCardOptionHint.
  ///
  /// In en, this message translates to:
  /// **'On the gym\'s secure payment page. Done in a minute.'**
  String get payByCardOptionHint;

  /// No description provided for @payManyHint.
  ///
  /// In en, this message translates to:
  /// **'Buy here: pay by card, or choose another way.'**
  String get payManyHint;

  /// No description provided for @payCardHint.
  ///
  /// In en, this message translates to:
  /// **'Buy here and pay by card.'**
  String get payCardHint;

  /// No description provided for @buyWithCard.
  ///
  /// In en, this message translates to:
  /// **'Buy with card'**
  String get buyWithCard;

  /// No description provided for @cardChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking your payment…'**
  String get cardChecking;

  /// No description provided for @cardDeclined.
  ///
  /// In en, this message translates to:
  /// **'The payment did not go through: {reason}'**
  String cardDeclined(String reason);

  /// No description provided for @cardPackageHint.
  ///
  /// In en, this message translates to:
  /// **'Your package is added as soon as the payment goes through.'**
  String get cardPackageHint;

  /// No description provided for @cardClassHint.
  ///
  /// In en, this message translates to:
  /// **'Your place is confirmed as soon as the payment goes through.'**
  String get cardClassHint;

  /// No description provided for @cardHeldUntil.
  ///
  /// In en, this message translates to:
  /// **'Pay by {when} to keep this order.'**
  String cardHeldUntil(String when);

  /// No description provided for @payAmountByCard.
  ///
  /// In en, this message translates to:
  /// **'Pay {amount} EGP by card'**
  String payAmountByCard(String amount);

  /// No description provided for @orderNotPayable.
  ///
  /// In en, this message translates to:
  /// **'This order can no longer be paid here.'**
  String get orderNotPayable;

  /// No description provided for @cardSecureNote.
  ///
  /// In en, this message translates to:
  /// **'Your card details go to the gym\'s payment provider, never to this app.'**
  String get cardSecureNote;

  /// No description provided for @cardPaidTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment received'**
  String get cardPaidTitle;

  /// No description provided for @cardPaidNeedsGym.
  ///
  /// In en, this message translates to:
  /// **'Payment received. The gym will finish adding your package. You do not need to pay again.'**
  String get cardPaidNeedsGym;

  /// No description provided for @cardPaidPackage.
  ///
  /// In en, this message translates to:
  /// **'Your package has been added.'**
  String get cardPaidPackage;

  /// No description provided for @cardPaidClass.
  ///
  /// In en, this message translates to:
  /// **'Your place in the class is booked.'**
  String get cardPaidClass;

  /// No description provided for @cardPaidFinishing.
  ///
  /// In en, this message translates to:
  /// **'The gym is finishing your order.'**
  String get cardPaidFinishing;

  /// No description provided for @cardFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment not completed'**
  String get cardFailedTitle;

  /// No description provided for @cardPendingTitle.
  ///
  /// In en, this message translates to:
  /// **'Still waiting for the bank'**
  String get cardPendingTitle;

  /// No description provided for @cardPendingBody.
  ///
  /// In en, this message translates to:
  /// **'If you paid, your order updates in a minute. Check My orders.'**
  String get cardPendingBody;

  /// No description provided for @cardClosedTitle.
  ///
  /// In en, this message translates to:
  /// **'Order closed'**
  String get cardClosedTitle;

  /// No description provided for @cardEnding.
  ///
  /// In en, this message translates to:
  /// **'Card ending {last4}'**
  String cardEnding(String last4);

  /// No description provided for @bookingPayByCard.
  ///
  /// In en, this message translates to:
  /// **'Pay to confirm'**
  String get bookingPayByCard;

  /// No description provided for @bookedPaid.
  ///
  /// In en, this message translates to:
  /// **'Booked · paid'**
  String get bookedPaid;

  /// No description provided for @paidClassCancelHint.
  ///
  /// In en, this message translates to:
  /// **'Paid by card. To cancel, contact the gym.'**
  String get paidClassCancelHint;

  /// No description provided for @payNow.
  ///
  /// In en, this message translates to:
  /// **'Pay now'**
  String get payNow;

  /// No description provided for @orderStatusPayByCard.
  ///
  /// In en, this message translates to:
  /// **'Waiting for card payment'**
  String get orderStatusPayByCard;

  /// No description provided for @orderStatusPaidCard.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get orderStatusPaidCard;

  /// No description provided for @orderStatusRefunded.
  ///
  /// In en, this message translates to:
  /// **'Refunded'**
  String get orderStatusRefunded;

  /// No description provided for @bookingDropInCardBody.
  ///
  /// In en, this message translates to:
  /// **'This class is not in your package. Pay {amount} EGP by card now to book your place.'**
  String bookingDropInCardBody(String amount);

  /// No description provided for @continueToPayment.
  ///
  /// In en, this message translates to:
  /// **'Continue to payment'**
  String get continueToPayment;

  /// No description provided for @errPaidBooking.
  ///
  /// In en, this message translates to:
  /// **'You paid for this class. Please contact the gym to cancel it.'**
  String get errPaidBooking;

  /// No description provided for @errPaymentPage.
  ///
  /// In en, this message translates to:
  /// **'The payment page could not open. Try again in a moment.'**
  String get errPaymentPage;

  /// No description provided for @statSessionsLeft.
  ///
  /// In en, this message translates to:
  /// **'Sessions left'**
  String get statSessionsLeft;

  /// No description provided for @statDaysLeft.
  ///
  /// In en, this message translates to:
  /// **'Days left'**
  String get statDaysLeft;

  /// No description provided for @endsOn.
  ///
  /// In en, this message translates to:
  /// **'Ends {date}'**
  String endsOn(String date);

  /// No description provided for @nextClass.
  ///
  /// In en, this message translates to:
  /// **'Next class'**
  String get nextClass;

  /// No description provided for @minutesShort.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String minutesShort(int minutes);

  /// No description provided for @qrFullScreen.
  ///
  /// In en, this message translates to:
  /// **'Show the QR code full screen'**
  String get qrFullScreen;

  /// No description provided for @homeLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load your membership.'**
  String get homeLoadFailed;

  /// No description provided for @currencyEgp.
  ///
  /// In en, this message translates to:
  /// **'EGP'**
  String get currencyEgp;

  /// No description provided for @packageOverline.
  ///
  /// In en, this message translates to:
  /// **'Package'**
  String get packageOverline;

  /// No description provided for @whatsIncluded.
  ///
  /// In en, this message translates to:
  /// **'What\'s included'**
  String get whatsIncluded;

  /// No description provided for @howToPay.
  ///
  /// In en, this message translates to:
  /// **'How to pay'**
  String get howToPay;

  /// No description provided for @giftLabel.
  ///
  /// In en, this message translates to:
  /// **'Gift'**
  String get giftLabel;

  /// No description provided for @packageDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get packageDetails;

  /// No description provided for @moreCount.
  ///
  /// In en, this message translates to:
  /// **'+{count} more'**
  String moreCount(int count);

  /// No description provided for @noClassesThisDay.
  ///
  /// In en, this message translates to:
  /// **'No classes on this day.'**
  String get noClassesThisDay;

  /// No description provided for @stepPlaced.
  ///
  /// In en, this message translates to:
  /// **'Placed'**
  String get stepPlaced;

  /// No description provided for @stepPay.
  ///
  /// In en, this message translates to:
  /// **'Pay'**
  String get stepPay;

  /// No description provided for @stepGymChecks.
  ///
  /// In en, this message translates to:
  /// **'Gym checks'**
  String get stepGymChecks;

  /// No description provided for @uploadScreenshotHint.
  ///
  /// In en, this message translates to:
  /// **'Pick the transfer receipt from your photos.'**
  String get uploadScreenshotHint;

  /// No description provided for @accountProfile.
  ///
  /// In en, this message translates to:
  /// **'Your details'**
  String get accountProfile;

  /// No description provided for @accountSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get accountSettings;

  /// No description provided for @guestWelcomeBodyShop.
  ///
  /// In en, this message translates to:
  /// **'You are registered with the gym as a guest. Pick a package to become a member.'**
  String get guestWelcomeBodyShop;

  /// No description provided for @guestBrowsePackages.
  ///
  /// In en, this message translates to:
  /// **'Browse packages'**
  String get guestBrowsePackages;

  /// No description provided for @guestOtherWays.
  ///
  /// In en, this message translates to:
  /// **'Other ways to join'**
  String get guestOtherWays;

  /// No description provided for @guestVisitReception.
  ///
  /// In en, this message translates to:
  /// **'Visit reception'**
  String get guestVisitReception;

  /// No description provided for @guestVisitReceptionHint.
  ///
  /// In en, this message translates to:
  /// **'The team can help you choose a package.'**
  String get guestVisitReceptionHint;

  /// No description provided for @guestSeeSchedule.
  ///
  /// In en, this message translates to:
  /// **'See the class schedule'**
  String get guestSeeSchedule;

  /// No description provided for @guestHowToJoin.
  ///
  /// In en, this message translates to:
  /// **'How to join'**
  String get guestHowToJoin;

  /// No description provided for @shopCategoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Browse by category'**
  String get shopCategoriesTitle;

  /// No description provided for @shopAllPackages.
  ///
  /// In en, this message translates to:
  /// **'All packages'**
  String get shopAllPackages;

  /// No description provided for @shopOtherCategory.
  ///
  /// In en, this message translates to:
  /// **'Other packages'**
  String get shopOtherCategory;

  /// No description provided for @shopPackagesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 package} other{{count} packages}}'**
  String shopPackagesCount(int count);

  /// No description provided for @shopFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get shopFrom;

  /// No description provided for @shopSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search packages'**
  String get shopSearchHint;

  /// No description provided for @shopNoMatches.
  ///
  /// In en, this message translates to:
  /// **'No packages match your search.'**
  String get shopNoMatches;

  /// No description provided for @shopLoadMoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load more packages.'**
  String get shopLoadMoreFailed;

  /// No description provided for @shopShowingCount.
  ///
  /// In en, this message translates to:
  /// **'Showing {shown} of {total}'**
  String shopShowingCount(int shown, int total);

  /// No description provided for @coachingTab.
  ///
  /// In en, this message translates to:
  /// **'Coaching'**
  String get coachingTab;

  /// No description provided for @coachingToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get coachingToday;

  /// No description provided for @coachingMyPlan.
  ///
  /// In en, this message translates to:
  /// **'My plan'**
  String get coachingMyPlan;

  /// No description provided for @myProgress.
  ///
  /// In en, this message translates to:
  /// **'InBody'**
  String get myProgress;

  /// No description provided for @coachingWorkout.
  ///
  /// In en, this message translates to:
  /// **'Workout'**
  String get coachingWorkout;

  /// No description provided for @coachingMeals.
  ///
  /// In en, this message translates to:
  /// **'Meals'**
  String get coachingMeals;

  /// No description provided for @coachingRestDay.
  ///
  /// In en, this message translates to:
  /// **'Rest day'**
  String get coachingRestDay;

  /// No description provided for @coachingRestDayHint.
  ///
  /// In en, this message translates to:
  /// **'No workout is scheduled for this day. Rest, or pick a day to train.'**
  String get coachingRestDayHint;

  /// No description provided for @coachingPickDay.
  ///
  /// In en, this message translates to:
  /// **'Train anyway'**
  String get coachingPickDay;

  /// No description provided for @coachingNoPlan.
  ///
  /// In en, this message translates to:
  /// **'Your coach hasn\'t shared a plan with you yet.'**
  String get coachingNoPlan;

  /// No description provided for @coachingPlanHidden.
  ///
  /// In en, this message translates to:
  /// **'Your coach has paused this plan for now.'**
  String get coachingPlanHidden;

  /// No description provided for @coachingPtExpired.
  ///
  /// In en, this message translates to:
  /// **'Your PT period ended, so your plan is paused. Renew at reception to carry on.'**
  String get coachingPtExpired;

  /// No description provided for @coachingSetsDone.
  ///
  /// In en, this message translates to:
  /// **'Sets done'**
  String get coachingSetsDone;

  /// No description provided for @coachingMealsDone.
  ///
  /// In en, this message translates to:
  /// **'Meals done'**
  String get coachingMealsDone;

  /// No description provided for @coachingSetLabel.
  ///
  /// In en, this message translates to:
  /// **'Set {n}'**
  String coachingSetLabel(int n);

  /// No description provided for @coachingWarmup.
  ///
  /// In en, this message translates to:
  /// **'Warm-up'**
  String get coachingWarmup;

  /// No description provided for @coachingReps.
  ///
  /// In en, this message translates to:
  /// **'Reps'**
  String get coachingReps;

  /// No description provided for @coachingKg.
  ///
  /// In en, this message translates to:
  /// **'kg'**
  String get coachingKg;

  /// No description provided for @coachingRestSeconds.
  ///
  /// In en, this message translates to:
  /// **'Rest {seconds}s'**
  String coachingRestSeconds(int seconds);

  /// No description provided for @coachingTempo.
  ///
  /// In en, this message translates to:
  /// **'Tempo {tempo}'**
  String coachingTempo(String tempo);

  /// No description provided for @coachingRestTimer.
  ///
  /// In en, this message translates to:
  /// **'Rest'**
  String get coachingRestTimer;

  /// No description provided for @coachingSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get coachingSkip;

  /// No description provided for @coachingWorkoutDone.
  ///
  /// In en, this message translates to:
  /// **'Workout complete. Well done!'**
  String get coachingWorkoutDone;

  /// No description provided for @coachingMarkSet.
  ///
  /// In en, this message translates to:
  /// **'Set {n} done'**
  String coachingMarkSet(int n);

  /// No description provided for @coachingKcal.
  ///
  /// In en, this message translates to:
  /// **'kcal'**
  String get coachingKcal;

  /// No description provided for @coachingProtein.
  ///
  /// In en, this message translates to:
  /// **'Protein'**
  String get coachingProtein;

  /// No description provided for @coachingCarbs.
  ///
  /// In en, this message translates to:
  /// **'Carbs'**
  String get coachingCarbs;

  /// No description provided for @coachingFat.
  ///
  /// In en, this message translates to:
  /// **'Fat'**
  String get coachingFat;

  /// No description provided for @coachingAteMeal.
  ///
  /// In en, this message translates to:
  /// **'Ate this meal'**
  String get coachingAteMeal;

  /// No description provided for @coachingOr.
  ///
  /// In en, this message translates to:
  /// **'or {name}'**
  String coachingOr(String name);

  /// No description provided for @coachingSavedOffline.
  ///
  /// In en, this message translates to:
  /// **'Saved on your phone. It will sync when you\'re back online.'**
  String get coachingSavedOffline;

  /// No description provided for @coachingOfflineData.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. Showing what\'s saved on your phone.'**
  String get coachingOfflineData;

  /// No description provided for @coachingPlanUpdated.
  ///
  /// In en, this message translates to:
  /// **'Your coach updated your plan. Loading the new one.'**
  String get coachingPlanUpdated;

  /// No description provided for @coachingTooOld.
  ///
  /// In en, this message translates to:
  /// **'Ticks can only be changed for the last 7 days.'**
  String get coachingTooOld;

  /// No description provided for @coachingWorkoutPlan.
  ///
  /// In en, this message translates to:
  /// **'Workout plan'**
  String get coachingWorkoutPlan;

  /// No description provided for @coachingMealPlan.
  ///
  /// In en, this message translates to:
  /// **'Meal plan'**
  String get coachingMealPlan;

  /// No description provided for @coachingDailyTargets.
  ///
  /// In en, this message translates to:
  /// **'Daily targets'**
  String get coachingDailyTargets;

  /// No description provided for @coachingAnyDay.
  ///
  /// In en, this message translates to:
  /// **'Any day'**
  String get coachingAnyDay;

  /// No description provided for @coachingPreviousDay.
  ///
  /// In en, this message translates to:
  /// **'Previous day'**
  String get coachingPreviousDay;

  /// No description provided for @coachingNextDay.
  ///
  /// In en, this message translates to:
  /// **'Next day'**
  String get coachingNextDay;

  /// No description provided for @coachingBackToToday.
  ///
  /// In en, this message translates to:
  /// **'Back to today'**
  String get coachingBackToToday;

  /// No description provided for @coachingStreak.
  ///
  /// In en, this message translates to:
  /// **'Day streak'**
  String get coachingStreak;

  /// No description provided for @coachingActiveDays.
  ///
  /// In en, this message translates to:
  /// **'Active days'**
  String get coachingActiveDays;

  /// No description provided for @coachingLast30Days.
  ///
  /// In en, this message translates to:
  /// **'Last 30 days'**
  String get coachingLast30Days;

  /// No description provided for @coachingMeasurements.
  ///
  /// In en, this message translates to:
  /// **'Measurements'**
  String get coachingMeasurements;

  /// No description provided for @coachingAddMeasurement.
  ///
  /// In en, this message translates to:
  /// **'Add measurement'**
  String get coachingAddMeasurement;

  /// No description provided for @coachingNoMeasurements.
  ///
  /// In en, this message translates to:
  /// **'No measurements yet. Add your weight or an InBody result.'**
  String get coachingNoMeasurements;

  /// No description provided for @coachingWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get coachingWeight;

  /// No description provided for @coachingBodyFat.
  ///
  /// In en, this message translates to:
  /// **'Body fat'**
  String get coachingBodyFat;

  /// No description provided for @coachingMuscle.
  ///
  /// In en, this message translates to:
  /// **'Muscle'**
  String get coachingMuscle;

  /// No description provided for @coachingWeightKgLabel.
  ///
  /// In en, this message translates to:
  /// **'Weight (kg)'**
  String get coachingWeightKgLabel;

  /// No description provided for @coachingMuscleKgLabel.
  ///
  /// In en, this message translates to:
  /// **'Skeletal muscle mass (kg)'**
  String get coachingMuscleKgLabel;

  /// No description provided for @coachingFatMassKgLabel.
  ///
  /// In en, this message translates to:
  /// **'Body fat mass (kg)'**
  String get coachingFatMassKgLabel;

  /// No description provided for @coachingBodyFatPctLabel.
  ///
  /// In en, this message translates to:
  /// **'Body fat (%)'**
  String get coachingBodyFatPctLabel;

  /// No description provided for @coachingBmiLabel.
  ///
  /// In en, this message translates to:
  /// **'BMI'**
  String get coachingBmiLabel;

  /// No description provided for @coachingVisceralLabel.
  ///
  /// In en, this message translates to:
  /// **'Visceral fat level'**
  String get coachingVisceralLabel;

  /// No description provided for @coachingBmrLabel.
  ///
  /// In en, this message translates to:
  /// **'BMR (kcal)'**
  String get coachingBmrLabel;

  /// No description provided for @coachingWaterLabel.
  ///
  /// In en, this message translates to:
  /// **'Body water (L)'**
  String get coachingWaterLabel;

  /// No description provided for @coachingInbodyScoreLabel.
  ///
  /// In en, this message translates to:
  /// **'InBody score'**
  String get coachingInbodyScoreLabel;

  /// No description provided for @coachingNotesLabel.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get coachingNotesLabel;

  /// No description provided for @coachingMeasuredOn.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get coachingMeasuredOn;

  /// No description provided for @coachingMoreFields.
  ///
  /// In en, this message translates to:
  /// **'More InBody results'**
  String get coachingMoreFields;

  /// No description provided for @coachingWeightRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your weight'**
  String get coachingWeightRequired;

  /// No description provided for @coachingNumberRange.
  ///
  /// In en, this message translates to:
  /// **'Enter a number from {min} to {max}'**
  String coachingNumberRange(String min, String max);

  /// No description provided for @coachingSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get coachingSave;

  /// No description provided for @coachingMeasurementSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved. Your coach can see it now.'**
  String get coachingMeasurementSaved;

  /// No description provided for @coachingDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get coachingDelete;

  /// No description provided for @coachingDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this entry?'**
  String get coachingDeleteTitle;

  /// No description provided for @coachingDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'Entries you added can be deleted for 24 hours.'**
  String get coachingDeleteBody;

  /// No description provided for @coachingDeleted.
  ///
  /// In en, this message translates to:
  /// **'Entry deleted'**
  String get coachingDeleted;

  /// No description provided for @coachingAddedByGym.
  ///
  /// In en, this message translates to:
  /// **'Added by your gym'**
  String get coachingAddedByGym;

  /// No description provided for @coachingCoachComment.
  ///
  /// In en, this message translates to:
  /// **'Coach: {comment}'**
  String coachingCoachComment(String comment);

  /// No description provided for @coachingSinceStart.
  ///
  /// In en, this message translates to:
  /// **'Since your first entry'**
  String get coachingSinceStart;

  /// No description provided for @coachingWeightTrend.
  ///
  /// In en, this message translates to:
  /// **'Weight trend'**
  String get coachingWeightTrend;

  /// No description provided for @coachingHomeCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Today\'s plan'**
  String get coachingHomeCardTitle;

  /// No description provided for @coachingHomeCardBody.
  ///
  /// In en, this message translates to:
  /// **'Your workout and meals from your coach.'**
  String get coachingHomeCardBody;

  /// No description provided for @coachingOpenPlan.
  ///
  /// In en, this message translates to:
  /// **'Open my plan'**
  String get coachingOpenPlan;

  /// No description provided for @coachingExerciseCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 exercise} other{{count} exercises}}'**
  String coachingExerciseCount(int count);

  /// No description provided for @coachingScanTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan your InBody printout'**
  String get coachingScanTitle;

  /// No description provided for @coachingScanBody.
  ///
  /// In en, this message translates to:
  /// **'Take a photo or pick the PDF. We fill in the numbers, then you check them.'**
  String get coachingScanBody;

  /// No description provided for @coachingScanCamera.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get coachingScanCamera;

  /// No description provided for @coachingScanGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose photo'**
  String get coachingScanGallery;

  /// No description provided for @coachingScanPdf.
  ///
  /// In en, this message translates to:
  /// **'Choose PDF'**
  String get coachingScanPdf;

  /// No description provided for @coachingScanAgain.
  ///
  /// In en, this message translates to:
  /// **'Scan again'**
  String get coachingScanAgain;

  /// No description provided for @coachingScanning.
  ///
  /// In en, this message translates to:
  /// **'Reading your printout…'**
  String get coachingScanning;

  /// No description provided for @coachingScanReview.
  ///
  /// In en, this message translates to:
  /// **'Check every number against your printout before saving. The reader can make mistakes.'**
  String get coachingScanReview;

  /// No description provided for @coachingScanReadField.
  ///
  /// In en, this message translates to:
  /// **'Read from your printout. Check it.'**
  String get coachingScanReadField;

  /// No description provided for @coachingScanDroppedField.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read this clearly. Type it from the printout.'**
  String get coachingScanDroppedField;

  /// No description provided for @coachingScanConfirm.
  ///
  /// In en, this message translates to:
  /// **'I checked these numbers against my printout'**
  String get coachingScanConfirm;

  /// No description provided for @coachingScanConfirmRequired.
  ///
  /// In en, this message translates to:
  /// **'Tick the box once you\'ve checked the numbers.'**
  String get coachingScanConfirmRequired;

  /// No description provided for @coachingScanAttachFailed.
  ///
  /// In en, this message translates to:
  /// **'Saved, but the printout couldn\'t be attached.'**
  String get coachingScanAttachFailed;

  /// No description provided for @coachingScanPrintout.
  ///
  /// In en, this message translates to:
  /// **'Your printout'**
  String get coachingScanPrintout;

  /// No description provided for @coachingProteinLabel.
  ///
  /// In en, this message translates to:
  /// **'Protein (kg)'**
  String get coachingProteinLabel;

  /// No description provided for @coachingMineralLabel.
  ///
  /// In en, this message translates to:
  /// **'Minerals (kg)'**
  String get coachingMineralLabel;

  /// No description provided for @coachingScanUnsureField.
  ///
  /// In en, this message translates to:
  /// **'Check this one carefully: it was hard to read.'**
  String get coachingScanUnsureField;

  /// No description provided for @privacyAndData.
  ///
  /// In en, this message translates to:
  /// **'Privacy and data'**
  String get privacyAndData;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyPolicy;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccount;

  /// No description provided for @deleteAccountIntro.
  ///
  /// In en, this message translates to:
  /// **'This deletes your account in the app. You will be signed out on every phone.'**
  String get deleteAccountIntro;

  /// No description provided for @deleteAccountRemoves.
  ///
  /// In en, this message translates to:
  /// **'Removed now: your app login and password, and the phones registered for notifications.'**
  String get deleteAccountRemoves;

  /// No description provided for @deleteAccountGymKeeps.
  ///
  /// In en, this message translates to:
  /// **'Your gym keeps its own records of your membership, subscriptions, payments and attendance. To have those erased, ask your gym.'**
  String get deleteAccountGymKeeps;

  /// No description provided for @deleteAccountComeBack.
  ///
  /// In en, this message translates to:
  /// **'To use the app again later, ask your gym for a new login.'**
  String get deleteAccountComeBack;

  /// No description provided for @deleteAccountPasswordHelper.
  ///
  /// In en, this message translates to:
  /// **'Enter your password to confirm it is you.'**
  String get deleteAccountPasswordHelper;

  /// No description provided for @deleteAccountQuestion.
  ///
  /// In en, this message translates to:
  /// **'Delete your account?'**
  String get deleteAccountQuestion;

  /// No description provided for @deleteAccountConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'You will be signed out and cannot sign in with this username and password again. This cannot be undone.'**
  String get deleteAccountConfirmBody;

  /// No description provided for @accountDeletedNotice.
  ///
  /// In en, this message translates to:
  /// **'Your account was deleted.'**
  String get accountDeletedNotice;

  /// No description provided for @cardChoiceTitle.
  ///
  /// In en, this message translates to:
  /// **'What are you checking in for?'**
  String get cardChoiceTitle;

  /// No description provided for @cardChoiceBody.
  ///
  /// In en, this message translates to:
  /// **'You tapped your card. Choose one.'**
  String get cardChoiceBody;

  /// No description provided for @cardChoiceBodyAt.
  ///
  /// In en, this message translates to:
  /// **'You tapped your card at {branch}. Choose one.'**
  String cardChoiceBodyAt(String branch);

  /// No description provided for @cardChoiceClass.
  ///
  /// In en, this message translates to:
  /// **'Booked class'**
  String get cardChoiceClass;

  /// No description provided for @cardChoicePt.
  ///
  /// In en, this message translates to:
  /// **'Personal training session'**
  String get cardChoicePt;

  /// No description provided for @cardChoiceOpenGym.
  ///
  /// In en, this message translates to:
  /// **'Open gym'**
  String get cardChoiceOpenGym;

  /// No description provided for @cardChoiceDone.
  ///
  /// In en, this message translates to:
  /// **'You\'re checked in.'**
  String get cardChoiceDone;

  /// No description provided for @cardChoiceExpired.
  ///
  /// In en, this message translates to:
  /// **'This check-in timed out. Ask the front desk to check you in.'**
  String get cardChoiceExpired;

  /// No description provided for @cardChoiceLater.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get cardChoiceLater;

  /// No description provided for @gymBusynessTitle.
  ///
  /// In en, this message translates to:
  /// **'How busy is the gym'**
  String get gymBusynessTitle;

  /// No description provided for @peakHoursTitle.
  ///
  /// In en, this message translates to:
  /// **'Peak hours'**
  String get peakHoursTitle;

  /// No description provided for @busyQuiet.
  ///
  /// In en, this message translates to:
  /// **'Quiet'**
  String get busyQuiet;

  /// No description provided for @busyModerate.
  ///
  /// In en, this message translates to:
  /// **'Moderate'**
  String get busyModerate;

  /// No description provided for @busyBusy.
  ///
  /// In en, this message translates to:
  /// **'Busy'**
  String get busyBusy;

  /// No description provided for @busyPacked.
  ///
  /// In en, this message translates to:
  /// **'Packed'**
  String get busyPacked;

  /// No description provided for @capacityNow.
  ///
  /// In en, this message translates to:
  /// **'At {percent}% capacity'**
  String capacityNow(int percent);

  /// No description provided for @busyNowHint.
  ///
  /// In en, this message translates to:
  /// **'Right now, based on check-ins'**
  String get busyNowHint;

  /// No description provided for @busyNowWithCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 member in now} other{{count} members in now}}'**
  String busyNowWithCount(int count);

  /// No description provided for @peakNowChip.
  ///
  /// In en, this message translates to:
  /// **'Peak'**
  String get peakNowChip;

  /// No description provided for @peakUntil.
  ///
  /// In en, this message translates to:
  /// **'Peak hours until {time}'**
  String peakUntil(String time);

  /// No description provided for @peakToday.
  ///
  /// In en, this message translates to:
  /// **'Peak today {start} – {end}'**
  String peakToday(String start, String end);

  /// No description provided for @peakOverToday.
  ///
  /// In en, this message translates to:
  /// **'Peak hours are over for today'**
  String get peakOverToday;

  /// No description provided for @noPeakToday.
  ///
  /// In en, this message translates to:
  /// **'No peak hours today'**
  String get noPeakToday;

  /// No description provided for @chooseBranch.
  ///
  /// In en, this message translates to:
  /// **'Choose branch'**
  String get chooseBranch;

  /// No description provided for @homeOfflineSaved.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. Showing your last saved details — your QR still works at reception.'**
  String get homeOfflineSaved;

  /// No description provided for @homeRefreshFailedSaved.
  ///
  /// In en, this message translates to:
  /// **'Could not refresh your membership. Showing your last saved details.'**
  String get homeRefreshFailedSaved;

  /// No description provided for @coachingMachine.
  ///
  /// In en, this message translates to:
  /// **'Machine'**
  String get coachingMachine;

  /// No description provided for @coachingHowTo.
  ///
  /// In en, this message translates to:
  /// **'How to do it'**
  String get coachingHowTo;

  /// No description provided for @coachingTips.
  ///
  /// In en, this message translates to:
  /// **'Tips'**
  String get coachingTips;

  /// No description provided for @coachingWatchDemo.
  ///
  /// In en, this message translates to:
  /// **'Watch demo'**
  String get coachingWatchDemo;

  /// No description provided for @coachingNoSteps.
  ///
  /// In en, this message translates to:
  /// **'No steps for this exercise yet. Ask your coach.'**
  String get coachingNoSteps;

  /// No description provided for @coachingMuscleName.
  ///
  /// In en, this message translates to:
  /// **'{muscle, select, chest{Chest} upper_back{Upper back} lats{Lats} lower_back{Lower back} traps{Traps} front_delts{Front delts} side_delts{Side delts} rear_delts{Rear delts} biceps{Biceps} triceps{Triceps} forearms{Forearms} abs{Abs} obliques{Obliques} glutes{Glutes} quads{Quads} hamstrings{Hamstrings} adductors{Adductors} abductors{Abductors} calves{Calves} neck{Neck} full_body{Full body} cardio{Cardio} other{{muscle}}}'**
  String coachingMuscleName(String muscle);

  /// No description provided for @coachingMusclesWorked.
  ///
  /// In en, this message translates to:
  /// **'Muscles worked'**
  String get coachingMusclesWorked;

  /// No description provided for @coachingAlsoWorks.
  ///
  /// In en, this message translates to:
  /// **'Also works: {muscles}'**
  String coachingAlsoWorks(String muscles);

  /// No description provided for @classScanButton.
  ///
  /// In en, this message translates to:
  /// **'Scan class QR'**
  String get classScanButton;

  /// No description provided for @classScanTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan class QR'**
  String get classScanTitle;

  /// No description provided for @classScanHint.
  ///
  /// In en, this message translates to:
  /// **'Point your camera at the QR code shown for your class.'**
  String get classScanHint;

  /// No description provided for @classScanCameraFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the camera. Allow camera access in Settings and try again.'**
  String get classScanCameraFailed;

  /// No description provided for @classScanNotClassCode.
  ///
  /// In en, this message translates to:
  /// **'This isn\'t a class check-in code.'**
  String get classScanNotClassCode;

  /// No description provided for @classScanExpired.
  ///
  /// In en, this message translates to:
  /// **'This code has expired. Scan the code on the screen again.'**
  String get classScanExpired;

  /// No description provided for @classScanDone.
  ///
  /// In en, this message translates to:
  /// **'You\'re checked into the class.'**
  String get classScanDone;

  /// No description provided for @classScanDoneCredits.
  ///
  /// In en, this message translates to:
  /// **'You\'re checked into the class · {count} session credits left'**
  String classScanDoneCredits(int count);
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
    'that was used.',
  );
}
