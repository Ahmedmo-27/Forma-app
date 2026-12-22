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
  String get errNoConnection =>
      'Could not reach the server. Check your connection and try again.';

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
  String get errPhotoAccess =>
      'Could not open your camera or photos. Allow access in Settings and try again.';

  @override
  String uploadTooBig(int mb) {
    return 'This file is over $mb MB. Choose a smaller one.';
  }

  @override
  String get uploadHintPhoto => 'JPG or PNG, up to 15 MB';

  @override
  String get uploadHintDocument => 'Photo or PDF (up to 40 pages), up to 15 MB';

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
  String get paidClassCancelHint => 'Already paid. To cancel, contact the gym.';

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
  String get errAlreadyCheckedIn => 'You are already checked in to this class.';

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
      'Removed now: your app login and password, the phones registered for notifications, and any health data synced from your watch.';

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

  @override
  String get trainingTab => 'My training';

  @override
  String get trainingHomeHint => 'Log your workouts and follow your progress';

  @override
  String get trainingLogWorkout => 'Log a workout';

  @override
  String get trainingEditWorkout => 'Change workout';

  @override
  String get trainingTips => 'For you';

  @override
  String get trainingRecords => 'Your records';

  @override
  String get trainingMyWorkouts => 'My workouts';

  @override
  String get trainingNoWorkouts =>
      'No workouts yet. Log your first one and we\'ll track your records.';

  @override
  String get coachNoteFromCoach => 'Your coach';

  @override
  String get coachNoteBadge => 'Coach left a note';

  @override
  String coachNoteFrom(String coach) {
    return 'From $coach';
  }

  @override
  String get coachMyCoachTab => 'My coach';

  @override
  String get coachNotesTitle => 'Notes from your coach';

  @override
  String get coachNotesEmpty =>
      'When your coach comments on a workout, the note shows here.';

  @override
  String get ptSessionsTitle => 'PT sessions';

  @override
  String ptSessionsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sessions left',
      one: '1 session left',
      zero: 'No sessions left',
    );
    return '$_temp0. A session is used when you check in at the desk.';
  }

  @override
  String get ptBook => 'Book';

  @override
  String get ptBookConfirmTitle => 'Book this time?';

  @override
  String ptBookConfirm(String when, int hours) {
    return '$when with your coach. You can cancel in the app up to $hours hours before.';
  }

  @override
  String get ptBooked => 'Booked. See you there!';

  @override
  String get ptCancel => 'Cancel';

  @override
  String get ptCancelled => 'Booking cancelled';

  @override
  String ptCancelUntil(int hours) {
    return 'You can cancel up to $hours hours before.';
  }

  @override
  String get ptCancelAskCoach =>
      'Too late to cancel in the app. Ask your coach.';

  @override
  String get ptFull => 'Full';

  @override
  String get ptNoTimes =>
      'Your coach hasn\'t opened times for the coming days yet.';

  @override
  String get ptAllBooked =>
      'Each booking holds one of your sessions, and they\'re all booked. Use one before booking another.';

  @override
  String get ptBookingNeedsPt =>
      'Booking times with your coach needs an active PT package.';

  @override
  String get ptStatusBooked => 'Booked';

  @override
  String get ptStatusAttended => 'Checked in';

  @override
  String get ptStatusUsed => 'Counted';

  @override
  String get ptStatusMissed => 'Missed';

  @override
  String get formClipsTitle => 'Form clips';

  @override
  String get formClipsSend => 'Send a form clip';

  @override
  String formClipsHint(int days) {
    return 'Film a set and your coach will check your form. Each clip is deleted $days days after you send it.';
  }

  @override
  String get formClipsHintKept =>
      'Film a set and your coach will check your form. Clips stay until you delete them.';

  @override
  String get formClipsSheetHint =>
      'You need a connection while the clip uploads.';

  @override
  String get formClipsExercise => 'Exercise (optional)';

  @override
  String get formClipsNote => 'Question for your coach (optional)';

  @override
  String formClipsRecord(int seconds) {
    return 'Record (up to $seconds s)';
  }

  @override
  String get formClipsChoose => 'Choose a video';

  @override
  String get formClipsSending => 'Sending your clip…';

  @override
  String get formClipsSent => 'Sent to your coach';

  @override
  String formClipsTooBig(int mb) {
    return 'This video is over $mb MB. Record it in 720p at 30 fps (see Camera tips).';
  }

  @override
  String formClipsDeletesOn(String date) {
    return 'Deleted on $date';
  }

  @override
  String get formClipsWaiting => 'Waiting for your coach';

  @override
  String get formClipsDelete => 'Delete clip';

  @override
  String get formClipsDeleteConfirm =>
      'Delete this clip? Your coach won\'t see it anymore.';

  @override
  String get formClipsUntitled => 'Form clip';

  @override
  String get formClipsVideoRemoved =>
      'Your coach deleted the video. Their note stays here.';

  @override
  String formClipsLimits(int seconds, int mb) {
    return 'Up to $seconds seconds and $mb MB. We shrink it to 720p before sending.';
  }

  @override
  String get formClipsTipsTitle => 'Camera tips for a small, clear video';

  @override
  String get formClipsTipsIos =>
      'Settings → Camera → Record Video → 720p HD at 30 fps.\nSettings → Camera → Formats → Most Compatible (plays on every computer).\nTurn off HDR Video, Cinematic and Action mode. Avoid 4K and 60 fps.';

  @override
  String get formClipsTipsAndroid =>
      'In the camera\'s video settings pick HD 720p (or 1080p) at 30 fps.\nTurn off 4K, 60 fps, HDR and Super steady.';

  @override
  String get formClipsTipsFraming =>
      'Film from the side with your whole body in frame, and keep the phone still (lean it on something).';

  @override
  String formClipsTooLong(int seconds) {
    return 'This video is longer than $seconds seconds. Trim it or record a shorter one.';
  }

  @override
  String formClipsPreparing(int percent) {
    return 'Preparing video… $percent%';
  }

  @override
  String formClipsSendingPercent(int percent) {
    return 'Sending… $percent%';
  }

  @override
  String get formClipsCancel => 'Cancel';

  @override
  String get formClipsCancelled => 'Clip not sent';

  @override
  String get formClipsUploadFailed =>
      'The upload stopped. Check your connection and try again.';

  @override
  String get trainingWaiting => 'Not sent yet';

  @override
  String get trainingWeekStreak => 'Week streak';

  @override
  String get trainingVisits => 'Visits';

  @override
  String trainingToMilestone(int left, int next) {
    String _temp0 = intl.Intl.pluralLogic(
      left,
      locale: localeName,
      other: '$left visits to reach $next',
      one: '1 visit to reach $next',
    );
    return '$_temp0';
  }

  @override
  String get trainingMeasurementsHint => 'Weight and InBody results';

  @override
  String get trainingPtHint => 'Meet the coaches and see how it works';

  @override
  String get trainingSeePt => 'See personal training';

  @override
  String trainingSeconds(int n) {
    return '$n sec';
  }

  @override
  String trainingMinutes(String n) {
    return '$n min';
  }

  @override
  String trainingKm(String n) {
    return '$n km';
  }

  @override
  String trainingReps(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n reps',
      one: '1 rep',
    );
    return '$_temp0';
  }

  @override
  String get trainingSecondsLabel => 'Seconds';

  @override
  String get trainingMinutesLabel => 'Minutes';

  @override
  String get trainingKmLabel => 'km';

  @override
  String get trainingTipRecordTitle => 'New record';

  @override
  String trainingTipRecord(String exercise, String set) {
    return '$exercise: $set. Your best so far.';
  }

  @override
  String trainingTipStallTitle(String exercise) {
    return '$exercise hasn\'t moved';
  }

  @override
  String trainingTipStall(int days) {
    return 'Your best is from $days days ago. Try more rest, fewer reps with more weight, or a different variation.';
  }

  @override
  String get trainingTipWeightTitle => 'Your weight is steady';

  @override
  String trainingTipWeight(int days) {
    return 'It hasn\'t changed in $days days. If you want it to, look at your food first.';
  }

  @override
  String trainingTipNoPlanTitle(int visits) {
    return '$visits visits in 30 days';
  }

  @override
  String get trainingTipNoPlan =>
      'You show up. A plan made for you would make those visits count more.';

  @override
  String trainingTipStreakTitle(int weeks) {
    return '$weeks weeks in a row';
  }

  @override
  String get trainingTipStreak => 'You trained every week. Keep it going.';

  @override
  String get trainingPrivacy =>
      'Only you can see this. If you start personal training, your coach will also see the workouts and measurements you logged before.';

  @override
  String get trainingPrivacyPt =>
      'Your coach can see the workouts you log here while your personal training is active.';

  @override
  String get trainingMeasurementPrivacy =>
      'Your coach sees your measurements only while you have personal training. That includes the ones you add before you start.';

  @override
  String get trainingName => 'Name (optional)';

  @override
  String get trainingNameHint => 'Leg day';

  @override
  String get trainingAddExercise => 'Add exercise';

  @override
  String get trainingRemoveExercise => 'Remove exercise';

  @override
  String get trainingAddSet => 'Add set';

  @override
  String trainingRemoveSet(int n) {
    return 'Remove set $n';
  }

  @override
  String get homeRenew => 'Renew package';

  @override
  String get trainingDraftTitle => 'Continue your workout?';

  @override
  String get trainingDraftBody =>
      'You started logging one and didn\'t save it.';

  @override
  String get trainingDraftDiscard => 'Start over';

  @override
  String get trainingDraftContinue => 'Continue';

  @override
  String get trainingCopyLast => 'Copy my last workout';

  @override
  String get trainingSearchExercise => 'Search exercises';

  @override
  String get trainingRecentExercises => 'Recent';

  @override
  String get trainingAllExercises => 'Exercise library';

  @override
  String get trainingNoExercises => 'No exercises found';

  @override
  String get trainingShowMore => 'Show more';

  @override
  String get trainingAddOneExercise => 'Add at least one exercise';

  @override
  String get trainingFillSets => 'Fill in every set, or remove the empty ones';

  @override
  String get trainingFillIn => 'Fill in';

  @override
  String get trainingSaved => 'Saved';

  @override
  String get trainingNotSaved =>
      'The gym\'s system couldn\'t save this workout. Check the date and the exercises.';

  @override
  String get trainingDeleteTitle => 'Delete this workout?';

  @override
  String get trainingDeleted => 'Workout deleted';

  @override
  String get trainingLeaveTitle => 'Leave without saving?';

  @override
  String get trainingLeaveBody => 'What you typed will be lost.';

  @override
  String get trainingLeave => 'Leave';

  @override
  String get ptHowTitle => 'How it works';

  @override
  String get ptHowPlanTitle => 'A plan made for you';

  @override
  String get ptHowPlan =>
      'Your coach writes your workouts and updates them as you improve.';

  @override
  String get ptHowSessionsTitle => 'One-to-one sessions';

  @override
  String get ptHowSessions =>
      'You train with your coach, who corrects your form.';

  @override
  String get ptHowFollowTitle => 'Someone follows up';

  @override
  String get ptHowFollow =>
      'Your coach sees what you log and tells you what to change.';

  @override
  String get ptSampleTitle => 'A sample training day';

  @override
  String get ptSampleNote => 'Only an example. Your coach writes yours.';

  @override
  String get ptSampleSquat => 'Squat';

  @override
  String get ptSampleSquatSets => '4 sets of 6–8 · rest 2 min';

  @override
  String get ptSampleBench => 'Bench press';

  @override
  String get ptSampleBenchSets => '3 sets of 8–10 · rest 90 sec';

  @override
  String get ptSampleRow => 'Seated row';

  @override
  String get ptSampleRowSets => '3 sets of 10–12 · rest 90 sec';

  @override
  String get ptSamplePlank => 'Plank';

  @override
  String get ptSamplePlankSets => '3 sets of 45 sec · rest 1 min';

  @override
  String get ptCoachesTitle => 'Our coaches';

  @override
  String get ptYourCoachTitle => 'Your coach';

  @override
  String get ptNoCoachYet =>
      'You don\'t have a coach yet. The gym will choose one for you.';

  @override
  String get ptCertificates => 'Certificates';

  @override
  String get ptResults => 'Client results';

  @override
  String get ptAskButton => 'I\'m interested in PT';

  @override
  String get ptAskTitle => 'Ask about personal training?';

  @override
  String get ptAskBody =>
      'The gym will contact you, with no charge and no commitment. If you start, your coach will see the workouts and measurements you already logged.';

  @override
  String get ptAskConfirm => 'Yes, contact me';

  @override
  String get ptStatusActive => 'Your personal training is active.';

  @override
  String get ptStatusPending =>
      'We got your request. The gym will contact you.';

  @override
  String ptStatusAssigned(String coach) {
    return '$coach is your coach and will talk to you about personal training.';
  }

  @override
  String get ptStatusAssignedNoName =>
      'A coach will talk to you about personal training.';

  @override
  String get ptStatusDeclined =>
      'The gym couldn\'t offer personal training last time. You can ask again.';

  @override
  String ptStatusDeclinedNote(String note) {
    return 'The gym answered: $note';
  }

  @override
  String get profilePhotoTitle => 'Your picture';

  @override
  String get profilePhotoHint =>
      'Only you see this picture in the app. The gym keeps its own photo for check-in.';

  @override
  String get profilePhotoCamera => 'Take photo';

  @override
  String get profilePhotoGallery => 'Choose photo';

  @override
  String get profilePhotoView => 'View picture';

  @override
  String get profilePhotoEdit => 'Crop or rotate';

  @override
  String get profilePhotoRotate => 'Rotate';

  @override
  String get profilePhotoEditHint => 'Drag to move. Pinch to zoom.';

  @override
  String get profilePhotoLoadFailed =>
      'Could not load your picture. Try again.';

  @override
  String get profilePhotoRemove => 'Remove picture';

  @override
  String get profilePhotoSaved => 'Picture saved';

  @override
  String get profilePhotoRemoved => 'Picture removed';

  @override
  String get checkInTitle => 'Weekly check-in';

  @override
  String get checkInNeedsPt =>
      'The weekly check-in is for members with personal training.';

  @override
  String get checkInHint =>
      'Tell your coach how this week went. 1 is low, 5 is high.';

  @override
  String get checkInEnergy => 'Energy';

  @override
  String get checkInSleep => 'Sleep';

  @override
  String get checkInStress => 'Stress';

  @override
  String get checkInWeight => 'Weight in kg (optional)';

  @override
  String get checkInComment => 'Anything your coach should know? (optional)';

  @override
  String get checkInSend => 'Send to my coach';

  @override
  String get checkInUpdate => 'Update check-in';

  @override
  String get checkInSent => 'Check-in sent to your coach';

  @override
  String get checkInDone => 'You sent this week\'s check-in';

  @override
  String get checkInEdit => 'Edit';

  @override
  String get checkInLastWeek => 'Your coach on last check-in';

  @override
  String get checkInWeightInvalid =>
      'Enter a weight between 20 and 400 kg, or leave it empty.';

  @override
  String get reportTitle => 'Monthly report';

  @override
  String get reportSubtitle => 'Your month with your coach';

  @override
  String get reportNeedsPt =>
      'The monthly report covers months with personal training.';

  @override
  String get reportPtSessions => 'PT sessions';

  @override
  String get reportVisits => 'Gym visits';

  @override
  String get reportWorkouts => 'Workouts logged';

  @override
  String get reportRecords => 'New records';

  @override
  String get reportPlanFollowed => 'Workout plan followed';

  @override
  String get reportMealsFollowed => 'Meal plan followed';

  @override
  String get reportWeight => 'Weight (kg)';

  @override
  String reportWeightChange(String start, String end) {
    return '$start → $end';
  }

  @override
  String reportNewRecords(String names) {
    return 'New records: $names';
  }

  @override
  String renewFewSessions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count PT sessions left',
      one: '1 PT session left',
      zero: 'No PT sessions left',
    );
    return '$_temp0';
  }

  @override
  String renewEnding(String date, int count) {
    return 'Your PT ends on $date with $count sessions unused';
  }

  @override
  String renewProgress(String items) {
    return 'Since you started: $items.';
  }

  @override
  String renewWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count workouts',
      one: '1 workout',
    );
    return '$_temp0';
  }

  @override
  String renewPtSessions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count PT sessions',
      one: '1 PT session',
    );
    return '$_temp0';
  }

  @override
  String renewRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count new records',
      one: '1 new record',
    );
    return '$_temp0';
  }

  @override
  String renewWeight(String change) {
    return '$change kg';
  }

  @override
  String get renewButton => 'Ask to renew personal training';

  @override
  String get renewRequested =>
      'Request sent. Your coach and the gym will contact you to renew.';

  @override
  String get helpTitle => 'Help & tutorials';

  @override
  String get helpSearch => 'Search tutorials';

  @override
  String get helpNoResults => 'No tutorials match your search.';

  @override
  String tourStepOf(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get tourNext => 'Next';

  @override
  String get tourSkip => 'Skip';

  @override
  String get tourDone => 'Done';

  @override
  String get tourClose => 'Close';

  @override
  String get tourOfferTitle => 'Take a quick tour?';

  @override
  String get tourOfferBody =>
      'A short walk through the app shows you where everything is. You can start it again any time from Account > Help & tutorials.';

  @override
  String get tourOfferStart => 'Start the tour';

  @override
  String get tourOfferLater => 'Not now';

  @override
  String get tourSecGettingStarted => 'Getting started';

  @override
  String get tourSecHome => 'Home & check-in';

  @override
  String get tourSecPackages => 'Packages & payments';

  @override
  String get tourSecClasses => 'Classes';

  @override
  String get tourSecOrders => 'Orders & requests';

  @override
  String get tourSecCoaching => 'Coaching';

  @override
  String get tourSecTraining => 'My training';

  @override
  String get tourSecAccount => 'Account';

  @override
  String get tourOverviewTitle => 'App tour';

  @override
  String get tourOverviewSub => 'What each tab is for';

  @override
  String get tourNavWelcome =>
      'Start here. See what the gym offers and how to join.';

  @override
  String get tourNavHome =>
      'Your pass for reception, your package at a glance, and today at the gym.';

  @override
  String get tourNavCoaching =>
      'Your coach\'s workout and nutrition plans, and your weekly check-in.';

  @override
  String get tourNavShop => 'Browse the gym\'s packages and class drop-ins.';

  @override
  String get tourNavSchedule => 'See the class timetable and book a place.';

  @override
  String get tourNavActivity =>
      'Your packages, check-ins, bookings, orders and requests, all in one place.';

  @override
  String get tourNavPackages =>
      'Your packages: what you have left and when each one ends.';

  @override
  String get tourNavCheckIns => 'Every visit you checked in at the gym.';

  @override
  String get tourNavTraining =>
      'Log your own workouts and follow your progress.';

  @override
  String get tourNavAccount =>
      'Your details, language, appearance, password, and this help.';

  @override
  String get tourHelpButtonTitle => 'Help on every screen';

  @override
  String get tourHelpButtonBody =>
      'Tap ? to see the tutorials for the screen you are on. On the first tab it shows all of them, with search. They are also in Account > Help & tutorials.';

  @override
  String get tourPhotoTitle => 'Your profile picture';

  @override
  String get tourPhotoSub => 'Add or change your own picture';

  @override
  String get tourPhotoBody =>
      'Tap your picture to take a photo or pick one from your phone. Once you have one, you can also use \"View picture\", \"Crop or rotate\" or \"Remove picture\". Only you see it. The photo the gym uses at check-in is separate.';

  @override
  String get tourLangTitle => 'Language and appearance';

  @override
  String get tourLangSub => 'Arabic or English, light or dark';

  @override
  String get tourLangBody =>
      'Pick Arabic or English, or follow your phone\'s language.';

  @override
  String get tourAppearanceBody =>
      'Choose light or dark, or follow your phone\'s setting.';

  @override
  String get tourPasswordSub => 'Set a new password for the app';

  @override
  String get tourPasswordBody =>
      'Open this to set a new password. You need your current password to do it.';

  @override
  String get tourQrTitle => 'Your check-in pass';

  @override
  String get tourQrSub => 'Show your QR code at reception';

  @override
  String get tourQrBody =>
      'Show this QR code at reception to check in. Tap it to open a big version that\'s easier to scan. It works without internet too, once the app has opened online.';

  @override
  String get tourScanSub => 'Check in to a class with its QR code';

  @override
  String get tourScanBody =>
      'In class, tap here and point your camera at the class\'s QR poster. That checks you in to the class. If the class uses session credits, you\'ll see how many you have left.';

  @override
  String get tourHomeTitle => 'Your Home screen';

  @override
  String get tourHomeSub => 'Your package, gym busyness and what\'s next';

  @override
  String get tourHomePackageTitle => 'Your package at a glance';

  @override
  String get tourHomePackageBody =>
      'Your current package: sessions left, days left and when it ends. Your check-in pass is right below it. If your membership is frozen or on hold, a notice shows above. When it is about to end, a button to renew shows here. Pull down to refresh.';

  @override
  String get tourHomeBusyBody =>
      'How full the gym is right now, how many members are in, and its usual peak hours. If the gym has more than one branch, pick the one you go to.';

  @override
  String get tourHomeNextClassBody =>
      'The next class you booked, with its time and whether it\'s paid.';

  @override
  String get tourHomePtBody =>
      'Your personal training sessions left, and when they expire.';

  @override
  String get tourShopTitle => 'Browse packages';

  @override
  String get tourShopBody =>
      'Everything the gym sells is here. If packages are grouped, open a group to see its packages and search them by name.';

  @override
  String get tourOpenPackageTitle => 'Open a package';

  @override
  String get tourOpenPackageBody =>
      'Tap a package to see its price, what it includes and the branches you can use it at.';

  @override
  String get tourDetailTitle => 'Price and what\'s included';

  @override
  String get tourDetailBody =>
      'The price, what you get, and the branches where you can use it.';

  @override
  String get tourDetailReceptionBody =>
      'The price, what you get, and the branches where you can use it. To join, visit reception and the team will set it up for you.';

  @override
  String get tourBrowseTitle => 'See the packages';

  @override
  String get tourBrowseSub => 'Prices and what each package includes';

  @override
  String get tourBuyTitle => 'Buy a package';

  @override
  String get tourBuySub => 'Pick a package and pay in the app';

  @override
  String get tourPayChooseBody =>
      'Choose how you want to pay. The button at the bottom changes to match.';

  @override
  String get tourPayCardTitle => 'Pay by card';

  @override
  String get tourPayCardBody =>
      'Pay on the gym\'s secure payment page. Your package is ready as soon as the payment goes through. If a payment doesn\'t go through, you can try again.';

  @override
  String get tourPayInstapayTitle => 'Pay by InstaPay';

  @override
  String tourPayInstapayBody(int hours) {
    return 'Transfer the amount by InstaPay, then send the screenshot of the transfer here within $hours hours. The gym checks it and activates your package.';
  }

  @override
  String get tourPayAtGymTitle => 'Pay at the gym';

  @override
  String tourPayAtGymBody(int hours) {
    return 'Order here and pay at reception. Reception holds the package for you for $hours hours.';
  }

  @override
  String get tourMyPackagesTitle => 'Your packages';

  @override
  String get tourMyPackagesSub => 'Sessions left, end dates and class credits';

  @override
  String get tourMyPackagesBody =>
      'Every package you\'ve had, newest first: sessions left, start and end dates, credits for each class, freeze days and guest invitations. When you buy one, it appears here.';

  @override
  String get tourCheckInsTitle => 'Your check-ins';

  @override
  String get tourCheckInsSub => 'Every visit, month by month';

  @override
  String get tourCheckInsBody =>
      'Every time you checked in, for the gym, a class or personal training, grouped by month with a count for each. Your visits appear here after your first check-in.';

  @override
  String get tourBookTitle => 'Book a class';

  @override
  String get tourBookSub => 'Pick a day and save your place';

  @override
  String get tourDaysTitle => 'Pick a day';

  @override
  String get tourDaysBody =>
      'Swipe through the coming days. Days with classes are shown in full colour.';

  @override
  String tourBookBody(int days, int count) {
    return 'Each class shows its time, coach and places left. Tap Book to save your place. You can book up to $days days ahead and have up to $count bookings at a time.';
  }

  @override
  String get tourWaitlistTitle => 'Join a waitlist';

  @override
  String get tourWaitlistSub => 'When a class is full';

  @override
  String get tourWaitlistBody =>
      'When a class is full, you can join its waitlist instead of booking, and see your place in line. If a place opens, we hold it for you for a short time and send a notification. Tap Claim spot before the countdown ends. You can leave the waitlist any time, and it closes an hour before the class.';

  @override
  String get tourDropInTitle => 'Drop in to a class';

  @override
  String get tourDropInSub => 'Pay for one class, no package needed';

  @override
  String get tourDropInPricesBody =>
      'The prices for a single visit or class, no membership needed.';

  @override
  String get tourDropInBody =>
      'A class that isn\'t in your package shows its drop-in price. Book it like any other class.';

  @override
  String get tourDropInCard => 'You can pay by card in the app.';

  @override
  String get tourDropInAtGym => 'You can pay at reception when you arrive.';

  @override
  String get tourMyBookingsTitle => 'Your bookings';

  @override
  String get tourMyBookingsSub => 'Upcoming and past classes, and cancelling';

  @override
  String get tourMyBookingsBody =>
      'Your upcoming classes come first, then past ones. Each shows whether it\'s confirmed or still needs paying. Your classes appear here once you book. Past ones show if you attended or missed them.';

  @override
  String get tourCancelBody =>
      'Tap Cancel booking on the card to free your place for someone else. For a class you already paid for, contact the gym instead.';

  @override
  String get tourOrdersTitle => 'Your orders';

  @override
  String get tourOrdersSub => 'Order code, status and paying';

  @override
  String get tourOrdersBody =>
      'Every package or class you ordered in the app, with its status. To pay at reception or by InstaPay, quote the big order code.';

  @override
  String get tourOrdersPayBody =>
      'An order that still needs paying shows what to do next: Pay now for a card, Send screenshot for InstaPay, or the date reception holds it until.';

  @override
  String get tourFreezeSub => 'Pause your package for a while';

  @override
  String get tourFreezeBody =>
      'Ask the gym to freeze your package for some days, up to the freeze days your package includes. The gym answers in the app. Choose the start date and how many days, and add a note if you like.';

  @override
  String get tourPtRequestSub => 'Ask for a personal training session';

  @override
  String get tourPtRequestBody =>
      'Tell the gym when you\'d like a personal training session. The team will contact you to arrange it.';

  @override
  String get tourOpenCoachingBody =>
      'Your coach\'s plans are here. Tap to open Coaching.';

  @override
  String get tourOpenTrainingBody =>
      'Your own workouts are here. Tap to open My training.';

  @override
  String get tourCoachTodayTitle => 'Today\'s plan';

  @override
  String get tourCoachTodaySub => 'Today\'s workout and meals';

  @override
  String get tourCoachTodayBody =>
      'Today\'s workout and meals from your coach. Tick what you did; it saves on its own, even without signal. You can go back up to 7 days to fill in what you missed.';

  @override
  String get tourCoachPlanTitle => 'Your full plan';

  @override
  String get tourCoachPlanSub => 'Every workout day and meal plan';

  @override
  String get tourCoachPlanBody =>
      'Your whole plan in one place: every workout day of the week, and each nutrition day with its meals and targets. Tap a day to open it, then tap an exercise to see how to do it.';

  @override
  String get tourMyCoachSub => 'Notes, form videos, check-ins and PT sessions';

  @override
  String get tourMyCoachBody =>
      'Your coach and their notes on your workouts. With personal training you can also send form videos, fill in the weekly check-in, and book a session at one of your coach\'s free times.';

  @override
  String get tourLogSub => 'Record a workout you did on your own';

  @override
  String get tourLogBody =>
      'Tap here to log a workout: give it a name if you like, pick the day, add exercises and enter your sets.';

  @override
  String get tourPtPreviewTitle => 'Personal training';

  @override
  String get tourPtPreviewSub => 'See how PT works and meet the coaches';

  @override
  String get tourPtPreviewBody =>
      'See how personal training works here, a sample plan and the coaches. If you\'re interested, tell the gym from there.';

  @override
  String get tourProgressSub => 'Measurements, InBody scan and day streak';

  @override
  String get tourProgressBody =>
      'Your body measurements, such as InBody results, live here. Tap to open them.';

  @override
  String get tourGuestSub => 'How to join the gym';

  @override
  String get tourGuestBody =>
      'You\'re registered as a guest for now. Visit reception to choose a package and become a member.';

  @override
  String get tourGuestShopBody =>
      'You\'re registered as a guest for now. Tap Browse packages to see what the gym offers and become a member.';

  @override
  String get tourGuestWaysTitle => 'Ways to join';

  @override
  String get tourGuestWaysBody =>
      'The reception team can help you choose a package.';

  @override
  String get tourGuestWhatsappBody =>
      'Tap the WhatsApp row to message the gym.';

  @override
  String get tourGuestScheduleBody =>
      'You can also open the class schedule from here.';

  @override
  String get tourContactTitle => 'Contact the gym';

  @override
  String get tourContactSub => 'Find the gym\'s WhatsApp number';

  @override
  String get tourContactBody =>
      'The gym\'s WhatsApp number is here at the top of Shop. Press and hold it to copy it.';

  @override
  String get tourNotifyTitle => 'Notifications';

  @override
  String get tourNotifySub => 'What the gym tells you, and in which language';

  @override
  String get tourNotifyBody =>
      'The app notifies you about things like orders, bookings and messages from the gym. Tap a notification to open the right screen. They come in the language you pick here. To turn them on or off, use your phone\'s settings.';

  @override
  String get tourCardTitle => 'If you have an entry card';

  @override
  String get tourCardBody =>
      'Some gyms give you a card to tap at the entrance. If you could be there for more than one thing, the app asks what you\'re checking in for: a booked class, personal training or open gym. Choose one and you\'re checked in.';

  @override
  String get tourBranchesTitle => 'Pick a branch';

  @override
  String get tourBranchesBody =>
      'Show classes at all branches, or only the one you go to.';

  @override
  String get tourSeeScheduleTitle => 'See the classes';

  @override
  String get tourSeeScheduleSub => 'Times, coaches and branches';

  @override
  String get tourSeeScheduleBody =>
      'Each class shows its time, length, coach and branch. To book a place, visit reception.';

  @override
  String get tourBookingPayBody =>
      'If you chose to pay for a class by card and didn\'t finish, tap Pay now on the booking. Your place is held only for a short time.';

  @override
  String get tourOrdersInstapayBody =>
      'Open the order to copy the gym\'s InstaPay details and the order code. Write the code in the transfer note, then send the screenshot. If the gym can\'t accept it, you\'ll see why and can send a new one. If the gym added a payment link, Open InstaPay takes you straight there.';

  @override
  String get tourOrdersCancelBody =>
      'Changed your mind? While an order is still waiting for payment, tap Cancel order on it.';

  @override
  String get tourRequestsTitle => 'Follow your requests';

  @override
  String get tourRequestsSub => 'The gym\'s answer, and cancelling';

  @override
  String get tourRequestsBody =>
      'Every freeze or personal training request you sent, with its status and the gym\'s reply. While one is still waiting, you can cancel it. Your requests appear here once you send one.';

  @override
  String get tourSetsTitle => 'Log your sets';

  @override
  String get tourSetsSub => 'Reps, weight, rest timer and past days';

  @override
  String get tourSetsBody =>
      'Tick each set when you finish it, and type the reps and weight you really did. Your coach can see them. On a rest day, you can pick a workout and train anyway.';

  @override
  String get tourRestBody =>
      'If the exercise has a rest time, a countdown starts when you tick a set. Tap Skip if you\'re ready sooner.';

  @override
  String get tourDaysBackTitle => 'Missed a day?';

  @override
  String get tourDaysBackBody =>
      'Use the arrows to go back up to 7 days and fill in what you did.';

  @override
  String get tourHowToTitle => 'How to do an exercise';

  @override
  String get tourHowToSub => 'Photos, machine, steps and tips';

  @override
  String get tourHowToBody =>
      'Tap an exercise with the info icon to see photos, the muscles it works, the machine, the steps and tips. Some have a demo video too. Under the name you may see the rest time and tempo. Exercises marked with the same letter are done together.';

  @override
  String get tourMealsTitle => 'Tick your meals';

  @override
  String get tourMealsSub => 'Meals, swaps and daily targets';

  @override
  String get tourMealsBody =>
      'Tick a whole meal, or only the items you ate. A line that starts with \"or\" is something you can eat instead.';

  @override
  String get tourRingsTitle => 'Calories and targets';

  @override
  String get tourRingsBody =>
      'The rings fill as you tick meals: calories, protein, carbs and fat against the day\'s targets from your coach.';

  @override
  String get tourOpenMyCoachBody =>
      'Everything between you and your coach is on this tab. Tap to open it.';

  @override
  String get tourNotesBody =>
      'The notes your coach leaves on your workouts appear here, newest first.';

  @override
  String get tourRenewTitle => 'Renew personal training';

  @override
  String get tourRenewBody =>
      'When your personal training is about to end, this card shows your progress so far. Tap the button to ask to renew, and the gym will contact you.';

  @override
  String get tourPtBookTitle => 'Book a PT session';

  @override
  String get tourPtBookSub => 'Pick one of your coach\'s free times';

  @override
  String get tourPtBookBody =>
      'Your coach\'s free times are listed by day. Tap one to book it. Booking holds one of your sessions, and it\'s used when you check in. Your bookings show here too, and you can cancel one until the time written on it. You\'ll also see how many sessions you have left and your last sessions.';

  @override
  String get tourWeeklyTitle => 'Weekly check-in';

  @override
  String get tourWeeklySub => 'Tell your coach how your week went';

  @override
  String get tourWeeklyBody =>
      'Rate your energy, sleep and stress from 1 to 5, add your weight or a comment if you like, then send. You can change it during the same week. Your coach\'s answer appears here.';

  @override
  String get tourClipsTitle => 'Send a form video';

  @override
  String get tourClipsSub => 'Let your coach check how you lift';

  @override
  String get tourClipsBody =>
      'Film a set or pick a video, and add the exercise and a note if you like. Stay online while it uploads. Your coach\'s note appears under the video, and you can delete a video any time. Tips on filming and the length limit show before you start, and you can cancel while it\'s sending.';

  @override
  String get tourReportBody =>
      'Open this to see a month with your coach: sessions, visits, workouts, new records, how much of the plan you followed, and your coach\'s notes. Pick an earlier month at the top. It also shows your meals, weight change and weekly check-ins when there are any.';

  @override
  String get tourLogTipsTitle => 'Log faster';

  @override
  String get tourLogTipsBody =>
      'Start from a copy of your last workout, or search the exercise library. An exercise you did before starts with its last numbers. No signal? The workout waits on your phone and goes up later. If the app closes before you save, you can continue where you stopped.';

  @override
  String get tourTrainProgTitle => 'Your training so far';

  @override
  String get tourTrainProgSub => 'Streak, tips, records and past workouts';

  @override
  String get tourStreakBody =>
      'How many weeks in a row you trained, your total visits, and how many are left to the next milestone.';

  @override
  String get tourTipsBody =>
      'Short tips based on your own training, such as a new record or a lift that stopped moving.';

  @override
  String get tourRecordsBody =>
      'Your best set for each exercise, and the day you did it.';

  @override
  String get tourWorkoutsBody =>
      'Every workout you logged, with a mark when your coach left a note. Tap one from the last 30 days to change or delete it.';

  @override
  String get tourHistoryBody =>
      'Your streak and active days. A stronger colour means you did more of that day\'s plan.';

  @override
  String get tourAddMeasureBody =>
      'Type your weight and any other numbers, or scan your InBody printout with the camera, a photo or a PDF. The app fills in the numbers; check each one before you save. Set the day you were measured if it wasn\'t today. Your coach sees your measurements only while you have personal training.';

  @override
  String get tourTrendBody =>
      'How your weight moved over time, and the change since your first measurement. Tap the line to see the weight on a day.';

  @override
  String get tourMeasureListBody =>
      'All your measurements, with the change from the one before and any comment from your coach. You can delete the ones you added.';

  @override
  String get tourDetailsTitle => 'Your details';

  @override
  String get tourDetailsSub => 'Your ID, phone, branch and coach';

  @override
  String get tourDetailsBody =>
      'What the gym has on file for you, such as your ID number, phone and branch. If something is wrong, ask reception to change it.';

  @override
  String get tourPrivacyTitle => 'Privacy and signing out';

  @override
  String get tourPrivacySub => 'Privacy policy, sign out, delete your account';

  @override
  String get tourPrivacyBody =>
      'Read how your data is used. It opens in your browser.';

  @override
  String get tourDeleteBody =>
      'This removes your app login for good, after you enter your password. The gym keeps its own records of your membership. To use the app again, you\'d need a new login from the gym.';

  @override
  String get tourSignOutBody =>
      'Sign out of this phone. You\'ll need your username and password to sign in again.';

  @override
  String get tourLogPrivacyTitle => 'Who can see your workouts';

  @override
  String get tourLogPrivacyBody =>
      'Only you, unless you have personal training. While it\'s active, your coach can see the workouts you log, including the ones from before you started.';

  @override
  String get tourCancelScheduleBody =>
      'You can also cancel from the class in Schedule.';

  @override
  String get newsTitle => 'News';

  @override
  String get newsAll => 'All';

  @override
  String get newsUnread => 'Unread';

  @override
  String get newsUnreadLabel => 'Unread';

  @override
  String get newsMarkAllRead => 'Mark all as read';

  @override
  String get newsEmpty =>
      'No news yet. Everything the gym sends you will be kept here.';

  @override
  String get newsAllCaughtUp => 'All caught up. You have read everything.';

  @override
  String get newsLoadFailed => 'Couldn\'t load your news.';

  @override
  String get newsToday => 'Today';

  @override
  String get newsYesterday => 'Yesterday';

  @override
  String newsUnreadCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count unread news items',
      one: '1 unread news item',
    );
    return '$_temp0';
  }

  @override
  String ordersWaitingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count orders waiting for you',
      one: '1 order waiting for you',
    );
    return '$_temp0';
  }

  @override
  String get tourNewsSub => 'Every notification, kept in one place';

  @override
  String get tourNewsOpenBody =>
      'Everything the gym sends you is kept here, even a notification you missed or turned off. The number shows what you haven\'t read.';

  @override
  String get tourNewsFilterTitle => 'All or unread';

  @override
  String get tourNewsFilterBody =>
      'Show everything, or only what you haven\'t read yet.';

  @override
  String get tourNewsRowTitle => 'One news item';

  @override
  String get tourNewsRowBody =>
      'Unread items are bold and have a dot. Tap one to read it and open the right screen.';

  @override
  String get tourNewsMarkAllBody =>
      'Mark everything on screen as read in one tap.';

  @override
  String get tourNotifyNewsBody =>
      'Missed one? Every notification is also kept in News, here in Account.';

  @override
  String get homeBookClass => 'Book a class';

  @override
  String get homeBookClassHint => 'No class booked yet. See what\'s on.';

  @override
  String get tourHomeBookBody =>
      'No class booked yet? The next one you can book shows here when there is one. Tap the card to see its day in Schedule.';

  @override
  String get classDetailsHint => 'Show class details';

  @override
  String get addToCalendar => 'Add to calendar';

  @override
  String get calendarFailed => 'Couldn\'t open your calendar.';

  @override
  String get restChannelName => 'Rest timer';

  @override
  String get restNotifTitle => 'Resting';

  @override
  String get restNotifBody => 'Your next set starts when this reaches zero.';

  @override
  String get restOverTitle => 'Rest is over';

  @override
  String get restOverBody => 'Time for your next set.';

  @override
  String get progressTitle => 'Your progress';

  @override
  String get progressWeekStreak => 'Weeks in a row';

  @override
  String get progressThisMonth => 'Visits this month';

  @override
  String get progressTotal => 'Total visits';

  @override
  String get progressStartStreak => 'Visit this week to start a streak.';

  @override
  String get progressKeepStreak =>
      'Come at least once a week to keep it going.';

  @override
  String progressNextBadge(int count, int milestone) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more visits to your $milestone-visit badge',
      one: '1 more visit to your $milestone-visit badge',
    );
    return '$_temp0';
  }

  @override
  String get progressAllBadges => 'Every badge earned. Legend!';

  @override
  String progressBadges(int earned, int all) {
    return 'Badges earned: $earned of $all';
  }

  @override
  String get tourHomeProgressBody =>
      'Your visits this month and your week streak. Come at least once a week to keep it going. Tap to see every visit and your badges.';

  @override
  String get badgesTitle => 'Your badges';

  @override
  String get tourBadgesBody =>
      'Badges for weeks in a row and for total visits. Every visit gets you closer to the next one.';

  @override
  String get progressBadgeVisits => 'visits';

  @override
  String get progressBadgeWeeks => 'weeks';

  @override
  String progressMonthRing(int count, int goal) {
    return '$count of $goal visits this month';
  }

  @override
  String progressBadgeA11y(int count, String unit, String state) {
    return '$count $unit badge, $state';
  }

  @override
  String get progressEarned => 'earned';

  @override
  String get progressLocked => 'not earned yet';

  @override
  String get phoneWidgetOff => 'Not available at your gym.';

  @override
  String get phoneWidgetWorkout => 'Today\'s workout';

  @override
  String get phoneWidgetWorkoutStale => 'Open Forma to see today\'s workout.';

  @override
  String get phoneWidgetMyQr => 'My QR';

  @override
  String get phoneWidgetScan => 'Scan class';

  @override
  String get phoneWidgetRest => 'Nothing planned today. Enjoy the rest.';

  @override
  String get shareMonth => 'Share my month';

  @override
  String get shareAction => 'Share';

  @override
  String get shareSeeThrough => 'See-through';

  @override
  String get shareSave => 'Save to photos';

  @override
  String get shareSaved =>
      'Saved to your photos. Add it on top of your story as a photo.';

  @override
  String get shareSaveFailed =>
      'Could not save the picture. Allow access to photos in Settings and try again.';

  @override
  String get shareGymColours => 'Gym colours';

  @override
  String get shareFailed => 'Could not share the picture. Try again.';

  @override
  String calendarDaysTrained(int count, String month) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days trained',
      one: '1 day trained',
    );
    return '$_temp0, $month';
  }

  @override
  String get tourCalendarTitle => 'Your month at a glance';

  @override
  String get tourCalendarBody =>
      'The filled days are the ones you came in. Use the arrows to see earlier months, and Share my month to send one as a picture with your gym\'s name. You can put your own photo behind it, or save a see-through one to place on your story.';

  @override
  String get classOnNow => 'On now';

  @override
  String classStartsIn(String time) {
    return 'Starts in $time';
  }

  @override
  String hoursLeft(int hours) {
    return '${hours}h';
  }

  @override
  String hoursMinutesLeft(int hours, int minutes) {
    return '${hours}h ${minutes}m';
  }

  @override
  String recordBefore(String set) {
    return 'Before: $set';
  }

  @override
  String get workoutLoggedCheer => 'Workout logged. Nice work!';

  @override
  String get galleryTitle => 'Gallery';

  @override
  String get gallerySeeAll => 'See all';

  @override
  String galleryPhotoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos',
      one: '1 photo',
    );
    return '$_temp0';
  }

  @override
  String galleryPhotoOf(int index, int count) {
    return 'Photo $index of $count';
  }

  @override
  String get galleryPhotoFailed => 'This photo did not load.';

  @override
  String get tourHomeGalleryBody =>
      'Photos of the gym\'s branches. Tap one to see them all.';

  @override
  String get healthTitle => 'My health';

  @override
  String get healthConnectTitle => 'Connect your watch';

  @override
  String healthPointReads(String hub) {
    return 'Forma reads your daily steps, calories, sleep, heart rate and workouts from $hub. It never changes them.';
  }

  @override
  String healthPointWatchApp(String hub) {
    return 'In your watch\'s app, such as Samsung Health or Garmin Connect, turn on sharing with $hub. An Apple Watch does this by itself.';
  }

  @override
  String get healthPointPrivate =>
      'Only you can see these numbers in the app. Your gym and your coach can\'t.';

  @override
  String get healthPointDelete =>
      'Disconnect at any time and Forma deletes the numbers it saved.';

  @override
  String get healthConnectAction => 'Connect';

  @override
  String get healthInstall => 'Get Health Connect';

  @override
  String get healthNeedsApp =>
      'Your phone needs the Health Connect app from Google Play, or its latest version.';

  @override
  String get healthUnavailable =>
      'This phone can\'t share health data with apps.';

  @override
  String get healthNotAllowed =>
      'Forma is not allowed to read your health data. If nothing opens, allow Forma in your phone\'s Health Connect settings.';

  @override
  String get healthAllow => 'Allow';

  @override
  String healthNoData(String hub) {
    return 'No health data yet. Check that your watch\'s app shares with $hub, and that Forma is allowed to read it.';
  }

  @override
  String get healthToday => 'Today';

  @override
  String get healthSteps => 'Steps';

  @override
  String get healthSleep => 'Sleep, hours';

  @override
  String get healthActiveKcal => 'Active kcal';

  @override
  String get healthHeartRate => 'Avg heart rate';

  @override
  String get healthRestingHeartRate => 'Resting heart rate';

  @override
  String get healthStepsWeek => 'Steps, last 7 days';

  @override
  String get healthNone => 'no data';

  @override
  String get healthWorkouts => 'Workouts from your watch';

  @override
  String healthMinutes(int count) {
    return '$count min';
  }

  @override
  String healthKcal(int count) {
    return '$count kcal';
  }

  @override
  String healthFrom(String sources) {
    return 'From $sources';
  }

  @override
  String healthSynced(String time) {
    return 'Last synced $time';
  }

  @override
  String get healthDisconnect => 'Disconnect and delete';

  @override
  String get healthDisconnectQuestion => 'Disconnect your watch?';

  @override
  String get healthDisconnectBody =>
      'Forma deletes the health numbers it saved and stops reading new ones on this phone. Your watch and its own app keep theirs.';

  @override
  String get healthDisconnected =>
      'Disconnected. Your health data was deleted from Forma.';

  @override
  String get healthRun => 'Run';

  @override
  String get healthWalk => 'Walk';

  @override
  String get healthRide => 'Bike ride';

  @override
  String get healthSwim => 'Swim';

  @override
  String get healthStrength => 'Strength training';

  @override
  String get healthYoga => 'Yoga';

  @override
  String get healthWorkout => 'Workout';

  @override
  String get tourHealthSub => 'Steps, sleep and heart rate from your watch';

  @override
  String get tourHealthBody =>
      'Connect your watch here to see your steps, sleep, heart rate and workouts in the app. Only you can see them.';
}
