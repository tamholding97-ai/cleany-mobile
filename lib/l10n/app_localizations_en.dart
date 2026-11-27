// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Cleany';

  @override
  String get notFoundGoHome => 'Back to Home';

  @override
  String get cancel => 'Cancel';

  @override
  String get errorForbidden => 'You don\'t have access to this.';

  @override
  String get errorHint => 'Please try again in a moment.';

  @override
  String get errorNotFound => 'We couldn\'t find what you were looking for.';

  @override
  String get errorServer =>
      'Our server is having trouble. Please try again shortly.';

  @override
  String get errorTooManyRequests =>
      'Too many attempts. Please wait a moment and try again.';

  @override
  String get errorUnauthorized =>
      'Your session has ended. Please log in again.';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get loadMoreFailed => 'Couldn\'t load more';

  @override
  String get loading => 'Loading…';

  @override
  String get noInternet => 'No internet connection';

  @override
  String get noInternetHint => 'Check your connection and try again.';

  @override
  String get notFoundBody => 'The link may be old or mistyped.';

  @override
  String get notFoundTitle => 'Page not found';

  @override
  String get ok => 'OK';

  @override
  String get requestTimedOut => 'The request timed out. Please try again.';

  @override
  String get retry => 'Retry';

  @override
  String get showPassword => 'Show password';

  @override
  String get somethingWentWrong => 'Something went wrong';

  @override
  String get toastErrorTitle => 'Error';

  @override
  String get toastInfoTitle => 'Good to know';

  @override
  String get toastSuccessTitle => 'Done';

  @override
  String get toastWarningTitle => 'Heads up';

  @override
  String get back => 'Back';

  @override
  String get close => 'Close';

  @override
  String get now => 'now';

  @override
  String get today => 'Today';

  @override
  String get tomorrow => 'Tomorrow';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get earlier => 'Earlier';

  @override
  String get justNow => 'Just now';

  @override
  String minAgo(Object n) {
    return '$n min ago';
  }

  @override
  String hAgo(Object n) {
    return '$n h ago';
  }

  @override
  String get todayShort => 'Today';

  @override
  String get optional => 'Optional';

  @override
  String get continueLabel => 'Continue';

  @override
  String get details => 'Details';

  @override
  String get seeAll => 'See all';

  @override
  String visitNofM(int n, int total) {
    return '$n of $total';
  }

  @override
  String visitDeckSem(int n, int total, String title, String date) {
    return 'Visit $n of $total, $title, $date';
  }

  @override
  String get change => 'Change';

  @override
  String get copy => 'Copy';

  @override
  String get copied => 'Copied';

  @override
  String get remove => 'Remove';

  @override
  String get saved => 'Saved';

  @override
  String get and => 'and';

  @override
  String get andJoin => ' and ';

  @override
  String get or => 'or';

  @override
  String get comma => ',';

  @override
  String get listSep => ', ';

  @override
  String get andLast => ' and ';

  @override
  String get yourTeam => 'your team';

  @override
  String get you => 'you';

  @override
  String get total => 'Total';

  @override
  String get date => 'Date';

  @override
  String get status => 'Status';

  @override
  String get language => 'Language';

  @override
  String get tagline => 'Cleaner spaces. Better living.';

  @override
  String get terms => 'Terms of Service';

  @override
  String get privacy => 'Privacy Policy';

  @override
  String get notFound => 'We couldn\'t find this.';

  @override
  String get hoursUnit => 'hours';

  @override
  String get jobs => 'jobs';

  @override
  String starsLabel(Object n) {
    return '$n out of 5 stars';
  }

  @override
  String get rateLabel => 'Your rating';

  @override
  String otpDigit(Object n) {
    return 'Digit $n';
  }

  @override
  String get decrease => 'Decrease';

  @override
  String get increase => 'Increase';

  @override
  String stepOf(Object n, Object total) {
    return 'Step $n of $total';
  }

  @override
  String stepN(Object n, Object total) {
    return '$n/$total';
  }

  @override
  String get mainNav => 'Main';

  @override
  String get tabHome => 'Home';

  @override
  String get tabBookings => 'Bookings';

  @override
  String get tabUpdates => 'Updates';

  @override
  String get tabProfile => 'Profile';

  @override
  String get signIn => 'Sign in';

  @override
  String get signOut => 'Sign out';

  @override
  String get signOutConfirmT => 'Sign out?';

  @override
  String get signOutConfirmB =>
      'You\'ll need your mobile number and password to sign in again.';

  @override
  String get createAccount => 'Create account';

  @override
  String get signedInToast => 'Signed in';

  @override
  String get bookCleaning => 'Book a cleaning';

  @override
  String get book => 'Book';

  @override
  String get bookNow => 'Book now';

  @override
  String get bookAgain => 'Book again';

  @override
  String get rebook => 'Rebook';

  @override
  String get helpCenter => 'Help centre';

  @override
  String get markAllRead => 'Mark all read';

  @override
  String get unread => 'Unread';

  @override
  String get demoResetDone => 'Demo data reset';

  @override
  String get resetDemo => 'Reset demo';

  @override
  String get goodMorning => 'Good morning';

  @override
  String get goodAfternoon => 'Good afternoon';

  @override
  String get goodEvening => 'Good evening';

  @override
  String rateHr(Object v) {
    return '$v/hr';
  }

  @override
  String minHours(int n) {
    return 'Min. $n hrs';
  }

  @override
  String get copyRef => 'Copy booking reference';

  @override
  String get checklist => 'Checklist';

  @override
  String get paidOnline => 'Paid online';

  @override
  String get accessEntry => 'Access and entry';

  @override
  String get specialRequests => 'Special requests';

  @override
  String get reportProblem => 'Report a problem';

  @override
  String get reportIssue => 'Report an issue';

  @override
  String get friday => 'Friday';

  @override
  String plateZ(Object v) {
    return 'Zone $v';
  }

  @override
  String plateS(Object v) {
    return 'Street $v';
  }

  @override
  String plateB(Object v) {
    return 'Bldg $v';
  }

  @override
  String plateLine(Object z, Object s, Object b) {
    return 'Zone $z · Street $s · Bldg $b';
  }

  @override
  String unitShort(Object u) {
    return 'Unit $u';
  }

  @override
  String floorShort(Object f) {
    return 'Floor $f';
  }

  @override
  String get addrHome => 'Home';

  @override
  String get addrWork => 'Work';

  @override
  String get addrOffice => 'Office';

  @override
  String get addrOther => 'Other';

  @override
  String get addAddress => 'Add a new address';

  @override
  String get address => 'Address';

  @override
  String get stPending => 'Pending confirmation';

  @override
  String get stConfirmed => 'Confirmed';

  @override
  String get stAssigned => 'Assigned';

  @override
  String get stInProgress => 'In progress';

  @override
  String get stCompleted => 'Completed';

  @override
  String get stCancelled => 'Cancelled';

  @override
  String get stUnable => 'Unable to fulfil';

  @override
  String get stPendingDone => 'Booking received';

  @override
  String stConfirmedDone(Object company) {
    return 'Confirmed by $company';
  }

  @override
  String get stConfirmedNext => 'Confirmation';

  @override
  String get stAssignedDone => 'Team assigned';

  @override
  String get stAssignedNext => 'Team assignment';

  @override
  String get stInProgressDone => 'Cleaning started';

  @override
  String get stInProgressNext => 'Cleaning';

  @override
  String get stCompletedDone => 'Completed';

  @override
  String get stCompletedNext => 'Completion';

  @override
  String stDescPending(Object company) {
    return 'Request sent to $company';
  }

  @override
  String stDescConfirmed(Object company) {
    return '$company checks the slot and confirms';
  }

  @override
  String get stDescAssigned => 'A trained team is matched to your visit';

  @override
  String get stDescInProgress => 'Your team checks in and starts';

  @override
  String get stDescCompleted => 'Checklist submitted, receipt ready';

  @override
  String get stLongPending =>
      'We\'ve received your booking and will confirm it shortly.';

  @override
  String get stLongConfirmed =>
      'Your booking is confirmed. We\'re assigning your team.';

  @override
  String get stLongInProgress => 'Your cleaning is under way.';

  @override
  String get stLongCompleted => 'All done. Thank you for choosing Cleany.';

  @override
  String get stLongCancelled => 'This booking was cancelled.';

  @override
  String get stLongUnable =>
      'We couldn\'t find a team for this time. There\'s nothing to pay.';

  @override
  String get payPaid => 'Paid';

  @override
  String get payDue => 'Due';

  @override
  String get payCollected => 'Collected';

  @override
  String get payOutstanding => 'Outstanding';

  @override
  String get payRefundPending => 'Refund in progress';

  @override
  String get payRefunded => 'Refunded';

  @override
  String get payPartiallyRefunded => 'Partly refunded';

  @override
  String get payVoid => 'No charge';

  @override
  String get errGeneric => 'Something went wrong. Please try again.';

  @override
  String get errName => 'Enter your full name.';

  @override
  String get errPhone => 'Enter an 8-digit Qatar mobile number.';

  @override
  String get errPhoneTaken =>
      'This number already has an account. Sign in instead.';

  @override
  String get errEmail => 'Enter a valid email address.';

  @override
  String get errEmailTaken => 'This email is already in use.';

  @override
  String get errPassword =>
      'Use 8–72 characters with an uppercase letter, a lowercase letter, a number and a symbol.';

  @override
  String get errPasswordEmpty => 'Enter your password.';

  @override
  String get errBadCredentials =>
      'That number and password don\'t match. Check them and try again.';

  @override
  String get errBadCode =>
      'That code doesn\'t match. Check the SMS and try again.';

  @override
  String errTooMany(Object s) {
    return 'Too many attempts. Try again in $s seconds.';
  }

  @override
  String get errNoAccount =>
      'There\'s no account with this number yet. Create one in a minute.';

  @override
  String get errValidation => 'Check the highlighted fields.';

  @override
  String get errSignedOut => 'Your session ended. Sign in again.';

  @override
  String get errArea => 'Choose your area.';

  @override
  String get errOutside => 'Cleany doesn\'t serve this area yet.';

  @override
  String get mobilePh => '8-digit mobile number';

  @override
  String get errZone => 'Enter the zone.';

  @override
  String errTooLong(Object n) {
    return 'Up to $n characters.';
  }

  @override
  String get errStreet => 'Enter the street number.';

  @override
  String get errBuilding => 'Enter the building number.';

  @override
  String get errUnit => 'Enter the unit or flat number.';

  @override
  String get errType => 'Choose one.';

  @override
  String get errShort => 'Add a few more words so we can help.';

  @override
  String get errFixFields => 'Please fix the highlighted fields.';

  @override
  String get errPickAddress => 'Choose an address for this visit.';

  @override
  String get errCannotCancel =>
      'This booking can\'t be cancelled in the app any more. Contact support.';

  @override
  String get errBadPassword => 'Your current password is not correct.';

  @override
  String get errStaffLogin => 'Employee ID or password is not correct.';

  @override
  String get errNotVerified => 'Verify your number to continue.';

  @override
  String get ob1E => 'Choose';

  @override
  String get ob1T => 'Your home deserves a reset.';

  @override
  String get ob1B =>
      'Book professional cleaning in a minute, without endless calls and messages.';

  @override
  String get ob2E => 'Schedule';

  @override
  String get ob2T => 'Pick a day, a time and the hours.';

  @override
  String get ob2B =>
      'Book one or several services in one visit, and see the full price before you confirm.';

  @override
  String get ob3E => 'Relax';

  @override
  String get ob3T => 'Pay in cash. Track every visit.';

  @override
  String get ob3B =>
      'Pay in cash when the job is done, with updates from booking to done.';

  @override
  String get continueGuest => 'Continue as guest';

  @override
  String get signInAs => 'Sign in as';

  @override
  String get asCustomer => 'Customer';

  @override
  String get asTeam => 'Team';

  @override
  String get teamSignInBtn => 'Sign in to the team app';

  @override
  String get teamSignedIn => 'Signed in to the team app';

  @override
  String get agreePre => 'By continuing you agree to the';

  @override
  String get welcomeBack => 'Welcome back';

  @override
  String get signInSub => 'Sign in with your mobile number.';

  @override
  String get errBadCodeEmail =>
      'That code doesn\'t match. Check your email and try again.';

  @override
  String get newHere => 'New to Cleany?';

  @override
  String get mobile => 'Mobile number';

  @override
  String get mobileHint => 'We\'ll text you a code to verify it.';

  @override
  String get password => 'Password';

  @override
  String get passwordHint =>
      '8+ characters: upper and lower case, a number and a symbol.';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get signInCode => 'Sign in with a one-time code';

  @override
  String get demoAccount => 'Demo account';

  @override
  String get fillIn => 'Fill in';

  @override
  String get createAccountT => 'Create your account';

  @override
  String get createAccountSub =>
      'It takes a minute. You can book straight after.';

  @override
  String get haveAccount => 'Already have an account?';

  @override
  String get fullName => 'Full name';

  @override
  String get fullNamePh => 'As you would like us to address you';

  @override
  String get email => 'Email';

  @override
  String get welcomeToast => 'Welcome to Cleany';

  @override
  String get verifyT => 'Verify your number';

  @override
  String verifySub(Object phone) {
    return 'Enter the 6-digit code we sent to $phone.';
  }

  @override
  String get verify => 'Verify';

  @override
  String resendIn(Object s) {
    return 'Resend code in $s';
  }

  @override
  String get resend => 'Resend code';

  @override
  String get codeResent => 'New code sent';

  @override
  String get demoCode => 'Demo code:';

  @override
  String get passwordUpdated => 'Password updated';

  @override
  String get resetT => 'Reset your password';

  @override
  String get resetSub => 'Enter your mobile number and we\'ll text you a code.';

  @override
  String resetSub2(Object phone) {
    return 'If $phone has an account, a code is on its way.';
  }

  @override
  String get sendCode => 'Send code';

  @override
  String get code => 'Code';

  @override
  String get newPassword => 'New password';

  @override
  String get updatePassword => 'Update password';

  @override
  String get gateE => 'You are browsing as a guest';

  @override
  String get gateTBook => 'Sign in to book';

  @override
  String get gateTRequest => 'Sign in to send a request';

  @override
  String get gateTBookings => 'Sign in to see your bookings';

  @override
  String get gateTNotifications => 'Sign in for booking updates';

  @override
  String get gateTProfile => 'Sign in to your account';

  @override
  String get gateTAddress => 'Sign in to save addresses';

  @override
  String get gateTCancel => 'Sign in to manage this booking';

  @override
  String get gateB =>
      'Create an account or sign in. We bring you straight back to where you were, with your choices kept.';

  @override
  String get gate1 => 'Book cleaning and maintenance visits';

  @override
  String get gate2 => 'Follow every visit, from booking to done';

  @override
  String get keepBrowsing => 'Keep browsing as a guest';

  @override
  String get guestName => 'Guest';

  @override
  String get guestProfileB =>
      'Sign in to book, follow your visits and save addresses.';

  @override
  String get guestNotifsT => 'Booking updates arrive here';

  @override
  String get guestNotifsB =>
      'Sign in to get confirmations, your team and reminders for each visit.';

  @override
  String get leaveGuest => 'Back to the welcome screen';

  @override
  String get legalPlaceholder =>
      'Draft text for review. Cleany will publish the final legal wording before launch.';

  @override
  String get terms1T => 'Bookings';

  @override
  String get terms1B =>
      'A booking is a request until Cleany confirms it. You see the price, duration and policy before you confirm.';

  @override
  String get terms2T => 'Prices and payment';

  @override
  String get terms2B =>
      'Prices are hourly, in Qatari riyals. Pay now online by card, pay later by card to the team or a payment link, or pay cash on delivery.';

  @override
  String get terms3T => 'Changes and cancellations';

  @override
  String get terms3B =>
      'Reschedule until 24 hours before the start. Cleany\'s own services can\'t be cancelled. A partner company\'s booking is cancelled only when the company accepts your request; accepted within 24 hours of the start, a 50% fee applies.';

  @override
  String get terms4T => 'Who does the work';

  @override
  String get terms4B =>
      'Cleany employs, trains and supervises its own team. Partner companies are checked and contracted by Cleany and send their own trained staff.';

  @override
  String get privacy1T => 'What we collect';

  @override
  String get privacy1B =>
      'Your name, contact details, addresses, bookings and payment status. Card numbers stay with our payment provider.';

  @override
  String get privacy2T => 'Who sees it';

  @override
  String get privacy2B =>
      'Your assigned team sees only what they need for your visit: first name, address, access notes and contact number.';

  @override
  String get privacy3T => 'How long we keep it';

  @override
  String get privacy3B =>
      'We keep records for as long as the law requires, then delete them.';

  @override
  String get privacy4T => 'Your choices';

  @override
  String get privacy4B =>
      'Change notification settings any time, and request account deletion from your profile.';

  @override
  String get hero1 => 'Your home deserves';

  @override
  String get hero2 => 'a reset.';

  @override
  String get chk1 => 'Trained team';

  @override
  String get chk2 => 'Flexible timing';

  @override
  String get chk3 => 'Reliable quality';

  @override
  String get yourAddresses => 'Your addresses';

  @override
  String get addressSelected => 'Address updated';

  @override
  String get nextClean => 'Your next visit';

  @override
  String teamAssigned(Object names) {
    return '$names assigned';
  }

  @override
  String get nextAvailable => 'Next available';

  @override
  String get naTitle => 'The next free times';

  @override
  String noneAvailable(Object n) {
    return 'No free times in the next $n days';
  }

  @override
  String get noneAvailableShort => 'Fully booked';

  @override
  String get guestPill => 'Browsing as a guest';

  @override
  String get guestPillB => 'Sign in to book';

  @override
  String howWas(Object svc) {
    return 'How was your $svc?';
  }

  @override
  String fromPrice(Object v) {
    return 'From $v';
  }

  @override
  String get recent => 'Recent';

  @override
  String get history => 'History';

  @override
  String get beyondCleaning => 'Beyond cleaning';

  @override
  String get companyLine =>
      'Cleany Facility Services W.L.L. · Part of TAM Holding Group';

  @override
  String get promoFirstE => 'Welcome offer';

  @override
  String promoFirstT(Object pct) {
    return '$pct% off your first booking';
  }

  @override
  String get promoFirstB => 'Applied automatically at checkout.';

  @override
  String get promoMorningE => 'Morning saver';

  @override
  String promoMorningT(Object pct) {
    return '$pct% off weekday mornings';
  }

  @override
  String get promoMorningB =>
      'Choose the morning, Sunday to Wednesday. The discount is applied for you.';

  @override
  String get bookMorning => 'Book a morning';

  @override
  String get servicesT => 'Services';

  @override
  String get servicesSub => 'Cleany\'s cleaning services, priced by the hour.';

  @override
  String get fAll => 'All';

  @override
  String get fHome => 'Home';

  @override
  String get fBusiness => 'Business';

  @override
  String get maintenanceTeaser => 'AC, plumbing, electrical, painting and more';

  @override
  String get perHourCleaner => 'per hour, per cleaner';

  @override
  String cleanersRange(Object n) {
    return '1–$n cleaners';
  }

  @override
  String get hoursDaily => 'Available daily, 8 AM – 8 PM (Fridays from 1 PM)';

  @override
  String get aboutService => 'About this service';

  @override
  String get whatsIncluded => 'What\'s included';

  @override
  String get notIncluded => 'Not included';

  @override
  String get goodToKnow => 'Good to know';

  @override
  String get gtkSuppliesT => 'Supplies are optional';

  @override
  String gtkSuppliesB(Object v) {
    return 'Use your own, or ask the team to bring products and equipment for $v per cleaner-hour.';
  }

  @override
  String get gtkCancelT => 'Rescheduling';

  @override
  String gtkCancelB(Object h) {
    return 'Reschedule for free until $h hours before the start.';
  }

  @override
  String get gtkMultiT => 'Add other services to the same visit';

  @override
  String gtkMultiB(Object n) {
    return 'Book several Cleany services together: one team, one time and one total, up to $n hours.';
  }

  @override
  String get fromLabel => 'From';

  @override
  String get bookService => 'Book this service';

  @override
  String get supportServices => 'Support services';

  @override
  String get quoteSent =>
      'Request sent. We will call you to arrange the inspection.';

  @override
  String quoteSheetSubCo(Object company) {
    return '$company · a technician visits first, then a quote';
  }

  @override
  String quoteSheetTN(int n) {
    return 'Inspection for $n services';
  }

  @override
  String get quoteOneVisit =>
      'One visit inspects them all, then you get one clear quote.';

  @override
  String get whenSuits => 'When suits you?';

  @override
  String get prefToday => 'Today';

  @override
  String get prefTomorrow => 'Tomorrow';

  @override
  String get prefWeek => 'This week';

  @override
  String get prefFlexible => 'I\'m flexible';

  @override
  String get describeJob => 'Describe the job';

  @override
  String get describeJobPh => 'e.g. The bedroom AC is leaking water';

  @override
  String get requestInspection => 'Request an inspection';

  @override
  String get businessService => 'Business cleaning';

  @override
  String get homeService => 'Home cleaning';

  @override
  String bookTitle(Object svc) {
    return 'Book $svc';
  }

  @override
  String get stepWhen => 'When';

  @override
  String get stepWhere => 'Where';

  @override
  String get stepReview => 'Review & pay';

  @override
  String get pickServiceT => 'What needs cleaning?';

  @override
  String get pickServiceSub =>
      'Tick one or more. Several services are done in one visit.';

  @override
  String get pickOneService => 'Choose at least one service';

  @override
  String continueNServices(int n) {
    return 'Continue with $n services';
  }

  @override
  String oneVisitNote(Object n) {
    return 'One team does every service you tick, in one visit of up to $n hours, with one total.';
  }

  @override
  String visitMaxNote(Object n) {
    return 'A visit can be up to $n hours. Book the rest as another visit.';
  }

  @override
  String get oneVisitShort => 'one visit';

  @override
  String get addServices => 'Add services';

  @override
  String get editServices => 'Edit services';

  @override
  String servicesUpdated(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Now $n services in this visit',
      one: 'Now $n service in this visit',
    );
    return '$_temp0';
  }

  @override
  String get hoursEach => 'Hours for each service';

  @override
  String get visitLength => 'Visit length';

  @override
  String visitMax(Object n) {
    return 'Up to $n hours in one visit';
  }

  @override
  String get cleanersVisit => 'Cleaners for the whole visit';

  @override
  String get noTimesBMulti =>
      'Fewer hours or fewer cleaners can open up more times, or book a service as its own visit.';

  @override
  String kvCalc(Object rate, Object h, Object c) {
    return '$rate × $h h × $c';
  }

  @override
  String get cleaningWord => 'Cleaning';

  @override
  String get totalVisit => 'Total for the visit';

  @override
  String get coErrTooLong =>
      'This visit is too long for one booking. Reduce the hours or book another visit.';

  @override
  String get coErrNotOffered =>
      'This company no longer offers one of these services.';

  @override
  String rateHrCleaner(Object v) {
    return '$v per hour, per cleaner';
  }

  @override
  String get sizeGuideT => 'How many hours?';

  @override
  String get sizeGuideSub => 'A guide for regular cleaning with one cleaner';

  @override
  String get twoCleanersRec => 'Two cleaners recommended';

  @override
  String get sizeGuideNote =>
      'Deep and move-in cleans usually take 1–2 hours longer.';

  @override
  String get full => 'Full';

  @override
  String legendPromo(Object pct) {
    return 'Days with $pct% off morning starts';
  }

  @override
  String get duration => 'How long?';

  @override
  String get notSure => 'Not sure?';

  @override
  String minFor(int n) {
    return 'Minimum $n hours for this service';
  }

  @override
  String get cleaners => 'Cleaners';

  @override
  String billable(Object n) {
    return '$n billable hours';
  }

  @override
  String recCleaners(int n) {
    return '$n recommended';
  }

  @override
  String get startTime => 'Start time';

  @override
  String get fridayNote => 'Fridays start at 1:00 PM, after midday prayer.';

  @override
  String get todMorning => 'Morning';

  @override
  String get todAfternoon => 'Afternoon';

  @override
  String get todEvening => 'Evening';

  @override
  String lastStart(Object h, Object time) {
    return 'Latest start for $h: $time';
  }

  @override
  String noTimes(Object day) {
    return 'No times available · $day';
  }

  @override
  String get noTimesB =>
      'Fewer hours or fewer cleaners can open up more times. Or try another day.';

  @override
  String endsAround(Object time) {
    return 'Ends around $time';
  }

  @override
  String get estTotal => 'Estimated total';

  @override
  String estTotalDisc(Object pct) {
    return 'Estimated total · $pct% off';
  }

  @override
  String get pickTime => 'Pick a time';

  @override
  String get slotFull => 'That time is fully booked';

  @override
  String get slotOwn => 'You already have a booking at this time';

  @override
  String get slotPast => 'Too soon to book';

  @override
  String get visitDetails => 'Visit details';

  @override
  String get accessPh => 'Gate code, concierge, which entrance…';

  @override
  String get parking => 'Parking';

  @override
  String get specialPh => 'Anything the team should know';

  @override
  String get contactVisit => 'Contact number for this visit';

  @override
  String get contactVisitHint => 'The team calls this number if they need you.';

  @override
  String get review => 'Review';

  @override
  String get area => 'Area';

  @override
  String get areaSub => 'Areas Cleany serves today';

  @override
  String get areaOther => 'My area is not listed';

  @override
  String get chooseArea => 'Choose area';

  @override
  String get addressSaved => 'Address saved';

  @override
  String get addressRemoved => 'Address removed';

  @override
  String get saveAs => 'Save as';

  @override
  String get labelPh => 'Name this address';

  @override
  String get propertyType => 'Property type';

  @override
  String get notifyArea => 'We\'ll tell you when Cleany reaches your area';

  @override
  String get notifyMe => 'Notify me';

  @override
  String get plateBuilding => 'Building';

  @override
  String get plateStreet => 'Street';

  @override
  String get plateZone => 'Zone';

  @override
  String get plateHint =>
      'Copy the numbers from the blue address plate on your building.';

  @override
  String get zone => 'Zone';

  @override
  String get street => 'Street';

  @override
  String get building => 'Building';

  @override
  String get buildingName => 'Building or tower name';

  @override
  String get buildingNamePh => 'e.g. Porto Arabia, Tower 12';

  @override
  String get unit => 'Unit / flat';

  @override
  String get floor => 'Floor';

  @override
  String get removeAddress => 'Remove this address';

  @override
  String get saveAddress => 'Save address';

  @override
  String get editAddress => 'Edit address';

  @override
  String get newAddress => 'New address';

  @override
  String get mapLabel => 'Map. Tap to place a pin.';

  @override
  String get mapTap => 'Optional · tap to drop a pin';

  @override
  String get mapMovePin => 'Tap again to move the pin';

  @override
  String get instructions => 'Instructions';

  @override
  String get addSupplies => 'The team brings supplies';

  @override
  String addSuppliesB(Object v) {
    return 'Products and equipment, +$v per cleaner-hour';
  }

  @override
  String get priceDetails => 'Price details';

  @override
  String kvSupplies(Object rate, Object n) {
    return 'Supplies · $rate × $n h';
  }

  @override
  String get kvSuppliesShort => 'Supplies and equipment';

  @override
  String kvDiscountFirst(Object pct) {
    return 'First booking −$pct%';
  }

  @override
  String kvDiscountMorning(Object pct) {
    return 'Morning saver −$pct%';
  }

  @override
  String get kvTax => 'Tax';

  @override
  String get priceServerNote =>
      'Cleany calculates and checks the price again when you confirm.';

  @override
  String get paymentMethod => 'Payment method';

  @override
  String get payOnline => 'Card online';

  @override
  String get payOnlineB =>
      'Debit or credit card, secured by our payment partner';

  @override
  String policyCleany(Object h) {
    return 'Cleany bookings can be rescheduled until $h hours before the start.';
  }

  @override
  String policyPartnerFree(Object company, Object when, Object pct) {
    return 'To cancel, send $company a request. Accepted before $when: no fee. After that: $pct%.';
  }

  @override
  String policyPartnerLate(Object company, Object pct) {
    return 'This starts soon: if $company accepts a cancellation request, a $pct% fee applies.';
  }

  @override
  String get confirmTerms =>
      'By confirming you agree to the Terms of Service and the changes and cancellation policy.';

  @override
  String get continuePay => 'Continue to payment';

  @override
  String get confirmBooking => 'Confirm booking';

  @override
  String get securePayment => 'Secure payment';

  @override
  String get securePaymentSub =>
      'Card details go straight to our payment provider.';

  @override
  String get cardNumber => 'Card number';

  @override
  String get expiry => 'Expiry';

  @override
  String get nameOnCard => 'Name on card';

  @override
  String payAmount(Object v) {
    return 'Pay $v';
  }

  @override
  String get demoCard => 'Demo cards, no real payment:';

  @override
  String get demoCardOk => 'Approved card';

  @override
  String get demoCardDecline => 'Declined card';

  @override
  String get cardSafety => 'Cleany never stores your full card number.';

  @override
  String get payStepAuth => 'Authorizing your card';

  @override
  String get payStepVerify => 'Cleany confirms the payment with the provider';

  @override
  String get payStepBook => 'Creating your booking';

  @override
  String get payVerifyNote =>
      'The booking is created only after Cleany\'s server has verified the payment.';

  @override
  String get slotGoneT => 'That time was just taken';

  @override
  String get slotGoneB =>
      'Someone booked it moments ago. Pick another time. Your other details are saved.';

  @override
  String get pickAnother => 'Pick another time';

  @override
  String get coErrSlotTaken =>
      'That time is no longer available. Pick another time.';

  @override
  String get coErrCardDeclined =>
      'Your bank declined this card. Try another card, or choose Cash on delivery.';

  @override
  String get coErrCardInvalid => 'Check the card number.';

  @override
  String get coErrPaymentRequired =>
      'We couldn\'t confirm the payment, and you haven\'t been charged.';

  @override
  String get coErrExpired => 'Your checkout timed out. Please confirm again.';

  @override
  String get coErrOutsideArea => 'Cleany doesn\'t serve this address yet.';

  @override
  String get coErrNoAddress => 'Choose an address for this visit.';

  @override
  String get coErrBadDuration => 'Choose a duration this service allows.';

  @override
  String get coErrValidation => 'Check the contact number for this visit.';

  @override
  String get bookingReceivedE => 'Thank you';

  @override
  String get bookingReceivedT => 'Booking received';

  @override
  String get bookingReceivedB =>
      'We\'ll confirm your appointment shortly. Updates arrive here and as notifications.';

  @override
  String get ssReceived => 'Request received';

  @override
  String get ssConfirming => 'Confirming your time';

  @override
  String get ssConfirmed => 'Time confirmed';

  @override
  String get ssAssigning => 'Assigning your team';

  @override
  String ssAssigned(Object names) {
    return 'Team assigned: $names';
  }

  @override
  String paidWith(Object brand, Object last4) {
    return 'Paid with $brand •••• $last4';
  }

  @override
  String get trackBooking => 'Track booking';

  @override
  String get backHome => 'Back to home';

  @override
  String get rateClean => 'Rate this clean';

  @override
  String get upcoming => 'Upcoming';

  @override
  String get past => 'Past';

  @override
  String arrivedAt(Object time) {
    return 'arrived $time';
  }

  @override
  String get getHelp => 'Get help';

  @override
  String durHM(int h, int m) {
    return '$h h $m min';
  }

  @override
  String durH(int h) {
    return '$h h';
  }

  @override
  String durM(int m) {
    return '$m min';
  }

  @override
  String progressOver(Object time, Object el, Object total) {
    return 'Started at $time · $el so far, over the booked $total';
  }

  @override
  String progressNote(Object time, Object el, Object total) {
    return 'Started at $time · $el of $total so far';
  }

  @override
  String teamRole(Object company) {
    return 'Team from $company';
  }

  @override
  String get withSupplies => 'Team brings supplies';

  @override
  String checklistDone(Object n, Object total) {
    return '$n of $total done';
  }

  @override
  String get checklistAllDone => 'Every task on the checklist was completed.';

  @override
  String get paymentStatusSep => 'Payment';

  @override
  String feeApplied(Object v) {
    return 'Cancellation fee: $v';
  }

  @override
  String collectedBy(Object name, Object time) {
    return 'Collected by $name at $time';
  }

  @override
  String get viewReceipt => 'View receipt';

  @override
  String get yourReview => 'Your review';

  @override
  String get reviewModeration =>
      'Your review is being checked before it is published.';

  @override
  String requestRef(Object ref) {
    return 'Request $ref';
  }

  @override
  String get reschedule => 'Reschedule';

  @override
  String reschedLate(Object h) {
    return 'Changes within $h hours of the start can\'t be made in the app.';
  }

  @override
  String get cleanyNoCancelNote =>
      'Cleany bookings can be rescheduled, but they can\'t be cancelled.';

  @override
  String servicesInVisit(int n) {
    return '$n services in one visit';
  }

  @override
  String visitOf(Object h) {
    return 'One visit of $h';
  }

  @override
  String get requestCancel => 'Request cancellation';

  @override
  String get crT => 'Request a cancellation';

  @override
  String crWho(Object company) {
    return '$company reviews your request and accepts or declines it.';
  }

  @override
  String crFreeRefund(Object company, Object v) {
    return 'Sent before the free-cancellation time: if $company accepts, there is no fee and $v goes back to your card.';
  }

  @override
  String crFree(Object company) {
    return 'Sent before the free-cancellation time: if $company accepts, there is nothing to pay.';
  }

  @override
  String crFeeRefund(Object company, Object pct, Object fee, Object v) {
    return 'The free-cancellation time has passed. If $company accepts, a $pct% fee of $fee applies and $v goes back to your card.';
  }

  @override
  String crFee(Object company, Object pct, Object fee) {
    return 'The free-cancellation time has passed. If $company accepts, a $pct% fee of $fee applies, payable in the app.';
  }

  @override
  String get cancelWhy => 'Tell us why';

  @override
  String get crNote => 'Message to the company';

  @override
  String get crNotePh => 'Anything they should know';

  @override
  String get crSend => 'Send request';

  @override
  String get keepBooking => 'Keep my booking';

  @override
  String crSentToast(Object company) {
    return 'Request sent to $company';
  }

  @override
  String get crSentBtn => 'Request sent';

  @override
  String get crPendingPill => 'Cancellation requested';

  @override
  String get crPendingT => 'Cancellation requested';

  @override
  String crPendingB(Object company, Object time) {
    return 'Sent to $company at $time. Your booking stays as it is until they answer.';
  }

  @override
  String crFeeIf(Object fee) {
    return '$fee fee if accepted';
  }

  @override
  String get crNoFee => 'no fee if accepted';

  @override
  String get crDeclinedT => 'Cancellation request declined';

  @override
  String crDeclinedB(Object company) {
    return '$company declined your request, so your booking goes ahead. You can still reschedule.';
  }

  @override
  String get crAcceptedT => 'Cancellation accepted';

  @override
  String crAcceptedB(Object company, Object time) {
    return '$company accepted your request at $time.';
  }

  @override
  String get errAlreadyRequested =>
      'You have already sent a cancellation request for this booking.';

  @override
  String get errCancelPending =>
      'This booking has a cancellation request waiting for an answer, so the time can\'t change now.';

  @override
  String get guestBookingsT => 'Your bookings live here';

  @override
  String get guestBookingsB =>
      'Sign in or create an account to book, follow each visit and see your receipts.';

  @override
  String get signInOrCreate => 'Sign in or create an account';

  @override
  String get browseServices => 'Browse services';

  @override
  String get reschedToast => 'New time requested';

  @override
  String get rescheduleT => 'Change time';

  @override
  String reschedCurrent(Object when) {
    return 'Current: $when';
  }

  @override
  String get newDate => 'New date';

  @override
  String get newTime => 'New start time';

  @override
  String get reschedSamePrice => 'The price stays the same.';

  @override
  String reschedCharge(Object v) {
    return 'The new time costs $v more, charged to the same card.';
  }

  @override
  String reschedRefund(Object v) {
    return 'The new time costs $v less. We refund the difference to your card.';
  }

  @override
  String reschedReconfirm(Object company) {
    return '$company reconfirms the new time and assigns a team.';
  }

  @override
  String get confirmChange => 'Confirm new time';

  @override
  String get receipt => 'Receipt';

  @override
  String get bookingRef => 'Booking';

  @override
  String get transaction => 'Transaction';

  @override
  String get collectedLabel => 'Collected by';

  @override
  String get refunded => 'Refunded';

  @override
  String get amountAfterRefund => 'Amount after refund';

  @override
  String get amountPaid => 'Amount paid';

  @override
  String get noUpcomingT => 'Nothing booked yet';

  @override
  String get noUpcomingB =>
      'Pick a service and a time. It takes about a minute.';

  @override
  String get noPastT => 'No past bookings';

  @override
  String get noPastB =>
      'Completed, cancelled and declined bookings appear here.';

  @override
  String refundDoneLine(Object v, Object ref) {
    return 'Refund of $v completed · $ref';
  }

  @override
  String refundPendingLine(Object v, Object ref) {
    return 'Refund of $v in progress · $ref';
  }

  @override
  String get rtlNote => 'Arabic, right-to-left layout';

  @override
  String get editProfile => 'Edit profile';

  @override
  String deletionPending(Object date) {
    return 'Account deletion requested. It will be completed by $date.';
  }

  @override
  String get deletionCancelled => 'Deletion request cancelled';

  @override
  String get cancelRequest => 'Cancel request';

  @override
  String get gAccount => 'Account';

  @override
  String get personalDetails => 'Personal details';

  @override
  String get savedAddresses => 'Saved addresses';

  @override
  String get security => 'Change password';

  @override
  String get gActivity => 'Activity';

  @override
  String get bookingHistory => 'Booking history';

  @override
  String get paymentsReceipts => 'Payments and receipts';

  @override
  String get gPrefs => 'Preferences';

  @override
  String get notifications => 'Notifications';

  @override
  String get gHelp => 'Help';

  @override
  String get myRequests => 'My requests';

  @override
  String get contactCleany => 'Contact Cleany';

  @override
  String get gLegal => 'Legal';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String versionLine(Object v) {
    return 'Cleany app · version $v';
  }

  @override
  String get groupLine => 'Part of TAM Holding Group';

  @override
  String get madeBy => 'Made by';

  @override
  String get demoTools => 'Demo tools';

  @override
  String get demoToolsB =>
      'This prototype runs on sample data stored in your browser. Partner companies are samples until real partners join.';

  @override
  String get openCustomerApp => 'Open customer app';

  @override
  String get openTeamApp => 'Open team app';

  @override
  String get phoneChangeHint => 'To change your number, contact support.';

  @override
  String get saveChanges => 'Save changes';

  @override
  String get defaultLabel => 'Default';

  @override
  String get noAddressesT => 'No saved addresses';

  @override
  String get noAddressesB => 'Add one to book faster.';

  @override
  String get noPaymentsT => 'No payments yet';

  @override
  String get noPaymentsB => 'Your receipts appear here after each booking.';

  @override
  String get cardsNote =>
      'Card details are held by our payment provider, not by Cleany.';

  @override
  String get changePassword => 'Change password';

  @override
  String get currentPassword => 'Current password';

  @override
  String get signedInDevices => 'Signed-in devices';

  @override
  String get thisDevice => 'this device';

  @override
  String get activeNow => 'Active now';

  @override
  String get othersSignedOut => 'Signed out of other devices';

  @override
  String get signOutOthers => 'Sign out of other devices';

  @override
  String get securityNote =>
      'Never share your password or a verification code with anyone, by phone, message or email.';

  @override
  String get whatWeSend => 'What we send';

  @override
  String get npBooking => 'Booking updates';

  @override
  String get npBookingB =>
      'Confirmation, team, start and completion. Always on.';

  @override
  String get npReminders => 'Reminders';

  @override
  String get npRemindersB => 'The day before your appointment';

  @override
  String get npOffers => 'Offers and promotions';

  @override
  String get npOffersB => 'Occasional discounts, never more than one a week.';

  @override
  String get howWeSend => 'How we send them';

  @override
  String get npPush => 'Push notifications';

  @override
  String get npSms => 'SMS';

  @override
  String get npEmail => 'Email';

  @override
  String get npAlwaysOn => 'Always on';

  @override
  String get npNote =>
      'Booking updates are needed to run your appointment, so they stay on.';

  @override
  String get deletionRequestedToast => 'Deletion requested';

  @override
  String get deleteT => 'Delete your account';

  @override
  String get deleteB =>
      'We will delete your account within 30 days. Until then you can cancel the request from your profile.';

  @override
  String get del1 => 'Your profile and saved addresses';

  @override
  String get del2 => 'Upcoming bookings, closed under the usual policy';

  @override
  String get del3 => 'Notification and marketing preferences';

  @override
  String get delKeep =>
      'Receipts and payment records are kept for as long as the law requires.';

  @override
  String get delConfirm => 'I understand this cannot be undone after 30 days.';

  @override
  String get requestDeletion => 'Request deletion';

  @override
  String get helpT => 'How can we help?';

  @override
  String get searchHelp => 'Search questions';

  @override
  String get noResultsT => 'No matches';

  @override
  String get noResultsB => 'Try other words, or contact us.';

  @override
  String get stillNeedHelp => 'Still need help?';

  @override
  String get stillNeedHelpB => 'Get in touch with us.';

  @override
  String get contact => 'Contact';

  @override
  String get contactT => 'We\'re here to help';

  @override
  String get contactHours => 'Every day, 10:00 AM – 6:30 PM';

  @override
  String get tapCopy => 'Tap to copy';

  @override
  String get ourOffice => 'Our office';

  @override
  String get sendRequest => 'Send a request';

  @override
  String quoteFor(Object svc) {
    return 'Quote: $svc';
  }

  @override
  String get supportRequest => 'Support request';

  @override
  String get noRequestsT => 'No requests';

  @override
  String get noRequestsB =>
      'Requests and complaints you send appear here with their status.';

  @override
  String openedOn(Object date) {
    return 'Opened $date';
  }

  @override
  String get tkOpen => 'Received';

  @override
  String get tkInReview => 'In review';

  @override
  String get tkResolved => 'Resolved';

  @override
  String get tkDescOpen => 'We have your request';

  @override
  String get tkDescInReview => 'Customer care looks into it';

  @override
  String get tkDescResolved => 'We tell you the outcome';

  @override
  String get resResolvedReclean =>
      'We sent the team back the next morning to finish the balcony glass, free of charge.';

  @override
  String get yourMessage => 'Your message';

  @override
  String get requestSent => 'Request sent';

  @override
  String get newRequest => 'New request';

  @override
  String get aboutBooking => 'Which booking is this about?';

  @override
  String get notBooking => 'Not about a booking';

  @override
  String get whatHappened => 'What happened?';

  @override
  String get tellUsMore => 'Tell us more';

  @override
  String get tellUsMorePh => 'What happened, and what would put it right?';

  @override
  String get addPhoto => 'Photo';

  @override
  String get addPhotoB => 'Add a photo';

  @override
  String get requestNote =>
      'You get a reference number and can follow the status under My requests.';

  @override
  String get reviewThanks => 'Thank you for your review';

  @override
  String get rvErrAlreadyReviewed => 'You have already reviewed this booking.';

  @override
  String get rvErrNotCompleted =>
      'You can review a booking once it is completed.';

  @override
  String howDid(Object names) {
    return 'How did $names do?';
  }

  @override
  String get rateWord1 => 'Poor';

  @override
  String get rateWord2 => 'Not great';

  @override
  String get rateWord3 => 'Okay';

  @override
  String get rateWord4 => 'Good';

  @override
  String get rateWord5 => 'Excellent';

  @override
  String get whatWentWell => 'What went well?';

  @override
  String get whatToImprove => 'What could be better?';

  @override
  String get writeReview => 'Write a review';

  @override
  String get writeReviewPh =>
      'Share details that would help other customers and our team';

  @override
  String get lowRatingNote =>
      'We\'re sorry. If something went wrong, tell us and we\'ll put it right.';

  @override
  String get submitReview => 'Submit review';

  @override
  String get nfAll => 'All';

  @override
  String get nfBookings => 'Bookings';

  @override
  String get nfSupport => 'Support';

  @override
  String get nfOffers => 'Offers';

  @override
  String get noUpdatesT => 'You\'re all caught up';

  @override
  String get noUpdatesB => 'Booking updates and reminders appear here.';

  @override
  String get manageNotifications => 'Manage notifications';

  @override
  String get nWelcomeT => 'Welcome to Cleany';

  @override
  String get nWelcomeB =>
      'Your first booking is 15% off. Book in about a minute.';

  @override
  String get nBookingReceivedT => 'Booking received';

  @override
  String nBookingReceivedB(Object svc, Object when) {
    return '$svc · $when. We will confirm it shortly.';
  }

  @override
  String get nBookingConfirmedT => 'Booking confirmed';

  @override
  String nBookingConfirmedB(Object company, Object svc, Object when) {
    return '$company confirmed your $svc on $when.';
  }

  @override
  String get nBookingAssignedT => 'Your team is set';

  @override
  String nBookingAssignedB(Object names, Object when) {
    return '$names will clean on $when.';
  }

  @override
  String nBookingAssignedBTech(Object names, Object when) {
    return '$names will come on $when.';
  }

  @override
  String nReminderT(Object svc) {
    return 'Coming up: $svc';
  }

  @override
  String nReminderB(Object when, Object names) {
    return '$when with $names. Please make sure the team can get in.';
  }

  @override
  String get nJobStartedT => 'Cleaning has started';

  @override
  String nJobStartedB(Object name, Object svc) {
    return '$name has started your $svc.';
  }

  @override
  String get nJobCompletedT => 'Your clean is complete';

  @override
  String nJobCompletedB(Object name, Object svc) {
    return 'How did $name do? Rate your $svc and see the receipt.';
  }

  @override
  String get nTeamOnWayT => 'Your team is on the way';

  @override
  String nTeamOnWayB(Object name, Object svc) {
    return '$name is on the way for your $svc.';
  }

  @override
  String get nBookingCancelledT => 'Booking cancelled';

  @override
  String nBookingCancelledB(Object svc, Object when) {
    return '$svc on $when is cancelled.';
  }

  @override
  String nFeeNote(Object fee) {
    return 'Cancellation fee: $fee.';
  }

  @override
  String get nCancelRequestedT => 'Cancellation request sent';

  @override
  String nCancelRequestedB(Object company, Object svc, Object when) {
    return '$company will answer your request for $svc on $when.';
  }

  @override
  String nFeeIfAccepted(Object fee) {
    return 'If accepted, a $fee fee applies.';
  }

  @override
  String get nCancelAcceptedT => 'Cancellation accepted';

  @override
  String nCancelAcceptedB(Object company, Object svc, Object when) {
    return '$company cancelled your $svc on $when.';
  }

  @override
  String nRefundNote(Object amount) {
    return '$amount is on its way back to your card.';
  }

  @override
  String get nCancelDeclinedT => 'Cancellation request declined';

  @override
  String nCancelDeclinedB(Object company, Object svc, Object when) {
    return '$company declined your request, so $svc on $when goes ahead. You can still reschedule.';
  }

  @override
  String get nBookingRescheduledT => 'New time requested';

  @override
  String nBookingRescheduledB(Object when) {
    return 'We\'re confirming $when.';
  }

  @override
  String nDiffMore(Object amount) {
    return '$amount extra charged to your card.';
  }

  @override
  String nDiffLess(Object amount) {
    return '$amount refunded to your card.';
  }

  @override
  String get nBookingUnableT => 'We can\'t make this time';

  @override
  String nBookingUnableB(Object company, Object when) {
    return 'No team at $company is free for $when. There\'s nothing to pay.';
  }

  @override
  String get nRefundStartedT => 'Refund started';

  @override
  String nRefundStartedB(Object amount) {
    return '$amount is on its way back to your card.';
  }

  @override
  String get nRefundDoneT => 'Refund complete';

  @override
  String nRefundDoneB(Object amount) {
    return '$amount has been refunded to your card.';
  }

  @override
  String nTicketCreatedT(Object ref) {
    return 'Request $ref received';
  }

  @override
  String get nTicketCreatedB => 'Customer care will review it shortly.';

  @override
  String nTicketUpdateT(Object ref) {
    return 'Request $ref in review';
  }

  @override
  String get nTicketUpdateB => 'A member of our team is looking into it.';

  @override
  String nTicketResolvedT(Object ref) {
    return 'Request $ref resolved';
  }

  @override
  String get nTicketResolvedB => 'Tap to see what we did.';

  @override
  String nQuoteReceivedT(Object ref) {
    return 'Inspection request $ref';
  }

  @override
  String nQuoteReceivedB(Object company, Object quotes) {
    return '$company will call you to arrange a site visit: $quotes.';
  }

  @override
  String get nQuoteUpdateT => 'We\'re on it';

  @override
  String nQuoteUpdateB(Object company, Object ref) {
    return '$company will call you shortly about $ref.';
  }

  @override
  String get nPromoMorningT => 'Morning saver: 10% off';

  @override
  String get nPromoMorningB =>
      'Choose the morning, Sunday to Wednesday, and save automatically.';

  @override
  String get nDeletionRequestedT => 'Account deletion requested';

  @override
  String get nDeletionRequestedB =>
      'We will complete it within 30 days. You can cancel from your profile.';

  @override
  String get nJobAssignedT => 'New job assigned';

  @override
  String nJobAssignedB(Object svc, Object when, Object area) {
    return '$svc · $when · $area';
  }

  @override
  String get nJobChangedT => 'Job rescheduled';

  @override
  String nJobChangedB(Object ref) {
    return '$ref has a new time. Check your schedule.';
  }

  @override
  String get nJobCancelledT => 'Job cancelled';

  @override
  String nJobCancelledB(Object ref, Object when) {
    return '$ref on $when was cancelled.';
  }

  @override
  String get nJobReminderT => 'Next job in under an hour';

  @override
  String nJobReminderB(Object svc, Object time, Object area) {
    return '$svc at $time · $area';
  }

  @override
  String get nIssueAckT => 'Supervisor notified';

  @override
  String nIssueAckB(Object ref, Object type) {
    return 'We received your report for $ref: $type.';
  }

  @override
  String get tabTop10 => 'Top 10';

  @override
  String get notificationsT => 'Notifications';

  @override
  String notificationsUnread(Object n) {
    return 'Notifications, $n unread';
  }

  @override
  String get hotline => 'Hotline and help';

  @override
  String get categoriesE => 'Categories';

  @override
  String get categoriesT => 'Cleaning or maintenance?';

  @override
  String get featuredE => 'Featured companies';

  @override
  String get featuredT => 'Cleany\'s partner companies';

  @override
  String fromRate(Object v) {
    return 'From $v/hr';
  }

  @override
  String rateShort(Object v) {
    return '$v/hr';
  }

  @override
  String get hourWord => 'hr';

  @override
  String get currencyShort => 'QAR';

  @override
  String get freeInspection => 'Inspection first';

  @override
  String get inspectionFree => 'Free inspection';

  @override
  String inspectionFee(String v) {
    return 'Inspection $v';
  }

  @override
  String get quoteAfterFreeInspection => 'Free inspection, then a quotation';

  @override
  String get companiesT => 'Partner companies';

  @override
  String get companiesSub => 'Book a partner from its own page.';

  @override
  String get searchCompanies => 'Companies';

  @override
  String get fCleaning => 'Cleaning';

  @override
  String get noCompaniesT => 'No companies match';

  @override
  String get noCompaniesB => 'Try another search or category.';

  @override
  String get coServices => 'Services';

  @override
  String get coReviews => 'Reviews';

  @override
  String get coAbout => 'About';

  @override
  String get coJobs => 'Jobs done';

  @override
  String get coRating => 'Rating';

  @override
  String get coConfirms => 'Confirms in';

  @override
  String coConfirmsV(Object n) {
    return '~$n min';
  }

  @override
  String get coSince => 'In Qatar since';

  @override
  String get coLanguages => 'Languages';

  @override
  String get coHours => 'Working hours';

  @override
  String get coHoursV => 'Daily 8:00 AM – 8:00 PM · Friday from 1:00 PM';

  @override
  String get coAreas => 'Areas';

  @override
  String get coAreasV => 'All Cleany service areas';

  @override
  String get coCheckedT => 'Checked by Cleany';

  @override
  String get coCheckedB =>
      'Trade licence and team records checked before joining. Ratings come only from customers who booked.';

  @override
  String get coInhouseB => 'Employed, trained and supervised by Cleany.';

  @override
  String get coGroup => 'Part of TAM Holding Group';

  @override
  String coOffer(Object pct, Object svc) {
    return '$pct% off $svc';
  }

  @override
  String coRatingBased(Object n) {
    return 'Based on $n reviews';
  }

  @override
  String get coYourReview => 'Your review';

  @override
  String get coQuoteOnly => 'Quotes after an inspection';

  @override
  String get pickCoService => 'Which service?';

  @override
  String byCompany(Object name) {
    return 'by $name';
  }

  @override
  String get company => 'Company';

  @override
  String get top10E => 'Top 10';

  @override
  String get top10T => 'Top 10 companies';

  @override
  String get top10Sub => 'The ten best partner companies on Cleany right now.';

  @override
  String get top10HomeT => 'Top-rated partner companies';

  @override
  String get top10HowT => 'How the ranking works:';

  @override
  String get top10HowB =>
      'companies are ranked by customer rating, number of reviews and completed jobs. A rating from a few reviews counts for less. Companies can\'t pay for a place.';

  @override
  String get top10First => 'Top rated';

  @override
  String get top10Foot =>
      'Updated as customers rate their visits. These are sample companies until real partners join through the partner application.';

  @override
  String top10Rank(Object n) {
    return '#$n in the Top 10';
  }

  @override
  String rankLabel(Object n) {
    return 'Rank $n';
  }

  @override
  String get seeTop10 => 'See the full Top 10';

  @override
  String nReviewsShort(Object n) {
    return '$n reviews';
  }

  @override
  String nJobsShort(Object n) {
    return '$n jobs';
  }

  @override
  String get allCompanies => 'All partner companies';

  @override
  String get ctaTop10 => 'See the Top 10';

  @override
  String get cleanyServices => 'Cleany Services';

  @override
  String get cleanyServicesSub =>
      'Cleaning and maintenance services from Cleany.';

  @override
  String get cleanyServicesStrip => 'Cleaning and maintenance from Cleany';

  @override
  String get cleanyCleaningE => 'Cleany cleaning';

  @override
  String get cleanyMaintE => 'Cleany maintenance';

  @override
  String get cleaningServices => 'Cleaning services';

  @override
  String get maintenanceServices => 'Maintenance services';

  @override
  String nServicesBook(Object n) {
    return '$n services · book by the hour';
  }

  @override
  String nServicesInspect(Object n) {
    return '$n services · inspection first';
  }

  @override
  String get byCleany => 'By Cleany';

  @override
  String get requestQuoteLong => 'Request an inspection';

  @override
  String get maintTickNote =>
      'Tick one or more services. One inspection covers them all, then you get a clear quote.';

  @override
  String get maintPickShort => 'Tick services';

  @override
  String get requestInspectionShort => 'Request inspection';

  @override
  String nServicesTicked(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n services',
      one: '$n service',
    );
    return '$_temp0';
  }

  @override
  String get multiCtaT => 'Several services in one visit';

  @override
  String multiCtaB(Object n) {
    return 'One team, one time and one total, up to $n hours.';
  }

  @override
  String get sampleCompaniesNote =>
      'Partner companies shown here are sample data until real companies join through the partner application.';

  @override
  String get fQuotes => 'Inspection first';

  @override
  String get coTickHint =>
      'Tick one or more services. Several are done in one visit, with one total.';

  @override
  String get coTickFirst => 'Tick the services you want first.';

  @override
  String get coTickQuoteFirst =>
      'Tick the services you need an inspection for.';

  @override
  String get chooseServices => 'Choose services';

  @override
  String bookNServices(int n) {
    return 'Book $n services';
  }

  @override
  String get coChangesT => 'Changes and cancellations';

  @override
  String coChangesCleany(Object h) {
    return 'Reschedule until $h hours before the start.';
  }

  @override
  String coChangesPartner(Object r, Object h, Object pct) {
    return 'Reschedule until $r hours before. To cancel, send a request; if the company accepts within $h hours of the start, a $pct% fee applies.';
  }

  @override
  String get providedBy => 'Provided by';

  @override
  String get bookedVia => 'Booked through Cleany';

  @override
  String kvDiscountProvider(Object pct) {
    return 'Company offer −$pct%';
  }

  @override
  String teamCompany(Object company) {
    return '$company team';
  }

  @override
  String get updatesSub =>
      'Offers, news and tips from Cleany and its companies';

  @override
  String get fkAll => 'All';

  @override
  String get fkOffer => 'Offers';

  @override
  String get fkNews => 'News';

  @override
  String get fkTip => 'Tips';

  @override
  String get kOffer => 'Offer';

  @override
  String get kNews => 'New';

  @override
  String get kTip => 'Tip';

  @override
  String get newBadge => 'New';

  @override
  String get ctaCompany => 'View company';

  @override
  String get ctaBook => 'Book now';

  @override
  String get ctaCategory => 'See services';

  @override
  String get manageOffers => 'Offer notifications';

  @override
  String get takePhoto => 'Take a photo';

  @override
  String get choosePhotos => 'Choose photos';

  @override
  String photosHint(Object max) {
    return 'Up to $max photos. They help us understand the issue.';
  }

  @override
  String photosCount(Object n, Object max) {
    return '$n of $max photos';
  }

  @override
  String photoN(Object n) {
    return 'Photo $n';
  }

  @override
  String get removePhoto => 'Remove photo';

  @override
  String get issuePhotos => 'Photos of the issue';

  @override
  String get yourPhotos => 'Your photos';

  @override
  String get contactNumber => 'Contact number';

  @override
  String contactNumberQuoteCo(Object company) {
    return '$company calls this number to arrange the inspection.';
  }

  @override
  String get contactNumberSupport =>
      'Customer care calls this number if they need more details.';

  @override
  String companyCallsOn(Object company, Object phone) {
    return '$company will call you on $phone.';
  }

  @override
  String careCallsOn(Object phone) {
    return 'Customer care will call you on $phone if needed.';
  }

  @override
  String get contactSub => 'Every day, 10:00 AM – 6:30 PM';

  @override
  String get callUs => 'Call us';

  @override
  String get emailUs => 'Email us';

  @override
  String get copyNumber => 'Copy number';

  @override
  String get copyEmail => 'Copy email';

  @override
  String get sendRequestB =>
      'Report an issue or ask for something, with photos';

  @override
  String get myRequestsB => 'Follow what you have sent';

  @override
  String get payLater => 'Pay later';

  @override
  String get pmNow => 'Pay now';

  @override
  String get pmNowB => 'Card online, before the visit';

  @override
  String get pmLater => 'Pay later';

  @override
  String get pmLaterB => 'Card to the team, or a link after';

  @override
  String get pmCod => 'Cash after the visit';

  @override
  String get pmCodB => 'Cash to the team when done';

  @override
  String get payCod => 'Cash after the visit';

  @override
  String get payNothing => 'Nothing to pay';

  @override
  String payCodV(Object v) {
    return 'Pay $v in cash to the team when the job is done';
  }

  @override
  String get payCodHow =>
      'Cash after the visit · pay the team when the job is done';

  @override
  String get payLaterT => 'Pay after the service';

  @override
  String get payLaterSub =>
      'Nothing is charged now. Choose how you will pay when the team has finished.';

  @override
  String get plDueLabel => 'Due after the service';

  @override
  String get plNothingNow => 'Nothing charged today';

  @override
  String get plChooseT => 'How will you pay?';

  @override
  String get plCard => 'Card to the team';

  @override
  String get plCardB =>
      'The team brings a card machine. Tap or insert your card when they finish.';

  @override
  String get plLink => 'Payment link';

  @override
  String get plLinkB =>
      'When the job is done we send a secure link to your phone and the app. Pay by card within 24 hours.';

  @override
  String get plCodHint =>
      'Paying in cash? Choose Cash after the visit on the review page.';

  @override
  String get plHow => 'How it works';

  @override
  String get plHow1 =>
      'Book now. Your booking is confirmed the same way as with Pay now.';

  @override
  String get plHow2 =>
      'The team does the job. You pay only after they have finished.';

  @override
  String plHow3(Object h) {
    return 'Plans change? Reschedule from Bookings until $h hours before the start.';
  }

  @override
  String get plHow3Any => 'Plans change? Reschedule from Bookings.';

  @override
  String get plContinue => 'Use this';

  @override
  String payLaterHow(Object how) {
    return 'Pay later · $how';
  }

  @override
  String payAfterV(Object v) {
    return 'You pay $v after the service';
  }

  @override
  String get plChange => 'Change';

  @override
  String get plPaidCashTeam => 'Paid in cash to the team';

  @override
  String get plPaidCardTeam => 'Paid by card to the team';

  @override
  String get payDueT => 'Payment due';

  @override
  String payDueB(Object v) {
    return 'Pay $v for this booking by card.';
  }

  @override
  String payDueBtn(Object v) {
    return 'Pay $v now';
  }

  @override
  String get payDueDone => 'Payment received. Thank you!';

  @override
  String get payStepRecord => 'Recording your payment';

  @override
  String get payErrNothingDue =>
      'There is nothing left to pay for this booking.';

  @override
  String get linkAfterJob => 'Payment link after the job';

  @override
  String reschedNewTotalLater(Object v) {
    return 'New total: $v, paid after the service.';
  }

  @override
  String nDiffMoreLater(Object amount) {
    return 'The new total is $amount higher, paid after the service.';
  }

  @override
  String nDiffLessLater(Object amount) {
    return 'The new total is $amount lower, paid after the service.';
  }

  @override
  String get nPayLinkT => 'Your payment link is ready';

  @override
  String nPayLinkB(Object amount, Object svc) {
    return 'Pay $amount for your $svc. Tap to pay securely by card.';
  }

  @override
  String get cardToCollect => 'Take card payment after the job';

  @override
  String get cardCollected => 'Card payment taken';

  @override
  String get cardCollectedBtn => 'Card payment taken';

  @override
  String get takeCardT => 'Take card payment';

  @override
  String takeCardB(Object v, Object name) {
    return 'Use the card machine to take $v from $name.';
  }

  @override
  String get linkNothing =>
      'Customer pays by payment link after the job. Nothing to collect.';

  @override
  String tagCollectCard(Object v) {
    return 'Card $v';
  }

  @override
  String get tagPayLink => 'Pays by link';

  @override
  String get toCollect => 'to collect';

  @override
  String get jiService => 'Service';

  @override
  String get jiServices => 'Services · one visit';

  @override
  String jiServicesInVisit(int n) {
    return '$n services in this visit';
  }

  @override
  String get jiOneChecklist =>
      'One checklist covers every service in this visit.';

  @override
  String get jiLength => 'Length';

  @override
  String get jiCustomer => 'Customer';

  @override
  String get jiWhere => 'Where';

  @override
  String get jiTeam => 'Team';

  @override
  String get jiPayment => 'Payment';

  @override
  String get jiHasNotes => 'Customer notes';

  @override
  String get jiYou => 'You';

  @override
  String get bfTitle => 'Book a service';

  @override
  String bfTitleCo(Object company) {
    return 'Book with $company';
  }

  @override
  String bfStep(Object n) {
    return 'Step $n of 6';
  }

  @override
  String get bfSend => 'Confirm booking request';

  @override
  String get bfSendPay => 'Continue to payment';

  @override
  String get bfPrice => 'Price';

  @override
  String get bfQuote => 'Quotation';

  @override
  String get bfQuoteFree =>
      'A technician visits first, then you get a quotation';

  @override
  String get bfAcctNote =>
      'From your account. Changes here apply to this booking only.';

  @override
  String get bfPickCat => 'What do you need?';

  @override
  String get bfGrpCleaning => 'Cleaning';

  @override
  String get bfGrpMaint => 'Maintenance and repairs';

  @override
  String get bfGrpMore => 'Facility and support';

  @override
  String get bfTypesMulti =>
      'Choose one or more. One team does them all in one visit.';

  @override
  String get bfTypesMultiQ => 'Choose one or more. One request, one quotation.';

  @override
  String bfTypesMax(Object n) {
    return 'Up to $n in one request';
  }

  @override
  String bfRate(Object v) {
    return '$v per worker-hour';
  }

  @override
  String bfRateFrom(Object v) {
    return 'From $v per worker-hour';
  }

  @override
  String get bfByQuote => 'Priced by quotation';

  @override
  String get bfCatChange => 'Change';

  @override
  String bfOnlyPartner(Object company) {
    return '$company offers these services';
  }

  @override
  String get bfPropertyT => 'The place';

  @override
  String get bfLocationT => 'Address';

  @override
  String get addAddressBtn => 'Add address';

  @override
  String get bfAddrNeeded => 'Add your address to continue.';

  @override
  String get bfAddrIncomplete =>
      'This address is missing some details. Change it or edit it in your addresses.';

  @override
  String get addrChange => 'Change';

  @override
  String get bfAreaPick => 'Choose the area';

  @override
  String get bfAreaSub => 'Areas Cleany covers';

  @override
  String get bfLocFail =>
      'Your location isn\'t available here. Paste a Google Maps link instead.';

  @override
  String get bfLocOk => 'Your location was added';

  @override
  String get bfLocFinding => 'Finding you…';

  @override
  String get bfAccessChips => 'Common instructions';

  @override
  String get bfWhenT => 'Date and time of day';

  @override
  String get bfOpen => 'Available';

  @override
  String get bfNoTeamShort => 'No team';

  @override
  String get bfNoTeamDays =>
      'No team is free for these services on these days.';

  @override
  String get bfNoTeamOthers => 'Another company may have times.';

  @override
  String get bfOtherCompanies => 'See other companies';

  @override
  String get bfDiscardT => 'Discard your answers?';

  @override
  String get bfDiscardB =>
      'You’ll leave the booking form and what you entered won’t be kept.';

  @override
  String get bfDiscard => 'Discard';

  @override
  String get bfKeepEditing => 'Keep editing';

  @override
  String get bfQuoteAcceptT => 'Accept this quotation?';

  @override
  String bfQuoteAcceptB(Object amount) {
    return '$amount, paid in cash to the team after the visit.';
  }

  @override
  String bfConfirmNoteCo(Object company) {
    return '$company confirms the exact arrival time within your time of day.';
  }

  @override
  String get roleLead => 'Team lead';

  @override
  String get roleCleaner => 'Cleaner';

  @override
  String get roleTech => 'Technician';

  @override
  String get bfFull => 'Full';

  @override
  String get bfClosed => 'Closed';

  @override
  String get bfSoon => 'Too soon';

  @override
  String bfEarliest(Object when) {
    return 'Earliest: $when';
  }

  @override
  String bfEarliestNone(Object n) {
    return 'No team is free in the next $n days. Pick a date instead.';
  }

  @override
  String bfTooLong(String company) {
    return 'Too long for one visit with $company. Choose fewer services or another company.';
  }

  @override
  String get bfAltAdd => 'Add an alternative date';

  @override
  String get bfAltRemove => 'Remove the alternative date';

  @override
  String get bfAltNone => 'None';

  @override
  String bfMorningOffer(Object pct, Object days) {
    return '−$pct% $days mornings';
  }

  @override
  String get bfHoursEach => 'Hours for each service';

  @override
  String get bfHoursReset => 'Use the estimate';

  @override
  String get bfHEstimated => 'estimated';

  @override
  String get bfHYours => 'your choice';

  @override
  String bfWorkersRec(Object n) {
    return 'Cleany suggests $n';
  }

  @override
  String get bfAttachVideo => 'Add a video';

  @override
  String bfAttachCount(Object n, Object max) {
    return '$n of $max photos';
  }

  @override
  String bfAttachHint(Object max) {
    return 'Up to $max photos.';
  }

  @override
  String bfVideoBig(Object mb) {
    return 'That video is over $mb MB. Try a shorter clip.';
  }

  @override
  String bfVideoLabel(Object size) {
    return 'Video · $size';
  }

  @override
  String get bfEdit => 'Edit';

  @override
  String get bfQuoteReasonType =>
      'This service is priced after an inspection or a review of your details.';

  @override
  String get bfQuoteReasonChosen =>
      'You asked for a quotation. We review your details, then send it to you to accept.';

  @override
  String get bfPayCardHow => 'How you pay by card';

  @override
  String get bfPayOnlineNow =>
      'Paid now by card. Refunded in full if Cleany can\'t come.';

  @override
  String get bfPayOnlineQuote => 'Paid by card when you accept the quotation.';

  @override
  String bfPayCashB(Object v) {
    return '$v in cash to the team when the job is done.';
  }

  @override
  String get bfPayCashQuote =>
      'The quoted amount, in cash to the team when the job is done.';

  @override
  String get bfTermsRead => 'Terms of Service';

  @override
  String get bfPrivacyRead => 'Privacy Policy';

  @override
  String get bfErrFix => 'Please check the highlighted answers.';

  @override
  String get bfERequired => 'Please fill this in';

  @override
  String get bfEPhone => 'Enter a Qatar mobile number (8 digits)';

  @override
  String get bfEEmail => 'Enter a valid email address';

  @override
  String bfEShort(Object n) {
    return 'Tell us a little more (at least $n characters)';
  }

  @override
  String bfETooBig(Object n) {
    return 'Up to $n';
  }

  @override
  String bfETooLong(Object n) {
    return 'Up to $n characters';
  }

  @override
  String get bfENumber => 'Enter a number';

  @override
  String get bfEPast => 'Choose today or a later date';

  @override
  String bfEFar(Object n) {
    return 'Choose a date within $n days';
  }

  @override
  String get bfEClosed => 'Choose another date or time of day';

  @override
  String get bfESame => 'Choose a different day from your preferred date';

  @override
  String get bfEMap => 'Paste a Google Maps link';

  @override
  String bfETooMany(Object n) {
    return 'Choose up to $n';
  }

  @override
  String get bfEConsent => 'Please agree to continue';

  @override
  String get bfESlotTaken =>
      'That time of day just filled up. Please choose another.';

  @override
  String get bfENotOffered =>
      'This company does not offer one of the services you chose.';

  @override
  String get bfEPriceChanged =>
      'The price changed. Please check it and pay again.';

  @override
  String get bfENoTimes => 'No team is free soon. Please choose a date.';

  @override
  String get bfEOutsideArea =>
      'This address is outside the areas Cleany covers.';

  @override
  String get bfSentE => 'Request received';

  @override
  String get bfSentTEst => 'We\'re confirming your time';

  @override
  String get bfSentTQuote => 'Your quotation is on its way';

  @override
  String bfSentBEst(Object company, Object when) {
    return 'Sent to $company for $when.';
  }

  @override
  String get bfSentBQuote =>
      'We review your details and photos, then send you a quotation to accept in the app.';

  @override
  String get bfSsTimeRun => 'Confirming the arrival time';

  @override
  String bfSsTimeDone(Object time, Object date) {
    return 'Arriving $time, $date';
  }

  @override
  String get bfSsReview => 'Reviewing your request';

  @override
  String get bfSsQuoteRun => 'Preparing your quotation';

  @override
  String bfSsQuoteDone(Object v) {
    return 'Quotation ready: $v';
  }

  @override
  String get bfSsTeam => 'Assigning a team';

  @override
  String get bfQuoteT => 'Your quotation';

  @override
  String bfQuoteValid(Object date) {
    return 'Valid until $date';
  }

  @override
  String get bfQuoteExpired =>
      'This quotation has expired. Send a new request or call us.';

  @override
  String get bfQuoteAccept => 'Accept quotation';

  @override
  String bfQuoteAcceptPay(Object v) {
    return 'Accept and pay $v';
  }

  @override
  String get bfQuoteDecline => 'Decline';

  @override
  String get bfQuoteNoteInspection =>
      'The technician confirms the work on site before starting.';

  @override
  String get bfQuoteNoteReview => 'Based on your details and photos.';

  @override
  String bfQuotePayHow(Object how) {
    return 'You pay: $how';
  }

  @override
  String get bfQuoteMaterials => 'Cleaning materials';

  @override
  String get bfQuoteDeclineT => 'Decline this quotation?';

  @override
  String get bfQuoteDeclineB =>
      'Your request closes. You can send a new one any time.';

  @override
  String get bfQuoteDeclineWhy => 'Anything to add?';

  @override
  String get bfQdPrice => 'Too expensive';

  @override
  String get bfQdTime => 'The timing no longer works';

  @override
  String get bfQdOtherCo => 'Going with someone else';

  @override
  String get bfQdNotNeeded => 'No longer needed';

  @override
  String get bfNotNow => 'Not now';

  @override
  String get bfQuoteTotal => 'Quotation total';

  @override
  String get bfOpenMap => 'Open in Google Maps';

  @override
  String bfTimeOnSite(Object h) {
    return 'About $h on site';
  }

  @override
  String get bfBilling => 'Billing';

  @override
  String get coErrQuoteExpired =>
      'This quotation has expired. Send a new request or call us.';

  @override
  String get coErrNoQuote => 'This quotation is no longer open.';

  @override
  String get bfQuoteAcceptedToast =>
      'Quotation accepted. We\'re confirming your time.';

  @override
  String get bfQuoteDeclinedToast => 'Quotation declined';

  @override
  String bfQuoteWaiting(Object company) {
    return '$company is preparing your quotation.';
  }

  @override
  String get bfQuoteDeclinedNote => 'You declined this quotation.';

  @override
  String bfPreferred(Object when) {
    return 'Preferred: $when';
  }

  @override
  String bfAltLine(Object date) {
    return 'Alternative date: $date';
  }

  @override
  String bfArrival(Object time, Object h) {
    return 'Arrives $time · about $h';
  }

  @override
  String bfConfirming(Object company) {
    return '$company is confirming the exact arrival time.';
  }

  @override
  String bfConfirmedAlt(Object company) {
    return 'Your preferred day was full, so $company used your alternative date.';
  }

  @override
  String get bfAnswers => 'Your answers';

  @override
  String bfRepeats(Object f) {
    return 'Repeats: $f';
  }

  @override
  String bfRecurringNote(Object company) {
    return '$company confirms each visit of a recurring booking with you.';
  }

  @override
  String get bfAttachments => 'Photos';

  @override
  String bfCompanyLine(Object company, Object tax) {
    return '$company · VAT $tax';
  }

  @override
  String bfTeamCompany(Object company) {
    return '$company sends its team for this visit.';
  }

  @override
  String get bfEstLabel => 'Estimated';

  @override
  String get bfNewWindow => 'New time of day';

  @override
  String bfReschedNote(Object company) {
    return '$company confirms the exact arrival time again. The price stays the same.';
  }

  @override
  String bfReschedCurrent(Object when) {
    return 'Now: $when';
  }

  @override
  String get bfReschedToast =>
      'New time requested. We\'ll confirm the arrival time.';

  @override
  String bfNextWindow(Object day, Object window) {
    return '$day · $window';
  }

  @override
  String get bfBookAgain => 'Book again';

  @override
  String get bfUnitsLabel => 'units';

  @override
  String coOfferCat(Object pct) {
    return '$pct% off with this company';
  }

  @override
  String get coCatHint =>
      'Choose a service. You pick the exact types, the date and the time of day in the booking form.';

  @override
  String get catCleaningSub =>
      'An estimated price from your property, then the company confirms the time';

  @override
  String get catCleaningNote =>
      'Tick several types of one service: one team does them in one visit, with one total.';

  @override
  String get catMaintNote =>
      'Describe the problem and add photos. You get a quotation, and nothing is done before you accept it.';

  @override
  String get stReceived => 'Request received';

  @override
  String get stUpdated => 'Updated';

  @override
  String stLongUpdated(Object company) {
    return '$company updated this booking. Pull down to see the latest.';
  }

  @override
  String get stReviewing => 'Under review';

  @override
  String get stQuoteSent => 'Quotation sent';

  @override
  String get stQuoteAccepted => 'Quotation accepted';

  @override
  String get stQuoteDeclined => 'Quotation declined';

  @override
  String stLongReceived(Object company) {
    return 'We have your request. $company is confirming the exact arrival time.';
  }

  @override
  String stLongReviewing(Object company) {
    return '$company is checking your details.';
  }

  @override
  String get stLongQuoteSent =>
      'Your quotation is ready. Accept it to go ahead.';

  @override
  String get stLongQuoteAccepted =>
      'Thank you. We\'re confirming the date and time.';

  @override
  String get stLongQuoteDeclined =>
      'You declined the quotation. Send a new request any time.';

  @override
  String get tlReceived => 'Request received';

  @override
  String tlReview(Object company) {
    return 'Reviewed by $company';
  }

  @override
  String get tlQuote => 'Quotation';

  @override
  String get tlQuoteAccepted => 'Quotation accepted';

  @override
  String get tlConfirmed => 'Arrival time confirmed';

  @override
  String get tlAssigned => 'Team assigned';

  @override
  String get tlInProgress => 'Work in progress';

  @override
  String get tlCompleted => 'Completed';

  @override
  String get tlWait => 'Next';

  @override
  String get tlRescheduled => 'date changed';

  @override
  String tlNowReviewing(Object company) {
    return '$company is checking your details.';
  }

  @override
  String tlNowQuote(Object company) {
    return '$company is preparing your quotation.';
  }

  @override
  String get tlNowAccept => 'Accept the quotation to go ahead.';

  @override
  String tlNowConfirm(Object company) {
    return '$company is choosing the exact arrival time.';
  }

  @override
  String tlArrives(String when) {
    return 'Arrives $when';
  }

  @override
  String tlNowAssign(Object company) {
    return '$company is assigning your team.';
  }

  @override
  String tlNowOwnTeam(Object company) {
    return '$company sends its own team on the day.';
  }

  @override
  String get tlNowWorking => 'Under way now.';

  @override
  String nRequestReceivedT(Object ref) {
    return 'Booking request $ref received';
  }

  @override
  String nRequestReceivedB(Object svc, Object when, Object company) {
    return '$svc · $when. $company confirms the exact arrival time shortly.';
  }

  @override
  String nRequestReceivedBQuote(Object svc, Object company) {
    return '$svc. $company reviews your details and sends you a quotation.';
  }

  @override
  String get nTimeConfirmedT => 'Arrival time confirmed';

  @override
  String nTimeConfirmedB(Object company, Object when, Object svc) {
    return '$company arrives $when for your $svc.';
  }

  @override
  String get nQuoteReadyT => 'Your quotation is ready';

  @override
  String nQuoteReadyB(Object svc, Object amount) {
    return '$svc: $amount. Open the booking to accept or decline.';
  }

  @override
  String get nQuoteAcceptedT => 'Quotation accepted';

  @override
  String nQuoteAcceptedB(Object amount, Object svc) {
    return '$amount for $svc. We\'re confirming the arrival time.';
  }

  @override
  String get nQuoteDeclinedT => 'Quotation declined';

  @override
  String nQuoteDeclinedB(Object ref) {
    return '$ref is closed. Send a new request any time.';
  }

  @override
  String get heroSearch => 'Search for a service or company';

  @override
  String get showE => 'Cleany services';

  @override
  String get showT => 'Cleaning and maintenance';

  @override
  String get showCleaning => 'Cleaning';

  @override
  String get showMaint => 'Maintenance';

  @override
  String showSlide(Object n, Object total) {
    return 'Slide $n of $total';
  }

  @override
  String get showBook => 'Book';

  @override
  String get showQuote => 'A technician visits first, then you get a quotation';

  @override
  String get catsE => 'Categories';

  @override
  String get catsT => 'What do you need?';

  @override
  String catsNCo(int n, Object Cleany) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Cleany and $n companies',
      one: 'Cleany and 1 company',
      zero: 'Cleany',
    );
    return '$_temp0';
  }

  @override
  String get kcFromCleany => 'From Cleany';

  @override
  String get kcFromPartners => 'From partner companies';

  @override
  String get kcPartnersNone => 'Only Cleany offers this service for now.';

  @override
  String get kcBookCleany => 'Book with Cleany';

  @override
  String get kcBookCo => 'Book';

  @override
  String kcPriceEst(Object v) {
    return 'Estimated price as you book, from $v per worker-hour';
  }

  @override
  String get kcPriceQuote =>
      'A technician visits first, then a quotation to accept';

  @override
  String get kcPriceSurvey => 'Site survey, then a proposal';

  @override
  String kcTypes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n services',
      one: '$n service',
    );
    return '$_temp0';
  }

  @override
  String get allServicesT => 'All Cleany services';

  @override
  String get gtkContinue => 'Continue to booking';

  @override
  String get gtkEstT => 'An estimated price as you go';

  @override
  String gtkEstB(Object v) {
    return 'From the size, rooms and bathrooms, from $v per worker-hour. You can ask for a quotation instead.';
  }

  @override
  String get gtkMatT => 'Cleaning materials are optional';

  @override
  String gtkMatB(Object v) {
    return 'Use your own, or the team brings them for $v per worker-hour.';
  }

  @override
  String get gtkQuoteT => 'A technician visits first, then you get a quotation';

  @override
  String get gtkQuoteB =>
      'Describe the job and add photos. Nothing is done before you accept the quotation.';

  @override
  String get gtkSurveyT => 'A site survey, then a proposal';

  @override
  String get gtkSurveyB =>
      'For one-time work or a monthly or yearly contract. The scope is agreed with you first.';

  @override
  String get gtkPhotosT => 'Photos help';

  @override
  String gtkPhotosB(Object n) {
    return 'Add up to $n photos of the place or the problem.';
  }

  @override
  String get gtkTimeT => 'You choose the time of day';

  @override
  String gtkTimeB(Object company) {
    return 'Morning, afternoon or evening. $company confirms the exact arrival time.';
  }

  @override
  String gtkPartnerT(Object company) {
    return '$company team';
  }

  @override
  String get gtkPartnerCancelT => 'Changes and cancellation';

  @override
  String gtkPartnerCancelB(Object r, Object h, Object pct) {
    return 'Reschedule until $r hours before. Cancellation is by request: free until $h hours before, $pct% after that.';
  }

  @override
  String get gtkTipResidentialCleaning =>
      'Tell us about pets and fragile items, so the team comes prepared.';

  @override
  String get gtkTipCommercialCleaning =>
      'Visits can be in the evening, after your opening hours.';

  @override
  String get gtkTipDeepCleaning =>
      'Deep cleaning takes longer: allow at least 3 hours, and empty the cupboards to be cleaned.';

  @override
  String get gtkTipOfficeCleaning =>
      'Cleaning can be set before or after working hours.';

  @override
  String get gtkTipFacilityManagement =>
      'Share the floor plans or a list of the facilities if you have them.';

  @override
  String get gtkTipAcMaintenance =>
      'Count the AC units to be checked and note any error code on the display.';

  @override
  String get gtkTipElectricalMaintenance =>
      'If there is a burning smell or sparks, switch off the main breaker and choose Urgent.';

  @override
  String get gtkTipPlumbing =>
      'For a leak, close the water valve until the plumber arrives.';

  @override
  String get gtkTipGeneralRepairs =>
      'Photos of the damage help the team bring the right tools and materials.';

  @override
  String get gtkTipPestControl =>
      'Keep children, pets and food away from treated rooms for a few hours.';

  @override
  String get gtkTipOtherServices =>
      'Tell us what you need in a few words; we come back to you with the details.';

  @override
  String get naPopE => 'Next free times';

  @override
  String naPopT(Object svc) {
    return 'Book $svc soon?';
  }

  @override
  String naPopB(Object n) {
    return 'Free times of day in the next $n days.';
  }

  @override
  String get naPopBook => 'Book this time';

  @override
  String naPopOffer(Object pct) {
    return '−$pct% mornings';
  }

  @override
  String get tabSearch => 'Search';

  @override
  String get searchT => 'Search';

  @override
  String get searchPh => 'Services, categories or companies';

  @override
  String get searchClear => 'Clear search';

  @override
  String get searchRecent => 'Recent searches';

  @override
  String get searchRecentClear => 'Clear';

  @override
  String get searchPopular => 'Popular searches';

  @override
  String get searchBrowse => 'Browse categories';

  @override
  String get searchServices => 'Services';

  @override
  String get searchCategories => 'Categories';

  @override
  String searchNoneT(Object q) {
    return 'Nothing found for “$q”';
  }

  @override
  String get searchNoneB =>
      'Try another word, such as cleaning, AC or a company name, or browse the categories.';

  @override
  String searchByPartners(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'By $n partner companies',
      one: 'By $n partner company',
    );
    return '$_temp0';
  }

  @override
  String get inboxNotifs => 'Notifications';

  @override
  String get inboxUpdates => 'Offers and news';

  @override
  String get bkTabUpcoming => 'Upcoming';

  @override
  String get bkTabActive => 'Active';

  @override
  String get bkTabPast => 'Past';

  @override
  String get noActiveT => 'Nothing under way right now';

  @override
  String get noActiveB =>
      'On the day of a visit, once your team is assigned, on the way or at work, it shows here.';

  @override
  String get bkArrived => 'Team arrived';

  @override
  String get bkToday => 'Today';

  @override
  String get demoJumpNext => 'Jump to my next visit';

  @override
  String get demoJumpNextB =>
      'Moves the demo clock to 10 minutes before your next confirmed visit.';

  @override
  String get demoNoNext => 'No confirmed visit to jump to yet.';

  @override
  String get tabShop => 'Shop';

  @override
  String get tabShopNew => 'New';

  @override
  String get heroSearchShop => 'Search for a service or product';

  @override
  String get searchPhShop => 'Services, products or companies';

  @override
  String get searchProducts => 'Products';

  @override
  String get searchShopCats => 'Shop categories';

  @override
  String get shopT => 'Cleany Shop';

  @override
  String get shopSub => 'Everything your home needs to stay fresh.';

  @override
  String get spBannerE => 'New on Cleany';

  @override
  String get spBannerT1 => 'Meet';

  @override
  String get spShopNow => 'Shop now';

  @override
  String get spSearchPh => 'Search products';

  @override
  String get spSearchT => 'Search the shop';

  @override
  String get spSearchNoneB => 'Try another word, or browse the categories.';

  @override
  String get spCollection => 'The Cleany Collection';

  @override
  String spFreeOver(Object v) {
    return 'Free delivery over $v';
  }

  @override
  String get spByCat => 'Shop by category';

  @override
  String get spBest => 'Best sellers';

  @override
  String get spAll => 'All products';

  @override
  String get spYourOrders => 'Your orders';

  @override
  String get spCategories => 'Categories';

  @override
  String get spProducts => 'Products';

  @override
  String get spTrack => 'Track';

  @override
  String spOrdersInProgress(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n orders in progress',
      one: '1 order in progress',
    );
    return '$_temp0';
  }

  @override
  String get spBrowse => 'Browse the shop';

  @override
  String get spClosedT => 'The shop is closed for now';

  @override
  String get spClosedB =>
      'Cleany Shop opens again soon. Your orders are in Profile › My orders.';

  @override
  String get spCart => 'Your cart';

  @override
  String spCartN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Your cart, $n items',
      one: 'Your cart, 1 item',
    );
    return '$_temp0';
  }

  @override
  String spAddName(Object name) {
    return 'Add $name to the cart';
  }

  @override
  String spAdded(Object name) {
    return '$name added to your cart';
  }

  @override
  String spRemoved(Object name) {
    return '$name removed';
  }

  @override
  String get spIn => 'In stock';

  @override
  String spInWhen(Object when) {
    return 'In stock · delivered $when';
  }

  @override
  String spLeft(Object n) {
    return 'Only $n left';
  }

  @override
  String get spOut => 'Out of stock';

  @override
  String get spOutNote => 'This product is out of stock. It comes back soon.';

  @override
  String get spHow => 'How to use';

  @override
  String get spQty => 'Quantity';

  @override
  String spInCart(Object n) {
    return '$n already in your cart';
  }

  @override
  String get spRelated => 'You may also like';

  @override
  String spAddCart(Object v) {
    return 'Add to cart · $v';
  }

  @override
  String get spMaxInCart => 'All we have is in your cart';

  @override
  String get spCartEmptyT => 'Your cart is empty';

  @override
  String get spCartEmptyB =>
      'Add the products your home needs. We deliver them to your door.';

  @override
  String spToFree(Object v) {
    return 'Add $v more for free delivery';
  }

  @override
  String get spFreeYes => 'Free delivery on this order';

  @override
  String get spDelivery => 'Delivery';

  @override
  String get spFree => 'Free';

  @override
  String spFeeNote(Object fee, Object v) {
    return 'Delivery is $fee, free from $v of products. Prices are checked again when you place the order.';
  }

  @override
  String get spCheckout => 'Checkout';

  @override
  String get spYourCart => 'Your cart';

  @override
  String get spNoWindows => 'No delivery times this week';

  @override
  String get spPickAddress => 'Choose an address below';

  @override
  String get spDay => 'Delivery day';

  @override
  String get spWindow => 'Delivery time';

  @override
  String get spWinOpen => 'Available';

  @override
  String get spWinShut => 'Closed';

  @override
  String spWinFri(Object time) {
    return 'From $time';
  }

  @override
  String spWinFriday(Object time) {
    return 'On Fridays we deliver from $time.';
  }

  @override
  String get spWinClosed =>
      'Orders for this time have closed. Please pick another time.';

  @override
  String get spWithVisit => 'With your next Cleany visit';

  @override
  String spWithVisitB(Object when, Object time) {
    return '$when · the team brings it at $time';
  }

  @override
  String spWithVisitWhen(Object when) {
    return 'With your visit · $when';
  }

  @override
  String get spAddress => 'Deliver to';

  @override
  String spVisitAddress(Object addr) {
    return 'The team brings it to your visit at $addr.';
  }

  @override
  String get spPayment => 'Payment';

  @override
  String get spPayOnline => 'Online payment';

  @override
  String get spPayCard => 'Card on delivery';

  @override
  String get spPayCash => 'Cash on delivery';

  @override
  String get spPayOnlineB =>
      'Pay by card now. Cleany confirms the payment with the bank before placing your order.';

  @override
  String get spPayCardB => 'Pay by card to the driver when your order arrives.';

  @override
  String get spPayCardVisitB =>
      'Pay by card to your team when they bring your order.';

  @override
  String get spPayCashB => 'Pay in cash when your order arrives.';

  @override
  String spPlace(Object v) {
    return 'Place order · $v';
  }

  @override
  String get spPayT => 'Pay for your order';

  @override
  String spPaySub(Object n) {
    return 'Cleany Shop · $n';
  }

  @override
  String get spPayStep => 'Placing your order';

  @override
  String spELeft(Object n) {
    return 'Only $n left in stock.';
  }

  @override
  String get spEOut => 'This product is out of stock.';

  @override
  String spEMaxQty(Object n) {
    return 'You can order up to $n of one product.';
  }

  @override
  String get spEShopClosed => 'The shop is closed for now.';

  @override
  String get spEPriceChanged =>
      'The total changed. Check it and place the order again.';

  @override
  String get spEWindowClosed =>
      'That delivery time has closed. Choose another one.';

  @override
  String get spEVisitUnavailable =>
      'Your visit changed. Choose a delivery time instead.';

  @override
  String get spECartEmpty => 'Your cart is empty.';

  @override
  String get spETooLate =>
      'Your order is already packed, so it can no longer be cancelled.';

  @override
  String get spENoAddress => 'Choose where to deliver your order.';

  @override
  String get spEOutsideArea => 'Cleany doesn\'t deliver to this address yet.';

  @override
  String get spECardDeclined =>
      'Your bank declined this card. Try another card, or pay on delivery.';

  @override
  String get spECardInvalid => 'Check the card number.';

  @override
  String get coErrOutOfStock =>
      'A product in your cart is no longer in stock. Check your cart.';

  @override
  String get coErrPriceChanged =>
      'The total changed. Check it and place the order again.';

  @override
  String get coErrWindowClosed =>
      'That delivery time has closed. Choose another one.';

  @override
  String get coErrVisitUnavailable =>
      'Your visit changed. Choose a delivery time instead.';

  @override
  String get coErrCartEmpty => 'Your cart is empty.';

  @override
  String get coErrShopClosed => 'The shop is closed for now.';

  @override
  String get spPlacedT => 'Order placed';

  @override
  String spPlacedB(Object when) {
    return 'It arrives $when. We let you know when it is on its way.';
  }

  @override
  String spPlacedBVisit(Object when, Object time) {
    return 'Your team brings it to your visit on $when at $time.';
  }

  @override
  String get spPayCashDue => 'Cash on delivery';

  @override
  String get spPayCardDue => 'Card on delivery';

  @override
  String get spTrackOrder => 'Track order';

  @override
  String get spKeepShopping => 'Keep shopping';

  @override
  String get spMyOrders => 'My orders';

  @override
  String get spMyOrdersB => 'Your Cleany Shop orders.';

  @override
  String get spOrdersNoneT => 'No orders yet';

  @override
  String get spOrdersNoneB => 'Your Cleany Shop orders appear here.';

  @override
  String get spOrderNone => 'This order is not in your account';

  @override
  String spDeliveredOn(Object when) {
    return 'Delivered $when';
  }

  @override
  String spCancelledOn(Object when) {
    return 'Cancelled $when';
  }

  @override
  String get spStPlaced => 'Order placed';

  @override
  String get spStUpdated => 'Order updated';

  @override
  String get spStConfirmed => 'Order confirmed';

  @override
  String get spStPacked => 'Packed';

  @override
  String get spStOutForDelivery => 'Out for delivery';

  @override
  String get spStDelivered => 'Delivered';

  @override
  String get spStCancelled => 'Cancelled';

  @override
  String get spStWithTeam => 'With your Cleany team';

  @override
  String get spStDeliveredVisit => 'Delivered at your visit';

  @override
  String get spOnWay => 'On its way';

  @override
  String spOrderRef(Object ref) {
    return 'Order $ref';
  }

  @override
  String spEta(Object when) {
    return 'Arriving $when';
  }

  @override
  String spEtaB(Object where) {
    return 'Delivered to $where';
  }

  @override
  String spEtaVisit(Object when, Object time) {
    return 'With your visit $when at $time';
  }

  @override
  String spEtaVisitB(Object where) {
    return 'Your Cleany team brings it to $where';
  }

  @override
  String get spEtaLate => 'Running late: on its way as soon as possible';

  @override
  String spEtaDelivered(Object when) {
    return 'Delivered $when';
  }

  @override
  String get spEtaCancelled => 'This order was cancelled';

  @override
  String get spTlPaid => 'paid online';

  @override
  String get spTlDue => 'pay on delivery';

  @override
  String get spTlPackedSoon => 'At the Cleany warehouse';

  @override
  String spTlOutWhen(Object when) {
    return 'The driver sets off $when';
  }

  @override
  String get spTlRunningLate => 'Running late';

  @override
  String spTlWithTeam(Object when) {
    return 'Your team picks it up for the visit $when';
  }

  @override
  String spTlAtVisit(Object when) {
    return '$when';
  }

  @override
  String spMovedNote(Object ref, Object when) {
    return 'Your visit $ref was cancelled, so your order now arrives $when.';
  }

  @override
  String get spPaidOnline => 'Paid online';

  @override
  String get spPaidCash => 'Paid in cash on delivery';

  @override
  String get spPaidCard => 'Paid by card on delivery';

  @override
  String get spPayVoid => 'Nothing to pay';

  @override
  String spRefunded(Object v) {
    return '$v refunded to your card';
  }

  @override
  String get spCancel => 'Cancel order';

  @override
  String get spCancelT => 'Cancel this order?';

  @override
  String get spCancelB =>
      'Your order is not packed yet, so you can cancel it at no cost.';

  @override
  String spCancelBRefund(Object v) {
    return 'Your order is not packed yet. We refund $v to your card.';
  }

  @override
  String get spCancelYes => 'Cancel order';

  @override
  String get spCancelNo => 'Keep my order';

  @override
  String get spCancelledToast => 'Order cancelled';

  @override
  String get spBuyAgain => 'Buy again';

  @override
  String spAgainDone(Object n) {
    return '$n added to your cart';
  }

  @override
  String get spHelp => 'Help with this order';

  @override
  String get spReceipt => 'Receipt';

  @override
  String get spRPlaced => 'Placed';

  @override
  String get spRPayment => 'Payment';

  @override
  String get spRStatus => 'Status';

  @override
  String get spRNo => 'Receipt no.';

  @override
  String get spRTo => 'Address';

  @override
  String get spRPayPaid => 'Paid';

  @override
  String get spRPayDue => 'Due on delivery';

  @override
  String get spRPayCollected => 'Paid on delivery';

  @override
  String get spRPayRefunded => 'Refunded';

  @override
  String get spRPayVoid => 'Cancelled';

  @override
  String get spFreshT => 'Keep it fresh between visits';

  @override
  String get spFreshB => 'The products our team uses, delivered to your door.';

  @override
  String get spFreshGo => 'Shop essentials';

  @override
  String get gateTShop => 'Sign in to place your order';

  @override
  String get gateShop1 => 'Your cart is kept';

  @override
  String get gateShop2 => 'Delivery to your saved addresses';

  @override
  String get nfShop => 'Shop';

  @override
  String get nShopPlacedT => 'Order placed';

  @override
  String nShopPlacedB(Object ref, Object when) {
    return '$ref arrives $when.';
  }

  @override
  String nShopPlacedBVisit(Object ref, Object when) {
    return '$ref comes with your visit $when.';
  }

  @override
  String get nShopPackedT => 'Your order is packed';

  @override
  String nShopPackedB(Object ref, Object when) {
    return '$ref is ready. It arrives $when.';
  }

  @override
  String nShopPackedBVisit(Object ref, Object when) {
    return '$ref is ready for your team to bring $when.';
  }

  @override
  String get nShopOutT => 'Your order is on its way';

  @override
  String get nShopOutTVisit => 'Your team has your order';

  @override
  String nShopOutB(Object when) {
    return 'Arriving $when.';
  }

  @override
  String nShopOutBVisit(Object ref) {
    return 'They bring $ref to your visit.';
  }

  @override
  String get nShopDeliveredT => 'Your order was delivered';

  @override
  String nShopDeliveredB(Object ref) {
    return '$ref was delivered. Enjoy your fresh home.';
  }

  @override
  String get nShopCancelledT => 'Order cancelled';

  @override
  String nShopCancelledB(Object ref) {
    return '$ref is cancelled.';
  }

  @override
  String nShopRefundNote(Object amount) {
    return '$amount goes back to your card.';
  }

  @override
  String get nShopMovedT => 'Your delivery moved';

  @override
  String nShopMovedB(Object ref, Object when) {
    return 'Your visit was cancelled, so $ref now arrives $when.';
  }

  @override
  String get dcShop => 'Cleany Shop';

  @override
  String get dcShopOn => 'Shop tab';

  @override
  String get dcShopBanner => 'Home banner';

  @override
  String get dcShopFee => 'Delivery fee';

  @override
  String get dcShopFree => 'Free from';

  @override
  String get dcShopOrder => 'Latest order';

  @override
  String get dcShopNone => 'No orders yet. Place one in the app.';

  @override
  String get dcShopTo => 'Move to';

  @override
  String get dcShopPacked => 'Packed';

  @override
  String get dcShopOut => 'Out';

  @override
  String get dcShopDelivered => 'Delivered';

  @override
  String get dcShopJump => 'Jump to the delivery time';

  @override
  String get dcShopStock => 'Stock';

  @override
  String get dcShopMarkOut => 'Mark out of stock';

  @override
  String get dcShopRestock => 'Back in stock';

  @override
  String get dcShopDone => 'Order moved on';

  @override
  String stLongAssigned(Object names, Object time) {
    return '$names will arrive at $time.';
  }

  @override
  String stLongAssignedTeam(Object time) {
    return 'Your team arrives at $time.';
  }

  @override
  String get coFeatured => 'Featured company';

  @override
  String get coNotListed =>
      'This company is not taking bookings on Cleany right now.';

  @override
  String get pwRulesHint =>
      '8 to 72 characters, with an upper and a lower case letter, a number and a symbol.';

  @override
  String get delNowB =>
      'Your account is deleted straight away: you\'re signed out on every device and can\'t sign in with it again.';

  @override
  String get delNowConfirm => 'I understand this can\'t be undone.';

  @override
  String get delNowPasswordHint => 'Enter your password to confirm.';

  @override
  String get delReasonLabel => 'Why are you leaving? (optional)';

  @override
  String get deleteNow => 'Delete my account';

  @override
  String get accountDeleted => 'Your account has been deleted';

  @override
  String get changeEmailT => 'Change your email';

  @override
  String get changePhoneT => 'Change your mobile number';

  @override
  String get newEmail => 'New email';

  @override
  String get newMobile => 'New mobile number';

  @override
  String codeSentToDest(String dest) {
    return 'Enter the 6-digit code we sent to $dest.';
  }

  @override
  String get emailUpdated => 'Email updated';

  @override
  String get phoneUpdated => 'Mobile number updated';

  @override
  String get contactChangeHint => 'We\'ll send a code to confirm the new one.';

  @override
  String lastSeenOn(String date) {
    return 'Last seen $date';
  }

  @override
  String get devicesNote =>
      'Changing your password signs out your other devices.';

  @override
  String get npApiEmpty =>
      'There\'s nothing to switch off right now. Messages about your bookings and account always reach you.';

  @override
  String get feedbackT => 'Send feedback';

  @override
  String get feedbackSub => 'Tell us what works and what doesn\'t.';

  @override
  String get fbIssue => 'Report an issue';

  @override
  String get fbImprovement => 'Suggest an improvement';

  @override
  String get fbGeneral => 'General feedback';

  @override
  String get fbPh => 'What would you like to tell us?';

  @override
  String get fbTooShort => 'Write at least 10 characters.';

  @override
  String get fbSend => 'Send';

  @override
  String get fbThanks => 'Thanks, we\'ve got your feedback';

  @override
  String get faqEmptyT => 'No questions yet';

  @override
  String get faqEmptyB =>
      'Our team is still writing the answers. Contact us and we\'ll help you directly.';

  @override
  String get contactTips => 'For a faster reply';

  @override
  String get legalAcceptT => 'Please review our updated terms';

  @override
  String get legalAcceptB => 'Accept the documents below to keep using Cleany.';

  @override
  String get legalAccept => 'I accept';

  @override
  String get legalRead => 'Read';

  @override
  String get reqUnavailableT => 'Requests aren\'t available yet';

  @override
  String get reqUnavailableB =>
      'For now, write to us by email or send us feedback and we\'ll take it from there.';

  @override
  String get rateUnavailableT => 'Ratings aren\'t available yet';

  @override
  String get rateUnavailableB =>
      'Thanks for wanting to tell us. You can send us feedback in the meantime.';

  @override
  String get updateT => 'A new version of Cleany';

  @override
  String get updateRequiredT => 'Please update Cleany';

  @override
  String get updateRequiredB =>
      'This version of the app is no longer supported. Update it to keep booking.';

  @override
  String get updateAvailableB =>
      'A newer version is ready, with the latest improvements.';

  @override
  String get updateNow => 'Update now';

  @override
  String get updateEyebrow => 'New version';

  @override
  String get updateLater => 'Later';

  @override
  String get updateFreeNote => 'Free from your app store';

  @override
  String get updateBenefitBooking => 'A smoother way to book';

  @override
  String get updateBenefitSpeed => 'Faster and more reliable';

  @override
  String get updateBenefitSecurity => 'The latest security fixes';

  @override
  String get chooseLocationT => 'Choose your location';

  @override
  String get chooseLocationEmptyB =>
      'Add your address so we can show the services and times available in your area.';

  @override
  String get showAllAddresses => 'Show all my addresses';

  @override
  String get addNewAddress => 'Add new address';

  @override
  String get addrSetDefault => 'Set as default';

  @override
  String get addrMenuEdit => 'Edit';

  @override
  String get addrMenuDelete => 'Delete';

  @override
  String get addrMore => 'More options';

  @override
  String get ctaUrl => 'Read more';

  @override
  String get tkConversation => 'Messages';

  @override
  String get tkFromCleany => 'Cleany';

  @override
  String get tkFromYou => 'You';

  @override
  String get tkNoMessages =>
      'No replies yet. Cleany\'s team will write to you here.';

  @override
  String get tkReplyPh => 'Write to Cleany\'s team';

  @override
  String get tkReplySend => 'Send';

  @override
  String get tkReplyReopens => 'Writing again opens this request again.';

  @override
  String get tkNewReply => 'New reply';

  @override
  String get errPasswordSame =>
      'Choose a new password different from your current one.';

  @override
  String get phoneAdd => 'Add your mobile number';

  @override
  String get phoneAddHint => 'We\'ll text you a 6-digit code to verify it.';

  @override
  String get contactLockedHint =>
      'Verified. It can\'t be changed in the app; contact support if it needs to change.';

  @override
  String get phoneUseOther => 'Use a different number';

  @override
  String get mapSearchT => 'Find your address';

  @override
  String get mapSearchPh => 'Search a building, street or area';

  @override
  String get mapDragHint =>
      'Search, or move the map until the pin is on your door.';

  @override
  String get mapFinding => 'Finding the address…';

  @override
  String get mapNoResults => 'No places found in Qatar';

  @override
  String get mapMyLocation => 'My location';

  @override
  String get mapLocationOff => 'Turn on location access to use where you are.';

  @override
  String get mapOutside =>
      'We don\'t serve this spot yet. Move the pin to an address in an area we cover.';

  @override
  String get mapPinNeeded => 'Place the pin on your address on the map.';

  @override
  String get locOffT => 'Location is off';

  @override
  String get locOffMsg =>
      'Turn on location services so the map can open where you are.';

  @override
  String get locBlockedT => 'Allow location access';

  @override
  String get locBlockedMsg =>
      'Location access for Cleany is turned off. Allow it in Settings so the map can open where you are and place your address correctly.';

  @override
  String get openSettings => 'Open Settings';

  @override
  String get notNow => 'Not now';

  @override
  String get addrMakeDefault => 'Default address';

  @override
  String get addrMakeDefaultSub => 'Use this address first when you book.';

  @override
  String get addrIsDefault =>
      'This is your default. Make another address the default to change it.';

  @override
  String get emailAddHint =>
      'Your mobile is verified. Now we\'ll email you a 6-digit code to verify your email.';

  @override
  String get emailUseOther => 'Use a different email';

  @override
  String get emailAfterMobileHint =>
      'We\'ll email you a code to verify it after your mobile.';

  @override
  String get emailAdd => 'Add your email';

  @override
  String get emailAddProfileHint =>
      'We\'ll email you a 6-digit code to verify it.';

  @override
  String get spBestSeller => 'Best Seller';

  @override
  String get spLess => 'One less';

  @override
  String get spMore => 'One more';

  @override
  String get spInCartNow => 'In your cart';

  @override
  String spViewCart(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'View cart · $n items',
      one: 'View cart · 1 item',
    );
    return '$_temp0';
  }

  @override
  String get removeAddressT => 'Remove this address?';

  @override
  String get removeAddressB =>
      'It won\'t be offered when you book. Bookings already made keep their address.';

  @override
  String get multiCtaBNoMax => 'One team, one time and one total.';

  @override
  String get gtkMultiBNoMax =>
      'Book several Cleany services together: one team, one time and one total.';

  @override
  String get gtkSuppliesBNoRate =>
      'Use your own, or ask the team to bring products and equipment. The price shows in your estimate.';

  @override
  String get gtkCancelBNoHours => 'Reschedule from Bookings before the start.';

  @override
  String get gtkPartnerCancelBNoHours =>
      'Reschedule from Bookings before the start. Cancellation is by request; your booking shows any fee before you send it.';

  @override
  String get coChangesCleanyNoHours =>
      'Reschedule from Bookings before the start.';

  @override
  String get coChangesPartnerNoHours =>
      'Reschedule from Bookings before the start. To cancel, send a request; your booking shows any fee before you send it.';

  @override
  String get reschedLateNoHours =>
      'It\'s too close to the start to change it here. Customer care can help.';

  @override
  String policyPartnerFreeNoPct(Object company, Object when) {
    return 'To cancel, send $company a request. Accepted before $when: no fee. After that, a fee may apply.';
  }

  @override
  String crFeeAmount(Object company, Object fee) {
    return 'If $company accepts, a fee of $fee applies.';
  }

  @override
  String get vatLabel => 'VAT';

  @override
  String dayStartsAt(Object time) {
    return 'Visits start at $time on this day.';
  }

  @override
  String get errCodeExpired =>
      'That code has expired. Tap Resend code for a new one.';

  @override
  String get emailNotVerified => 'Not verified';

  @override
  String get emailVerifyHint =>
      'We sent a code to this email. Enter it to confirm your email, or send a new one.';

  @override
  String get emailEnterCode => 'Enter code';

  @override
  String get emailSendAgain => 'Send email again';

  @override
  String emailSentAgain(String email) {
    return 'We\'ve sent a new code to $email.';
  }

  @override
  String get confirmEmailT => 'Confirm your email';

  @override
  String get emailConfirmed => 'Email confirmed';

  @override
  String emailResendWait(int s) {
    return 'We\'ve just sent it. You can send it again in $s seconds.';
  }

  @override
  String get bfNoTeam => 'No team free then';

  @override
  String get maintenanceT => 'Cleany is under maintenance';

  @override
  String bfFreqWish(String f) {
    return '$f: the company will confirm';
  }

  @override
  String bfFreqWishNote(String company) {
    return 'This books one visit. $company will contact you to arrange the repeat visits.';
  }

  @override
  String bfUploading(int n, int total, int pct) {
    return 'Sending photos: $n of $total · $pct%';
  }

  @override
  String bfUploadFailed(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n files',
      one: '1 file',
    );
    return 'Your request was sent, but $_temp0 couldn\'t be uploaded.';
  }

  @override
  String bfImageBig(int mb) {
    return 'A photo can be up to $mb MB.';
  }

  @override
  String bfFilesBig(int mb) {
    return 'Photos together can be up to $mb MB.';
  }

  @override
  String get quoteIssue => 'Issue found';

  @override
  String get quoteWork => 'Work to do';

  @override
  String get quoteMaterials => 'Materials';

  @override
  String get quoteParts => 'Parts';

  @override
  String get quoteLabour => 'Labour';

  @override
  String get quoteTakes => 'Time needed';

  @override
  String daysN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get quoteExpiredT => 'Quotation expired';

  @override
  String quoteExpiredB(String company) {
    return 'It can\'t be accepted any more. $company can send you a new one.';
  }

  @override
  String get priceBreakdown => 'Price breakdown';

  @override
  String get kvSubtotal => 'Subtotal';

  @override
  String get kvDiscount => 'Discount';

  @override
  String payCollectedOf(String v, String total) {
    return 'Collected $v of $total';
  }

  @override
  String dueOutstandingB(String v) {
    return '$v is still owed for this visit. Pay it to the team or contact the company.';
  }

  @override
  String dueLateFeeB(String v) {
    return 'A late cancellation fee of $v is owed.';
  }

  @override
  String dueBy(String date) {
    return 'Due by $date';
  }

  @override
  String get inspectionT => 'Site inspection';

  @override
  String get finishPhotosT => 'Photos of the finished work';

  @override
  String get videoLabel => 'Video';

  @override
  String cancelYourReason(String r) {
    return 'Your reason: $r';
  }

  @override
  String cancelCompanyNote(String company, String note) {
    return '$company\'s note: $note';
  }

  @override
  String cancelReasonLine(String r) {
    return 'Reason: $r';
  }

  @override
  String rateUntil(String date) {
    return 'You can rate this visit until $date.';
  }

  @override
  String get stVisitApproval => 'Site visit to approve';

  @override
  String get stVisitApproved => 'Site visit approved';

  @override
  String get stVisitScheduled => 'Site visit booked';

  @override
  String get stInspected => 'Inspected';

  @override
  String stLongVisitApproval(String company) {
    return '$company offers a site visit. Approve it to go on.';
  }

  @override
  String stLongVisitApproved(String company) {
    return '$company will book the site visit and tell you when.';
  }

  @override
  String stLongVisitScheduled(String company) {
    return '$company booked a site visit to see the work and prepare your quotation.';
  }

  @override
  String stLongInspected(String company) {
    return 'The technician inspected the work. $company is preparing your quotation.';
  }

  @override
  String get tlVisitBooked => 'Site visit booked';

  @override
  String get tlInspected => 'Inspection done';

  @override
  String get tlInspection => 'Inspection';

  @override
  String tlNowVisit(String company) {
    return '$company will book a site visit';
  }

  @override
  String tlNowInspected(String company) {
    return '$company is preparing your quotation';
  }

  @override
  String get siteVisitT => 'Site visit';

  @override
  String siteVisitTech(String name) {
    return 'Technician: $name';
  }

  @override
  String bfNotesTooLong(int n) {
    return 'Your instructions and access notes together can be up to $n characters. Please shorten them.';
  }

  @override
  String get upErrTooMany =>
      'This request already has as many files as it can take.';

  @override
  String get upErrPhotoBig => 'This photo is too large.';

  @override
  String get upErrVideoBig => 'This video is too large.';

  @override
  String get upErrTotalBig => 'The files together are too large.';

  @override
  String get upErrType =>
      'This kind of file can\'t be sent. Use a JPG, PNG or WebP photo.';

  @override
  String get upErrClosed => 'Files can\'t be added once the work has started.';

  @override
  String get upErrFailed =>
      'It couldn\'t be sent. Check your connection and try again.';

  @override
  String upFailedT(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n files weren\'t sent',
      one: '1 file wasn\'t sent',
    );
    return '$_temp0';
  }

  @override
  String get upRetry => 'Send again';

  @override
  String get upSent => 'Files sent';

  @override
  String get photoUnreadable =>
      'This photo\'s format can\'t be read. Choose another photo.';

  @override
  String mbN(String n) {
    return '$n MB';
  }

  @override
  String get addrAccessNotes => 'Access notes';

  @override
  String get addrAccessNotesHint =>
      'Shown to the team on every visit to this address.';

  @override
  String get bfTeamBringsIt => 'The team brings it';

  @override
  String get bfTeamBringsThem => 'The team brings them';

  @override
  String get mediaAddT => 'Add a photo';

  @override
  String get mediaCamera => 'Camera';

  @override
  String get mediaGallery => 'Gallery';

  @override
  String get mediaVideo => 'Video';

  @override
  String mediaCount(int n, int max) {
    return '$n of $max';
  }

  @override
  String mediaMaxReached(int max) {
    return 'Up to $max: only the first ones were added.';
  }

  @override
  String spDriverOnWay(Object name) {
    return '$name is on the way';
  }

  @override
  String spDriverNamed(String name) {
    return 'Driver: $name';
  }

  @override
  String spDriverEta(Object name, Object min) {
    return '$name is on the way · about $min min';
  }

  @override
  String spEtaByDriver(Object name, Object where) {
    return 'Delivered by $name to $where';
  }

  @override
  String get spDeliveryPhotos => 'Delivery photos';

  @override
  String spPayDue(Object v) {
    return 'Payment due $v';
  }

  @override
  String spPayDueCash(Object v) {
    return 'Payment due $v in cash';
  }

  @override
  String spCancelReason(Object reason) {
    return 'Reason: $reason';
  }

  @override
  String get spCancelledByYou => 'Cancelled by you';

  @override
  String get spCancelledByCleany => 'Cancelled by Cleany';

  @override
  String crAcceptedNoTime(Object company) {
    return '$company accepted your request.';
  }

  @override
  String reschedCancelPending(Object company) {
    return 'You can reschedule once $company answers your cancellation request.';
  }

  @override
  String get reschedClosed =>
      'This booking can\'t be rescheduled at this stage. Customer care can help.';

  @override
  String get spEAlreadyCancelled => 'This order is already cancelled.';

  @override
  String get spECardOff =>
      'Card payment isn\'t available right now. Please pay in cash.';

  @override
  String get payShopOrder => 'Cleany Shop order';

  @override
  String rcptPaidParts(Object n) {
    return 'Paid in $n parts';
  }

  @override
  String gatePay(Object methods) {
    return 'Pay: $methods';
  }

  @override
  String get noneAvailableNoDays => 'No free times found';

  @override
  String spMovedNoteFree(Object ref, Object when) {
    return 'Your visit $ref was cancelled, so your order now arrives $when, still with free delivery.';
  }

  @override
  String get msListT => 'Shops';

  @override
  String get msListSub => 'Cleaning and home supplies from shops you trust.';

  @override
  String get msSearchPh => 'Search shops and products';

  @override
  String msSearchIn(Object shop) {
    return 'Search in $shop';
  }

  @override
  String get msAll => 'All';

  @override
  String get msFeatured => 'Featured';

  @override
  String get msAllShops => 'All stores';

  @override
  String msShopsN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n shops',
      one: '1 shop',
    );
    return '$_temp0';
  }

  @override
  String msEta(int min, int max) {
    return '$min–$max min';
  }

  @override
  String get msFreeDelivery => 'Free delivery';

  @override
  String msFee(Object fee) {
    return 'Delivery $fee';
  }

  @override
  String msFreeOver(Object amount) {
    return 'Free delivery over $amount';
  }

  @override
  String msMinOrder(Object amount) {
    return 'Min. order $amount';
  }

  @override
  String msOpensAt(Object time) {
    return 'Opens $time';
  }

  @override
  String get msClosed => 'Closed';

  @override
  String msClosedNote(Object shop, Object time) {
    return '$shop is closed now. You can browse and fill your basket; ordering opens at $time.';
  }

  @override
  String msClosedNoteNoTime(Object shop) {
    return '$shop is closed now. You can browse and fill your basket.';
  }

  @override
  String get msEmptyT => 'No shops yet';

  @override
  String get msEmptyB => 'Shops will show here as they join Cleany.';

  @override
  String get msNoMatchT => 'No shops match';

  @override
  String get msNoMatchB => 'Try another filter.';

  @override
  String get msNewBasketT => 'Start a new basket?';

  @override
  String msNewBasketB(Object shop) {
    return 'Your basket has items from $shop. Adding this item will clear it.';
  }

  @override
  String msNewBasketReorderB(Object shop) {
    return 'Your basket has items from $shop. Ordering this again will clear it.';
  }

  @override
  String get msOneShopNote => 'A basket holds items from one shop at a time.';

  @override
  String get msClearAdd => 'Clear basket and add';

  @override
  String get msClearReorder => 'Clear basket and reorder';

  @override
  String get msKeep => 'Keep my basket';

  @override
  String get msAnotherShop => 'another shop';

  @override
  String get msViewBasket => 'View basket';

  @override
  String msAddMore(Object amount) {
    return 'Add $amount more to order';
  }

  @override
  String msFromShop(Object shop) {
    return 'From $shop';
  }

  @override
  String msItemsN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String get msSearchT => 'Search';

  @override
  String get msRecent => 'Recent searches';

  @override
  String get msClearRecent => 'Clear';

  @override
  String get msShops => 'Shops';

  @override
  String get msProducts => 'Products';

  @override
  String msNoResultsT(Object q) {
    return 'No results for “$q”';
  }

  @override
  String get msNoResultsB => 'Check the spelling, or try one of these:';

  @override
  String get msTypeMore => 'Type at least 2 letters.';

  @override
  String msOffPct(int n) {
    return '−$n%';
  }

  @override
  String get msCartOther => 'Your basket has items from another shop.';

  @override
  String msEMinOrder(Object amount) {
    return 'This shop’s minimum order is $amount.';
  }

  @override
  String msBasketFrom(Object shop) {
    return 'Your basket from $shop';
  }

  @override
  String get msPromo => 'Offer';

  @override
  String msOpenShop(Object shop) {
    return 'Open $shop';
  }

  @override
  String get msDeliverTo => 'Deliver to';

  @override
  String get msSetAddress => 'Set your address';

  @override
  String get msSearchAllPh => 'Search detergents, brands, stores…';

  @override
  String get msBigBrands => 'Big brands near you';

  @override
  String get msFilterOffers => 'Offers';

  @override
  String get msFilterFast => 'Under 30 mins';

  @override
  String msOpenNow(int n) {
    return '$n open now';
  }

  @override
  String msBranchKm(Object branch, Object km) {
    return '$branch branch · $km km';
  }

  @override
  String msBranchOnly(Object branch) {
    return '$branch branch';
  }

  @override
  String msServing(Object branch) {
    return '$branch branch · serving your area';
  }

  @override
  String msOpensTomorrowAt(Object time) {
    return 'Opens tomorrow at $time';
  }

  @override
  String msOpensAtTime(Object time) {
    return 'Opens at $time';
  }

  @override
  String get msDeliveryTime => 'Delivery time';

  @override
  String get msDeliveryFeeT => 'Delivery fee';

  @override
  String get msMinOrderT => 'Min. order';

  @override
  String get msFree => 'Free';

  @override
  String get msNone => 'None';

  @override
  String get msShopByCats => 'Shop by categories';

  @override
  String get msBestNear => 'Best sellers near you';

  @override
  String get msSortBy => 'Sort by';

  @override
  String get msSortRecommended => 'Featured';

  @override
  String get msSortPriceAsc => 'Price: low to high';

  @override
  String get msSortPriceDesc => 'Price: high to low';

  @override
  String get msSortName => 'Name: A–Z';

  @override
  String get msSortBestSellers => 'Best sellers';

  @override
  String get msSortNewest => 'Newest';

  @override
  String get msBestSellerTag => 'Best seller';

  @override
  String get msViewCart => 'View cart';

  @override
  String get msCartT => 'Cart';

  @override
  String get msPaySummary => 'Payment summary';

  @override
  String get msCartTotal => 'Cart total';

  @override
  String get msDiscount => 'Discount';

  @override
  String get msTotalAmount => 'Total amount';

  @override
  String get msCheckoutBtn => 'Checkout';

  @override
  String get msFeeHelp => 'About the delivery fee';

  @override
  String get msReadFees => 'Read about fees';

  @override
  String get msGotIt => 'Got it';

  @override
  String msDeliverToKind(Object kind) {
    return 'Deliver to · $kind';
  }

  @override
  String get msChange => 'Change';

  @override
  String get msDelivery => 'Delivery';

  @override
  String msArriving(int min, int max) {
    return 'Arriving in $min–$max mins';
  }

  @override
  String get msPayWith => 'Pay with';

  @override
  String get msCash => 'Cash';

  @override
  String get msCashSub => 'Pay the rider on delivery';

  @override
  String get msPlaceOrder => 'Place order';

  @override
  String get msSearchingAll => 'Searching all stores';

  @override
  String msSearchingIn(Object name) {
    return 'Searching only in $name';
  }

  @override
  String get msStoreH => 'Store';

  @override
  String msItemsFrom(Object store) {
    return 'Items from $store';
  }

  @override
  String get msOtherMarts => 'Other marts near you';

  @override
  String msFoundIn(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Found in $n stores near you',
      one: 'Found in 1 store near you',
    );
    return '$_temp0';
  }

  @override
  String get msViewStore => 'View store';

  @override
  String msBranchT(Object branch) {
    return 'Switch to the $branch branch?';
  }

  @override
  String msBranchB(Object store, Object old, Object branch) {
    return '$store $old doesn\'t deliver to this address. Your cart will be cleared and you\'ll shop from the $branch branch.';
  }

  @override
  String get msBranchGoneT => 'Change the delivery address?';

  @override
  String msBranchGoneB(Object store) {
    return '$store doesn\'t deliver to this address. Your cart will be cleared.';
  }

  @override
  String get msBranchYes => 'Clear cart and switch';

  @override
  String get msBranchNo => 'Keep current address';

  @override
  String get msAddressT => 'Delivery address';

  @override
  String get msAddAddress => 'Add a new address';

  @override
  String get msCartEmptyB => 'Add items from a store to see them here.';

  @override
  String get msBrowseStores => 'Browse stores';

  @override
  String get trkHeadingStore => 'Heading to store';

  @override
  String get trkHeadingYou => 'Heading to you';

  @override
  String trkArrivesIn(int n) {
    return 'Arrives in $n min';
  }

  @override
  String get trkAccepted => 'Order accepted';

  @override
  String get trkPacking => 'Packing your order';

  @override
  String get trkPickedUp => 'Picked up';

  @override
  String trkEta(Object range) {
    return 'Estimated arrival $range';
  }

  @override
  String trkEtaUpdated(Object range) {
    return 'Updated arrival $range';
  }

  @override
  String trkEtaOriginal(Object range) {
    return 'Originally $range';
  }

  @override
  String get trkStepAccepted => 'Accepted';

  @override
  String get trkStepPacking => 'Packing';

  @override
  String get trkStepOnWay => 'On the way';

  @override
  String get trkStepDelivered => 'Delivered';

  @override
  String get trkCall => 'Call';

  @override
  String trkCallName(Object name) {
    return 'Call $name';
  }

  @override
  String trkDeliverTo(Object label) {
    return 'Deliver to $label';
  }

  @override
  String trkMoreItems(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n more items',
      one: '1 more item',
    );
    return '$_temp0';
  }

  @override
  String get trkFewerItems => 'Show fewer';

  @override
  String get trkOrderSummary => 'Order summary';

  @override
  String get trkRecenter => 'Recenter the map';

  @override
  String get trkPaidCash => 'Cash on delivery';

  @override
  String get trkCourier => 'Your courier';

  @override
  String get msNotHere => 'Doesn\'t deliver to your address';

  @override
  String get msNowClosed =>
      'The store is closed now: ordering opens when it opens.';

  @override
  String get msNowNotHere => 'This store doesn\'t deliver to your address.';

  @override
  String get msNowNotOffered => 'This store doesn\'t deliver right away.';

  @override
  String get rtReturnItems => 'Return items';

  @override
  String get rtWhich => 'Which items?';

  @override
  String get rtWhy => 'What\'s wrong?';

  @override
  String get rtPhotos => 'Photos of the problem';

  @override
  String get rtPhotosNeeded => 'Add at least one photo.';

  @override
  String get rtNote => 'Anything to add? (optional)';

  @override
  String get rtSubmit => 'Send return request';

  @override
  String get rtSent => 'Return requested';

  @override
  String get rtMyReturns => 'My returns';

  @override
  String get rtNoneT => 'No returns';

  @override
  String get rtNoneB => 'Returns you ask for show here.';

  @override
  String get rtMoneyBack => 'Money back';

  @override
  String get rtMoneyCash => 'In cash, when the items are collected';

  @override
  String rtDeliveryBack(Object amount) {
    return 'Includes the delivery fee $amount';
  }

  @override
  String get rtShopDecision => 'The shop\'s answer';

  @override
  String get rtCleanyDecision => 'Cleany\'s decision';

  @override
  String get rtWithCleany => 'Cleany is reviewing it.';

  @override
  String get rtEscalate => 'Ask Cleany to review';

  @override
  String rtEscalateUntil(Object date) {
    return 'You can ask Cleany until $date.';
  }

  @override
  String get rtEscalateNote => 'Tell us why (optional)';

  @override
  String get rtEscalated => 'Sent to Cleany';

  @override
  String get rtCancel => 'Cancel return';

  @override
  String get rtCancelT => 'Cancel this return?';

  @override
  String get rtCancelB => 'The items stay with you and nothing is refunded.';

  @override
  String get rtKeep => 'Keep it';

  @override
  String get rtCancelled => 'Return cancelled';

  @override
  String rtCollector(Object name) {
    return 'Collected by $name';
  }

  @override
  String get rtUpdates => 'Updates';

  @override
  String rtUntil(Object date) {
    return 'Returns possible until $date';
  }

  @override
  String get rtPickItems => 'Choose at least one item.';

  @override
  String get rtPickReason => 'Choose a reason.';

  @override
  String rtReturnRef(Object ref) {
    return 'Return $ref';
  }

  @override
  String get srAboutOrder => 'Which order';

  @override
  String get srChooseOrder => 'Choose the order';

  @override
  String get srNoOrders => 'No Cleany Shop orders yet.';

  @override
  String get msSearchStoresPh => 'Search stores';

  @override
  String msClosesAt(Object time) {
    return 'Closes at $time';
  }

  @override
  String msOpenUntil(Object time) {
    return 'Open · until $time';
  }

  @override
  String get msOpenShort => 'Open';

  @override
  String msClosedOpens(Object when) {
    return 'Closed · opens $when';
  }

  @override
  String msClosedNowOpens(Object when) {
    return 'Closed now · opens $when';
  }
}
