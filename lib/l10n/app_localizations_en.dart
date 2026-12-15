// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get platformTagline => 'Gym & Fitness Management Platform';

  @override
  String get memberSignIn => 'Member sign in';

  @override
  String get signInHint =>
      'Use the username and password your gym sent you on WhatsApp.';

  @override
  String get usernameLabel => 'Username';

  @override
  String get usernameRequired => 'Username is required';

  @override
  String get usernameFormat =>
      'Use the username from your WhatsApp message, like gym.1024 or gym.g512';

  @override
  String get passwordLabel => 'Password';

  @override
  String get passwordHint => 'Enter your password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get showPassword => 'Show password';

  @override
  String get passwordRequired => 'Password is required';

  @override
  String get signIn => 'Sign In';

  @override
  String get forgotPassword =>
      'Forgot your password? Ask the gym reception to send a new one.';

  @override
  String copyright(int year) {
    return '© $year Forma. All rights reserved.';
  }

  @override
  String get wrongCredentials => 'Wrong username or password';

  @override
  String get tabHome => 'Home';

  @override
  String get tabWelcome => 'Welcome';

  @override
  String get tabPackages => 'Packages';

  @override
  String get tabCheckIns => 'Check-ins';

  @override
  String get tabAccount => 'Account';

  @override
  String greeting(String name) {
    return 'Hi, $name';
  }

  @override
  String get membershipOnHold =>
      'Your membership is on hold. Please talk to reception.';

  @override
  String suspendedUntil(String date) {
    return 'Suspended until $date.';
  }

  @override
  String frozenUntil(String date) {
    return 'Membership frozen until $date.';
  }

  @override
  String get frozen => 'Membership frozen.';

  @override
  String get showAtReception => 'Show this at reception';

  @override
  String get noMemberIdYet => 'No member ID yet';

  @override
  String memberNumber(String code) {
    return 'Member #$code';
  }

  @override
  String get noActivePackage =>
      'No active package. Ask reception about memberships.';

  @override
  String sessionsLeftOf(int left, int total) {
    return '$left of $total sessions left';
  }

  @override
  String startsOn(String date) {
    return 'Starts $date';
  }

  @override
  String endsOnDaysLeft(String date, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days left',
      one: '1 day left',
      zero: 'last day',
    );
    return 'Ends $date · $_temp0';
  }

  @override
  String get personalTraining => 'Personal training';

  @override
  String expiresOn(String date) {
    return 'Expires $date';
  }

  @override
  String get tryAgain => 'Try again';

  @override
  String guestWelcomeTitle(String gym) {
    return 'Welcome to $gym';
  }

  @override
  String get guestBadge => 'Guest account';

  @override
  String get guestWelcomeBody =>
      'You are registered with the gym as a guest. Visit reception to choose a package and become a member.';

  @override
  String get messageGymWhatsapp => 'Message the gym on WhatsApp';

  @override
  String get noPackages => 'No packages yet.';

  @override
  String get start => 'Start';

  @override
  String get end => 'End';

  @override
  String get sessions => 'Sessions';

  @override
  String sessionsUsedLeft(int used, int left) {
    return '$used used · $left left';
  }

  @override
  String get sessionCredits => 'Session credits';

  @override
  String countOfTotal(int count, int total) {
    return '$count of $total';
  }

  @override
  String get freezeAllowance => 'Freeze allowance';

  @override
  String daysCount(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get invitations => 'Invitations';

  @override
  String get noCheckIns => 'No check-ins yet.';

  @override
  String get checkInSession => 'Session';

  @override
  String get checkInGym => 'Gym visit';

  @override
  String get memberIdLabel => 'Member ID';

  @override
  String get guestIdLabel => 'System ID';

  @override
  String get phone => 'Phone';

  @override
  String get birthdate => 'Birthdate';

  @override
  String get branch => 'Branch';

  @override
  String get coach => 'Coach';

  @override
  String get changePassword => 'Change password';

  @override
  String get signOut => 'Sign out';

  @override
  String get poweredBy => 'Powered by Forma';

  @override
  String get signOutQuestion => 'Sign out?';

  @override
  String get signOutBody =>
      'You will need your username and password to sign in again.';

  @override
  String get cancel => 'Cancel';

  @override
  String get language => 'Language';

  @override
  String get languagePhone => 'Phone language';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageArabic => 'العربية';

  @override
  String get appearance => 'Appearance';

  @override
  String get appearancePhone => 'Same as phone';

  @override
  String get appearanceLight => 'Light';

  @override
  String get appearanceDark => 'Dark';

  @override
  String get useAtLeast8 => 'Use at least 8 characters';

  @override
  String get useLetterAndNumber => 'Use at least one letter and one number';

  @override
  String get differentPassword =>
      'Choose a password different from the current one';

  @override
  String get passwordChanged => 'Password changed';

  @override
  String get welcomeChoosePassword =>
      'Welcome! Choose your own password to replace the one your gym sent you.';

  @override
  String get currentPassword => 'Current password';

  @override
  String get currentPasswordRequired => 'Current password is required';

  @override
  String get newPassword => 'New password';

  @override
  String get newPasswordHelper => '8+ characters, a letter and a number';

  @override
  String get confirmNewPassword => 'Confirm new password';

  @override
  String get passwordsDoNotMatch => 'Passwords do not match';

  @override
  String get savePassword => 'Save password';

  @override
  String get statusActive => 'Active';

  @override
  String get statusUpcoming => 'Upcoming';

  @override
  String get statusExpired => 'Expired';

  @override
  String get statusCompleted => 'Completed';

  @override
  String get statusUsedUp => 'Used up';

  @override
  String get statusClosed => 'Closed';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get statusRefunded => 'Refunded';

  @override
  String get statusTransferred => 'Transferred';

  @override
  String get tabShop => 'Shop';

  @override
  String get tabSchedule => 'Schedule';

  @override
  String get tabActivity => 'My activity';

  @override
  String get visitReception => 'To subscribe or book, visit reception.';

  @override
  String priceEgp(String amount) {
    return '$amount EGP';
  }

  @override
  String durationMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months',
      one: '1 month',
    );
    return '$_temp0';
  }

  @override
  String gymVisits(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gym visits',
      one: '1 gym visit',
    );
    return '$_temp0';
  }

  @override
  String get unlimitedGym => 'Unlimited gym access';

  @override
  String get allClasses => 'All classes';

  @override
  String classesList(String names) {
    return 'Classes: $names';
  }

  @override
  String classCredits(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count class credits',
      one: '1 class credit',
    );
    return '$_temp0';
  }

  @override
  String freePtSessions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count free PT sessions',
      one: '1 free PT session',
    );
    return '$_temp0';
  }

  @override
  String freezeUpTo(int count) {
    return 'Freeze up to $count days';
  }

  @override
  String guestInvitations(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count guest invitations',
      one: '1 guest invitation',
    );
    return '$_temp0';
  }

  @override
  String sharedBy(int count) {
    return 'Shared by $count people';
  }

  @override
  String giftFreezeDays(int count) {
    return 'Gift: $count extra freeze days';
  }

  @override
  String giftInvitations(int count) {
    return 'Gift: $count extra invitations';
  }

  @override
  String giftPtSessions(int count) {
    return 'Gift: $count PT sessions';
  }

  @override
  String giftClassCredits(int count) {
    return 'Gift: $count class credits';
  }

  @override
  String giftItem(String name) {
    return 'Gift: $name';
  }

  @override
  String branchesList(String names) {
    return 'Branches: $names';
  }

  @override
  String get dropInsTitle => 'Drop-ins';

  @override
  String get dropInsHint => 'Pay for one visit, no membership needed.';

  @override
  String get gymDayPass => 'Gym day pass';

  @override
  String gymDayPassBranch(String branch) {
    return 'Gym day pass · $branch';
  }

  @override
  String get catalogLoadFailed =>
      'Could not load the gym\'s offers. Pull to try again.';

  @override
  String get noPackagesYet => 'No packages to show yet.';

  @override
  String get youreIn => 'You\'re in';

  @override
  String seatsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seats left',
      one: '1 seat left',
    );
    return '$_temp0';
  }

  @override
  String get classFull => 'Full';

  @override
  String get joinWaitlist => 'Join waitlist';

  @override
  String get leaveWaitlist => 'Leave waitlist';

  @override
  String waitlistPosition(int position) {
    return '#$position on waitlist';
  }

  @override
  String waitlistWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count waiting',
      one: '1 waiting',
    );
    return '$_temp0';
  }

  @override
  String get claimSpot => 'Claim spot';

  @override
  String spotHeldFor(String time) {
    return 'Held for you · $time';
  }

  @override
  String get waitlistJoinTitle => 'Join the waitlist?';

  @override
  String get waitlistJoinBody =>
      'If a spot opens, we hold it for you for a short time and send you a notification. Claim it in the app before the hold ends. The waitlist closes an hour before the class.';

  @override
  String get waitlistJoined => 'You\'re on the waitlist';

  @override
  String get waitlistLeft => 'You left the waitlist';

  @override
  String get waitlistLeaveConfirm => 'Leave the waitlist?';

  @override
  String get waitlistLeaveHeldBody =>
      'The spot held for you goes to the next person in line.';

  @override
  String get spotClaimed => 'Spot claimed. You\'re booked.';

  @override
  String dropInPrice(String amount) {
    return 'Drop-in $amount EGP';
  }

  @override
  String get scheduleLoadFailed =>
      'Could not load the class schedule. Pull to try again.';

  @override
  String noClassesNextDays(int count) {
    return 'No classes in the next $count days.';
  }

  @override
  String get allBranches => 'All branches';

  @override
  String get bookClass => 'Book';

  @override
  String get bookDropIn => 'Book · pay at the gym';

  @override
  String get bookingConfirmTitle => 'Book this class?';

  @override
  String get bookingIncluded =>
      'Included in your package. Show your check-in code when you arrive.';

  @override
  String bookingDropInBody(String amount) {
    return 'This class is not in your package. Pay $amount EGP at reception when you arrive.';
  }

  @override
  String get bookingDropInBodyNoPrice =>
      'This class is not in your package. Pay at reception when you arrive.';

  @override
  String get confirmBooking => 'Book it';

  @override
  String get bookingDone => 'You\'re booked. See you there!';

  @override
  String get cancelBooking => 'Cancel booking';

  @override
  String get cancelBookingConfirm => 'Cancel your place in this class?';

  @override
  String get bookingCancelled => 'Booking cancelled.';

  @override
  String cancelUntil(int hours) {
    return 'You can cancel up to $hours hours before the class.';
  }

  @override
  String get keepIt => 'Keep it';

  @override
  String get bookedLabel => 'Booked';

  @override
  String get bookedPayAtGym => 'Booked · pay at the gym';

  @override
  String get inYourPackage => 'In your package';

  @override
  String get orderPayAtGym => 'Order, pay at the gym';

  @override
  String get payAtGymHint => 'Order here, then pay at reception.';

  @override
  String orderConfirmTitle(String name) {
    return 'Order $name?';
  }

  @override
  String orderConfirmBody(String amount, int hours) {
    return 'Reception will have it ready. Pay $amount EGP at the gym within $hours hours.';
  }

  @override
  String orderConfirmBodyNoPrice(int hours) {
    return 'Reception will have it ready. Pay at the gym within $hours hours.';
  }

  @override
  String get placeOrder => 'Place order';

  @override
  String get orderPlacedTitle => 'Order placed';

  @override
  String get orderPlacedBody => 'Show this number at reception to pay:';

  @override
  String get done => 'Done';

  @override
  String get tabBookings => 'Bookings';

  @override
  String get tabOrders => 'Orders';

  @override
  String get tabRequests => 'Requests';

  @override
  String get upcomingLabel => 'Upcoming';

  @override
  String get pastLabel => 'Past';

  @override
  String get noBookings => 'No bookings yet. Book a class from the schedule.';

  @override
  String get noOrders => 'No orders yet.';

  @override
  String get loadFailed => 'Could not load this. Pull to try again.';

  @override
  String get bookingAttended => 'Attended';

  @override
  String get bookingCancelledStatus => 'Cancelled';

  @override
  String get bookingMissed => 'Missed';

  @override
  String get orderStatusPending => 'Pay at reception';

  @override
  String get orderStatusDone => 'Done';

  @override
  String get orderStatusExpired => 'Expired';

  @override
  String get orderStatusCancelled => 'Cancelled';

  @override
  String orderHeldUntil(String when) {
    return 'Held until $when';
  }

  @override
  String orderNumber(String number) {
    return 'Order $number';
  }

  @override
  String classDropIn(String name) {
    return 'Class drop-in · $name';
  }

  @override
  String get cancelOrder => 'Cancel order';

  @override
  String get cancelOrderConfirm => 'Cancel this order?';

  @override
  String get orderCancelled => 'Order cancelled.';

  @override
  String get askFreeze => 'Ask for a freeze';

  @override
  String get askPt => 'Ask for a PT session';

  @override
  String freezeDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count freeze days left',
      one: '1 freeze day left',
      zero: 'No freeze days left',
    );
    return '$_temp0';
  }

  @override
  String get needPackageToFreeze =>
      'You need an active package to ask for a freeze.';

  @override
  String get freezeStartLabel => 'Start date';

  @override
  String get freezeDaysLabel => 'Days';

  @override
  String get noteOptional => 'Note (optional)';

  @override
  String get sendRequest => 'Send request';

  @override
  String get ptPreferredTime => 'When suits you?';

  @override
  String get ptPreferredHint => 'e.g. weekday evenings';

  @override
  String get ptDetailsRequired => 'Tell the gym when suits you.';

  @override
  String get requestSent => 'Request sent. The gym will answer here.';

  @override
  String requestFreezeTitle(int days, String date) {
    return 'Freeze $days days from $date';
  }

  @override
  String get requestPtTitle => 'PT session';

  @override
  String get requestPending => 'Waiting';

  @override
  String get requestApproved => 'Approved';

  @override
  String get requestDeclined => 'Declined';

  @override
  String get requestCancelled => 'Cancelled';

  @override
  String gymReply(String note) {
    return 'Gym: $note';
  }

  @override
  String get cancelRequest => 'Cancel request';

  @override
  String get noRequests => 'No requests yet.';

  @override
  String get requestWaiting => 'You already have a request like this waiting.';

  @override
  String get errSlotFull => 'This class is full.';

  @override
  String get errAlreadyBooked => 'You\'re already on this class.';

  @override
  String errBookingLimit(int count) {
    return 'You can hold up to $count upcoming bookings.';
  }

  @override
  String get errNotCovered =>
      'Your package doesn\'t include this class. Please ask reception.';

  @override
  String get errTooLateToCancel =>
      'It\'s too late to cancel in the app. Please contact the gym.';

  @override
  String get errSlotStarted => 'This class has already started.';

  @override
  String errOutsideWindow(int count) {
    return 'You can book up to $count days ahead.';
  }

  @override
  String get errOrderOpen =>
      'You already have a package order in progress. Finish or cancel it first.';

  @override
  String get errPackageGone => 'This package is no longer offered.';

  @override
  String get errFreezeLimit => 'You don\'t have enough freeze days left.';

  @override
  String get errAccountOnHold =>
      'Your account is on hold. Please ask reception.';

  @override
  String get errNotAvailable => 'This is not available at your gym right now.';

  @override
  String get payByInstapay => 'Pay by InstaPay';

  @override
  String get buyWithInstapay => 'Buy with InstaPay';

  @override
  String get buyPackage => 'Buy';

  @override
  String get payInstapayHint => 'Buy here and pay by InstaPay.';

  @override
  String get payBothHint => 'Buy here, then pay at reception or by InstaPay.';

  @override
  String get choosePaymentTitle => 'How do you want to pay?';

  @override
  String get payAtGymOption => 'Pay at the gym';

  @override
  String payAtGymOptionHint(int hours) {
    return 'Reception holds it for $hours hours.';
  }

  @override
  String get payInstapayOptionHint =>
      'Transfer now and send the screenshot here.';

  @override
  String instapayConfirmBody(String amount, int hours) {
    return 'You\'ll transfer $amount EGP by InstaPay, then send the screenshot within $hours hours.';
  }

  @override
  String get continueLabel => 'Continue';

  @override
  String get instapayAmount => 'Amount to transfer';

  @override
  String get instapayReference => 'Reference';

  @override
  String get instapayReferenceHint =>
      'Write this in the transfer note so the gym can find your payment.';

  @override
  String get instapaySendTo => 'Send to';

  @override
  String get instapayAddress => 'InstaPay address';

  @override
  String get instapayMobile => 'Mobile number';

  @override
  String get instapayAccountName => 'Account name';

  @override
  String get openInstapay => 'Open InstaPay';

  @override
  String get copyLabel => 'Copy';

  @override
  String get copiedLabel => 'Copied';

  @override
  String get instapaySteps =>
      'Transfer the exact amount, take a screenshot of the confirmation, then send it here.';

  @override
  String get sendScreenshot => 'Send screenshot';

  @override
  String get sendNewScreenshot => 'Send a new screenshot';

  @override
  String get sendingScreenshot => 'Sending…';

  @override
  String proofDueBy(String when) {
    return 'Send the screenshot by $when';
  }

  @override
  String proofRejected(String reason) {
    return 'The gym could not accept your screenshot: $reason';
  }

  @override
  String get proofSent => 'Screenshot sent. The gym is checking your payment.';

  @override
  String get paymentConfirmed =>
      'Payment confirmed. Reception is adding your package.';

  @override
  String get orderClosedNote => 'This order is closed.';

  @override
  String get orderStatusSendProof => 'Send screenshot';

  @override
  String get orderStatusChecking => 'Being checked';

  @override
  String get orderStatusPaid => 'Paid';

  @override
  String get viewPayment => 'Payment details';

  @override
  String get errProofLimit => 'Please contact the gym about this payment.';

  @override
  String get errProofClosed => 'This order can no longer take a screenshot.';

  @override
  String get errImageUnreadable =>
      'Could not open that image. Try another screenshot.';

  @override
  String get payByCard => 'Pay by card';

  @override
  String get payByCardOption => 'Pay by card now';

  @override
  String get payByCardOptionHint =>
      'On the gym\'s secure payment page. Done in a minute.';

  @override
  String get payManyHint => 'Buy here: pay by card, or choose another way.';

  @override
  String get payCardHint => 'Buy here and pay by card.';

  @override
  String get buyWithCard => 'Buy with card';

  @override
  String get cardChecking => 'Checking your payment…';

  @override
  String cardDeclined(String reason) {
    return 'The payment did not go through: $reason';
  }

  @override
  String get cardPackageHint =>
      'Your package is added as soon as the payment goes through.';

  @override
  String get cardClassHint =>
      'Your place is confirmed as soon as the payment goes through.';

  @override
  String cardHeldUntil(String when) {
    return 'Pay by $when to keep this order.';
  }

  @override
  String payAmountByCard(String amount) {
    return 'Pay $amount EGP by card';
  }

  @override
  String get orderNotPayable => 'This order can no longer be paid here.';

  @override
  String get cardSecureNote =>
      'Your card details go to the gym\'s payment provider, never to this app.';

  @override
  String get cardPaidTitle => 'Payment received';

  @override
  String get cardPaidNeedsGym =>
      'Payment received. The gym will finish adding your package. You do not need to pay again.';

  @override
  String get cardPaidPackage => 'Your package has been added.';

  @override
  String get cardPaidClass => 'Your place in the class is booked.';

  @override
  String get cardPaidFinishing => 'The gym is finishing your order.';

  @override
  String get cardFailedTitle => 'Payment not completed';

  @override
  String get cardPendingTitle => 'Still waiting for the bank';

  @override
  String get cardPendingBody =>
      'If you paid, your order updates in a minute. Check My orders.';

  @override
  String get cardClosedTitle => 'Order closed';

  @override
  String cardEnding(String last4) {
    return 'Card ending $last4';
  }

  @override
  String get bookingPayByCard => 'Pay to confirm';

  @override
  String get bookedPaid => 'Booked · paid';

  @override
  String get paidClassCancelHint => 'Paid by card. To cancel, contact the gym.';

  @override
  String get payNow => 'Pay now';

  @override
  String get orderStatusPayByCard => 'Waiting for card payment';

  @override
  String get orderStatusPaidCard => 'Paid';

  @override
  String get orderStatusRefunded => 'Refunded';

  @override
  String bookingDropInCardBody(String amount) {
    return 'This class is not in your package. Pay $amount EGP by card now to book your place.';
  }

  @override
  String get continueToPayment => 'Continue to payment';

  @override
  String get errPaidBooking =>
      'You paid for this class. Please contact the gym to cancel it.';

  @override
  String get errPaymentPage =>
      'The payment page could not open. Try again in a moment.';

  @override
  String get statSessionsLeft => 'Sessions left';

  @override
  String get statDaysLeft => 'Days left';

  @override
  String endsOn(String date) {
    return 'Ends $date';
  }

  @override
  String get nextClass => 'Next class';

  @override
  String minutesShort(int minutes) {
    return '$minutes min';
  }

  @override
  String get qrFullScreen => 'Show the QR code full screen';

  @override
  String get homeLoadFailed => 'Could not load your membership.';

  @override
  String get currencyEgp => 'EGP';

  @override
  String get packageOverline => 'Package';

  @override
  String get whatsIncluded => 'What\'s included';

  @override
  String get howToPay => 'How to pay';

  @override
  String get giftLabel => 'Gift';

  @override
  String get packageDetails => 'Details';

  @override
  String moreCount(int count) {
    return '+$count more';
  }

  @override
  String get noClassesThisDay => 'No classes on this day.';

  @override
  String get stepPlaced => 'Placed';

  @override
  String get stepPay => 'Pay';

  @override
  String get stepGymChecks => 'Gym checks';

  @override
  String get uploadScreenshotHint =>
      'Pick the transfer receipt from your photos.';

  @override
  String get accountProfile => 'Your details';

  @override
  String get accountSettings => 'Settings';

  @override
  String get guestWelcomeBodyShop =>
      'You are registered with the gym as a guest. Pick a package to become a member.';

  @override
  String get guestBrowsePackages => 'Browse packages';

  @override
  String get guestOtherWays => 'Other ways to join';

  @override
  String get guestVisitReception => 'Visit reception';

  @override
  String get guestVisitReceptionHint =>
      'The team can help you choose a package.';

  @override
  String get guestSeeSchedule => 'See the class schedule';

  @override
  String get guestHowToJoin => 'How to join';

  @override
  String get shopCategoriesTitle => 'Browse by category';

  @override
  String get shopAllPackages => 'All packages';

  @override
  String get shopOtherCategory => 'Other packages';

  @override
  String shopPackagesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count packages',
      one: '1 package',
    );
    return '$_temp0';
  }

  @override
  String get shopFrom => 'From';

  @override
  String get shopSearchHint => 'Search packages';

  @override
  String get shopNoMatches => 'No packages match your search.';

  @override
  String get shopLoadMoreFailed => 'Couldn\'t load more packages.';

  @override
  String shopShowingCount(int shown, int total) {
    return 'Showing $shown of $total';
  }

  @override
  String get coachingTab => 'Coaching';

  @override
  String get coachingToday => 'Today';

  @override
  String get coachingMyPlan => 'My plan';

  @override
  String get myProgress => 'InBody';

  @override
  String get coachingWorkout => 'Workout';

  @override
  String get coachingMeals => 'Meals';

  @override
  String get coachingRestDay => 'Rest day';

  @override
  String get coachingRestDayHint =>
      'No workout is scheduled for this day. Rest, or pick a day to train.';

  @override
  String get coachingPickDay => 'Train anyway';

  @override
  String get coachingNoPlan => 'Your coach hasn\'t shared a plan with you yet.';

  @override
  String get coachingPlanHidden => 'Your coach has paused this plan for now.';

  @override
  String get coachingPtExpired =>
      'Your PT period ended, so your plan is paused. Renew at reception to carry on.';

  @override
  String get coachingSetsDone => 'Sets done';

  @override
  String get coachingMealsDone => 'Meals done';

  @override
  String coachingSetLabel(int n) {
    return 'Set $n';
  }

  @override
  String get coachingWarmup => 'Warm-up';

  @override
  String get coachingReps => 'Reps';

  @override
  String get coachingKg => 'kg';

  @override
  String coachingRestSeconds(int seconds) {
    return 'Rest ${seconds}s';
  }

  @override
  String coachingTempo(String tempo) {
    return 'Tempo $tempo';
  }

  @override
  String get coachingRestTimer => 'Rest';

  @override
  String get coachingSkip => 'Skip';

  @override
  String get coachingWorkoutDone => 'Workout complete. Well done!';

  @override
  String coachingMarkSet(int n) {
    return 'Set $n done';
  }

  @override
  String get coachingKcal => 'kcal';

  @override
  String get coachingProtein => 'Protein';

  @override
  String get coachingCarbs => 'Carbs';

  @override
  String get coachingFat => 'Fat';

  @override
  String get coachingAteMeal => 'Ate this meal';

  @override
  String coachingOr(String name) {
    return 'or $name';
  }

  @override
  String get coachingSavedOffline =>
      'Saved on your phone. It will sync when you\'re back online.';

  @override
  String get coachingOfflineData =>
      'You\'re offline. Showing what\'s saved on your phone.';

  @override
  String get coachingPlanUpdated =>
      'Your coach updated your plan. Loading the new one.';

  @override
  String get coachingTooOld => 'Ticks can only be changed for the last 7 days.';

  @override
  String get coachingWorkoutPlan => 'Workout plan';

  @override
  String get coachingMealPlan => 'Meal plan';

  @override
  String get coachingDailyTargets => 'Daily targets';

  @override
  String get coachingAnyDay => 'Any day';

  @override
  String get coachingPreviousDay => 'Previous day';

  @override
  String get coachingNextDay => 'Next day';

  @override
  String get coachingBackToToday => 'Back to today';

  @override
  String get coachingStreak => 'Day streak';

  @override
  String get coachingActiveDays => 'Active days';

  @override
  String get coachingLast30Days => 'Last 30 days';

  @override
  String get coachingMeasurements => 'Measurements';

  @override
  String get coachingAddMeasurement => 'Add measurement';

  @override
  String get coachingNoMeasurements =>
      'No measurements yet. Add your weight or an InBody result.';

  @override
  String get coachingWeight => 'Weight';

  @override
  String get coachingBodyFat => 'Body fat';

  @override
  String get coachingMuscle => 'Muscle';

  @override
  String get coachingWeightKgLabel => 'Weight (kg)';

  @override
  String get coachingMuscleKgLabel => 'Skeletal muscle mass (kg)';

  @override
  String get coachingFatMassKgLabel => 'Body fat mass (kg)';

  @override
  String get coachingBodyFatPctLabel => 'Body fat (%)';

  @override
  String get coachingBmiLabel => 'BMI';

  @override
  String get coachingVisceralLabel => 'Visceral fat level';

  @override
  String get coachingBmrLabel => 'BMR (kcal)';

  @override
  String get coachingWaterLabel => 'Body water (L)';

  @override
  String get coachingInbodyScoreLabel => 'InBody score';

  @override
  String get coachingNotesLabel => 'Notes';

  @override
  String get coachingMeasuredOn => 'Date';

  @override
  String get coachingMoreFields => 'More InBody results';

  @override
  String get coachingWeightRequired => 'Enter your weight';

  @override
  String coachingNumberRange(String min, String max) {
    return 'Enter a number from $min to $max';
  }

  @override
  String get coachingSave => 'Save';

  @override
  String get coachingMeasurementSaved => 'Saved. Your coach can see it now.';

  @override
  String get coachingDelete => 'Delete';

  @override
  String get coachingDeleteTitle => 'Delete this entry?';

  @override
  String get coachingDeleteBody =>
      'Entries you added can be deleted for 24 hours.';

  @override
  String get coachingDeleted => 'Entry deleted';

  @override
  String get coachingAddedByGym => 'Added by your gym';

  @override
  String coachingCoachComment(String comment) {
    return 'Coach: $comment';
  }

  @override
  String get coachingSinceStart => 'Since your first entry';

  @override
  String get coachingWeightTrend => 'Weight trend';

  @override
  String get coachingHomeCardTitle => 'Today\'s plan';

  @override
  String get coachingHomeCardBody => 'Your workout and meals from your coach.';

  @override
  String get coachingOpenPlan => 'Open my plan';

  @override
  String coachingExerciseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count exercises',
      one: '1 exercise',
    );
    return '$_temp0';
  }

  @override
  String get coachingScanTitle => 'Scan your InBody printout';

  @override
  String get coachingScanBody =>
      'Take a photo or pick the PDF. We fill in the numbers, then you check them.';

  @override
  String get coachingScanCamera => 'Take photo';

  @override
  String get coachingScanGallery => 'Choose photo';

  @override
  String get coachingScanPdf => 'Choose PDF';

  @override
  String get coachingScanAgain => 'Scan again';

  @override
  String get coachingScanning => 'Reading your printout…';

  @override
  String get coachingScanReview =>
      'Check every number against your printout before saving. The reader can make mistakes.';

  @override
  String get coachingScanReadField => 'Read from your printout. Check it.';

  @override
  String get coachingScanDroppedField =>
      'Couldn\'t read this clearly. Type it from the printout.';

  @override
  String get coachingScanConfirm =>
      'I checked these numbers against my printout';

  @override
  String get coachingScanConfirmRequired =>
      'Tick the box once you\'ve checked the numbers.';

  @override
  String get coachingScanAttachFailed =>
      'Saved, but the printout couldn\'t be attached.';

  @override
  String get coachingScanPrintout => 'Your printout';

  @override
  String get coachingProteinLabel => 'Protein (kg)';

  @override
  String get coachingMineralLabel => 'Minerals (kg)';

  @override
  String get coachingScanUnsureField =>
      'Check this one carefully: it was hard to read.';

  @override
  String get privacyAndData => 'Privacy and data';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteAccountIntro =>
      'This deletes your account in the app. You will be signed out on every phone.';

  @override
  String get deleteAccountRemoves =>
      'Removed now: your app login and password, and the phones registered for notifications.';

  @override
  String get deleteAccountGymKeeps =>
      'Your gym keeps its own records of your membership, subscriptions, payments and attendance. To have those erased, ask your gym.';

  @override
  String get deleteAccountComeBack =>
      'To use the app again later, ask your gym for a new login.';

  @override
  String get deleteAccountPasswordHelper =>
      'Enter your password to confirm it is you.';

  @override
  String get deleteAccountQuestion => 'Delete your account?';

  @override
  String get deleteAccountConfirmBody =>
      'You will be signed out and cannot sign in with this username and password again. This cannot be undone.';

  @override
  String get accountDeletedNotice => 'Your account was deleted.';

  @override
  String get cardChoiceTitle => 'What are you checking in for?';

  @override
  String get cardChoiceBody => 'You tapped your card. Choose one.';

  @override
  String cardChoiceBodyAt(String branch) {
    return 'You tapped your card at $branch. Choose one.';
  }

  @override
  String get cardChoiceClass => 'Booked class';

  @override
  String get cardChoicePt => 'Personal training session';

  @override
  String get cardChoiceOpenGym => 'Open gym';

  @override
  String get cardChoiceDone => 'You\'re checked in.';

  @override
  String get cardChoiceExpired =>
      'This check-in timed out. Ask the front desk to check you in.';

  @override
  String get cardChoiceLater => 'Not now';

  @override
  String get gymBusynessTitle => 'How busy is the gym';

  @override
  String get peakHoursTitle => 'Peak hours';

  @override
  String get busyQuiet => 'Quiet';

  @override
  String get busyModerate => 'Moderate';

  @override
  String get busyBusy => 'Busy';

  @override
  String get busyPacked => 'Packed';

  @override
  String capacityNow(int percent) {
    return 'At $percent% capacity';
  }

  @override
  String get busyNowHint => 'Right now, based on check-ins';

  @override
  String busyNowWithCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count members in now',
      one: '1 member in now',
    );
    return '$_temp0';
  }

  @override
  String get peakNowChip => 'Peak';

  @override
  String peakUntil(String time) {
    return 'Peak hours until $time';
  }

  @override
  String peakToday(String start, String end) {
    return 'Peak today $start – $end';
  }

  @override
  String get peakOverToday => 'Peak hours are over for today';

  @override
  String get noPeakToday => 'No peak hours today';

  @override
  String get chooseBranch => 'Choose branch';

  @override
  String get homeOfflineSaved =>
      'You\'re offline. Showing your last saved details — your QR still works at reception.';

  @override
  String get homeRefreshFailedSaved =>
      'Could not refresh your membership. Showing your last saved details.';

  @override
  String get coachingMachine => 'Machine';

  @override
  String get coachingHowTo => 'How to do it';

  @override
  String get coachingTips => 'Tips';

  @override
  String get coachingWatchDemo => 'Watch demo';

  @override
  String get coachingNoSteps =>
      'No steps for this exercise yet. Ask your coach.';

  @override
  String coachingMuscleName(String muscle) {
    String _temp0 = intl.Intl.selectLogic(muscle, {
      'chest': 'Chest',
      'upper_back': 'Upper back',
      'lats': 'Lats',
      'lower_back': 'Lower back',
      'traps': 'Traps',
      'front_delts': 'Front delts',
      'side_delts': 'Side delts',
      'rear_delts': 'Rear delts',
      'biceps': 'Biceps',
      'triceps': 'Triceps',
      'forearms': 'Forearms',
      'abs': 'Abs',
      'obliques': 'Obliques',
      'glutes': 'Glutes',
      'quads': 'Quads',
      'hamstrings': 'Hamstrings',
      'adductors': 'Adductors',
      'abductors': 'Abductors',
      'calves': 'Calves',
      'neck': 'Neck',
      'full_body': 'Full body',
      'cardio': 'Cardio',
      'other': '$muscle',
    });
    return '$_temp0';
  }

  @override
  String get coachingMusclesWorked => 'Muscles worked';

  @override
  String coachingAlsoWorks(String muscles) {
    return 'Also works: $muscles';
  }

  @override
  String get classScanButton => 'Scan class QR';

  @override
  String get classScanTitle => 'Scan class QR';

  @override
  String get classScanHint =>
      'Point your camera at the QR code shown for your class.';

  @override
  String get classScanCameraFailed =>
      'Could not open the camera. Allow camera access in Settings and try again.';

  @override
  String get classScanNotClassCode => 'This isn\'t a class check-in code.';

  @override
  String get classScanExpired =>
      'This code has expired. Scan the code on the screen again.';

  @override
  String get classScanDone => 'You\'re checked into the class.';

  @override
  String classScanDoneCredits(int count) {
    return 'You\'re checked into the class · $count session credits left';
  }
}
