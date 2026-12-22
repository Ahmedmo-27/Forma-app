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

  /// No description provided for @errNoConnection.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the server. Check your connection and try again.'**
  String get errNoConnection;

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

  /// No description provided for @errPhotoAccess.
  ///
  /// In en, this message translates to:
  /// **'Could not open your camera or photos. Allow access in Settings and try again.'**
  String get errPhotoAccess;

  /// No description provided for @uploadTooBig.
  ///
  /// In en, this message translates to:
  /// **'This file is over {mb} MB. Choose a smaller one.'**
  String uploadTooBig(int mb);

  /// No description provided for @uploadHintPhoto.
  ///
  /// In en, this message translates to:
  /// **'JPG or PNG, up to 15 MB'**
  String get uploadHintPhoto;

  /// No description provided for @uploadHintDocument.
  ///
  /// In en, this message translates to:
  /// **'Photo or PDF (up to 40 pages), up to 15 MB'**
  String get uploadHintDocument;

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
  /// **'Already paid. To cancel, contact the gym.'**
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

  /// No description provided for @errAlreadyCheckedIn.
  ///
  /// In en, this message translates to:
  /// **'You are already checked in to this class.'**
  String get errAlreadyCheckedIn;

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
  /// **'Removed now: your app login and password, the phones registered for notifications, and any health data synced from your watch.'**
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

  /// No description provided for @trainingTab.
  ///
  /// In en, this message translates to:
  /// **'My training'**
  String get trainingTab;

  /// No description provided for @trainingHomeHint.
  ///
  /// In en, this message translates to:
  /// **'Log your workouts and follow your progress'**
  String get trainingHomeHint;

  /// No description provided for @trainingLogWorkout.
  ///
  /// In en, this message translates to:
  /// **'Log a workout'**
  String get trainingLogWorkout;

  /// No description provided for @trainingEditWorkout.
  ///
  /// In en, this message translates to:
  /// **'Change workout'**
  String get trainingEditWorkout;

  /// No description provided for @trainingTips.
  ///
  /// In en, this message translates to:
  /// **'For you'**
  String get trainingTips;

  /// No description provided for @trainingRecords.
  ///
  /// In en, this message translates to:
  /// **'Your records'**
  String get trainingRecords;

  /// No description provided for @trainingMyWorkouts.
  ///
  /// In en, this message translates to:
  /// **'My workouts'**
  String get trainingMyWorkouts;

  /// No description provided for @trainingNoWorkouts.
  ///
  /// In en, this message translates to:
  /// **'No workouts yet. Log your first one and we\'ll track your records.'**
  String get trainingNoWorkouts;

  /// No description provided for @coachNoteFromCoach.
  ///
  /// In en, this message translates to:
  /// **'Your coach'**
  String get coachNoteFromCoach;

  /// No description provided for @coachNoteBadge.
  ///
  /// In en, this message translates to:
  /// **'Coach left a note'**
  String get coachNoteBadge;

  /// No description provided for @coachNoteFrom.
  ///
  /// In en, this message translates to:
  /// **'From {coach}'**
  String coachNoteFrom(String coach);

  /// No description provided for @coachMyCoachTab.
  ///
  /// In en, this message translates to:
  /// **'My coach'**
  String get coachMyCoachTab;

  /// No description provided for @coachNotesTitle.
  ///
  /// In en, this message translates to:
  /// **'Notes from your coach'**
  String get coachNotesTitle;

  /// No description provided for @coachNotesEmpty.
  ///
  /// In en, this message translates to:
  /// **'When your coach comments on a workout, the note shows here.'**
  String get coachNotesEmpty;

  /// No description provided for @ptSessionsTitle.
  ///
  /// In en, this message translates to:
  /// **'PT sessions'**
  String get ptSessionsTitle;

  /// No description provided for @ptSessionsLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No sessions left} =1{1 session left} other{{count} sessions left}}. A session is used when you check in at the desk.'**
  String ptSessionsLeft(int count);

  /// No description provided for @ptBook.
  ///
  /// In en, this message translates to:
  /// **'Book'**
  String get ptBook;

  /// No description provided for @ptBookConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Book this time?'**
  String get ptBookConfirmTitle;

  /// No description provided for @ptBookConfirm.
  ///
  /// In en, this message translates to:
  /// **'{when} with your coach. You can cancel in the app up to {hours} hours before.'**
  String ptBookConfirm(String when, int hours);

  /// No description provided for @ptBooked.
  ///
  /// In en, this message translates to:
  /// **'Booked. See you there!'**
  String get ptBooked;

  /// No description provided for @ptCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get ptCancel;

  /// No description provided for @ptCancelled.
  ///
  /// In en, this message translates to:
  /// **'Booking cancelled'**
  String get ptCancelled;

  /// No description provided for @ptCancelUntil.
  ///
  /// In en, this message translates to:
  /// **'You can cancel up to {hours} hours before.'**
  String ptCancelUntil(int hours);

  /// No description provided for @ptCancelAskCoach.
  ///
  /// In en, this message translates to:
  /// **'Too late to cancel in the app. Ask your coach.'**
  String get ptCancelAskCoach;

  /// No description provided for @ptFull.
  ///
  /// In en, this message translates to:
  /// **'Full'**
  String get ptFull;

  /// No description provided for @ptNoTimes.
  ///
  /// In en, this message translates to:
  /// **'Your coach hasn\'t opened times for the coming days yet.'**
  String get ptNoTimes;

  /// No description provided for @ptAllBooked.
  ///
  /// In en, this message translates to:
  /// **'Each booking holds one of your sessions, and they\'re all booked. Use one before booking another.'**
  String get ptAllBooked;

  /// No description provided for @ptBookingNeedsPt.
  ///
  /// In en, this message translates to:
  /// **'Booking times with your coach needs an active PT package.'**
  String get ptBookingNeedsPt;

  /// No description provided for @ptStatusBooked.
  ///
  /// In en, this message translates to:
  /// **'Booked'**
  String get ptStatusBooked;

  /// No description provided for @ptStatusAttended.
  ///
  /// In en, this message translates to:
  /// **'Checked in'**
  String get ptStatusAttended;

  /// No description provided for @ptStatusUsed.
  ///
  /// In en, this message translates to:
  /// **'Counted'**
  String get ptStatusUsed;

  /// No description provided for @ptStatusMissed.
  ///
  /// In en, this message translates to:
  /// **'Missed'**
  String get ptStatusMissed;

  /// No description provided for @formClipsTitle.
  ///
  /// In en, this message translates to:
  /// **'Form clips'**
  String get formClipsTitle;

  /// No description provided for @formClipsSend.
  ///
  /// In en, this message translates to:
  /// **'Send a form clip'**
  String get formClipsSend;

  /// No description provided for @formClipsHint.
  ///
  /// In en, this message translates to:
  /// **'Film a set and your coach will check your form. Each clip is deleted {days} days after you send it.'**
  String formClipsHint(int days);

  /// No description provided for @formClipsHintKept.
  ///
  /// In en, this message translates to:
  /// **'Film a set and your coach will check your form. Clips stay until you delete them.'**
  String get formClipsHintKept;

  /// No description provided for @formClipsSheetHint.
  ///
  /// In en, this message translates to:
  /// **'You need a connection while the clip uploads.'**
  String get formClipsSheetHint;

  /// No description provided for @formClipsExercise.
  ///
  /// In en, this message translates to:
  /// **'Exercise (optional)'**
  String get formClipsExercise;

  /// No description provided for @formClipsNote.
  ///
  /// In en, this message translates to:
  /// **'Question for your coach (optional)'**
  String get formClipsNote;

  /// No description provided for @formClipsRecord.
  ///
  /// In en, this message translates to:
  /// **'Record (up to {seconds} s)'**
  String formClipsRecord(int seconds);

  /// No description provided for @formClipsChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose a video'**
  String get formClipsChoose;

  /// No description provided for @formClipsSending.
  ///
  /// In en, this message translates to:
  /// **'Sending your clip…'**
  String get formClipsSending;

  /// No description provided for @formClipsSent.
  ///
  /// In en, this message translates to:
  /// **'Sent to your coach'**
  String get formClipsSent;

  /// No description provided for @formClipsTooBig.
  ///
  /// In en, this message translates to:
  /// **'This video is over {mb} MB. Record it in 720p at 30 fps (see Camera tips).'**
  String formClipsTooBig(int mb);

  /// No description provided for @formClipsDeletesOn.
  ///
  /// In en, this message translates to:
  /// **'Deleted on {date}'**
  String formClipsDeletesOn(String date);

  /// No description provided for @formClipsWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for your coach'**
  String get formClipsWaiting;

  /// No description provided for @formClipsDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete clip'**
  String get formClipsDelete;

  /// No description provided for @formClipsDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this clip? Your coach won\'t see it anymore.'**
  String get formClipsDeleteConfirm;

  /// No description provided for @formClipsUntitled.
  ///
  /// In en, this message translates to:
  /// **'Form clip'**
  String get formClipsUntitled;

  /// No description provided for @formClipsVideoRemoved.
  ///
  /// In en, this message translates to:
  /// **'Your coach deleted the video. Their note stays here.'**
  String get formClipsVideoRemoved;

  /// No description provided for @formClipsLimits.
  ///
  /// In en, this message translates to:
  /// **'Up to {seconds} seconds and {mb} MB. We shrink it to 720p before sending.'**
  String formClipsLimits(int seconds, int mb);

  /// No description provided for @formClipsTipsTitle.
  ///
  /// In en, this message translates to:
  /// **'Camera tips for a small, clear video'**
  String get formClipsTipsTitle;

  /// No description provided for @formClipsTipsIos.
  ///
  /// In en, this message translates to:
  /// **'Settings → Camera → Record Video → 720p HD at 30 fps.\nSettings → Camera → Formats → Most Compatible (plays on every computer).\nTurn off HDR Video, Cinematic and Action mode. Avoid 4K and 60 fps.'**
  String get formClipsTipsIos;

  /// No description provided for @formClipsTipsAndroid.
  ///
  /// In en, this message translates to:
  /// **'In the camera\'s video settings pick HD 720p (or 1080p) at 30 fps.\nTurn off 4K, 60 fps, HDR and Super steady.'**
  String get formClipsTipsAndroid;

  /// No description provided for @formClipsTipsFraming.
  ///
  /// In en, this message translates to:
  /// **'Film from the side with your whole body in frame, and keep the phone still (lean it on something).'**
  String get formClipsTipsFraming;

  /// No description provided for @formClipsTooLong.
  ///
  /// In en, this message translates to:
  /// **'This video is longer than {seconds} seconds. Trim it or record a shorter one.'**
  String formClipsTooLong(int seconds);

  /// No description provided for @formClipsPreparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing video… {percent}%'**
  String formClipsPreparing(int percent);

  /// No description provided for @formClipsSendingPercent.
  ///
  /// In en, this message translates to:
  /// **'Sending… {percent}%'**
  String formClipsSendingPercent(int percent);

  /// No description provided for @formClipsCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get formClipsCancel;

  /// No description provided for @formClipsCancelled.
  ///
  /// In en, this message translates to:
  /// **'Clip not sent'**
  String get formClipsCancelled;

  /// No description provided for @formClipsUploadFailed.
  ///
  /// In en, this message translates to:
  /// **'The upload stopped. Check your connection and try again.'**
  String get formClipsUploadFailed;

  /// No description provided for @trainingWaiting.
  ///
  /// In en, this message translates to:
  /// **'Not sent yet'**
  String get trainingWaiting;

  /// No description provided for @trainingWeekStreak.
  ///
  /// In en, this message translates to:
  /// **'Week streak'**
  String get trainingWeekStreak;

  /// No description provided for @trainingVisits.
  ///
  /// In en, this message translates to:
  /// **'Visits'**
  String get trainingVisits;

  /// No description provided for @trainingToMilestone.
  ///
  /// In en, this message translates to:
  /// **'{left, plural, =1{1 visit to reach {next}} other{{left} visits to reach {next}}}'**
  String trainingToMilestone(int left, int next);

  /// No description provided for @trainingMeasurementsHint.
  ///
  /// In en, this message translates to:
  /// **'Weight and InBody results'**
  String get trainingMeasurementsHint;

  /// No description provided for @trainingPtHint.
  ///
  /// In en, this message translates to:
  /// **'Meet the coaches and see how it works'**
  String get trainingPtHint;

  /// No description provided for @trainingSeePt.
  ///
  /// In en, this message translates to:
  /// **'See personal training'**
  String get trainingSeePt;

  /// No description provided for @trainingSeconds.
  ///
  /// In en, this message translates to:
  /// **'{n} sec'**
  String trainingSeconds(int n);

  /// No description provided for @trainingMinutes.
  ///
  /// In en, this message translates to:
  /// **'{n} min'**
  String trainingMinutes(String n);

  /// No description provided for @trainingKm.
  ///
  /// In en, this message translates to:
  /// **'{n} km'**
  String trainingKm(String n);

  /// No description provided for @trainingReps.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 rep} other{{n} reps}}'**
  String trainingReps(int n);

  /// No description provided for @trainingSecondsLabel.
  ///
  /// In en, this message translates to:
  /// **'Seconds'**
  String get trainingSecondsLabel;

  /// No description provided for @trainingMinutesLabel.
  ///
  /// In en, this message translates to:
  /// **'Minutes'**
  String get trainingMinutesLabel;

  /// No description provided for @trainingKmLabel.
  ///
  /// In en, this message translates to:
  /// **'km'**
  String get trainingKmLabel;

  /// No description provided for @trainingTipRecordTitle.
  ///
  /// In en, this message translates to:
  /// **'New record'**
  String get trainingTipRecordTitle;

  /// No description provided for @trainingTipRecord.
  ///
  /// In en, this message translates to:
  /// **'{exercise}: {set}. Your best so far.'**
  String trainingTipRecord(String exercise, String set);

  /// No description provided for @trainingTipStallTitle.
  ///
  /// In en, this message translates to:
  /// **'{exercise} hasn\'t moved'**
  String trainingTipStallTitle(String exercise);

  /// No description provided for @trainingTipStall.
  ///
  /// In en, this message translates to:
  /// **'Your best is from {days} days ago. Try more rest, fewer reps with more weight, or a different variation.'**
  String trainingTipStall(int days);

  /// No description provided for @trainingTipWeightTitle.
  ///
  /// In en, this message translates to:
  /// **'Your weight is steady'**
  String get trainingTipWeightTitle;

  /// No description provided for @trainingTipWeight.
  ///
  /// In en, this message translates to:
  /// **'It hasn\'t changed in {days} days. If you want it to, look at your food first.'**
  String trainingTipWeight(int days);

  /// No description provided for @trainingTipNoPlanTitle.
  ///
  /// In en, this message translates to:
  /// **'{visits} visits in 30 days'**
  String trainingTipNoPlanTitle(int visits);

  /// No description provided for @trainingTipNoPlan.
  ///
  /// In en, this message translates to:
  /// **'You show up. A plan made for you would make those visits count more.'**
  String get trainingTipNoPlan;

  /// No description provided for @trainingTipStreakTitle.
  ///
  /// In en, this message translates to:
  /// **'{weeks} weeks in a row'**
  String trainingTipStreakTitle(int weeks);

  /// No description provided for @trainingTipStreak.
  ///
  /// In en, this message translates to:
  /// **'You trained every week. Keep it going.'**
  String get trainingTipStreak;

  /// No description provided for @trainingPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Only you can see this. If you start personal training, your coach will also see the workouts and measurements you logged before.'**
  String get trainingPrivacy;

  /// No description provided for @trainingPrivacyPt.
  ///
  /// In en, this message translates to:
  /// **'Your coach can see the workouts you log here while your personal training is active.'**
  String get trainingPrivacyPt;

  /// No description provided for @trainingMeasurementPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Your coach sees your measurements only while you have personal training. That includes the ones you add before you start.'**
  String get trainingMeasurementPrivacy;

  /// No description provided for @trainingName.
  ///
  /// In en, this message translates to:
  /// **'Name (optional)'**
  String get trainingName;

  /// No description provided for @trainingNameHint.
  ///
  /// In en, this message translates to:
  /// **'Leg day'**
  String get trainingNameHint;

  /// No description provided for @trainingAddExercise.
  ///
  /// In en, this message translates to:
  /// **'Add exercise'**
  String get trainingAddExercise;

  /// No description provided for @trainingRemoveExercise.
  ///
  /// In en, this message translates to:
  /// **'Remove exercise'**
  String get trainingRemoveExercise;

  /// No description provided for @trainingAddSet.
  ///
  /// In en, this message translates to:
  /// **'Add set'**
  String get trainingAddSet;

  /// No description provided for @trainingRemoveSet.
  ///
  /// In en, this message translates to:
  /// **'Remove set {n}'**
  String trainingRemoveSet(int n);

  /// No description provided for @homeRenew.
  ///
  /// In en, this message translates to:
  /// **'Renew package'**
  String get homeRenew;

  /// No description provided for @trainingDraftTitle.
  ///
  /// In en, this message translates to:
  /// **'Continue your workout?'**
  String get trainingDraftTitle;

  /// No description provided for @trainingDraftBody.
  ///
  /// In en, this message translates to:
  /// **'You started logging one and didn\'t save it.'**
  String get trainingDraftBody;

  /// No description provided for @trainingDraftDiscard.
  ///
  /// In en, this message translates to:
  /// **'Start over'**
  String get trainingDraftDiscard;

  /// No description provided for @trainingDraftContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get trainingDraftContinue;

  /// No description provided for @trainingCopyLast.
  ///
  /// In en, this message translates to:
  /// **'Copy my last workout'**
  String get trainingCopyLast;

  /// No description provided for @trainingSearchExercise.
  ///
  /// In en, this message translates to:
  /// **'Search exercises'**
  String get trainingSearchExercise;

  /// No description provided for @trainingRecentExercises.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get trainingRecentExercises;

  /// No description provided for @trainingAllExercises.
  ///
  /// In en, this message translates to:
  /// **'Exercise library'**
  String get trainingAllExercises;

  /// No description provided for @trainingNoExercises.
  ///
  /// In en, this message translates to:
  /// **'No exercises found'**
  String get trainingNoExercises;

  /// No description provided for @trainingShowMore.
  ///
  /// In en, this message translates to:
  /// **'Show more'**
  String get trainingShowMore;

  /// No description provided for @trainingAddOneExercise.
  ///
  /// In en, this message translates to:
  /// **'Add at least one exercise'**
  String get trainingAddOneExercise;

  /// No description provided for @trainingFillSets.
  ///
  /// In en, this message translates to:
  /// **'Fill in every set, or remove the empty ones'**
  String get trainingFillSets;

  /// No description provided for @trainingFillIn.
  ///
  /// In en, this message translates to:
  /// **'Fill in'**
  String get trainingFillIn;

  /// No description provided for @trainingSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get trainingSaved;

  /// No description provided for @trainingNotSaved.
  ///
  /// In en, this message translates to:
  /// **'The gym\'s system couldn\'t save this workout. Check the date and the exercises.'**
  String get trainingNotSaved;

  /// No description provided for @trainingDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this workout?'**
  String get trainingDeleteTitle;

  /// No description provided for @trainingDeleted.
  ///
  /// In en, this message translates to:
  /// **'Workout deleted'**
  String get trainingDeleted;

  /// No description provided for @trainingLeaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave without saving?'**
  String get trainingLeaveTitle;

  /// No description provided for @trainingLeaveBody.
  ///
  /// In en, this message translates to:
  /// **'What you typed will be lost.'**
  String get trainingLeaveBody;

  /// No description provided for @trainingLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get trainingLeave;

  /// No description provided for @ptHowTitle.
  ///
  /// In en, this message translates to:
  /// **'How it works'**
  String get ptHowTitle;

  /// No description provided for @ptHowPlanTitle.
  ///
  /// In en, this message translates to:
  /// **'A plan made for you'**
  String get ptHowPlanTitle;

  /// No description provided for @ptHowPlan.
  ///
  /// In en, this message translates to:
  /// **'Your coach writes your workouts and updates them as you improve.'**
  String get ptHowPlan;

  /// No description provided for @ptHowSessionsTitle.
  ///
  /// In en, this message translates to:
  /// **'One-to-one sessions'**
  String get ptHowSessionsTitle;

  /// No description provided for @ptHowSessions.
  ///
  /// In en, this message translates to:
  /// **'You train with your coach, who corrects your form.'**
  String get ptHowSessions;

  /// No description provided for @ptHowFollowTitle.
  ///
  /// In en, this message translates to:
  /// **'Someone follows up'**
  String get ptHowFollowTitle;

  /// No description provided for @ptHowFollow.
  ///
  /// In en, this message translates to:
  /// **'Your coach sees what you log and tells you what to change.'**
  String get ptHowFollow;

  /// No description provided for @ptSampleTitle.
  ///
  /// In en, this message translates to:
  /// **'A sample training day'**
  String get ptSampleTitle;

  /// No description provided for @ptSampleNote.
  ///
  /// In en, this message translates to:
  /// **'Only an example. Your coach writes yours.'**
  String get ptSampleNote;

  /// No description provided for @ptSampleSquat.
  ///
  /// In en, this message translates to:
  /// **'Squat'**
  String get ptSampleSquat;

  /// No description provided for @ptSampleSquatSets.
  ///
  /// In en, this message translates to:
  /// **'4 sets of 6–8 · rest 2 min'**
  String get ptSampleSquatSets;

  /// No description provided for @ptSampleBench.
  ///
  /// In en, this message translates to:
  /// **'Bench press'**
  String get ptSampleBench;

  /// No description provided for @ptSampleBenchSets.
  ///
  /// In en, this message translates to:
  /// **'3 sets of 8–10 · rest 90 sec'**
  String get ptSampleBenchSets;

  /// No description provided for @ptSampleRow.
  ///
  /// In en, this message translates to:
  /// **'Seated row'**
  String get ptSampleRow;

  /// No description provided for @ptSampleRowSets.
  ///
  /// In en, this message translates to:
  /// **'3 sets of 10–12 · rest 90 sec'**
  String get ptSampleRowSets;

  /// No description provided for @ptSamplePlank.
  ///
  /// In en, this message translates to:
  /// **'Plank'**
  String get ptSamplePlank;

  /// No description provided for @ptSamplePlankSets.
  ///
  /// In en, this message translates to:
  /// **'3 sets of 45 sec · rest 1 min'**
  String get ptSamplePlankSets;

  /// No description provided for @ptCoachesTitle.
  ///
  /// In en, this message translates to:
  /// **'Our coaches'**
  String get ptCoachesTitle;

  /// No description provided for @ptYourCoachTitle.
  ///
  /// In en, this message translates to:
  /// **'Your coach'**
  String get ptYourCoachTitle;

  /// No description provided for @ptNoCoachYet.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have a coach yet. The gym will choose one for you.'**
  String get ptNoCoachYet;

  /// No description provided for @ptCertificates.
  ///
  /// In en, this message translates to:
  /// **'Certificates'**
  String get ptCertificates;

  /// No description provided for @ptResults.
  ///
  /// In en, this message translates to:
  /// **'Client results'**
  String get ptResults;

  /// No description provided for @ptAskButton.
  ///
  /// In en, this message translates to:
  /// **'I\'m interested in PT'**
  String get ptAskButton;

  /// No description provided for @ptAskTitle.
  ///
  /// In en, this message translates to:
  /// **'Ask about personal training?'**
  String get ptAskTitle;

  /// No description provided for @ptAskBody.
  ///
  /// In en, this message translates to:
  /// **'The gym will contact you, with no charge and no commitment. If you start, your coach will see the workouts and measurements you already logged.'**
  String get ptAskBody;

  /// No description provided for @ptAskConfirm.
  ///
  /// In en, this message translates to:
  /// **'Yes, contact me'**
  String get ptAskConfirm;

  /// No description provided for @ptStatusActive.
  ///
  /// In en, this message translates to:
  /// **'Your personal training is active.'**
  String get ptStatusActive;

  /// No description provided for @ptStatusPending.
  ///
  /// In en, this message translates to:
  /// **'We got your request. The gym will contact you.'**
  String get ptStatusPending;

  /// No description provided for @ptStatusAssigned.
  ///
  /// In en, this message translates to:
  /// **'{coach} is your coach and will talk to you about personal training.'**
  String ptStatusAssigned(String coach);

  /// No description provided for @ptStatusAssignedNoName.
  ///
  /// In en, this message translates to:
  /// **'A coach will talk to you about personal training.'**
  String get ptStatusAssignedNoName;

  /// No description provided for @ptStatusDeclined.
  ///
  /// In en, this message translates to:
  /// **'The gym couldn\'t offer personal training last time. You can ask again.'**
  String get ptStatusDeclined;

  /// No description provided for @ptStatusDeclinedNote.
  ///
  /// In en, this message translates to:
  /// **'The gym answered: {note}'**
  String ptStatusDeclinedNote(String note);

  /// No description provided for @profilePhotoTitle.
  ///
  /// In en, this message translates to:
  /// **'Your picture'**
  String get profilePhotoTitle;

  /// No description provided for @profilePhotoHint.
  ///
  /// In en, this message translates to:
  /// **'Only you see this picture in the app. The gym keeps its own photo for check-in.'**
  String get profilePhotoHint;

  /// No description provided for @profilePhotoCamera.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get profilePhotoCamera;

  /// No description provided for @profilePhotoGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose photo'**
  String get profilePhotoGallery;

  /// No description provided for @profilePhotoView.
  ///
  /// In en, this message translates to:
  /// **'View picture'**
  String get profilePhotoView;

  /// No description provided for @profilePhotoEdit.
  ///
  /// In en, this message translates to:
  /// **'Crop or rotate'**
  String get profilePhotoEdit;

  /// No description provided for @profilePhotoRotate.
  ///
  /// In en, this message translates to:
  /// **'Rotate'**
  String get profilePhotoRotate;

  /// No description provided for @profilePhotoEditHint.
  ///
  /// In en, this message translates to:
  /// **'Drag to move. Pinch to zoom.'**
  String get profilePhotoEditHint;

  /// No description provided for @profilePhotoLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load your picture. Try again.'**
  String get profilePhotoLoadFailed;

  /// No description provided for @profilePhotoRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove picture'**
  String get profilePhotoRemove;

  /// No description provided for @profilePhotoSaved.
  ///
  /// In en, this message translates to:
  /// **'Picture saved'**
  String get profilePhotoSaved;

  /// No description provided for @profilePhotoRemoved.
  ///
  /// In en, this message translates to:
  /// **'Picture removed'**
  String get profilePhotoRemoved;

  /// No description provided for @checkInTitle.
  ///
  /// In en, this message translates to:
  /// **'Weekly check-in'**
  String get checkInTitle;

  /// No description provided for @checkInNeedsPt.
  ///
  /// In en, this message translates to:
  /// **'The weekly check-in is for members with personal training.'**
  String get checkInNeedsPt;

  /// No description provided for @checkInHint.
  ///
  /// In en, this message translates to:
  /// **'Tell your coach how this week went. 1 is low, 5 is high.'**
  String get checkInHint;

  /// No description provided for @checkInEnergy.
  ///
  /// In en, this message translates to:
  /// **'Energy'**
  String get checkInEnergy;

  /// No description provided for @checkInSleep.
  ///
  /// In en, this message translates to:
  /// **'Sleep'**
  String get checkInSleep;

  /// No description provided for @checkInStress.
  ///
  /// In en, this message translates to:
  /// **'Stress'**
  String get checkInStress;

  /// No description provided for @checkInWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight in kg (optional)'**
  String get checkInWeight;

  /// No description provided for @checkInComment.
  ///
  /// In en, this message translates to:
  /// **'Anything your coach should know? (optional)'**
  String get checkInComment;

  /// No description provided for @checkInSend.
  ///
  /// In en, this message translates to:
  /// **'Send to my coach'**
  String get checkInSend;

  /// No description provided for @checkInUpdate.
  ///
  /// In en, this message translates to:
  /// **'Update check-in'**
  String get checkInUpdate;

  /// No description provided for @checkInSent.
  ///
  /// In en, this message translates to:
  /// **'Check-in sent to your coach'**
  String get checkInSent;

  /// No description provided for @checkInDone.
  ///
  /// In en, this message translates to:
  /// **'You sent this week\'s check-in'**
  String get checkInDone;

  /// No description provided for @checkInEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get checkInEdit;

  /// No description provided for @checkInLastWeek.
  ///
  /// In en, this message translates to:
  /// **'Your coach on last check-in'**
  String get checkInLastWeek;

  /// No description provided for @checkInWeightInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a weight between 20 and 400 kg, or leave it empty.'**
  String get checkInWeightInvalid;

  /// No description provided for @reportTitle.
  ///
  /// In en, this message translates to:
  /// **'Monthly report'**
  String get reportTitle;

  /// No description provided for @reportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your month with your coach'**
  String get reportSubtitle;

  /// No description provided for @reportNeedsPt.
  ///
  /// In en, this message translates to:
  /// **'The monthly report covers months with personal training.'**
  String get reportNeedsPt;

  /// No description provided for @reportPtSessions.
  ///
  /// In en, this message translates to:
  /// **'PT sessions'**
  String get reportPtSessions;

  /// No description provided for @reportVisits.
  ///
  /// In en, this message translates to:
  /// **'Gym visits'**
  String get reportVisits;

  /// No description provided for @reportWorkouts.
  ///
  /// In en, this message translates to:
  /// **'Workouts logged'**
  String get reportWorkouts;

  /// No description provided for @reportRecords.
  ///
  /// In en, this message translates to:
  /// **'New records'**
  String get reportRecords;

  /// No description provided for @reportPlanFollowed.
  ///
  /// In en, this message translates to:
  /// **'Workout plan followed'**
  String get reportPlanFollowed;

  /// No description provided for @reportMealsFollowed.
  ///
  /// In en, this message translates to:
  /// **'Meal plan followed'**
  String get reportMealsFollowed;

  /// No description provided for @reportWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight (kg)'**
  String get reportWeight;

  /// No description provided for @reportWeightChange.
  ///
  /// In en, this message translates to:
  /// **'{start} → {end}'**
  String reportWeightChange(String start, String end);

  /// No description provided for @reportNewRecords.
  ///
  /// In en, this message translates to:
  /// **'New records: {names}'**
  String reportNewRecords(String names);

  /// No description provided for @renewFewSessions.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No PT sessions left} =1{1 PT session left} other{{count} PT sessions left}}'**
  String renewFewSessions(int count);

  /// No description provided for @renewEnding.
  ///
  /// In en, this message translates to:
  /// **'Your PT ends on {date} with {count} sessions unused'**
  String renewEnding(String date, int count);

  /// No description provided for @renewProgress.
  ///
  /// In en, this message translates to:
  /// **'Since you started: {items}.'**
  String renewProgress(String items);

  /// No description provided for @renewWorkouts.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 workout} other{{count} workouts}}'**
  String renewWorkouts(int count);

  /// No description provided for @renewPtSessions.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 PT session} other{{count} PT sessions}}'**
  String renewPtSessions(int count);

  /// No description provided for @renewRecords.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 new record} other{{count} new records}}'**
  String renewRecords(int count);

  /// No description provided for @renewWeight.
  ///
  /// In en, this message translates to:
  /// **'{change} kg'**
  String renewWeight(String change);

  /// No description provided for @renewButton.
  ///
  /// In en, this message translates to:
  /// **'Ask to renew personal training'**
  String get renewButton;

  /// No description provided for @renewRequested.
  ///
  /// In en, this message translates to:
  /// **'Request sent. Your coach and the gym will contact you to renew.'**
  String get renewRequested;

  /// No description provided for @helpTitle.
  ///
  /// In en, this message translates to:
  /// **'Help & tutorials'**
  String get helpTitle;

  /// No description provided for @helpSearch.
  ///
  /// In en, this message translates to:
  /// **'Search tutorials'**
  String get helpSearch;

  /// No description provided for @helpNoResults.
  ///
  /// In en, this message translates to:
  /// **'No tutorials match your search.'**
  String get helpNoResults;

  /// No description provided for @tourStepOf.
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}'**
  String tourStepOf(int current, int total);

  /// No description provided for @tourNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get tourNext;

  /// No description provided for @tourSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get tourSkip;

  /// No description provided for @tourDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get tourDone;

  /// No description provided for @tourClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get tourClose;

  /// No description provided for @tourOfferTitle.
  ///
  /// In en, this message translates to:
  /// **'Take a quick tour?'**
  String get tourOfferTitle;

  /// No description provided for @tourOfferBody.
  ///
  /// In en, this message translates to:
  /// **'A short walk through the app shows you where everything is. You can start it again any time from Account > Help & tutorials.'**
  String get tourOfferBody;

  /// No description provided for @tourOfferStart.
  ///
  /// In en, this message translates to:
  /// **'Start the tour'**
  String get tourOfferStart;

  /// No description provided for @tourOfferLater.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get tourOfferLater;

  /// No description provided for @tourSecGettingStarted.
  ///
  /// In en, this message translates to:
  /// **'Getting started'**
  String get tourSecGettingStarted;

  /// No description provided for @tourSecHome.
  ///
  /// In en, this message translates to:
  /// **'Home & check-in'**
  String get tourSecHome;

  /// No description provided for @tourSecPackages.
  ///
  /// In en, this message translates to:
  /// **'Packages & payments'**
  String get tourSecPackages;

  /// No description provided for @tourSecClasses.
  ///
  /// In en, this message translates to:
  /// **'Classes'**
  String get tourSecClasses;

  /// No description provided for @tourSecOrders.
  ///
  /// In en, this message translates to:
  /// **'Orders & requests'**
  String get tourSecOrders;

  /// No description provided for @tourSecCoaching.
  ///
  /// In en, this message translates to:
  /// **'Coaching'**
  String get tourSecCoaching;

  /// No description provided for @tourSecTraining.
  ///
  /// In en, this message translates to:
  /// **'My training'**
  String get tourSecTraining;

  /// No description provided for @tourSecAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get tourSecAccount;

  /// No description provided for @tourOverviewTitle.
  ///
  /// In en, this message translates to:
  /// **'App tour'**
  String get tourOverviewTitle;

  /// No description provided for @tourOverviewSub.
  ///
  /// In en, this message translates to:
  /// **'What each tab is for'**
  String get tourOverviewSub;

  /// No description provided for @tourNavWelcome.
  ///
  /// In en, this message translates to:
  /// **'Start here. See what the gym offers and how to join.'**
  String get tourNavWelcome;

  /// No description provided for @tourNavHome.
  ///
  /// In en, this message translates to:
  /// **'Your pass for reception, your package at a glance, and today at the gym.'**
  String get tourNavHome;

  /// No description provided for @tourNavCoaching.
  ///
  /// In en, this message translates to:
  /// **'Your coach\'s workout and nutrition plans, and your weekly check-in.'**
  String get tourNavCoaching;

  /// No description provided for @tourNavShop.
  ///
  /// In en, this message translates to:
  /// **'Browse the gym\'s packages and class drop-ins.'**
  String get tourNavShop;

  /// No description provided for @tourNavSchedule.
  ///
  /// In en, this message translates to:
  /// **'See the class timetable and book a place.'**
  String get tourNavSchedule;

  /// No description provided for @tourNavActivity.
  ///
  /// In en, this message translates to:
  /// **'Your packages, check-ins, bookings, orders and requests, all in one place.'**
  String get tourNavActivity;

  /// No description provided for @tourNavPackages.
  ///
  /// In en, this message translates to:
  /// **'Your packages: what you have left and when each one ends.'**
  String get tourNavPackages;

  /// No description provided for @tourNavCheckIns.
  ///
  /// In en, this message translates to:
  /// **'Every visit you checked in at the gym.'**
  String get tourNavCheckIns;

  /// No description provided for @tourNavTraining.
  ///
  /// In en, this message translates to:
  /// **'Log your own workouts and follow your progress.'**
  String get tourNavTraining;

  /// No description provided for @tourNavAccount.
  ///
  /// In en, this message translates to:
  /// **'Your details, language, appearance, password, and this help.'**
  String get tourNavAccount;

  /// No description provided for @tourHelpButtonTitle.
  ///
  /// In en, this message translates to:
  /// **'Help on every screen'**
  String get tourHelpButtonTitle;

  /// No description provided for @tourHelpButtonBody.
  ///
  /// In en, this message translates to:
  /// **'Tap ? to see the tutorials for the screen you are on. On the first tab it shows all of them, with search. They are also in Account > Help & tutorials.'**
  String get tourHelpButtonBody;

  /// No description provided for @tourPhotoTitle.
  ///
  /// In en, this message translates to:
  /// **'Your profile picture'**
  String get tourPhotoTitle;

  /// No description provided for @tourPhotoSub.
  ///
  /// In en, this message translates to:
  /// **'Add or change your own picture'**
  String get tourPhotoSub;

  /// No description provided for @tourPhotoBody.
  ///
  /// In en, this message translates to:
  /// **'Tap your picture to take a photo or pick one from your phone. Once you have one, you can also use \"View picture\", \"Crop or rotate\" or \"Remove picture\". Only you see it. The photo the gym uses at check-in is separate.'**
  String get tourPhotoBody;

  /// No description provided for @tourLangTitle.
  ///
  /// In en, this message translates to:
  /// **'Language and appearance'**
  String get tourLangTitle;

  /// No description provided for @tourLangSub.
  ///
  /// In en, this message translates to:
  /// **'Arabic or English, light or dark'**
  String get tourLangSub;

  /// No description provided for @tourLangBody.
  ///
  /// In en, this message translates to:
  /// **'Pick Arabic or English, or follow your phone\'s language.'**
  String get tourLangBody;

  /// No description provided for @tourAppearanceBody.
  ///
  /// In en, this message translates to:
  /// **'Choose light or dark, or follow your phone\'s setting.'**
  String get tourAppearanceBody;

  /// No description provided for @tourPasswordSub.
  ///
  /// In en, this message translates to:
  /// **'Set a new password for the app'**
  String get tourPasswordSub;

  /// No description provided for @tourPasswordBody.
  ///
  /// In en, this message translates to:
  /// **'Open this to set a new password. You need your current password to do it.'**
  String get tourPasswordBody;

  /// No description provided for @tourQrTitle.
  ///
  /// In en, this message translates to:
  /// **'Your check-in pass'**
  String get tourQrTitle;

  /// No description provided for @tourQrSub.
  ///
  /// In en, this message translates to:
  /// **'Show your QR code at reception'**
  String get tourQrSub;

  /// No description provided for @tourQrBody.
  ///
  /// In en, this message translates to:
  /// **'Show this QR code at reception to check in. Tap it to open a big version that\'s easier to scan. It works without internet too, once the app has opened online.'**
  String get tourQrBody;

  /// No description provided for @tourScanSub.
  ///
  /// In en, this message translates to:
  /// **'Check in to a class with its QR code'**
  String get tourScanSub;

  /// No description provided for @tourScanBody.
  ///
  /// In en, this message translates to:
  /// **'In class, tap here and point your camera at the class\'s QR poster. That checks you in to the class. If the class uses session credits, you\'ll see how many you have left.'**
  String get tourScanBody;

  /// No description provided for @tourHomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Home screen'**
  String get tourHomeTitle;

  /// No description provided for @tourHomeSub.
  ///
  /// In en, this message translates to:
  /// **'Your package, gym busyness and what\'s next'**
  String get tourHomeSub;

  /// No description provided for @tourHomePackageTitle.
  ///
  /// In en, this message translates to:
  /// **'Your package at a glance'**
  String get tourHomePackageTitle;

  /// No description provided for @tourHomePackageBody.
  ///
  /// In en, this message translates to:
  /// **'Your current package: sessions left, days left and when it ends. Your check-in pass is right below it. If your membership is frozen or on hold, a notice shows above. When it is about to end, a button to renew shows here. Pull down to refresh.'**
  String get tourHomePackageBody;

  /// No description provided for @tourHomeBusyBody.
  ///
  /// In en, this message translates to:
  /// **'How full the gym is right now, how many members are in, and its usual peak hours. If the gym has more than one branch, pick the one you go to.'**
  String get tourHomeBusyBody;

  /// No description provided for @tourHomeNextClassBody.
  ///
  /// In en, this message translates to:
  /// **'The next class you booked, with its time and whether it\'s paid.'**
  String get tourHomeNextClassBody;

  /// No description provided for @tourHomePtBody.
  ///
  /// In en, this message translates to:
  /// **'Your personal training sessions left, and when they expire.'**
  String get tourHomePtBody;

  /// No description provided for @tourShopTitle.
  ///
  /// In en, this message translates to:
  /// **'Browse packages'**
  String get tourShopTitle;

  /// No description provided for @tourShopBody.
  ///
  /// In en, this message translates to:
  /// **'Everything the gym sells is here. If packages are grouped, open a group to see its packages and search them by name.'**
  String get tourShopBody;

  /// No description provided for @tourOpenPackageTitle.
  ///
  /// In en, this message translates to:
  /// **'Open a package'**
  String get tourOpenPackageTitle;

  /// No description provided for @tourOpenPackageBody.
  ///
  /// In en, this message translates to:
  /// **'Tap a package to see its price, what it includes and the branches you can use it at.'**
  String get tourOpenPackageBody;

  /// No description provided for @tourDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Price and what\'s included'**
  String get tourDetailTitle;

  /// No description provided for @tourDetailBody.
  ///
  /// In en, this message translates to:
  /// **'The price, what you get, and the branches where you can use it.'**
  String get tourDetailBody;

  /// No description provided for @tourDetailReceptionBody.
  ///
  /// In en, this message translates to:
  /// **'The price, what you get, and the branches where you can use it. To join, visit reception and the team will set it up for you.'**
  String get tourDetailReceptionBody;

  /// No description provided for @tourBrowseTitle.
  ///
  /// In en, this message translates to:
  /// **'See the packages'**
  String get tourBrowseTitle;

  /// No description provided for @tourBrowseSub.
  ///
  /// In en, this message translates to:
  /// **'Prices and what each package includes'**
  String get tourBrowseSub;

  /// No description provided for @tourBuyTitle.
  ///
  /// In en, this message translates to:
  /// **'Buy a package'**
  String get tourBuyTitle;

  /// No description provided for @tourBuySub.
  ///
  /// In en, this message translates to:
  /// **'Pick a package and pay in the app'**
  String get tourBuySub;

  /// No description provided for @tourPayChooseBody.
  ///
  /// In en, this message translates to:
  /// **'Choose how you want to pay. The button at the bottom changes to match.'**
  String get tourPayChooseBody;

  /// No description provided for @tourPayCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Pay by card'**
  String get tourPayCardTitle;

  /// No description provided for @tourPayCardBody.
  ///
  /// In en, this message translates to:
  /// **'Pay on the gym\'s secure payment page. Your package is ready as soon as the payment goes through. If a payment doesn\'t go through, you can try again.'**
  String get tourPayCardBody;

  /// No description provided for @tourPayInstapayTitle.
  ///
  /// In en, this message translates to:
  /// **'Pay by InstaPay'**
  String get tourPayInstapayTitle;

  /// No description provided for @tourPayInstapayBody.
  ///
  /// In en, this message translates to:
  /// **'Transfer the amount by InstaPay, then send the screenshot of the transfer here within {hours} hours. The gym checks it and activates your package.'**
  String tourPayInstapayBody(int hours);

  /// No description provided for @tourPayAtGymTitle.
  ///
  /// In en, this message translates to:
  /// **'Pay at the gym'**
  String get tourPayAtGymTitle;

  /// No description provided for @tourPayAtGymBody.
  ///
  /// In en, this message translates to:
  /// **'Order here and pay at reception. Reception holds the package for you for {hours} hours.'**
  String tourPayAtGymBody(int hours);

  /// No description provided for @tourMyPackagesTitle.
  ///
  /// In en, this message translates to:
  /// **'Your packages'**
  String get tourMyPackagesTitle;

  /// No description provided for @tourMyPackagesSub.
  ///
  /// In en, this message translates to:
  /// **'Sessions left, end dates and class credits'**
  String get tourMyPackagesSub;

  /// No description provided for @tourMyPackagesBody.
  ///
  /// In en, this message translates to:
  /// **'Every package you\'ve had, newest first: sessions left, start and end dates, credits for each class, freeze days and guest invitations. When you buy one, it appears here.'**
  String get tourMyPackagesBody;

  /// No description provided for @tourCheckInsTitle.
  ///
  /// In en, this message translates to:
  /// **'Your check-ins'**
  String get tourCheckInsTitle;

  /// No description provided for @tourCheckInsSub.
  ///
  /// In en, this message translates to:
  /// **'Every visit, month by month'**
  String get tourCheckInsSub;

  /// No description provided for @tourCheckInsBody.
  ///
  /// In en, this message translates to:
  /// **'Every time you checked in, for the gym, a class or personal training, grouped by month with a count for each. Your visits appear here after your first check-in.'**
  String get tourCheckInsBody;

  /// No description provided for @tourBookTitle.
  ///
  /// In en, this message translates to:
  /// **'Book a class'**
  String get tourBookTitle;

  /// No description provided for @tourBookSub.
  ///
  /// In en, this message translates to:
  /// **'Pick a day and save your place'**
  String get tourBookSub;

  /// No description provided for @tourDaysTitle.
  ///
  /// In en, this message translates to:
  /// **'Pick a day'**
  String get tourDaysTitle;

  /// No description provided for @tourDaysBody.
  ///
  /// In en, this message translates to:
  /// **'Swipe through the coming days. Days with classes are shown in full colour.'**
  String get tourDaysBody;

  /// No description provided for @tourBookBody.
  ///
  /// In en, this message translates to:
  /// **'Each class shows its time, coach and places left. Tap Book to save your place. You can book up to {days} days ahead and have up to {count} bookings at a time.'**
  String tourBookBody(int days, int count);

  /// No description provided for @tourWaitlistTitle.
  ///
  /// In en, this message translates to:
  /// **'Join a waitlist'**
  String get tourWaitlistTitle;

  /// No description provided for @tourWaitlistSub.
  ///
  /// In en, this message translates to:
  /// **'When a class is full'**
  String get tourWaitlistSub;

  /// No description provided for @tourWaitlistBody.
  ///
  /// In en, this message translates to:
  /// **'When a class is full, you can join its waitlist instead of booking, and see your place in line. If a place opens, we hold it for you for a short time and send a notification. Tap Claim spot before the countdown ends. You can leave the waitlist any time, and it closes an hour before the class.'**
  String get tourWaitlistBody;

  /// No description provided for @tourDropInTitle.
  ///
  /// In en, this message translates to:
  /// **'Drop in to a class'**
  String get tourDropInTitle;

  /// No description provided for @tourDropInSub.
  ///
  /// In en, this message translates to:
  /// **'Pay for one class, no package needed'**
  String get tourDropInSub;

  /// No description provided for @tourDropInPricesBody.
  ///
  /// In en, this message translates to:
  /// **'The prices for a single visit or class, no membership needed.'**
  String get tourDropInPricesBody;

  /// No description provided for @tourDropInBody.
  ///
  /// In en, this message translates to:
  /// **'A class that isn\'t in your package shows its drop-in price. Book it like any other class.'**
  String get tourDropInBody;

  /// No description provided for @tourDropInCard.
  ///
  /// In en, this message translates to:
  /// **'You can pay by card in the app.'**
  String get tourDropInCard;

  /// No description provided for @tourDropInAtGym.
  ///
  /// In en, this message translates to:
  /// **'You can pay at reception when you arrive.'**
  String get tourDropInAtGym;

  /// No description provided for @tourMyBookingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Your bookings'**
  String get tourMyBookingsTitle;

  /// No description provided for @tourMyBookingsSub.
  ///
  /// In en, this message translates to:
  /// **'Upcoming and past classes, and cancelling'**
  String get tourMyBookingsSub;

  /// No description provided for @tourMyBookingsBody.
  ///
  /// In en, this message translates to:
  /// **'Your upcoming classes come first, then past ones. Each shows whether it\'s confirmed or still needs paying. Your classes appear here once you book. Past ones show if you attended or missed them.'**
  String get tourMyBookingsBody;

  /// No description provided for @tourCancelBody.
  ///
  /// In en, this message translates to:
  /// **'Tap Cancel booking on the card to free your place for someone else. For a class you already paid for, contact the gym instead.'**
  String get tourCancelBody;

  /// No description provided for @tourOrdersTitle.
  ///
  /// In en, this message translates to:
  /// **'Your orders'**
  String get tourOrdersTitle;

  /// No description provided for @tourOrdersSub.
  ///
  /// In en, this message translates to:
  /// **'Order code, status and paying'**
  String get tourOrdersSub;

  /// No description provided for @tourOrdersBody.
  ///
  /// In en, this message translates to:
  /// **'Every package or class you ordered in the app, with its status. To pay at reception or by InstaPay, quote the big order code.'**
  String get tourOrdersBody;

  /// No description provided for @tourOrdersPayBody.
  ///
  /// In en, this message translates to:
  /// **'An order that still needs paying shows what to do next: Pay now for a card, Send screenshot for InstaPay, or the date reception holds it until.'**
  String get tourOrdersPayBody;

  /// No description provided for @tourFreezeSub.
  ///
  /// In en, this message translates to:
  /// **'Pause your package for a while'**
  String get tourFreezeSub;

  /// No description provided for @tourFreezeBody.
  ///
  /// In en, this message translates to:
  /// **'Ask the gym to freeze your package for some days, up to the freeze days your package includes. The gym answers in the app. Choose the start date and how many days, and add a note if you like.'**
  String get tourFreezeBody;

  /// No description provided for @tourPtRequestSub.
  ///
  /// In en, this message translates to:
  /// **'Ask for a personal training session'**
  String get tourPtRequestSub;

  /// No description provided for @tourPtRequestBody.
  ///
  /// In en, this message translates to:
  /// **'Tell the gym when you\'d like a personal training session. The team will contact you to arrange it.'**
  String get tourPtRequestBody;

  /// No description provided for @tourOpenCoachingBody.
  ///
  /// In en, this message translates to:
  /// **'Your coach\'s plans are here. Tap to open Coaching.'**
  String get tourOpenCoachingBody;

  /// No description provided for @tourOpenTrainingBody.
  ///
  /// In en, this message translates to:
  /// **'Your own workouts are here. Tap to open My training.'**
  String get tourOpenTrainingBody;

  /// No description provided for @tourCoachTodayTitle.
  ///
  /// In en, this message translates to:
  /// **'Today\'s plan'**
  String get tourCoachTodayTitle;

  /// No description provided for @tourCoachTodaySub.
  ///
  /// In en, this message translates to:
  /// **'Today\'s workout and meals'**
  String get tourCoachTodaySub;

  /// No description provided for @tourCoachTodayBody.
  ///
  /// In en, this message translates to:
  /// **'Today\'s workout and meals from your coach. Tick what you did; it saves on its own, even without signal. You can go back up to 7 days to fill in what you missed.'**
  String get tourCoachTodayBody;

  /// No description provided for @tourCoachPlanTitle.
  ///
  /// In en, this message translates to:
  /// **'Your full plan'**
  String get tourCoachPlanTitle;

  /// No description provided for @tourCoachPlanSub.
  ///
  /// In en, this message translates to:
  /// **'Every workout day and meal plan'**
  String get tourCoachPlanSub;

  /// No description provided for @tourCoachPlanBody.
  ///
  /// In en, this message translates to:
  /// **'Your whole plan in one place: every workout day of the week, and each nutrition day with its meals and targets. Tap a day to open it, then tap an exercise to see how to do it.'**
  String get tourCoachPlanBody;

  /// No description provided for @tourMyCoachSub.
  ///
  /// In en, this message translates to:
  /// **'Notes, form videos, check-ins and PT sessions'**
  String get tourMyCoachSub;

  /// No description provided for @tourMyCoachBody.
  ///
  /// In en, this message translates to:
  /// **'Your coach and their notes on your workouts. With personal training you can also send form videos, fill in the weekly check-in, and book a session at one of your coach\'s free times.'**
  String get tourMyCoachBody;

  /// No description provided for @tourLogSub.
  ///
  /// In en, this message translates to:
  /// **'Record a workout you did on your own'**
  String get tourLogSub;

  /// No description provided for @tourLogBody.
  ///
  /// In en, this message translates to:
  /// **'Tap here to log a workout: give it a name if you like, pick the day, add exercises and enter your sets.'**
  String get tourLogBody;

  /// No description provided for @tourPtPreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Personal training'**
  String get tourPtPreviewTitle;

  /// No description provided for @tourPtPreviewSub.
  ///
  /// In en, this message translates to:
  /// **'See how PT works and meet the coaches'**
  String get tourPtPreviewSub;

  /// No description provided for @tourPtPreviewBody.
  ///
  /// In en, this message translates to:
  /// **'See how personal training works here, a sample plan and the coaches. If you\'re interested, tell the gym from there.'**
  String get tourPtPreviewBody;

  /// No description provided for @tourProgressSub.
  ///
  /// In en, this message translates to:
  /// **'Measurements, InBody scan and day streak'**
  String get tourProgressSub;

  /// No description provided for @tourProgressBody.
  ///
  /// In en, this message translates to:
  /// **'Your body measurements, such as InBody results, live here. Tap to open them.'**
  String get tourProgressBody;

  /// No description provided for @tourGuestSub.
  ///
  /// In en, this message translates to:
  /// **'How to join the gym'**
  String get tourGuestSub;

  /// No description provided for @tourGuestBody.
  ///
  /// In en, this message translates to:
  /// **'You\'re registered as a guest for now. Visit reception to choose a package and become a member.'**
  String get tourGuestBody;

  /// No description provided for @tourGuestShopBody.
  ///
  /// In en, this message translates to:
  /// **'You\'re registered as a guest for now. Tap Browse packages to see what the gym offers and become a member.'**
  String get tourGuestShopBody;

  /// No description provided for @tourGuestWaysTitle.
  ///
  /// In en, this message translates to:
  /// **'Ways to join'**
  String get tourGuestWaysTitle;

  /// No description provided for @tourGuestWaysBody.
  ///
  /// In en, this message translates to:
  /// **'The reception team can help you choose a package.'**
  String get tourGuestWaysBody;

  /// No description provided for @tourGuestWhatsappBody.
  ///
  /// In en, this message translates to:
  /// **'Tap the WhatsApp row to message the gym.'**
  String get tourGuestWhatsappBody;

  /// No description provided for @tourGuestScheduleBody.
  ///
  /// In en, this message translates to:
  /// **'You can also open the class schedule from here.'**
  String get tourGuestScheduleBody;

  /// No description provided for @tourContactTitle.
  ///
  /// In en, this message translates to:
  /// **'Contact the gym'**
  String get tourContactTitle;

  /// No description provided for @tourContactSub.
  ///
  /// In en, this message translates to:
  /// **'Find the gym\'s WhatsApp number'**
  String get tourContactSub;

  /// No description provided for @tourContactBody.
  ///
  /// In en, this message translates to:
  /// **'The gym\'s WhatsApp number is here at the top of Shop. Press and hold it to copy it.'**
  String get tourContactBody;

  /// No description provided for @tourNotifyTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get tourNotifyTitle;

  /// No description provided for @tourNotifySub.
  ///
  /// In en, this message translates to:
  /// **'What the gym tells you, and in which language'**
  String get tourNotifySub;

  /// No description provided for @tourNotifyBody.
  ///
  /// In en, this message translates to:
  /// **'The app notifies you about things like orders, bookings and messages from the gym. Tap a notification to open the right screen. They come in the language you pick here. To turn them on or off, use your phone\'s settings.'**
  String get tourNotifyBody;

  /// No description provided for @tourCardTitle.
  ///
  /// In en, this message translates to:
  /// **'If you have an entry card'**
  String get tourCardTitle;

  /// No description provided for @tourCardBody.
  ///
  /// In en, this message translates to:
  /// **'Some gyms give you a card to tap at the entrance. If you could be there for more than one thing, the app asks what you\'re checking in for: a booked class, personal training or open gym. Choose one and you\'re checked in.'**
  String get tourCardBody;

  /// No description provided for @tourBranchesTitle.
  ///
  /// In en, this message translates to:
  /// **'Pick a branch'**
  String get tourBranchesTitle;

  /// No description provided for @tourBranchesBody.
  ///
  /// In en, this message translates to:
  /// **'Show classes at all branches, or only the one you go to.'**
  String get tourBranchesBody;

  /// No description provided for @tourSeeScheduleTitle.
  ///
  /// In en, this message translates to:
  /// **'See the classes'**
  String get tourSeeScheduleTitle;

  /// No description provided for @tourSeeScheduleSub.
  ///
  /// In en, this message translates to:
  /// **'Times, coaches and branches'**
  String get tourSeeScheduleSub;

  /// No description provided for @tourSeeScheduleBody.
  ///
  /// In en, this message translates to:
  /// **'Each class shows its time, length, coach and branch. To book a place, visit reception.'**
  String get tourSeeScheduleBody;

  /// No description provided for @tourBookingPayBody.
  ///
  /// In en, this message translates to:
  /// **'If you chose to pay for a class by card and didn\'t finish, tap Pay now on the booking. Your place is held only for a short time.'**
  String get tourBookingPayBody;

  /// No description provided for @tourOrdersInstapayBody.
  ///
  /// In en, this message translates to:
  /// **'Open the order to copy the gym\'s InstaPay details and the order code. Write the code in the transfer note, then send the screenshot. If the gym can\'t accept it, you\'ll see why and can send a new one. If the gym added a payment link, Open InstaPay takes you straight there.'**
  String get tourOrdersInstapayBody;

  /// No description provided for @tourOrdersCancelBody.
  ///
  /// In en, this message translates to:
  /// **'Changed your mind? While an order is still waiting for payment, tap Cancel order on it.'**
  String get tourOrdersCancelBody;

  /// No description provided for @tourRequestsTitle.
  ///
  /// In en, this message translates to:
  /// **'Follow your requests'**
  String get tourRequestsTitle;

  /// No description provided for @tourRequestsSub.
  ///
  /// In en, this message translates to:
  /// **'The gym\'s answer, and cancelling'**
  String get tourRequestsSub;

  /// No description provided for @tourRequestsBody.
  ///
  /// In en, this message translates to:
  /// **'Every freeze or personal training request you sent, with its status and the gym\'s reply. While one is still waiting, you can cancel it. Your requests appear here once you send one.'**
  String get tourRequestsBody;

  /// No description provided for @tourSetsTitle.
  ///
  /// In en, this message translates to:
  /// **'Log your sets'**
  String get tourSetsTitle;

  /// No description provided for @tourSetsSub.
  ///
  /// In en, this message translates to:
  /// **'Reps, weight, rest timer and past days'**
  String get tourSetsSub;

  /// No description provided for @tourSetsBody.
  ///
  /// In en, this message translates to:
  /// **'Tick each set when you finish it, and type the reps and weight you really did. Your coach can see them. On a rest day, you can pick a workout and train anyway.'**
  String get tourSetsBody;

  /// No description provided for @tourRestBody.
  ///
  /// In en, this message translates to:
  /// **'If the exercise has a rest time, a countdown starts when you tick a set. Tap Skip if you\'re ready sooner.'**
  String get tourRestBody;

  /// No description provided for @tourDaysBackTitle.
  ///
  /// In en, this message translates to:
  /// **'Missed a day?'**
  String get tourDaysBackTitle;

  /// No description provided for @tourDaysBackBody.
  ///
  /// In en, this message translates to:
  /// **'Use the arrows to go back up to 7 days and fill in what you did.'**
  String get tourDaysBackBody;

  /// No description provided for @tourHowToTitle.
  ///
  /// In en, this message translates to:
  /// **'How to do an exercise'**
  String get tourHowToTitle;

  /// No description provided for @tourHowToSub.
  ///
  /// In en, this message translates to:
  /// **'Photos, machine, steps and tips'**
  String get tourHowToSub;

  /// No description provided for @tourHowToBody.
  ///
  /// In en, this message translates to:
  /// **'Tap an exercise with the info icon to see photos, the muscles it works, the machine, the steps and tips. Some have a demo video too. Under the name you may see the rest time and tempo. Exercises marked with the same letter are done together.'**
  String get tourHowToBody;

  /// No description provided for @tourMealsTitle.
  ///
  /// In en, this message translates to:
  /// **'Tick your meals'**
  String get tourMealsTitle;

  /// No description provided for @tourMealsSub.
  ///
  /// In en, this message translates to:
  /// **'Meals, swaps and daily targets'**
  String get tourMealsSub;

  /// No description provided for @tourMealsBody.
  ///
  /// In en, this message translates to:
  /// **'Tick a whole meal, or only the items you ate. A line that starts with \"or\" is something you can eat instead.'**
  String get tourMealsBody;

  /// No description provided for @tourRingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Calories and targets'**
  String get tourRingsTitle;

  /// No description provided for @tourRingsBody.
  ///
  /// In en, this message translates to:
  /// **'The rings fill as you tick meals: calories, protein, carbs and fat against the day\'s targets from your coach.'**
  String get tourRingsBody;

  /// No description provided for @tourOpenMyCoachBody.
  ///
  /// In en, this message translates to:
  /// **'Everything between you and your coach is on this tab. Tap to open it.'**
  String get tourOpenMyCoachBody;

  /// No description provided for @tourNotesBody.
  ///
  /// In en, this message translates to:
  /// **'The notes your coach leaves on your workouts appear here, newest first.'**
  String get tourNotesBody;

  /// No description provided for @tourRenewTitle.
  ///
  /// In en, this message translates to:
  /// **'Renew personal training'**
  String get tourRenewTitle;

  /// No description provided for @tourRenewBody.
  ///
  /// In en, this message translates to:
  /// **'When your personal training is about to end, this card shows your progress so far. Tap the button to ask to renew, and the gym will contact you.'**
  String get tourRenewBody;

  /// No description provided for @tourPtBookTitle.
  ///
  /// In en, this message translates to:
  /// **'Book a PT session'**
  String get tourPtBookTitle;

  /// No description provided for @tourPtBookSub.
  ///
  /// In en, this message translates to:
  /// **'Pick one of your coach\'s free times'**
  String get tourPtBookSub;

  /// No description provided for @tourPtBookBody.
  ///
  /// In en, this message translates to:
  /// **'Your coach\'s free times are listed by day. Tap one to book it. Booking holds one of your sessions, and it\'s used when you check in. Your bookings show here too, and you can cancel one until the time written on it. You\'ll also see how many sessions you have left and your last sessions.'**
  String get tourPtBookBody;

  /// No description provided for @tourWeeklyTitle.
  ///
  /// In en, this message translates to:
  /// **'Weekly check-in'**
  String get tourWeeklyTitle;

  /// No description provided for @tourWeeklySub.
  ///
  /// In en, this message translates to:
  /// **'Tell your coach how your week went'**
  String get tourWeeklySub;

  /// No description provided for @tourWeeklyBody.
  ///
  /// In en, this message translates to:
  /// **'Rate your energy, sleep and stress from 1 to 5, add your weight or a comment if you like, then send. You can change it during the same week. Your coach\'s answer appears here.'**
  String get tourWeeklyBody;

  /// No description provided for @tourClipsTitle.
  ///
  /// In en, this message translates to:
  /// **'Send a form video'**
  String get tourClipsTitle;

  /// No description provided for @tourClipsSub.
  ///
  /// In en, this message translates to:
  /// **'Let your coach check how you lift'**
  String get tourClipsSub;

  /// No description provided for @tourClipsBody.
  ///
  /// In en, this message translates to:
  /// **'Film a set or pick a video, and add the exercise and a note if you like. Stay online while it uploads. Your coach\'s note appears under the video, and you can delete a video any time. Tips on filming and the length limit show before you start, and you can cancel while it\'s sending.'**
  String get tourClipsBody;

  /// No description provided for @tourReportBody.
  ///
  /// In en, this message translates to:
  /// **'Open this to see a month with your coach: sessions, visits, workouts, new records, how much of the plan you followed, and your coach\'s notes. Pick an earlier month at the top. It also shows your meals, weight change and weekly check-ins when there are any.'**
  String get tourReportBody;

  /// No description provided for @tourLogTipsTitle.
  ///
  /// In en, this message translates to:
  /// **'Log faster'**
  String get tourLogTipsTitle;

  /// No description provided for @tourLogTipsBody.
  ///
  /// In en, this message translates to:
  /// **'Start from a copy of your last workout, or search the exercise library. An exercise you did before starts with its last numbers. No signal? The workout waits on your phone and goes up later. If the app closes before you save, you can continue where you stopped.'**
  String get tourLogTipsBody;

  /// No description provided for @tourTrainProgTitle.
  ///
  /// In en, this message translates to:
  /// **'Your training so far'**
  String get tourTrainProgTitle;

  /// No description provided for @tourTrainProgSub.
  ///
  /// In en, this message translates to:
  /// **'Streak, tips, records and past workouts'**
  String get tourTrainProgSub;

  /// No description provided for @tourStreakBody.
  ///
  /// In en, this message translates to:
  /// **'How many weeks in a row you trained, your total visits, and how many are left to the next milestone.'**
  String get tourStreakBody;

  /// No description provided for @tourTipsBody.
  ///
  /// In en, this message translates to:
  /// **'Short tips based on your own training, such as a new record or a lift that stopped moving.'**
  String get tourTipsBody;

  /// No description provided for @tourRecordsBody.
  ///
  /// In en, this message translates to:
  /// **'Your best set for each exercise, and the day you did it.'**
  String get tourRecordsBody;

  /// No description provided for @tourWorkoutsBody.
  ///
  /// In en, this message translates to:
  /// **'Every workout you logged, with a mark when your coach left a note. Tap one from the last 30 days to change or delete it.'**
  String get tourWorkoutsBody;

  /// No description provided for @tourHistoryBody.
  ///
  /// In en, this message translates to:
  /// **'Your streak and active days. A stronger colour means you did more of that day\'s plan.'**
  String get tourHistoryBody;

  /// No description provided for @tourAddMeasureBody.
  ///
  /// In en, this message translates to:
  /// **'Type your weight and any other numbers, or scan your InBody printout with the camera, a photo or a PDF. The app fills in the numbers; check each one before you save. Set the day you were measured if it wasn\'t today. Your coach sees your measurements only while you have personal training.'**
  String get tourAddMeasureBody;

  /// No description provided for @tourTrendBody.
  ///
  /// In en, this message translates to:
  /// **'How your weight moved over time, and the change since your first measurement. Tap the line to see the weight on a day.'**
  String get tourTrendBody;

  /// No description provided for @tourMeasureListBody.
  ///
  /// In en, this message translates to:
  /// **'All your measurements, with the change from the one before and any comment from your coach. You can delete the ones you added.'**
  String get tourMeasureListBody;

  /// No description provided for @tourDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Your details'**
  String get tourDetailsTitle;

  /// No description provided for @tourDetailsSub.
  ///
  /// In en, this message translates to:
  /// **'Your ID, phone, branch and coach'**
  String get tourDetailsSub;

  /// No description provided for @tourDetailsBody.
  ///
  /// In en, this message translates to:
  /// **'What the gym has on file for you, such as your ID number, phone and branch. If something is wrong, ask reception to change it.'**
  String get tourDetailsBody;

  /// No description provided for @tourPrivacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy and signing out'**
  String get tourPrivacyTitle;

  /// No description provided for @tourPrivacySub.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy, sign out, delete your account'**
  String get tourPrivacySub;

  /// No description provided for @tourPrivacyBody.
  ///
  /// In en, this message translates to:
  /// **'Read how your data is used. It opens in your browser.'**
  String get tourPrivacyBody;

  /// No description provided for @tourDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'This removes your app login for good, after you enter your password. The gym keeps its own records of your membership. To use the app again, you\'d need a new login from the gym.'**
  String get tourDeleteBody;

  /// No description provided for @tourSignOutBody.
  ///
  /// In en, this message translates to:
  /// **'Sign out of this phone. You\'ll need your username and password to sign in again.'**
  String get tourSignOutBody;

  /// No description provided for @tourLogPrivacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Who can see your workouts'**
  String get tourLogPrivacyTitle;

  /// No description provided for @tourLogPrivacyBody.
  ///
  /// In en, this message translates to:
  /// **'Only you, unless you have personal training. While it\'s active, your coach can see the workouts you log, including the ones from before you started.'**
  String get tourLogPrivacyBody;

  /// No description provided for @tourCancelScheduleBody.
  ///
  /// In en, this message translates to:
  /// **'You can also cancel from the class in Schedule.'**
  String get tourCancelScheduleBody;

  /// No description provided for @newsTitle.
  ///
  /// In en, this message translates to:
  /// **'News'**
  String get newsTitle;

  /// No description provided for @newsAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get newsAll;

  /// No description provided for @newsUnread.
  ///
  /// In en, this message translates to:
  /// **'Unread'**
  String get newsUnread;

  /// No description provided for @newsUnreadLabel.
  ///
  /// In en, this message translates to:
  /// **'Unread'**
  String get newsUnreadLabel;

  /// No description provided for @newsMarkAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all as read'**
  String get newsMarkAllRead;

  /// No description provided for @newsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No news yet. Everything the gym sends you will be kept here.'**
  String get newsEmpty;

  /// No description provided for @newsAllCaughtUp.
  ///
  /// In en, this message translates to:
  /// **'All caught up. You have read everything.'**
  String get newsAllCaughtUp;

  /// No description provided for @newsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your news.'**
  String get newsLoadFailed;

  /// No description provided for @newsToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get newsToday;

  /// No description provided for @newsYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get newsYesterday;

  /// No description provided for @newsUnreadCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 unread news item} other{{count} unread news items}}'**
  String newsUnreadCount(int count);

  /// No description provided for @ordersWaitingCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 order waiting for you} other{{count} orders waiting for you}}'**
  String ordersWaitingCount(int count);

  /// No description provided for @tourNewsSub.
  ///
  /// In en, this message translates to:
  /// **'Every notification, kept in one place'**
  String get tourNewsSub;

  /// No description provided for @tourNewsOpenBody.
  ///
  /// In en, this message translates to:
  /// **'Everything the gym sends you is kept here, even a notification you missed or turned off. The number shows what you haven\'t read.'**
  String get tourNewsOpenBody;

  /// No description provided for @tourNewsFilterTitle.
  ///
  /// In en, this message translates to:
  /// **'All or unread'**
  String get tourNewsFilterTitle;

  /// No description provided for @tourNewsFilterBody.
  ///
  /// In en, this message translates to:
  /// **'Show everything, or only what you haven\'t read yet.'**
  String get tourNewsFilterBody;

  /// No description provided for @tourNewsRowTitle.
  ///
  /// In en, this message translates to:
  /// **'One news item'**
  String get tourNewsRowTitle;

  /// No description provided for @tourNewsRowBody.
  ///
  /// In en, this message translates to:
  /// **'Unread items are bold and have a dot. Tap one to read it and open the right screen.'**
  String get tourNewsRowBody;

  /// No description provided for @tourNewsMarkAllBody.
  ///
  /// In en, this message translates to:
  /// **'Mark everything on screen as read in one tap.'**
  String get tourNewsMarkAllBody;

  /// No description provided for @tourNotifyNewsBody.
  ///
  /// In en, this message translates to:
  /// **'Missed one? Every notification is also kept in News, here in Account.'**
  String get tourNotifyNewsBody;

  /// No description provided for @homeBookClass.
  ///
  /// In en, this message translates to:
  /// **'Book a class'**
  String get homeBookClass;

  /// No description provided for @homeBookClassHint.
  ///
  /// In en, this message translates to:
  /// **'No class booked yet. See what\'s on.'**
  String get homeBookClassHint;

  /// No description provided for @tourHomeBookBody.
  ///
  /// In en, this message translates to:
  /// **'No class booked yet? The next one you can book shows here when there is one. Tap the card to see its day in Schedule.'**
  String get tourHomeBookBody;

  /// No description provided for @classDetailsHint.
  ///
  /// In en, this message translates to:
  /// **'Show class details'**
  String get classDetailsHint;

  /// No description provided for @addToCalendar.
  ///
  /// In en, this message translates to:
  /// **'Add to calendar'**
  String get addToCalendar;

  /// No description provided for @calendarFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open your calendar.'**
  String get calendarFailed;

  /// No description provided for @restChannelName.
  ///
  /// In en, this message translates to:
  /// **'Rest timer'**
  String get restChannelName;

  /// No description provided for @restNotifTitle.
  ///
  /// In en, this message translates to:
  /// **'Resting'**
  String get restNotifTitle;

  /// No description provided for @restNotifBody.
  ///
  /// In en, this message translates to:
  /// **'Your next set starts when this reaches zero.'**
  String get restNotifBody;

  /// No description provided for @restOverTitle.
  ///
  /// In en, this message translates to:
  /// **'Rest is over'**
  String get restOverTitle;

  /// No description provided for @restOverBody.
  ///
  /// In en, this message translates to:
  /// **'Time for your next set.'**
  String get restOverBody;

  /// No description provided for @progressTitle.
  ///
  /// In en, this message translates to:
  /// **'Your progress'**
  String get progressTitle;

  /// No description provided for @progressWeekStreak.
  ///
  /// In en, this message translates to:
  /// **'Weeks in a row'**
  String get progressWeekStreak;

  /// No description provided for @progressThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Visits this month'**
  String get progressThisMonth;

  /// No description provided for @progressTotal.
  ///
  /// In en, this message translates to:
  /// **'Total visits'**
  String get progressTotal;

  /// No description provided for @progressStartStreak.
  ///
  /// In en, this message translates to:
  /// **'Visit this week to start a streak.'**
  String get progressStartStreak;

  /// No description provided for @progressKeepStreak.
  ///
  /// In en, this message translates to:
  /// **'Come at least once a week to keep it going.'**
  String get progressKeepStreak;

  /// No description provided for @progressNextBadge.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 more visit to your {milestone}-visit badge} other{{count} more visits to your {milestone}-visit badge}}'**
  String progressNextBadge(int count, int milestone);

  /// No description provided for @progressAllBadges.
  ///
  /// In en, this message translates to:
  /// **'Every badge earned. Legend!'**
  String get progressAllBadges;

  /// No description provided for @progressBadges.
  ///
  /// In en, this message translates to:
  /// **'Badges earned: {earned} of {all}'**
  String progressBadges(int earned, int all);

  /// No description provided for @tourHomeProgressBody.
  ///
  /// In en, this message translates to:
  /// **'Your visits this month and your week streak. Come at least once a week to keep it going. Tap to see every visit and your badges.'**
  String get tourHomeProgressBody;

  /// No description provided for @badgesTitle.
  ///
  /// In en, this message translates to:
  /// **'Your badges'**
  String get badgesTitle;

  /// No description provided for @tourBadgesBody.
  ///
  /// In en, this message translates to:
  /// **'Badges for weeks in a row and for total visits. Every visit gets you closer to the next one.'**
  String get tourBadgesBody;

  /// No description provided for @progressBadgeVisits.
  ///
  /// In en, this message translates to:
  /// **'visits'**
  String get progressBadgeVisits;

  /// No description provided for @progressBadgeWeeks.
  ///
  /// In en, this message translates to:
  /// **'weeks'**
  String get progressBadgeWeeks;

  /// No description provided for @progressMonthRing.
  ///
  /// In en, this message translates to:
  /// **'{count} of {goal} visits this month'**
  String progressMonthRing(int count, int goal);

  /// No description provided for @progressBadgeA11y.
  ///
  /// In en, this message translates to:
  /// **'{count} {unit} badge, {state}'**
  String progressBadgeA11y(int count, String unit, String state);

  /// No description provided for @progressEarned.
  ///
  /// In en, this message translates to:
  /// **'earned'**
  String get progressEarned;

  /// No description provided for @progressLocked.
  ///
  /// In en, this message translates to:
  /// **'not earned yet'**
  String get progressLocked;

  /// No description provided for @phoneWidgetOff.
  ///
  /// In en, this message translates to:
  /// **'Not available at your gym.'**
  String get phoneWidgetOff;

  /// No description provided for @phoneWidgetWorkout.
  ///
  /// In en, this message translates to:
  /// **'Today\'s workout'**
  String get phoneWidgetWorkout;

  /// No description provided for @phoneWidgetWorkoutStale.
  ///
  /// In en, this message translates to:
  /// **'Open Forma to see today\'s workout.'**
  String get phoneWidgetWorkoutStale;

  /// No description provided for @phoneWidgetMyQr.
  ///
  /// In en, this message translates to:
  /// **'My QR'**
  String get phoneWidgetMyQr;

  /// No description provided for @phoneWidgetScan.
  ///
  /// In en, this message translates to:
  /// **'Scan class'**
  String get phoneWidgetScan;

  /// No description provided for @phoneWidgetRest.
  ///
  /// In en, this message translates to:
  /// **'Nothing planned today. Enjoy the rest.'**
  String get phoneWidgetRest;

  /// No description provided for @shareMonth.
  ///
  /// In en, this message translates to:
  /// **'Share my month'**
  String get shareMonth;

  /// No description provided for @shareAction.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get shareAction;

  /// No description provided for @shareSeeThrough.
  ///
  /// In en, this message translates to:
  /// **'See-through'**
  String get shareSeeThrough;

  /// No description provided for @shareSave.
  ///
  /// In en, this message translates to:
  /// **'Save to photos'**
  String get shareSave;

  /// No description provided for @shareSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved to your photos. Add it on top of your story as a photo.'**
  String get shareSaved;

  /// No description provided for @shareSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the picture. Allow access to photos in Settings and try again.'**
  String get shareSaveFailed;

  /// No description provided for @shareGymColours.
  ///
  /// In en, this message translates to:
  /// **'Gym colours'**
  String get shareGymColours;

  /// No description provided for @shareFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not share the picture. Try again.'**
  String get shareFailed;

  /// No description provided for @calendarDaysTrained.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day trained} other{{count} days trained}}, {month}'**
  String calendarDaysTrained(int count, String month);

  /// No description provided for @tourCalendarTitle.
  ///
  /// In en, this message translates to:
  /// **'Your month at a glance'**
  String get tourCalendarTitle;

  /// No description provided for @tourCalendarBody.
  ///
  /// In en, this message translates to:
  /// **'The filled days are the ones you came in. Use the arrows to see earlier months, and Share my month to send one as a picture with your gym\'s name. You can put your own photo behind it, or save a see-through one to place on your story.'**
  String get tourCalendarBody;

  /// No description provided for @classOnNow.
  ///
  /// In en, this message translates to:
  /// **'On now'**
  String get classOnNow;

  /// No description provided for @classStartsIn.
  ///
  /// In en, this message translates to:
  /// **'Starts in {time}'**
  String classStartsIn(String time);

  /// No description provided for @hoursLeft.
  ///
  /// In en, this message translates to:
  /// **'{hours}h'**
  String hoursLeft(int hours);

  /// No description provided for @hoursMinutesLeft.
  ///
  /// In en, this message translates to:
  /// **'{hours}h {minutes}m'**
  String hoursMinutesLeft(int hours, int minutes);

  /// No description provided for @recordBefore.
  ///
  /// In en, this message translates to:
  /// **'Before: {set}'**
  String recordBefore(String set);

  /// No description provided for @workoutLoggedCheer.
  ///
  /// In en, this message translates to:
  /// **'Workout logged. Nice work!'**
  String get workoutLoggedCheer;

  /// No description provided for @galleryTitle.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get galleryTitle;

  /// No description provided for @gallerySeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get gallerySeeAll;

  /// No description provided for @galleryPhotoCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 photo} other{{count} photos}}'**
  String galleryPhotoCount(int count);

  /// No description provided for @galleryPhotoOf.
  ///
  /// In en, this message translates to:
  /// **'Photo {index} of {count}'**
  String galleryPhotoOf(int index, int count);

  /// No description provided for @galleryPhotoFailed.
  ///
  /// In en, this message translates to:
  /// **'This photo did not load.'**
  String get galleryPhotoFailed;

  /// No description provided for @tourHomeGalleryBody.
  ///
  /// In en, this message translates to:
  /// **'Photos of the gym\'s branches. Tap one to see them all.'**
  String get tourHomeGalleryBody;

  /// No description provided for @healthTitle.
  ///
  /// In en, this message translates to:
  /// **'My health'**
  String get healthTitle;

  /// No description provided for @healthConnectTitle.
  ///
  /// In en, this message translates to:
  /// **'Connect your watch'**
  String get healthConnectTitle;

  /// No description provided for @healthPointReads.
  ///
  /// In en, this message translates to:
  /// **'Forma reads your daily steps, calories, sleep, heart rate and workouts from {hub}. It never changes them.'**
  String healthPointReads(String hub);

  /// No description provided for @healthPointWatchApp.
  ///
  /// In en, this message translates to:
  /// **'In your watch\'s app, such as Samsung Health or Garmin Connect, turn on sharing with {hub}. An Apple Watch does this by itself.'**
  String healthPointWatchApp(String hub);

  /// No description provided for @healthPointPrivate.
  ///
  /// In en, this message translates to:
  /// **'Only you can see these numbers in the app. Your gym and your coach can\'t.'**
  String get healthPointPrivate;

  /// No description provided for @healthPointDelete.
  ///
  /// In en, this message translates to:
  /// **'Disconnect at any time and Forma deletes the numbers it saved.'**
  String get healthPointDelete;

  /// No description provided for @healthConnectAction.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get healthConnectAction;

  /// No description provided for @healthInstall.
  ///
  /// In en, this message translates to:
  /// **'Get Health Connect'**
  String get healthInstall;

  /// No description provided for @healthNeedsApp.
  ///
  /// In en, this message translates to:
  /// **'Your phone needs the Health Connect app from Google Play, or its latest version.'**
  String get healthNeedsApp;

  /// No description provided for @healthUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This phone can\'t share health data with apps.'**
  String get healthUnavailable;

  /// No description provided for @healthNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'Forma is not allowed to read your health data. If nothing opens, allow Forma in your phone\'s Health Connect settings.'**
  String get healthNotAllowed;

  /// No description provided for @healthAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get healthAllow;

  /// No description provided for @healthNoData.
  ///
  /// In en, this message translates to:
  /// **'No health data yet. Check that your watch\'s app shares with {hub}, and that Forma is allowed to read it.'**
  String healthNoData(String hub);

  /// No description provided for @healthToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get healthToday;

  /// No description provided for @healthSteps.
  ///
  /// In en, this message translates to:
  /// **'Steps'**
  String get healthSteps;

  /// No description provided for @healthSleep.
  ///
  /// In en, this message translates to:
  /// **'Sleep, hours'**
  String get healthSleep;

  /// No description provided for @healthActiveKcal.
  ///
  /// In en, this message translates to:
  /// **'Active kcal'**
  String get healthActiveKcal;

  /// No description provided for @healthHeartRate.
  ///
  /// In en, this message translates to:
  /// **'Avg heart rate'**
  String get healthHeartRate;

  /// No description provided for @healthRestingHeartRate.
  ///
  /// In en, this message translates to:
  /// **'Resting heart rate'**
  String get healthRestingHeartRate;

  /// No description provided for @healthStepsWeek.
  ///
  /// In en, this message translates to:
  /// **'Steps, last 7 days'**
  String get healthStepsWeek;

  /// No description provided for @healthNone.
  ///
  /// In en, this message translates to:
  /// **'no data'**
  String get healthNone;

  /// No description provided for @healthWorkouts.
  ///
  /// In en, this message translates to:
  /// **'Workouts from your watch'**
  String get healthWorkouts;

  /// No description provided for @healthMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count} min'**
  String healthMinutes(int count);

  /// No description provided for @healthKcal.
  ///
  /// In en, this message translates to:
  /// **'{count} kcal'**
  String healthKcal(int count);

  /// No description provided for @healthFrom.
  ///
  /// In en, this message translates to:
  /// **'From {sources}'**
  String healthFrom(String sources);

  /// No description provided for @healthSynced.
  ///
  /// In en, this message translates to:
  /// **'Last synced {time}'**
  String healthSynced(String time);

  /// No description provided for @healthDisconnect.
  ///
  /// In en, this message translates to:
  /// **'Disconnect and delete'**
  String get healthDisconnect;

  /// No description provided for @healthDisconnectQuestion.
  ///
  /// In en, this message translates to:
  /// **'Disconnect your watch?'**
  String get healthDisconnectQuestion;

  /// No description provided for @healthDisconnectBody.
  ///
  /// In en, this message translates to:
  /// **'Forma deletes the health numbers it saved and stops reading new ones on this phone. Your watch and its own app keep theirs.'**
  String get healthDisconnectBody;

  /// No description provided for @healthDisconnected.
  ///
  /// In en, this message translates to:
  /// **'Disconnected. Your health data was deleted from Forma.'**
  String get healthDisconnected;

  /// No description provided for @healthRun.
  ///
  /// In en, this message translates to:
  /// **'Run'**
  String get healthRun;

  /// No description provided for @healthWalk.
  ///
  /// In en, this message translates to:
  /// **'Walk'**
  String get healthWalk;

  /// No description provided for @healthRide.
  ///
  /// In en, this message translates to:
  /// **'Bike ride'**
  String get healthRide;

  /// No description provided for @healthSwim.
  ///
  /// In en, this message translates to:
  /// **'Swim'**
  String get healthSwim;

  /// No description provided for @healthStrength.
  ///
  /// In en, this message translates to:
  /// **'Strength training'**
  String get healthStrength;

  /// No description provided for @healthYoga.
  ///
  /// In en, this message translates to:
  /// **'Yoga'**
  String get healthYoga;

  /// No description provided for @healthWorkout.
  ///
  /// In en, this message translates to:
  /// **'Workout'**
  String get healthWorkout;

  /// No description provided for @tourHealthSub.
  ///
  /// In en, this message translates to:
  /// **'Steps, sleep and heart rate from your watch'**
  String get tourHealthSub;

  /// No description provided for @tourHealthBody.
  ///
  /// In en, this message translates to:
  /// **'Connect your watch here to see your steps, sleep, heart rate and workouts in the app. Only you can see them.'**
  String get tourHealthBody;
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
