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

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Cleany'**
  String get appTitle;

  /// No description provided for @notFoundGoHome.
  ///
  /// In en, this message translates to:
  /// **'Back to Home'**
  String get notFoundGoHome;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @errorForbidden.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have access to this.'**
  String get errorForbidden;

  /// No description provided for @errorHint.
  ///
  /// In en, this message translates to:
  /// **'Please try again in a moment.'**
  String get errorHint;

  /// No description provided for @errorNotFound.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find what you were looking for.'**
  String get errorNotFound;

  /// No description provided for @errorServer.
  ///
  /// In en, this message translates to:
  /// **'Our server is having trouble. Please try again shortly.'**
  String get errorServer;

  /// No description provided for @errorTooManyRequests.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please wait a moment and try again.'**
  String get errorTooManyRequests;

  /// No description provided for @errorUnauthorized.
  ///
  /// In en, this message translates to:
  /// **'Your session has ended. Please log in again.'**
  String get errorUnauthorized;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @loadMoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load more'**
  String get loadMoreFailed;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get loading;

  /// No description provided for @noInternet.
  ///
  /// In en, this message translates to:
  /// **'No internet connection'**
  String get noInternet;

  /// No description provided for @noInternetHint.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get noInternetHint;

  /// No description provided for @notFoundBody.
  ///
  /// In en, this message translates to:
  /// **'The link may be old or mistyped.'**
  String get notFoundBody;

  /// No description provided for @notFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Page not found'**
  String get notFoundTitle;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @requestTimedOut.
  ///
  /// In en, this message translates to:
  /// **'The request timed out. Please try again.'**
  String get requestTimedOut;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @somethingWentWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get somethingWentWrong;

  /// No description provided for @toastErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get toastErrorTitle;

  /// No description provided for @toastInfoTitle.
  ///
  /// In en, this message translates to:
  /// **'Good to know'**
  String get toastInfoTitle;

  /// No description provided for @toastSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get toastSuccessTitle;

  /// No description provided for @toastWarningTitle.
  ///
  /// In en, this message translates to:
  /// **'Heads up'**
  String get toastWarningTitle;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @now.
  ///
  /// In en, this message translates to:
  /// **'now'**
  String get now;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @tomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get tomorrow;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @earlier.
  ///
  /// In en, this message translates to:
  /// **'Earlier'**
  String get earlier;

  /// No description provided for @justNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get justNow;

  /// No description provided for @minAgo.
  ///
  /// In en, this message translates to:
  /// **'{n} min ago'**
  String minAgo(Object n);

  /// No description provided for @hAgo.
  ///
  /// In en, this message translates to:
  /// **'{n} h ago'**
  String hAgo(Object n);

  /// No description provided for @todayShort.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get todayShort;

  /// No description provided for @optional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get optional;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @details.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get details;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @visitNofM.
  ///
  /// In en, this message translates to:
  /// **'{n} of {total}'**
  String visitNofM(int n, int total);

  /// No description provided for @visitDeckSem.
  ///
  /// In en, this message translates to:
  /// **'Visit {n} of {total}, {title}, {date}'**
  String visitDeckSem(int n, int total, String title, String date);

  /// No description provided for @change.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get change;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get copied;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get saved;

  /// No description provided for @and.
  ///
  /// In en, this message translates to:
  /// **'and'**
  String get and;

  /// No description provided for @andJoin.
  ///
  /// In en, this message translates to:
  /// **' and '**
  String get andJoin;

  /// No description provided for @or.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get or;

  /// No description provided for @comma.
  ///
  /// In en, this message translates to:
  /// **','**
  String get comma;

  /// No description provided for @listSep.
  ///
  /// In en, this message translates to:
  /// **', '**
  String get listSep;

  /// No description provided for @andLast.
  ///
  /// In en, this message translates to:
  /// **' and '**
  String get andLast;

  /// No description provided for @yourTeam.
  ///
  /// In en, this message translates to:
  /// **'your team'**
  String get yourTeam;

  /// No description provided for @you.
  ///
  /// In en, this message translates to:
  /// **'you'**
  String get you;

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @status.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get status;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Cleaner spaces. Better living.'**
  String get tagline;

  /// No description provided for @terms.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get terms;

  /// No description provided for @privacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacy;

  /// No description provided for @notFound.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find this.'**
  String get notFound;

  /// No description provided for @hoursUnit.
  ///
  /// In en, this message translates to:
  /// **'hours'**
  String get hoursUnit;

  /// No description provided for @jobs.
  ///
  /// In en, this message translates to:
  /// **'jobs'**
  String get jobs;

  /// No description provided for @starsLabel.
  ///
  /// In en, this message translates to:
  /// **'{n} out of 5 stars'**
  String starsLabel(Object n);

  /// No description provided for @rateLabel.
  ///
  /// In en, this message translates to:
  /// **'Your rating'**
  String get rateLabel;

  /// No description provided for @otpDigit.
  ///
  /// In en, this message translates to:
  /// **'Digit {n}'**
  String otpDigit(Object n);

  /// No description provided for @decrease.
  ///
  /// In en, this message translates to:
  /// **'Decrease'**
  String get decrease;

  /// No description provided for @increase.
  ///
  /// In en, this message translates to:
  /// **'Increase'**
  String get increase;

  /// No description provided for @stepOf.
  ///
  /// In en, this message translates to:
  /// **'Step {n} of {total}'**
  String stepOf(Object n, Object total);

  /// No description provided for @stepN.
  ///
  /// In en, this message translates to:
  /// **'{n}/{total}'**
  String stepN(Object n, Object total);

  /// No description provided for @mainNav.
  ///
  /// In en, this message translates to:
  /// **'Main'**
  String get mainNav;

  /// No description provided for @tabHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get tabHome;

  /// No description provided for @tabBookings.
  ///
  /// In en, this message translates to:
  /// **'Bookings'**
  String get tabBookings;

  /// No description provided for @tabUpdates.
  ///
  /// In en, this message translates to:
  /// **'Updates'**
  String get tabUpdates;

  /// No description provided for @tabProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get tabProfile;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @signOutConfirmT.
  ///
  /// In en, this message translates to:
  /// **'Sign out?'**
  String get signOutConfirmT;

  /// No description provided for @signOutConfirmB.
  ///
  /// In en, this message translates to:
  /// **'You\'ll need your mobile number and password to sign in again.'**
  String get signOutConfirmB;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccount;

  /// No description provided for @signedInToast.
  ///
  /// In en, this message translates to:
  /// **'Signed in'**
  String get signedInToast;

  /// No description provided for @bookCleaning.
  ///
  /// In en, this message translates to:
  /// **'Book a cleaning'**
  String get bookCleaning;

  /// No description provided for @book.
  ///
  /// In en, this message translates to:
  /// **'Book'**
  String get book;

  /// No description provided for @bookNow.
  ///
  /// In en, this message translates to:
  /// **'Book now'**
  String get bookNow;

  /// No description provided for @bookAgain.
  ///
  /// In en, this message translates to:
  /// **'Book again'**
  String get bookAgain;

  /// No description provided for @rebook.
  ///
  /// In en, this message translates to:
  /// **'Rebook'**
  String get rebook;

  /// No description provided for @helpCenter.
  ///
  /// In en, this message translates to:
  /// **'Help centre'**
  String get helpCenter;

  /// No description provided for @markAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all read'**
  String get markAllRead;

  /// No description provided for @unread.
  ///
  /// In en, this message translates to:
  /// **'Unread'**
  String get unread;

  /// No description provided for @demoResetDone.
  ///
  /// In en, this message translates to:
  /// **'Demo data reset'**
  String get demoResetDone;

  /// No description provided for @resetDemo.
  ///
  /// In en, this message translates to:
  /// **'Reset demo'**
  String get resetDemo;

  /// No description provided for @goodMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get goodMorning;

  /// No description provided for @goodAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get goodAfternoon;

  /// No description provided for @goodEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get goodEvening;

  /// No description provided for @rateHr.
  ///
  /// In en, this message translates to:
  /// **'{v}/hr'**
  String rateHr(Object v);

  /// No description provided for @minHours.
  ///
  /// In en, this message translates to:
  /// **'Min. {n} hrs'**
  String minHours(int n);

  /// No description provided for @copyRef.
  ///
  /// In en, this message translates to:
  /// **'Copy booking reference'**
  String get copyRef;

  /// No description provided for @checklist.
  ///
  /// In en, this message translates to:
  /// **'Checklist'**
  String get checklist;

  /// No description provided for @paidOnline.
  ///
  /// In en, this message translates to:
  /// **'Paid online'**
  String get paidOnline;

  /// No description provided for @accessEntry.
  ///
  /// In en, this message translates to:
  /// **'Access and entry'**
  String get accessEntry;

  /// No description provided for @specialRequests.
  ///
  /// In en, this message translates to:
  /// **'Special requests'**
  String get specialRequests;

  /// No description provided for @reportProblem.
  ///
  /// In en, this message translates to:
  /// **'Report a problem'**
  String get reportProblem;

  /// No description provided for @reportIssue.
  ///
  /// In en, this message translates to:
  /// **'Report an issue'**
  String get reportIssue;

  /// No description provided for @friday.
  ///
  /// In en, this message translates to:
  /// **'Friday'**
  String get friday;

  /// No description provided for @plateZ.
  ///
  /// In en, this message translates to:
  /// **'Zone {v}'**
  String plateZ(Object v);

  /// No description provided for @plateS.
  ///
  /// In en, this message translates to:
  /// **'Street {v}'**
  String plateS(Object v);

  /// No description provided for @plateB.
  ///
  /// In en, this message translates to:
  /// **'Bldg {v}'**
  String plateB(Object v);

  /// No description provided for @plateLine.
  ///
  /// In en, this message translates to:
  /// **'Zone {z} · Street {s} · Bldg {b}'**
  String plateLine(Object z, Object s, Object b);

  /// No description provided for @unitShort.
  ///
  /// In en, this message translates to:
  /// **'Unit {u}'**
  String unitShort(Object u);

  /// No description provided for @floorShort.
  ///
  /// In en, this message translates to:
  /// **'Floor {f}'**
  String floorShort(Object f);

  /// No description provided for @addrHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get addrHome;

  /// No description provided for @addrWork.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get addrWork;

  /// No description provided for @addrOffice.
  ///
  /// In en, this message translates to:
  /// **'Office'**
  String get addrOffice;

  /// No description provided for @addrOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get addrOther;

  /// No description provided for @addAddress.
  ///
  /// In en, this message translates to:
  /// **'Add a new address'**
  String get addAddress;

  /// No description provided for @address.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get address;

  /// No description provided for @stPending.
  ///
  /// In en, this message translates to:
  /// **'Pending confirmation'**
  String get stPending;

  /// No description provided for @stConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get stConfirmed;

  /// No description provided for @stAssigned.
  ///
  /// In en, this message translates to:
  /// **'Assigned'**
  String get stAssigned;

  /// No description provided for @stInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get stInProgress;

  /// No description provided for @stCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get stCompleted;

  /// No description provided for @stCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get stCancelled;

  /// No description provided for @stUnable.
  ///
  /// In en, this message translates to:
  /// **'Unable to fulfil'**
  String get stUnable;

  /// No description provided for @stPendingDone.
  ///
  /// In en, this message translates to:
  /// **'Booking received'**
  String get stPendingDone;

  /// No description provided for @stConfirmedDone.
  ///
  /// In en, this message translates to:
  /// **'Confirmed by {company}'**
  String stConfirmedDone(Object company);

  /// No description provided for @stConfirmedNext.
  ///
  /// In en, this message translates to:
  /// **'Confirmation'**
  String get stConfirmedNext;

  /// No description provided for @stAssignedDone.
  ///
  /// In en, this message translates to:
  /// **'Team assigned'**
  String get stAssignedDone;

  /// No description provided for @stAssignedNext.
  ///
  /// In en, this message translates to:
  /// **'Team assignment'**
  String get stAssignedNext;

  /// No description provided for @stInProgressDone.
  ///
  /// In en, this message translates to:
  /// **'Cleaning started'**
  String get stInProgressDone;

  /// No description provided for @stInProgressNext.
  ///
  /// In en, this message translates to:
  /// **'Cleaning'**
  String get stInProgressNext;

  /// No description provided for @stCompletedDone.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get stCompletedDone;

  /// No description provided for @stCompletedNext.
  ///
  /// In en, this message translates to:
  /// **'Completion'**
  String get stCompletedNext;

  /// No description provided for @stDescPending.
  ///
  /// In en, this message translates to:
  /// **'Request sent to {company}'**
  String stDescPending(Object company);

  /// No description provided for @stDescConfirmed.
  ///
  /// In en, this message translates to:
  /// **'{company} checks the slot and confirms'**
  String stDescConfirmed(Object company);

  /// No description provided for @stDescAssigned.
  ///
  /// In en, this message translates to:
  /// **'A trained team is matched to your visit'**
  String get stDescAssigned;

  /// No description provided for @stDescInProgress.
  ///
  /// In en, this message translates to:
  /// **'Your team checks in and starts'**
  String get stDescInProgress;

  /// No description provided for @stDescCompleted.
  ///
  /// In en, this message translates to:
  /// **'Checklist submitted, receipt ready'**
  String get stDescCompleted;

  /// No description provided for @stLongPending.
  ///
  /// In en, this message translates to:
  /// **'We\'ve received your booking and will confirm it shortly.'**
  String get stLongPending;

  /// No description provided for @stLongConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Your booking is confirmed. We\'re assigning your team.'**
  String get stLongConfirmed;

  /// No description provided for @stLongInProgress.
  ///
  /// In en, this message translates to:
  /// **'Your cleaning is under way.'**
  String get stLongInProgress;

  /// No description provided for @stLongCompleted.
  ///
  /// In en, this message translates to:
  /// **'All done. Thank you for choosing Cleany.'**
  String get stLongCompleted;

  /// No description provided for @stLongCancelled.
  ///
  /// In en, this message translates to:
  /// **'This booking was cancelled.'**
  String get stLongCancelled;

  /// No description provided for @stLongUnable.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find a team for this time. There\'s nothing to pay.'**
  String get stLongUnable;

  /// No description provided for @payPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get payPaid;

  /// No description provided for @payDue.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get payDue;

  /// No description provided for @payCollected.
  ///
  /// In en, this message translates to:
  /// **'Collected'**
  String get payCollected;

  /// No description provided for @payOutstanding.
  ///
  /// In en, this message translates to:
  /// **'Outstanding'**
  String get payOutstanding;

  /// No description provided for @payRefundPending.
  ///
  /// In en, this message translates to:
  /// **'Refund in progress'**
  String get payRefundPending;

  /// No description provided for @payRefunded.
  ///
  /// In en, this message translates to:
  /// **'Refunded'**
  String get payRefunded;

  /// No description provided for @payPartiallyRefunded.
  ///
  /// In en, this message translates to:
  /// **'Partly refunded'**
  String get payPartiallyRefunded;

  /// No description provided for @payVoid.
  ///
  /// In en, this message translates to:
  /// **'No charge'**
  String get payVoid;

  /// No description provided for @errGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errGeneric;

  /// No description provided for @errName.
  ///
  /// In en, this message translates to:
  /// **'Enter your full name.'**
  String get errName;

  /// No description provided for @errPhone.
  ///
  /// In en, this message translates to:
  /// **'Enter an 8-digit Qatar mobile number.'**
  String get errPhone;

  /// No description provided for @errPhoneTaken.
  ///
  /// In en, this message translates to:
  /// **'This number already has an account. Sign in instead.'**
  String get errPhoneTaken;

  /// No description provided for @errEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get errEmail;

  /// No description provided for @errEmailTaken.
  ///
  /// In en, this message translates to:
  /// **'This email is already in use.'**
  String get errEmailTaken;

  /// No description provided for @errPassword.
  ///
  /// In en, this message translates to:
  /// **'Use 8–72 characters with an uppercase letter, a lowercase letter, a number and a symbol.'**
  String get errPassword;

  /// No description provided for @errPasswordEmpty.
  ///
  /// In en, this message translates to:
  /// **'Enter your password.'**
  String get errPasswordEmpty;

  /// No description provided for @errBadCredentials.
  ///
  /// In en, this message translates to:
  /// **'That number and password don\'t match. Check them and try again.'**
  String get errBadCredentials;

  /// No description provided for @errBadCode.
  ///
  /// In en, this message translates to:
  /// **'That code doesn\'t match. Check the SMS and try again.'**
  String get errBadCode;

  /// No description provided for @errTooMany.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Try again in {s} seconds.'**
  String errTooMany(Object s);

  /// No description provided for @errNoAccount.
  ///
  /// In en, this message translates to:
  /// **'There\'s no account with this number yet. Create one in a minute.'**
  String get errNoAccount;

  /// No description provided for @errValidation.
  ///
  /// In en, this message translates to:
  /// **'Check the highlighted fields.'**
  String get errValidation;

  /// No description provided for @errSignedOut.
  ///
  /// In en, this message translates to:
  /// **'Your session ended. Sign in again.'**
  String get errSignedOut;

  /// No description provided for @errArea.
  ///
  /// In en, this message translates to:
  /// **'Choose your area.'**
  String get errArea;

  /// No description provided for @errOutside.
  ///
  /// In en, this message translates to:
  /// **'Cleany doesn\'t serve this area yet.'**
  String get errOutside;

  /// No description provided for @mobilePh.
  ///
  /// In en, this message translates to:
  /// **'8-digit mobile number'**
  String get mobilePh;

  /// No description provided for @errZone.
  ///
  /// In en, this message translates to:
  /// **'Enter the zone.'**
  String get errZone;

  /// No description provided for @errTooLong.
  ///
  /// In en, this message translates to:
  /// **'Up to {n} characters.'**
  String errTooLong(Object n);

  /// No description provided for @errStreet.
  ///
  /// In en, this message translates to:
  /// **'Enter the street number.'**
  String get errStreet;

  /// No description provided for @errBuilding.
  ///
  /// In en, this message translates to:
  /// **'Enter the building number.'**
  String get errBuilding;

  /// No description provided for @errUnit.
  ///
  /// In en, this message translates to:
  /// **'Enter the unit or flat number.'**
  String get errUnit;

  /// No description provided for @errType.
  ///
  /// In en, this message translates to:
  /// **'Choose one.'**
  String get errType;

  /// No description provided for @errShort.
  ///
  /// In en, this message translates to:
  /// **'Add a few more words so we can help.'**
  String get errShort;

  /// No description provided for @errFixFields.
  ///
  /// In en, this message translates to:
  /// **'Please fix the highlighted fields.'**
  String get errFixFields;

  /// No description provided for @errPickAddress.
  ///
  /// In en, this message translates to:
  /// **'Choose an address for this visit.'**
  String get errPickAddress;

  /// No description provided for @errCannotCancel.
  ///
  /// In en, this message translates to:
  /// **'This booking can\'t be cancelled in the app any more. Contact support.'**
  String get errCannotCancel;

  /// No description provided for @errBadPassword.
  ///
  /// In en, this message translates to:
  /// **'Your current password is not correct.'**
  String get errBadPassword;

  /// No description provided for @errStaffLogin.
  ///
  /// In en, this message translates to:
  /// **'Employee ID or password is not correct.'**
  String get errStaffLogin;

  /// No description provided for @errNotVerified.
  ///
  /// In en, this message translates to:
  /// **'Verify your number to continue.'**
  String get errNotVerified;

  /// No description provided for @ob1E.
  ///
  /// In en, this message translates to:
  /// **'Choose'**
  String get ob1E;

  /// No description provided for @ob1T.
  ///
  /// In en, this message translates to:
  /// **'Your home deserves a reset.'**
  String get ob1T;

  /// No description provided for @ob1B.
  ///
  /// In en, this message translates to:
  /// **'Book professional cleaning in a minute, without endless calls and messages.'**
  String get ob1B;

  /// No description provided for @ob2E.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get ob2E;

  /// No description provided for @ob2T.
  ///
  /// In en, this message translates to:
  /// **'Pick a day, a time and the hours.'**
  String get ob2T;

  /// No description provided for @ob2B.
  ///
  /// In en, this message translates to:
  /// **'Book one or several services in one visit, and see the full price before you confirm.'**
  String get ob2B;

  /// No description provided for @ob3E.
  ///
  /// In en, this message translates to:
  /// **'Relax'**
  String get ob3E;

  /// No description provided for @ob3T.
  ///
  /// In en, this message translates to:
  /// **'Pay in cash. Track every visit.'**
  String get ob3T;

  /// No description provided for @ob3B.
  ///
  /// In en, this message translates to:
  /// **'Pay in cash when the job is done, with updates from booking to done.'**
  String get ob3B;

  /// No description provided for @continueGuest.
  ///
  /// In en, this message translates to:
  /// **'Continue as guest'**
  String get continueGuest;

  /// No description provided for @signInAs.
  ///
  /// In en, this message translates to:
  /// **'Sign in as'**
  String get signInAs;

  /// No description provided for @asCustomer.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get asCustomer;

  /// No description provided for @asTeam.
  ///
  /// In en, this message translates to:
  /// **'Team'**
  String get asTeam;

  /// No description provided for @teamSignInBtn.
  ///
  /// In en, this message translates to:
  /// **'Sign in to the team app'**
  String get teamSignInBtn;

  /// No description provided for @teamSignedIn.
  ///
  /// In en, this message translates to:
  /// **'Signed in to the team app'**
  String get teamSignedIn;

  /// No description provided for @agreePre.
  ///
  /// In en, this message translates to:
  /// **'By continuing you agree to the'**
  String get agreePre;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get welcomeBack;

  /// No description provided for @signInSub.
  ///
  /// In en, this message translates to:
  /// **'Sign in with your mobile number.'**
  String get signInSub;

  /// No description provided for @errBadCodeEmail.
  ///
  /// In en, this message translates to:
  /// **'That code doesn\'t match. Check your email and try again.'**
  String get errBadCodeEmail;

  /// No description provided for @newHere.
  ///
  /// In en, this message translates to:
  /// **'New to Cleany?'**
  String get newHere;

  /// No description provided for @mobile.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get mobile;

  /// No description provided for @mobileHint.
  ///
  /// In en, this message translates to:
  /// **'We\'ll text you a code to verify it.'**
  String get mobileHint;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @passwordHint.
  ///
  /// In en, this message translates to:
  /// **'8+ characters: upper and lower case, a number and a symbol.'**
  String get passwordHint;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPassword;

  /// No description provided for @signInCode.
  ///
  /// In en, this message translates to:
  /// **'Sign in with a one-time code'**
  String get signInCode;

  /// No description provided for @demoAccount.
  ///
  /// In en, this message translates to:
  /// **'Demo account'**
  String get demoAccount;

  /// No description provided for @fillIn.
  ///
  /// In en, this message translates to:
  /// **'Fill in'**
  String get fillIn;

  /// No description provided for @createAccountT.
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get createAccountT;

  /// No description provided for @createAccountSub.
  ///
  /// In en, this message translates to:
  /// **'It takes a minute. You can book straight after.'**
  String get createAccountSub;

  /// No description provided for @haveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get haveAccount;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullName;

  /// No description provided for @fullNamePh.
  ///
  /// In en, this message translates to:
  /// **'As you would like us to address you'**
  String get fullNamePh;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @welcomeToast.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Cleany'**
  String get welcomeToast;

  /// No description provided for @verifyT.
  ///
  /// In en, this message translates to:
  /// **'Verify your number'**
  String get verifyT;

  /// No description provided for @verifySub.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code we sent to {phone}.'**
  String verifySub(Object phone);

  /// No description provided for @verify.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get verify;

  /// No description provided for @resendIn.
  ///
  /// In en, this message translates to:
  /// **'Resend code in {s}'**
  String resendIn(Object s);

  /// No description provided for @resend.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get resend;

  /// No description provided for @codeResent.
  ///
  /// In en, this message translates to:
  /// **'New code sent'**
  String get codeResent;

  /// No description provided for @demoCode.
  ///
  /// In en, this message translates to:
  /// **'Demo code:'**
  String get demoCode;

  /// No description provided for @passwordUpdated.
  ///
  /// In en, this message translates to:
  /// **'Password updated'**
  String get passwordUpdated;

  /// No description provided for @resetT.
  ///
  /// In en, this message translates to:
  /// **'Reset your password'**
  String get resetT;

  /// No description provided for @resetSub.
  ///
  /// In en, this message translates to:
  /// **'Enter your mobile number and we\'ll text you a code.'**
  String get resetSub;

  /// No description provided for @resetSub2.
  ///
  /// In en, this message translates to:
  /// **'If {phone} has an account, a code is on its way.'**
  String resetSub2(Object phone);

  /// No description provided for @sendCode.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get sendCode;

  /// No description provided for @code.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get code;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPassword;

  /// No description provided for @updatePassword.
  ///
  /// In en, this message translates to:
  /// **'Update password'**
  String get updatePassword;

  /// No description provided for @gateE.
  ///
  /// In en, this message translates to:
  /// **'You are browsing as a guest'**
  String get gateE;

  /// No description provided for @gateTBook.
  ///
  /// In en, this message translates to:
  /// **'Sign in to book'**
  String get gateTBook;

  /// No description provided for @gateTRequest.
  ///
  /// In en, this message translates to:
  /// **'Sign in to send a request'**
  String get gateTRequest;

  /// No description provided for @gateTBookings.
  ///
  /// In en, this message translates to:
  /// **'Sign in to see your bookings'**
  String get gateTBookings;

  /// No description provided for @gateTNotifications.
  ///
  /// In en, this message translates to:
  /// **'Sign in for booking updates'**
  String get gateTNotifications;

  /// No description provided for @gateTProfile.
  ///
  /// In en, this message translates to:
  /// **'Sign in to your account'**
  String get gateTProfile;

  /// No description provided for @gateTAddress.
  ///
  /// In en, this message translates to:
  /// **'Sign in to save addresses'**
  String get gateTAddress;

  /// No description provided for @gateTCancel.
  ///
  /// In en, this message translates to:
  /// **'Sign in to manage this booking'**
  String get gateTCancel;

  /// No description provided for @gateB.
  ///
  /// In en, this message translates to:
  /// **'Create an account or sign in. We bring you straight back to where you were, with your choices kept.'**
  String get gateB;

  /// No description provided for @gate1.
  ///
  /// In en, this message translates to:
  /// **'Book cleaning and maintenance visits'**
  String get gate1;

  /// No description provided for @gate2.
  ///
  /// In en, this message translates to:
  /// **'Follow every visit, from booking to done'**
  String get gate2;

  /// No description provided for @keepBrowsing.
  ///
  /// In en, this message translates to:
  /// **'Keep browsing as a guest'**
  String get keepBrowsing;

  /// No description provided for @guestName.
  ///
  /// In en, this message translates to:
  /// **'Guest'**
  String get guestName;

  /// No description provided for @guestProfileB.
  ///
  /// In en, this message translates to:
  /// **'Sign in to book, follow your visits and save addresses.'**
  String get guestProfileB;

  /// No description provided for @guestNotifsT.
  ///
  /// In en, this message translates to:
  /// **'Booking updates arrive here'**
  String get guestNotifsT;

  /// No description provided for @guestNotifsB.
  ///
  /// In en, this message translates to:
  /// **'Sign in to get confirmations, your team and reminders for each visit.'**
  String get guestNotifsB;

  /// No description provided for @leaveGuest.
  ///
  /// In en, this message translates to:
  /// **'Back to the welcome screen'**
  String get leaveGuest;

  /// No description provided for @legalPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Draft text for review. Cleany will publish the final legal wording before launch.'**
  String get legalPlaceholder;

  /// No description provided for @terms1T.
  ///
  /// In en, this message translates to:
  /// **'Bookings'**
  String get terms1T;

  /// No description provided for @terms1B.
  ///
  /// In en, this message translates to:
  /// **'A booking is a request until Cleany confirms it. You see the price, duration and policy before you confirm.'**
  String get terms1B;

  /// No description provided for @terms2T.
  ///
  /// In en, this message translates to:
  /// **'Prices and payment'**
  String get terms2T;

  /// No description provided for @terms2B.
  ///
  /// In en, this message translates to:
  /// **'Prices are hourly, in Qatari riyals. Pay now online by card, pay later by card to the team or a payment link, or pay cash on delivery.'**
  String get terms2B;

  /// No description provided for @terms3T.
  ///
  /// In en, this message translates to:
  /// **'Changes and cancellations'**
  String get terms3T;

  /// No description provided for @terms3B.
  ///
  /// In en, this message translates to:
  /// **'Reschedule until 24 hours before the start. Cleany\'s own services can\'t be cancelled. A partner company\'s booking is cancelled only when the company accepts your request; accepted within 24 hours of the start, a 50% fee applies.'**
  String get terms3B;

  /// No description provided for @terms4T.
  ///
  /// In en, this message translates to:
  /// **'Who does the work'**
  String get terms4T;

  /// No description provided for @terms4B.
  ///
  /// In en, this message translates to:
  /// **'Cleany employs, trains and supervises its own team. Partner companies are checked and contracted by Cleany and send their own trained staff.'**
  String get terms4B;

  /// No description provided for @privacy1T.
  ///
  /// In en, this message translates to:
  /// **'What we collect'**
  String get privacy1T;

  /// No description provided for @privacy1B.
  ///
  /// In en, this message translates to:
  /// **'Your name, contact details, addresses, bookings and payment status. Card numbers stay with our payment provider.'**
  String get privacy1B;

  /// No description provided for @privacy2T.
  ///
  /// In en, this message translates to:
  /// **'Who sees it'**
  String get privacy2T;

  /// No description provided for @privacy2B.
  ///
  /// In en, this message translates to:
  /// **'Your assigned team sees only what they need for your visit: first name, address, access notes and contact number.'**
  String get privacy2B;

  /// No description provided for @privacy3T.
  ///
  /// In en, this message translates to:
  /// **'How long we keep it'**
  String get privacy3T;

  /// No description provided for @privacy3B.
  ///
  /// In en, this message translates to:
  /// **'We keep records for as long as the law requires, then delete them.'**
  String get privacy3B;

  /// No description provided for @privacy4T.
  ///
  /// In en, this message translates to:
  /// **'Your choices'**
  String get privacy4T;

  /// No description provided for @privacy4B.
  ///
  /// In en, this message translates to:
  /// **'Change notification settings any time, and request account deletion from your profile.'**
  String get privacy4B;

  /// No description provided for @hero1.
  ///
  /// In en, this message translates to:
  /// **'Your home deserves'**
  String get hero1;

  /// No description provided for @hero2.
  ///
  /// In en, this message translates to:
  /// **'a reset.'**
  String get hero2;

  /// No description provided for @chk1.
  ///
  /// In en, this message translates to:
  /// **'Trained team'**
  String get chk1;

  /// No description provided for @chk2.
  ///
  /// In en, this message translates to:
  /// **'Flexible timing'**
  String get chk2;

  /// No description provided for @chk3.
  ///
  /// In en, this message translates to:
  /// **'Reliable quality'**
  String get chk3;

  /// No description provided for @yourAddresses.
  ///
  /// In en, this message translates to:
  /// **'Your addresses'**
  String get yourAddresses;

  /// No description provided for @addressSelected.
  ///
  /// In en, this message translates to:
  /// **'Address updated'**
  String get addressSelected;

  /// No description provided for @nextClean.
  ///
  /// In en, this message translates to:
  /// **'Your next visit'**
  String get nextClean;

  /// No description provided for @teamAssigned.
  ///
  /// In en, this message translates to:
  /// **'{names} assigned'**
  String teamAssigned(Object names);

  /// No description provided for @nextAvailable.
  ///
  /// In en, this message translates to:
  /// **'Next available'**
  String get nextAvailable;

  /// No description provided for @naTitle.
  ///
  /// In en, this message translates to:
  /// **'The next free times'**
  String get naTitle;

  /// No description provided for @noneAvailable.
  ///
  /// In en, this message translates to:
  /// **'No free times in the next {n} days'**
  String noneAvailable(Object n);

  /// No description provided for @noneAvailableShort.
  ///
  /// In en, this message translates to:
  /// **'Fully booked'**
  String get noneAvailableShort;

  /// No description provided for @guestPill.
  ///
  /// In en, this message translates to:
  /// **'Browsing as a guest'**
  String get guestPill;

  /// No description provided for @guestPillB.
  ///
  /// In en, this message translates to:
  /// **'Sign in to book'**
  String get guestPillB;

  /// No description provided for @howWas.
  ///
  /// In en, this message translates to:
  /// **'How was your {svc}?'**
  String howWas(Object svc);

  /// No description provided for @fromPrice.
  ///
  /// In en, this message translates to:
  /// **'From {v}'**
  String fromPrice(Object v);

  /// No description provided for @recent.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get recent;

  /// No description provided for @history.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get history;

  /// No description provided for @beyondCleaning.
  ///
  /// In en, this message translates to:
  /// **'Beyond cleaning'**
  String get beyondCleaning;

  /// No description provided for @companyLine.
  ///
  /// In en, this message translates to:
  /// **'Cleany Facility Services W.L.L. · Part of TAM Holding Group'**
  String get companyLine;

  /// No description provided for @promoFirstE.
  ///
  /// In en, this message translates to:
  /// **'Welcome offer'**
  String get promoFirstE;

  /// No description provided for @promoFirstT.
  ///
  /// In en, this message translates to:
  /// **'{pct}% off your first booking'**
  String promoFirstT(Object pct);

  /// No description provided for @promoFirstB.
  ///
  /// In en, this message translates to:
  /// **'Applied automatically at checkout.'**
  String get promoFirstB;

  /// No description provided for @promoMorningE.
  ///
  /// In en, this message translates to:
  /// **'Morning saver'**
  String get promoMorningE;

  /// No description provided for @promoMorningT.
  ///
  /// In en, this message translates to:
  /// **'{pct}% off weekday mornings'**
  String promoMorningT(Object pct);

  /// No description provided for @promoMorningB.
  ///
  /// In en, this message translates to:
  /// **'Choose the morning, Sunday to Wednesday. The discount is applied for you.'**
  String get promoMorningB;

  /// No description provided for @bookMorning.
  ///
  /// In en, this message translates to:
  /// **'Book a morning'**
  String get bookMorning;

  /// No description provided for @servicesT.
  ///
  /// In en, this message translates to:
  /// **'Services'**
  String get servicesT;

  /// No description provided for @servicesSub.
  ///
  /// In en, this message translates to:
  /// **'Cleany\'s cleaning services, priced by the hour.'**
  String get servicesSub;

  /// No description provided for @fAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get fAll;

  /// No description provided for @fHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get fHome;

  /// No description provided for @fBusiness.
  ///
  /// In en, this message translates to:
  /// **'Business'**
  String get fBusiness;

  /// No description provided for @maintenanceTeaser.
  ///
  /// In en, this message translates to:
  /// **'AC, plumbing, electrical, painting and more'**
  String get maintenanceTeaser;

  /// No description provided for @perHourCleaner.
  ///
  /// In en, this message translates to:
  /// **'per hour, per cleaner'**
  String get perHourCleaner;

  /// No description provided for @cleanersRange.
  ///
  /// In en, this message translates to:
  /// **'1–{n} cleaners'**
  String cleanersRange(Object n);

  /// No description provided for @hoursDaily.
  ///
  /// In en, this message translates to:
  /// **'Available daily, 8 AM – 8 PM (Fridays from 1 PM)'**
  String get hoursDaily;

  /// No description provided for @aboutService.
  ///
  /// In en, this message translates to:
  /// **'About this service'**
  String get aboutService;

  /// No description provided for @whatsIncluded.
  ///
  /// In en, this message translates to:
  /// **'What\'s included'**
  String get whatsIncluded;

  /// No description provided for @notIncluded.
  ///
  /// In en, this message translates to:
  /// **'Not included'**
  String get notIncluded;

  /// No description provided for @goodToKnow.
  ///
  /// In en, this message translates to:
  /// **'Good to know'**
  String get goodToKnow;

  /// No description provided for @gtkSuppliesT.
  ///
  /// In en, this message translates to:
  /// **'Supplies are optional'**
  String get gtkSuppliesT;

  /// No description provided for @gtkSuppliesB.
  ///
  /// In en, this message translates to:
  /// **'Use your own, or ask the team to bring products and equipment for {v} per cleaner-hour.'**
  String gtkSuppliesB(Object v);

  /// No description provided for @gtkCancelT.
  ///
  /// In en, this message translates to:
  /// **'Rescheduling'**
  String get gtkCancelT;

  /// No description provided for @gtkCancelB.
  ///
  /// In en, this message translates to:
  /// **'Reschedule for free until {h} hours before the start.'**
  String gtkCancelB(Object h);

  /// No description provided for @gtkMultiT.
  ///
  /// In en, this message translates to:
  /// **'Add other services to the same visit'**
  String get gtkMultiT;

  /// No description provided for @gtkMultiB.
  ///
  /// In en, this message translates to:
  /// **'Book several Cleany services together: one team, one time and one total, up to {n} hours.'**
  String gtkMultiB(Object n);

  /// No description provided for @fromLabel.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get fromLabel;

  /// No description provided for @bookService.
  ///
  /// In en, this message translates to:
  /// **'Book this service'**
  String get bookService;

  /// No description provided for @supportServices.
  ///
  /// In en, this message translates to:
  /// **'Support services'**
  String get supportServices;

  /// No description provided for @quoteSent.
  ///
  /// In en, this message translates to:
  /// **'Request sent. We will call you to arrange the inspection.'**
  String get quoteSent;

  /// No description provided for @quoteSheetSubCo.
  ///
  /// In en, this message translates to:
  /// **'{company} · a technician visits first, then a quote'**
  String quoteSheetSubCo(Object company);

  /// No description provided for @quoteSheetTN.
  ///
  /// In en, this message translates to:
  /// **'Inspection for {n} services'**
  String quoteSheetTN(int n);

  /// No description provided for @quoteOneVisit.
  ///
  /// In en, this message translates to:
  /// **'One visit inspects them all, then you get one clear quote.'**
  String get quoteOneVisit;

  /// No description provided for @whenSuits.
  ///
  /// In en, this message translates to:
  /// **'When suits you?'**
  String get whenSuits;

  /// No description provided for @prefToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get prefToday;

  /// No description provided for @prefTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get prefTomorrow;

  /// No description provided for @prefWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get prefWeek;

  /// No description provided for @prefFlexible.
  ///
  /// In en, this message translates to:
  /// **'I\'m flexible'**
  String get prefFlexible;

  /// No description provided for @describeJob.
  ///
  /// In en, this message translates to:
  /// **'Describe the job'**
  String get describeJob;

  /// No description provided for @describeJobPh.
  ///
  /// In en, this message translates to:
  /// **'e.g. The bedroom AC is leaking water'**
  String get describeJobPh;

  /// No description provided for @requestInspection.
  ///
  /// In en, this message translates to:
  /// **'Request an inspection'**
  String get requestInspection;

  /// No description provided for @businessService.
  ///
  /// In en, this message translates to:
  /// **'Business cleaning'**
  String get businessService;

  /// No description provided for @homeService.
  ///
  /// In en, this message translates to:
  /// **'Home cleaning'**
  String get homeService;

  /// No description provided for @bookTitle.
  ///
  /// In en, this message translates to:
  /// **'Book {svc}'**
  String bookTitle(Object svc);

  /// No description provided for @stepWhen.
  ///
  /// In en, this message translates to:
  /// **'When'**
  String get stepWhen;

  /// No description provided for @stepWhere.
  ///
  /// In en, this message translates to:
  /// **'Where'**
  String get stepWhere;

  /// No description provided for @stepReview.
  ///
  /// In en, this message translates to:
  /// **'Review & pay'**
  String get stepReview;

  /// No description provided for @pickServiceT.
  ///
  /// In en, this message translates to:
  /// **'What needs cleaning?'**
  String get pickServiceT;

  /// No description provided for @pickServiceSub.
  ///
  /// In en, this message translates to:
  /// **'Tick one or more. Several services are done in one visit.'**
  String get pickServiceSub;

  /// No description provided for @pickOneService.
  ///
  /// In en, this message translates to:
  /// **'Choose at least one service'**
  String get pickOneService;

  /// No description provided for @continueNServices.
  ///
  /// In en, this message translates to:
  /// **'Continue with {n} services'**
  String continueNServices(int n);

  /// No description provided for @oneVisitNote.
  ///
  /// In en, this message translates to:
  /// **'One team does every service you tick, in one visit of up to {n} hours, with one total.'**
  String oneVisitNote(Object n);

  /// No description provided for @visitMaxNote.
  ///
  /// In en, this message translates to:
  /// **'A visit can be up to {n} hours. Book the rest as another visit.'**
  String visitMaxNote(Object n);

  /// No description provided for @oneVisitShort.
  ///
  /// In en, this message translates to:
  /// **'one visit'**
  String get oneVisitShort;

  /// No description provided for @addServices.
  ///
  /// In en, this message translates to:
  /// **'Add services'**
  String get addServices;

  /// No description provided for @editServices.
  ///
  /// In en, this message translates to:
  /// **'Edit services'**
  String get editServices;

  /// No description provided for @servicesUpdated.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Now {n} service in this visit} other{Now {n} services in this visit}}'**
  String servicesUpdated(int n);

  /// No description provided for @hoursEach.
  ///
  /// In en, this message translates to:
  /// **'Hours for each service'**
  String get hoursEach;

  /// No description provided for @visitLength.
  ///
  /// In en, this message translates to:
  /// **'Visit length'**
  String get visitLength;

  /// No description provided for @visitMax.
  ///
  /// In en, this message translates to:
  /// **'Up to {n} hours in one visit'**
  String visitMax(Object n);

  /// No description provided for @cleanersVisit.
  ///
  /// In en, this message translates to:
  /// **'Cleaners for the whole visit'**
  String get cleanersVisit;

  /// No description provided for @noTimesBMulti.
  ///
  /// In en, this message translates to:
  /// **'Fewer hours or fewer cleaners can open up more times, or book a service as its own visit.'**
  String get noTimesBMulti;

  /// No description provided for @kvCalc.
  ///
  /// In en, this message translates to:
  /// **'{rate} × {h} h × {c}'**
  String kvCalc(Object rate, Object h, Object c);

  /// No description provided for @cleaningWord.
  ///
  /// In en, this message translates to:
  /// **'Cleaning'**
  String get cleaningWord;

  /// No description provided for @totalVisit.
  ///
  /// In en, this message translates to:
  /// **'Total for the visit'**
  String get totalVisit;

  /// No description provided for @coErrTooLong.
  ///
  /// In en, this message translates to:
  /// **'This visit is too long for one booking. Reduce the hours or book another visit.'**
  String get coErrTooLong;

  /// No description provided for @coErrNotOffered.
  ///
  /// In en, this message translates to:
  /// **'This company no longer offers one of these services.'**
  String get coErrNotOffered;

  /// No description provided for @rateHrCleaner.
  ///
  /// In en, this message translates to:
  /// **'{v} per hour, per cleaner'**
  String rateHrCleaner(Object v);

  /// No description provided for @sizeGuideT.
  ///
  /// In en, this message translates to:
  /// **'How many hours?'**
  String get sizeGuideT;

  /// No description provided for @sizeGuideSub.
  ///
  /// In en, this message translates to:
  /// **'A guide for regular cleaning with one cleaner'**
  String get sizeGuideSub;

  /// No description provided for @twoCleanersRec.
  ///
  /// In en, this message translates to:
  /// **'Two cleaners recommended'**
  String get twoCleanersRec;

  /// No description provided for @sizeGuideNote.
  ///
  /// In en, this message translates to:
  /// **'Deep and move-in cleans usually take 1–2 hours longer.'**
  String get sizeGuideNote;

  /// No description provided for @full.
  ///
  /// In en, this message translates to:
  /// **'Full'**
  String get full;

  /// No description provided for @legendPromo.
  ///
  /// In en, this message translates to:
  /// **'Days with {pct}% off morning starts'**
  String legendPromo(Object pct);

  /// No description provided for @duration.
  ///
  /// In en, this message translates to:
  /// **'How long?'**
  String get duration;

  /// No description provided for @notSure.
  ///
  /// In en, this message translates to:
  /// **'Not sure?'**
  String get notSure;

  /// No description provided for @minFor.
  ///
  /// In en, this message translates to:
  /// **'Minimum {n} hours for this service'**
  String minFor(int n);

  /// No description provided for @cleaners.
  ///
  /// In en, this message translates to:
  /// **'Cleaners'**
  String get cleaners;

  /// No description provided for @billable.
  ///
  /// In en, this message translates to:
  /// **'{n} billable hours'**
  String billable(Object n);

  /// No description provided for @recCleaners.
  ///
  /// In en, this message translates to:
  /// **'{n} recommended'**
  String recCleaners(int n);

  /// No description provided for @startTime.
  ///
  /// In en, this message translates to:
  /// **'Start time'**
  String get startTime;

  /// No description provided for @fridayNote.
  ///
  /// In en, this message translates to:
  /// **'Fridays start at 1:00 PM, after midday prayer.'**
  String get fridayNote;

  /// No description provided for @todMorning.
  ///
  /// In en, this message translates to:
  /// **'Morning'**
  String get todMorning;

  /// No description provided for @todAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Afternoon'**
  String get todAfternoon;

  /// No description provided for @todEvening.
  ///
  /// In en, this message translates to:
  /// **'Evening'**
  String get todEvening;

  /// No description provided for @lastStart.
  ///
  /// In en, this message translates to:
  /// **'Latest start for {h}: {time}'**
  String lastStart(Object h, Object time);

  /// No description provided for @noTimes.
  ///
  /// In en, this message translates to:
  /// **'No times available · {day}'**
  String noTimes(Object day);

  /// No description provided for @noTimesB.
  ///
  /// In en, this message translates to:
  /// **'Fewer hours or fewer cleaners can open up more times. Or try another day.'**
  String get noTimesB;

  /// No description provided for @endsAround.
  ///
  /// In en, this message translates to:
  /// **'Ends around {time}'**
  String endsAround(Object time);

  /// No description provided for @estTotal.
  ///
  /// In en, this message translates to:
  /// **'Estimated total'**
  String get estTotal;

  /// No description provided for @estTotalDisc.
  ///
  /// In en, this message translates to:
  /// **'Estimated total · {pct}% off'**
  String estTotalDisc(Object pct);

  /// No description provided for @pickTime.
  ///
  /// In en, this message translates to:
  /// **'Pick a time'**
  String get pickTime;

  /// No description provided for @slotFull.
  ///
  /// In en, this message translates to:
  /// **'That time is fully booked'**
  String get slotFull;

  /// No description provided for @slotOwn.
  ///
  /// In en, this message translates to:
  /// **'You already have a booking at this time'**
  String get slotOwn;

  /// No description provided for @slotPast.
  ///
  /// In en, this message translates to:
  /// **'Too soon to book'**
  String get slotPast;

  /// No description provided for @visitDetails.
  ///
  /// In en, this message translates to:
  /// **'Visit details'**
  String get visitDetails;

  /// No description provided for @accessPh.
  ///
  /// In en, this message translates to:
  /// **'Gate code, concierge, which entrance…'**
  String get accessPh;

  /// No description provided for @parking.
  ///
  /// In en, this message translates to:
  /// **'Parking'**
  String get parking;

  /// No description provided for @specialPh.
  ///
  /// In en, this message translates to:
  /// **'Anything the team should know'**
  String get specialPh;

  /// No description provided for @contactVisit.
  ///
  /// In en, this message translates to:
  /// **'Contact number for this visit'**
  String get contactVisit;

  /// No description provided for @contactVisitHint.
  ///
  /// In en, this message translates to:
  /// **'The team calls this number if they need you.'**
  String get contactVisitHint;

  /// No description provided for @review.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get review;

  /// No description provided for @area.
  ///
  /// In en, this message translates to:
  /// **'Area'**
  String get area;

  /// No description provided for @areaSub.
  ///
  /// In en, this message translates to:
  /// **'Areas Cleany serves today'**
  String get areaSub;

  /// No description provided for @areaOther.
  ///
  /// In en, this message translates to:
  /// **'My area is not listed'**
  String get areaOther;

  /// No description provided for @chooseArea.
  ///
  /// In en, this message translates to:
  /// **'Choose area'**
  String get chooseArea;

  /// No description provided for @addressSaved.
  ///
  /// In en, this message translates to:
  /// **'Address saved'**
  String get addressSaved;

  /// No description provided for @addressRemoved.
  ///
  /// In en, this message translates to:
  /// **'Address removed'**
  String get addressRemoved;

  /// No description provided for @saveAs.
  ///
  /// In en, this message translates to:
  /// **'Save as'**
  String get saveAs;

  /// No description provided for @labelPh.
  ///
  /// In en, this message translates to:
  /// **'Name this address'**
  String get labelPh;

  /// No description provided for @propertyType.
  ///
  /// In en, this message translates to:
  /// **'Property type'**
  String get propertyType;

  /// No description provided for @notifyArea.
  ///
  /// In en, this message translates to:
  /// **'We\'ll tell you when Cleany reaches your area'**
  String get notifyArea;

  /// No description provided for @notifyMe.
  ///
  /// In en, this message translates to:
  /// **'Notify me'**
  String get notifyMe;

  /// No description provided for @plateBuilding.
  ///
  /// In en, this message translates to:
  /// **'Building'**
  String get plateBuilding;

  /// No description provided for @plateStreet.
  ///
  /// In en, this message translates to:
  /// **'Street'**
  String get plateStreet;

  /// No description provided for @plateZone.
  ///
  /// In en, this message translates to:
  /// **'Zone'**
  String get plateZone;

  /// No description provided for @plateHint.
  ///
  /// In en, this message translates to:
  /// **'Copy the numbers from the blue address plate on your building.'**
  String get plateHint;

  /// No description provided for @zone.
  ///
  /// In en, this message translates to:
  /// **'Zone'**
  String get zone;

  /// No description provided for @street.
  ///
  /// In en, this message translates to:
  /// **'Street'**
  String get street;

  /// No description provided for @building.
  ///
  /// In en, this message translates to:
  /// **'Building'**
  String get building;

  /// No description provided for @buildingName.
  ///
  /// In en, this message translates to:
  /// **'Building or tower name'**
  String get buildingName;

  /// No description provided for @buildingNamePh.
  ///
  /// In en, this message translates to:
  /// **'e.g. Porto Arabia, Tower 12'**
  String get buildingNamePh;

  /// No description provided for @unit.
  ///
  /// In en, this message translates to:
  /// **'Unit / flat'**
  String get unit;

  /// No description provided for @floor.
  ///
  /// In en, this message translates to:
  /// **'Floor'**
  String get floor;

  /// No description provided for @removeAddress.
  ///
  /// In en, this message translates to:
  /// **'Remove this address'**
  String get removeAddress;

  /// No description provided for @saveAddress.
  ///
  /// In en, this message translates to:
  /// **'Save address'**
  String get saveAddress;

  /// No description provided for @editAddress.
  ///
  /// In en, this message translates to:
  /// **'Edit address'**
  String get editAddress;

  /// No description provided for @newAddress.
  ///
  /// In en, this message translates to:
  /// **'New address'**
  String get newAddress;

  /// No description provided for @mapLabel.
  ///
  /// In en, this message translates to:
  /// **'Map. Tap to place a pin.'**
  String get mapLabel;

  /// No description provided for @mapTap.
  ///
  /// In en, this message translates to:
  /// **'Optional · tap to drop a pin'**
  String get mapTap;

  /// No description provided for @mapMovePin.
  ///
  /// In en, this message translates to:
  /// **'Tap again to move the pin'**
  String get mapMovePin;

  /// No description provided for @instructions.
  ///
  /// In en, this message translates to:
  /// **'Instructions'**
  String get instructions;

  /// No description provided for @addSupplies.
  ///
  /// In en, this message translates to:
  /// **'The team brings supplies'**
  String get addSupplies;

  /// No description provided for @addSuppliesB.
  ///
  /// In en, this message translates to:
  /// **'Products and equipment, +{v} per cleaner-hour'**
  String addSuppliesB(Object v);

  /// No description provided for @priceDetails.
  ///
  /// In en, this message translates to:
  /// **'Price details'**
  String get priceDetails;

  /// No description provided for @kvSupplies.
  ///
  /// In en, this message translates to:
  /// **'Supplies · {rate} × {n} h'**
  String kvSupplies(Object rate, Object n);

  /// No description provided for @kvSuppliesShort.
  ///
  /// In en, this message translates to:
  /// **'Supplies and equipment'**
  String get kvSuppliesShort;

  /// No description provided for @kvDiscountFirst.
  ///
  /// In en, this message translates to:
  /// **'First booking −{pct}%'**
  String kvDiscountFirst(Object pct);

  /// No description provided for @kvDiscountMorning.
  ///
  /// In en, this message translates to:
  /// **'Morning saver −{pct}%'**
  String kvDiscountMorning(Object pct);

  /// No description provided for @kvTax.
  ///
  /// In en, this message translates to:
  /// **'Tax'**
  String get kvTax;

  /// No description provided for @priceServerNote.
  ///
  /// In en, this message translates to:
  /// **'Cleany calculates and checks the price again when you confirm.'**
  String get priceServerNote;

  /// No description provided for @paymentMethod.
  ///
  /// In en, this message translates to:
  /// **'Payment method'**
  String get paymentMethod;

  /// No description provided for @payOnline.
  ///
  /// In en, this message translates to:
  /// **'Card online'**
  String get payOnline;

  /// No description provided for @payOnlineB.
  ///
  /// In en, this message translates to:
  /// **'Debit or credit card, secured by our payment partner'**
  String get payOnlineB;

  /// No description provided for @policyCleany.
  ///
  /// In en, this message translates to:
  /// **'Cleany bookings can be rescheduled until {h} hours before the start.'**
  String policyCleany(Object h);

  /// No description provided for @policyPartnerFree.
  ///
  /// In en, this message translates to:
  /// **'To cancel, send {company} a request. Accepted before {when}: no fee. After that: {pct}%.'**
  String policyPartnerFree(Object company, Object when, Object pct);

  /// No description provided for @policyPartnerLate.
  ///
  /// In en, this message translates to:
  /// **'This starts soon: if {company} accepts a cancellation request, a {pct}% fee applies.'**
  String policyPartnerLate(Object company, Object pct);

  /// No description provided for @confirmTerms.
  ///
  /// In en, this message translates to:
  /// **'By confirming you agree to the Terms of Service and the changes and cancellation policy.'**
  String get confirmTerms;

  /// No description provided for @continuePay.
  ///
  /// In en, this message translates to:
  /// **'Continue to payment'**
  String get continuePay;

  /// No description provided for @confirmBooking.
  ///
  /// In en, this message translates to:
  /// **'Confirm booking'**
  String get confirmBooking;

  /// No description provided for @securePayment.
  ///
  /// In en, this message translates to:
  /// **'Secure payment'**
  String get securePayment;

  /// No description provided for @securePaymentSub.
  ///
  /// In en, this message translates to:
  /// **'Card details go straight to our payment provider.'**
  String get securePaymentSub;

  /// No description provided for @cardNumber.
  ///
  /// In en, this message translates to:
  /// **'Card number'**
  String get cardNumber;

  /// No description provided for @expiry.
  ///
  /// In en, this message translates to:
  /// **'Expiry'**
  String get expiry;

  /// No description provided for @nameOnCard.
  ///
  /// In en, this message translates to:
  /// **'Name on card'**
  String get nameOnCard;

  /// No description provided for @payAmount.
  ///
  /// In en, this message translates to:
  /// **'Pay {v}'**
  String payAmount(Object v);

  /// No description provided for @demoCard.
  ///
  /// In en, this message translates to:
  /// **'Demo cards, no real payment:'**
  String get demoCard;

  /// No description provided for @demoCardOk.
  ///
  /// In en, this message translates to:
  /// **'Approved card'**
  String get demoCardOk;

  /// No description provided for @demoCardDecline.
  ///
  /// In en, this message translates to:
  /// **'Declined card'**
  String get demoCardDecline;

  /// No description provided for @cardSafety.
  ///
  /// In en, this message translates to:
  /// **'Cleany never stores your full card number.'**
  String get cardSafety;

  /// No description provided for @payStepAuth.
  ///
  /// In en, this message translates to:
  /// **'Authorizing your card'**
  String get payStepAuth;

  /// No description provided for @payStepVerify.
  ///
  /// In en, this message translates to:
  /// **'Cleany confirms the payment with the provider'**
  String get payStepVerify;

  /// No description provided for @payStepBook.
  ///
  /// In en, this message translates to:
  /// **'Creating your booking'**
  String get payStepBook;

  /// No description provided for @payVerifyNote.
  ///
  /// In en, this message translates to:
  /// **'The booking is created only after Cleany\'s server has verified the payment.'**
  String get payVerifyNote;

  /// No description provided for @slotGoneT.
  ///
  /// In en, this message translates to:
  /// **'That time was just taken'**
  String get slotGoneT;

  /// No description provided for @slotGoneB.
  ///
  /// In en, this message translates to:
  /// **'Someone booked it moments ago. Pick another time. Your other details are saved.'**
  String get slotGoneB;

  /// No description provided for @pickAnother.
  ///
  /// In en, this message translates to:
  /// **'Pick another time'**
  String get pickAnother;

  /// No description provided for @coErrSlotTaken.
  ///
  /// In en, this message translates to:
  /// **'That time is no longer available. Pick another time.'**
  String get coErrSlotTaken;

  /// No description provided for @coErrCardDeclined.
  ///
  /// In en, this message translates to:
  /// **'Your bank declined this card. Try another card, or choose Cash on delivery.'**
  String get coErrCardDeclined;

  /// No description provided for @coErrCardInvalid.
  ///
  /// In en, this message translates to:
  /// **'Check the card number.'**
  String get coErrCardInvalid;

  /// No description provided for @coErrPaymentRequired.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t confirm the payment, and you haven\'t been charged.'**
  String get coErrPaymentRequired;

  /// No description provided for @coErrExpired.
  ///
  /// In en, this message translates to:
  /// **'Your checkout timed out. Please confirm again.'**
  String get coErrExpired;

  /// No description provided for @coErrOutsideArea.
  ///
  /// In en, this message translates to:
  /// **'Cleany doesn\'t serve this address yet.'**
  String get coErrOutsideArea;

  /// No description provided for @coErrNoAddress.
  ///
  /// In en, this message translates to:
  /// **'Choose an address for this visit.'**
  String get coErrNoAddress;

  /// No description provided for @coErrBadDuration.
  ///
  /// In en, this message translates to:
  /// **'Choose a duration this service allows.'**
  String get coErrBadDuration;

  /// No description provided for @coErrValidation.
  ///
  /// In en, this message translates to:
  /// **'Check the contact number for this visit.'**
  String get coErrValidation;

  /// No description provided for @bookingReceivedE.
  ///
  /// In en, this message translates to:
  /// **'Thank you'**
  String get bookingReceivedE;

  /// No description provided for @bookingReceivedT.
  ///
  /// In en, this message translates to:
  /// **'Booking received'**
  String get bookingReceivedT;

  /// No description provided for @bookingReceivedB.
  ///
  /// In en, this message translates to:
  /// **'We\'ll confirm your appointment shortly. Updates arrive here and as notifications.'**
  String get bookingReceivedB;

  /// No description provided for @ssReceived.
  ///
  /// In en, this message translates to:
  /// **'Request received'**
  String get ssReceived;

  /// No description provided for @ssConfirming.
  ///
  /// In en, this message translates to:
  /// **'Confirming your time'**
  String get ssConfirming;

  /// No description provided for @ssConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Time confirmed'**
  String get ssConfirmed;

  /// No description provided for @ssAssigning.
  ///
  /// In en, this message translates to:
  /// **'Assigning your team'**
  String get ssAssigning;

  /// No description provided for @ssAssigned.
  ///
  /// In en, this message translates to:
  /// **'Team assigned: {names}'**
  String ssAssigned(Object names);

  /// No description provided for @paidWith.
  ///
  /// In en, this message translates to:
  /// **'Paid with {brand} •••• {last4}'**
  String paidWith(Object brand, Object last4);

  /// No description provided for @trackBooking.
  ///
  /// In en, this message translates to:
  /// **'Track booking'**
  String get trackBooking;

  /// No description provided for @backHome.
  ///
  /// In en, this message translates to:
  /// **'Back to home'**
  String get backHome;

  /// No description provided for @rateClean.
  ///
  /// In en, this message translates to:
  /// **'Rate this clean'**
  String get rateClean;

  /// No description provided for @upcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get upcoming;

  /// No description provided for @past.
  ///
  /// In en, this message translates to:
  /// **'Past'**
  String get past;

  /// No description provided for @arrivedAt.
  ///
  /// In en, this message translates to:
  /// **'arrived {time}'**
  String arrivedAt(Object time);

  /// No description provided for @getHelp.
  ///
  /// In en, this message translates to:
  /// **'Get help'**
  String get getHelp;

  /// No description provided for @durHM.
  ///
  /// In en, this message translates to:
  /// **'{h} h {m} min'**
  String durHM(int h, int m);

  /// No description provided for @durH.
  ///
  /// In en, this message translates to:
  /// **'{h} h'**
  String durH(int h);

  /// No description provided for @durM.
  ///
  /// In en, this message translates to:
  /// **'{m} min'**
  String durM(int m);

  /// No description provided for @progressOver.
  ///
  /// In en, this message translates to:
  /// **'Started at {time} · {el} so far, over the booked {total}'**
  String progressOver(Object time, Object el, Object total);

  /// No description provided for @progressNote.
  ///
  /// In en, this message translates to:
  /// **'Started at {time} · {el} of {total} so far'**
  String progressNote(Object time, Object el, Object total);

  /// No description provided for @teamRole.
  ///
  /// In en, this message translates to:
  /// **'Team from {company}'**
  String teamRole(Object company);

  /// No description provided for @withSupplies.
  ///
  /// In en, this message translates to:
  /// **'Team brings supplies'**
  String get withSupplies;

  /// No description provided for @checklistDone.
  ///
  /// In en, this message translates to:
  /// **'{n} of {total} done'**
  String checklistDone(Object n, Object total);

  /// No description provided for @checklistAllDone.
  ///
  /// In en, this message translates to:
  /// **'Every task on the checklist was completed.'**
  String get checklistAllDone;

  /// No description provided for @paymentStatusSep.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get paymentStatusSep;

  /// No description provided for @feeApplied.
  ///
  /// In en, this message translates to:
  /// **'Cancellation fee: {v}'**
  String feeApplied(Object v);

  /// No description provided for @collectedBy.
  ///
  /// In en, this message translates to:
  /// **'Collected by {name} at {time}'**
  String collectedBy(Object name, Object time);

  /// No description provided for @viewReceipt.
  ///
  /// In en, this message translates to:
  /// **'View receipt'**
  String get viewReceipt;

  /// No description provided for @yourReview.
  ///
  /// In en, this message translates to:
  /// **'Your review'**
  String get yourReview;

  /// No description provided for @reviewModeration.
  ///
  /// In en, this message translates to:
  /// **'Your review is being checked before it is published.'**
  String get reviewModeration;

  /// No description provided for @requestRef.
  ///
  /// In en, this message translates to:
  /// **'Request {ref}'**
  String requestRef(Object ref);

  /// No description provided for @reschedule.
  ///
  /// In en, this message translates to:
  /// **'Reschedule'**
  String get reschedule;

  /// No description provided for @reschedLate.
  ///
  /// In en, this message translates to:
  /// **'Changes within {h} hours of the start can\'t be made in the app.'**
  String reschedLate(Object h);

  /// No description provided for @cleanyNoCancelNote.
  ///
  /// In en, this message translates to:
  /// **'Cleany bookings can be rescheduled, but they can\'t be cancelled.'**
  String get cleanyNoCancelNote;

  /// No description provided for @servicesInVisit.
  ///
  /// In en, this message translates to:
  /// **'{n} services in one visit'**
  String servicesInVisit(int n);

  /// No description provided for @visitOf.
  ///
  /// In en, this message translates to:
  /// **'One visit of {h}'**
  String visitOf(Object h);

  /// No description provided for @requestCancel.
  ///
  /// In en, this message translates to:
  /// **'Request cancellation'**
  String get requestCancel;

  /// No description provided for @crT.
  ///
  /// In en, this message translates to:
  /// **'Request a cancellation'**
  String get crT;

  /// No description provided for @crWho.
  ///
  /// In en, this message translates to:
  /// **'{company} reviews your request and accepts or declines it.'**
  String crWho(Object company);

  /// No description provided for @crFreeRefund.
  ///
  /// In en, this message translates to:
  /// **'Sent before the free-cancellation time: if {company} accepts, there is no fee and {v} goes back to your card.'**
  String crFreeRefund(Object company, Object v);

  /// No description provided for @crFree.
  ///
  /// In en, this message translates to:
  /// **'Sent before the free-cancellation time: if {company} accepts, there is nothing to pay.'**
  String crFree(Object company);

  /// No description provided for @crFeeRefund.
  ///
  /// In en, this message translates to:
  /// **'The free-cancellation time has passed. If {company} accepts, a {pct}% fee of {fee} applies and {v} goes back to your card.'**
  String crFeeRefund(Object company, Object pct, Object fee, Object v);

  /// No description provided for @crFee.
  ///
  /// In en, this message translates to:
  /// **'The free-cancellation time has passed. If {company} accepts, a {pct}% fee of {fee} applies, payable in the app.'**
  String crFee(Object company, Object pct, Object fee);

  /// No description provided for @cancelWhy.
  ///
  /// In en, this message translates to:
  /// **'Tell us why'**
  String get cancelWhy;

  /// No description provided for @crNote.
  ///
  /// In en, this message translates to:
  /// **'Message to the company'**
  String get crNote;

  /// No description provided for @crNotePh.
  ///
  /// In en, this message translates to:
  /// **'Anything they should know'**
  String get crNotePh;

  /// No description provided for @crSend.
  ///
  /// In en, this message translates to:
  /// **'Send request'**
  String get crSend;

  /// No description provided for @keepBooking.
  ///
  /// In en, this message translates to:
  /// **'Keep my booking'**
  String get keepBooking;

  /// No description provided for @crSentToast.
  ///
  /// In en, this message translates to:
  /// **'Request sent to {company}'**
  String crSentToast(Object company);

  /// No description provided for @crSentBtn.
  ///
  /// In en, this message translates to:
  /// **'Request sent'**
  String get crSentBtn;

  /// No description provided for @crPendingPill.
  ///
  /// In en, this message translates to:
  /// **'Cancellation requested'**
  String get crPendingPill;

  /// No description provided for @crPendingT.
  ///
  /// In en, this message translates to:
  /// **'Cancellation requested'**
  String get crPendingT;

  /// No description provided for @crPendingB.
  ///
  /// In en, this message translates to:
  /// **'Sent to {company} at {time}. Your booking stays as it is until they answer.'**
  String crPendingB(Object company, Object time);

  /// No description provided for @crFeeIf.
  ///
  /// In en, this message translates to:
  /// **'{fee} fee if accepted'**
  String crFeeIf(Object fee);

  /// No description provided for @crNoFee.
  ///
  /// In en, this message translates to:
  /// **'no fee if accepted'**
  String get crNoFee;

  /// No description provided for @crDeclinedT.
  ///
  /// In en, this message translates to:
  /// **'Cancellation request declined'**
  String get crDeclinedT;

  /// No description provided for @crDeclinedB.
  ///
  /// In en, this message translates to:
  /// **'{company} declined your request, so your booking goes ahead. You can still reschedule.'**
  String crDeclinedB(Object company);

  /// No description provided for @crAcceptedT.
  ///
  /// In en, this message translates to:
  /// **'Cancellation accepted'**
  String get crAcceptedT;

  /// No description provided for @crAcceptedB.
  ///
  /// In en, this message translates to:
  /// **'{company} accepted your request at {time}.'**
  String crAcceptedB(Object company, Object time);

  /// No description provided for @errAlreadyRequested.
  ///
  /// In en, this message translates to:
  /// **'You have already sent a cancellation request for this booking.'**
  String get errAlreadyRequested;

  /// No description provided for @errCancelPending.
  ///
  /// In en, this message translates to:
  /// **'This booking has a cancellation request waiting for an answer, so the time can\'t change now.'**
  String get errCancelPending;

  /// No description provided for @guestBookingsT.
  ///
  /// In en, this message translates to:
  /// **'Your bookings live here'**
  String get guestBookingsT;

  /// No description provided for @guestBookingsB.
  ///
  /// In en, this message translates to:
  /// **'Sign in or create an account to book, follow each visit and see your receipts.'**
  String get guestBookingsB;

  /// No description provided for @signInOrCreate.
  ///
  /// In en, this message translates to:
  /// **'Sign in or create an account'**
  String get signInOrCreate;

  /// No description provided for @browseServices.
  ///
  /// In en, this message translates to:
  /// **'Browse services'**
  String get browseServices;

  /// No description provided for @reschedToast.
  ///
  /// In en, this message translates to:
  /// **'New time requested'**
  String get reschedToast;

  /// No description provided for @rescheduleT.
  ///
  /// In en, this message translates to:
  /// **'Change time'**
  String get rescheduleT;

  /// No description provided for @reschedCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current: {when}'**
  String reschedCurrent(Object when);

  /// No description provided for @newDate.
  ///
  /// In en, this message translates to:
  /// **'New date'**
  String get newDate;

  /// No description provided for @newTime.
  ///
  /// In en, this message translates to:
  /// **'New start time'**
  String get newTime;

  /// No description provided for @reschedSamePrice.
  ///
  /// In en, this message translates to:
  /// **'The price stays the same.'**
  String get reschedSamePrice;

  /// No description provided for @reschedCharge.
  ///
  /// In en, this message translates to:
  /// **'The new time costs {v} more, charged to the same card.'**
  String reschedCharge(Object v);

  /// No description provided for @reschedRefund.
  ///
  /// In en, this message translates to:
  /// **'The new time costs {v} less. We refund the difference to your card.'**
  String reschedRefund(Object v);

  /// No description provided for @reschedReconfirm.
  ///
  /// In en, this message translates to:
  /// **'{company} reconfirms the new time and assigns a team.'**
  String reschedReconfirm(Object company);

  /// No description provided for @confirmChange.
  ///
  /// In en, this message translates to:
  /// **'Confirm new time'**
  String get confirmChange;

  /// No description provided for @receipt.
  ///
  /// In en, this message translates to:
  /// **'Receipt'**
  String get receipt;

  /// No description provided for @bookingRef.
  ///
  /// In en, this message translates to:
  /// **'Booking'**
  String get bookingRef;

  /// No description provided for @transaction.
  ///
  /// In en, this message translates to:
  /// **'Transaction'**
  String get transaction;

  /// No description provided for @collectedLabel.
  ///
  /// In en, this message translates to:
  /// **'Collected by'**
  String get collectedLabel;

  /// No description provided for @refunded.
  ///
  /// In en, this message translates to:
  /// **'Refunded'**
  String get refunded;

  /// No description provided for @amountAfterRefund.
  ///
  /// In en, this message translates to:
  /// **'Amount after refund'**
  String get amountAfterRefund;

  /// No description provided for @amountPaid.
  ///
  /// In en, this message translates to:
  /// **'Amount paid'**
  String get amountPaid;

  /// No description provided for @noUpcomingT.
  ///
  /// In en, this message translates to:
  /// **'Nothing booked yet'**
  String get noUpcomingT;

  /// No description provided for @noUpcomingB.
  ///
  /// In en, this message translates to:
  /// **'Pick a service and a time. It takes about a minute.'**
  String get noUpcomingB;

  /// No description provided for @noPastT.
  ///
  /// In en, this message translates to:
  /// **'No past bookings'**
  String get noPastT;

  /// No description provided for @noPastB.
  ///
  /// In en, this message translates to:
  /// **'Completed, cancelled and declined bookings appear here.'**
  String get noPastB;

  /// No description provided for @refundDoneLine.
  ///
  /// In en, this message translates to:
  /// **'Refund of {v} completed · {ref}'**
  String refundDoneLine(Object v, Object ref);

  /// No description provided for @refundPendingLine.
  ///
  /// In en, this message translates to:
  /// **'Refund of {v} in progress · {ref}'**
  String refundPendingLine(Object v, Object ref);

  /// No description provided for @rtlNote.
  ///
  /// In en, this message translates to:
  /// **'Arabic, right-to-left layout'**
  String get rtlNote;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get editProfile;

  /// No description provided for @deletionPending.
  ///
  /// In en, this message translates to:
  /// **'Account deletion requested. It will be completed by {date}.'**
  String deletionPending(Object date);

  /// No description provided for @deletionCancelled.
  ///
  /// In en, this message translates to:
  /// **'Deletion request cancelled'**
  String get deletionCancelled;

  /// No description provided for @cancelRequest.
  ///
  /// In en, this message translates to:
  /// **'Cancel request'**
  String get cancelRequest;

  /// No description provided for @gAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get gAccount;

  /// No description provided for @personalDetails.
  ///
  /// In en, this message translates to:
  /// **'Personal details'**
  String get personalDetails;

  /// No description provided for @savedAddresses.
  ///
  /// In en, this message translates to:
  /// **'Saved addresses'**
  String get savedAddresses;

  /// No description provided for @security.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get security;

  /// No description provided for @gActivity.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get gActivity;

  /// No description provided for @bookingHistory.
  ///
  /// In en, this message translates to:
  /// **'Booking history'**
  String get bookingHistory;

  /// No description provided for @paymentsReceipts.
  ///
  /// In en, this message translates to:
  /// **'Payments and receipts'**
  String get paymentsReceipts;

  /// No description provided for @gPrefs.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get gPrefs;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @gHelp.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get gHelp;

  /// No description provided for @myRequests.
  ///
  /// In en, this message translates to:
  /// **'My requests'**
  String get myRequests;

  /// No description provided for @contactCleany.
  ///
  /// In en, this message translates to:
  /// **'Contact Cleany'**
  String get contactCleany;

  /// No description provided for @gLegal.
  ///
  /// In en, this message translates to:
  /// **'Legal'**
  String get gLegal;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccount;

  /// No description provided for @versionLine.
  ///
  /// In en, this message translates to:
  /// **'Cleany app · version {v}'**
  String versionLine(Object v);

  /// No description provided for @groupLine.
  ///
  /// In en, this message translates to:
  /// **'Part of TAM Holding Group'**
  String get groupLine;

  /// No description provided for @madeBy.
  ///
  /// In en, this message translates to:
  /// **'Made by'**
  String get madeBy;

  /// No description provided for @demoTools.
  ///
  /// In en, this message translates to:
  /// **'Demo tools'**
  String get demoTools;

  /// No description provided for @demoToolsB.
  ///
  /// In en, this message translates to:
  /// **'This prototype runs on sample data stored in your browser. Partner companies are samples until real partners join.'**
  String get demoToolsB;

  /// No description provided for @openCustomerApp.
  ///
  /// In en, this message translates to:
  /// **'Open customer app'**
  String get openCustomerApp;

  /// No description provided for @openTeamApp.
  ///
  /// In en, this message translates to:
  /// **'Open team app'**
  String get openTeamApp;

  /// No description provided for @phoneChangeHint.
  ///
  /// In en, this message translates to:
  /// **'To change your number, contact support.'**
  String get phoneChangeHint;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get saveChanges;

  /// No description provided for @defaultLabel.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get defaultLabel;

  /// No description provided for @noAddressesT.
  ///
  /// In en, this message translates to:
  /// **'No saved addresses'**
  String get noAddressesT;

  /// No description provided for @noAddressesB.
  ///
  /// In en, this message translates to:
  /// **'Add one to book faster.'**
  String get noAddressesB;

  /// No description provided for @noPaymentsT.
  ///
  /// In en, this message translates to:
  /// **'No payments yet'**
  String get noPaymentsT;

  /// No description provided for @noPaymentsB.
  ///
  /// In en, this message translates to:
  /// **'Your receipts appear here after each booking.'**
  String get noPaymentsB;

  /// No description provided for @cardsNote.
  ///
  /// In en, this message translates to:
  /// **'Card details are held by our payment provider, not by Cleany.'**
  String get cardsNote;

  /// No description provided for @changePassword.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get changePassword;

  /// No description provided for @currentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get currentPassword;

  /// No description provided for @signedInDevices.
  ///
  /// In en, this message translates to:
  /// **'Signed-in devices'**
  String get signedInDevices;

  /// No description provided for @thisDevice.
  ///
  /// In en, this message translates to:
  /// **'this device'**
  String get thisDevice;

  /// No description provided for @activeNow.
  ///
  /// In en, this message translates to:
  /// **'Active now'**
  String get activeNow;

  /// No description provided for @othersSignedOut.
  ///
  /// In en, this message translates to:
  /// **'Signed out of other devices'**
  String get othersSignedOut;

  /// No description provided for @signOutOthers.
  ///
  /// In en, this message translates to:
  /// **'Sign out of other devices'**
  String get signOutOthers;

  /// No description provided for @securityNote.
  ///
  /// In en, this message translates to:
  /// **'Never share your password or a verification code with anyone, by phone, message or email.'**
  String get securityNote;

  /// No description provided for @whatWeSend.
  ///
  /// In en, this message translates to:
  /// **'What we send'**
  String get whatWeSend;

  /// No description provided for @npBooking.
  ///
  /// In en, this message translates to:
  /// **'Booking updates'**
  String get npBooking;

  /// No description provided for @npBookingB.
  ///
  /// In en, this message translates to:
  /// **'Confirmation, team, start and completion. Always on.'**
  String get npBookingB;

  /// No description provided for @npReminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get npReminders;

  /// No description provided for @npRemindersB.
  ///
  /// In en, this message translates to:
  /// **'The day before your appointment'**
  String get npRemindersB;

  /// No description provided for @npOffers.
  ///
  /// In en, this message translates to:
  /// **'Offers and promotions'**
  String get npOffers;

  /// No description provided for @npOffersB.
  ///
  /// In en, this message translates to:
  /// **'Occasional discounts, never more than one a week.'**
  String get npOffersB;

  /// No description provided for @howWeSend.
  ///
  /// In en, this message translates to:
  /// **'How we send them'**
  String get howWeSend;

  /// No description provided for @npPush.
  ///
  /// In en, this message translates to:
  /// **'Push notifications'**
  String get npPush;

  /// No description provided for @npSms.
  ///
  /// In en, this message translates to:
  /// **'SMS'**
  String get npSms;

  /// No description provided for @npEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get npEmail;

  /// No description provided for @npAlwaysOn.
  ///
  /// In en, this message translates to:
  /// **'Always on'**
  String get npAlwaysOn;

  /// No description provided for @npNote.
  ///
  /// In en, this message translates to:
  /// **'Booking updates are needed to run your appointment, so they stay on.'**
  String get npNote;

  /// No description provided for @deletionRequestedToast.
  ///
  /// In en, this message translates to:
  /// **'Deletion requested'**
  String get deletionRequestedToast;

  /// No description provided for @deleteT.
  ///
  /// In en, this message translates to:
  /// **'Delete your account'**
  String get deleteT;

  /// No description provided for @deleteB.
  ///
  /// In en, this message translates to:
  /// **'We will delete your account within 30 days. Until then you can cancel the request from your profile.'**
  String get deleteB;

  /// No description provided for @del1.
  ///
  /// In en, this message translates to:
  /// **'Your profile and saved addresses'**
  String get del1;

  /// No description provided for @del2.
  ///
  /// In en, this message translates to:
  /// **'Upcoming bookings, closed under the usual policy'**
  String get del2;

  /// No description provided for @del3.
  ///
  /// In en, this message translates to:
  /// **'Notification and marketing preferences'**
  String get del3;

  /// No description provided for @delKeep.
  ///
  /// In en, this message translates to:
  /// **'Receipts and payment records are kept for as long as the law requires.'**
  String get delKeep;

  /// No description provided for @delConfirm.
  ///
  /// In en, this message translates to:
  /// **'I understand this cannot be undone after 30 days.'**
  String get delConfirm;

  /// No description provided for @requestDeletion.
  ///
  /// In en, this message translates to:
  /// **'Request deletion'**
  String get requestDeletion;

  /// No description provided for @helpT.
  ///
  /// In en, this message translates to:
  /// **'How can we help?'**
  String get helpT;

  /// No description provided for @searchHelp.
  ///
  /// In en, this message translates to:
  /// **'Search questions'**
  String get searchHelp;

  /// No description provided for @noResultsT.
  ///
  /// In en, this message translates to:
  /// **'No matches'**
  String get noResultsT;

  /// No description provided for @noResultsB.
  ///
  /// In en, this message translates to:
  /// **'Try other words, or contact us.'**
  String get noResultsB;

  /// No description provided for @stillNeedHelp.
  ///
  /// In en, this message translates to:
  /// **'Still need help?'**
  String get stillNeedHelp;

  /// No description provided for @stillNeedHelpB.
  ///
  /// In en, this message translates to:
  /// **'Get in touch with us.'**
  String get stillNeedHelpB;

  /// No description provided for @contact.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get contact;

  /// No description provided for @contactT.
  ///
  /// In en, this message translates to:
  /// **'We\'re here to help'**
  String get contactT;

  /// No description provided for @contactHours.
  ///
  /// In en, this message translates to:
  /// **'Every day, 10:00 AM – 6:30 PM'**
  String get contactHours;

  /// No description provided for @tapCopy.
  ///
  /// In en, this message translates to:
  /// **'Tap to copy'**
  String get tapCopy;

  /// No description provided for @ourOffice.
  ///
  /// In en, this message translates to:
  /// **'Our office'**
  String get ourOffice;

  /// No description provided for @sendRequest.
  ///
  /// In en, this message translates to:
  /// **'Send a request'**
  String get sendRequest;

  /// No description provided for @quoteFor.
  ///
  /// In en, this message translates to:
  /// **'Quote: {svc}'**
  String quoteFor(Object svc);

  /// No description provided for @supportRequest.
  ///
  /// In en, this message translates to:
  /// **'Support request'**
  String get supportRequest;

  /// No description provided for @noRequestsT.
  ///
  /// In en, this message translates to:
  /// **'No requests'**
  String get noRequestsT;

  /// No description provided for @noRequestsB.
  ///
  /// In en, this message translates to:
  /// **'Requests and complaints you send appear here with their status.'**
  String get noRequestsB;

  /// No description provided for @openedOn.
  ///
  /// In en, this message translates to:
  /// **'Opened {date}'**
  String openedOn(Object date);

  /// No description provided for @tkOpen.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get tkOpen;

  /// No description provided for @tkInReview.
  ///
  /// In en, this message translates to:
  /// **'In review'**
  String get tkInReview;

  /// No description provided for @tkResolved.
  ///
  /// In en, this message translates to:
  /// **'Resolved'**
  String get tkResolved;

  /// No description provided for @tkDescOpen.
  ///
  /// In en, this message translates to:
  /// **'We have your request'**
  String get tkDescOpen;

  /// No description provided for @tkDescInReview.
  ///
  /// In en, this message translates to:
  /// **'Customer care looks into it'**
  String get tkDescInReview;

  /// No description provided for @tkDescResolved.
  ///
  /// In en, this message translates to:
  /// **'We tell you the outcome'**
  String get tkDescResolved;

  /// No description provided for @resResolvedReclean.
  ///
  /// In en, this message translates to:
  /// **'We sent the team back the next morning to finish the balcony glass, free of charge.'**
  String get resResolvedReclean;

  /// No description provided for @yourMessage.
  ///
  /// In en, this message translates to:
  /// **'Your message'**
  String get yourMessage;

  /// No description provided for @requestSent.
  ///
  /// In en, this message translates to:
  /// **'Request sent'**
  String get requestSent;

  /// No description provided for @newRequest.
  ///
  /// In en, this message translates to:
  /// **'New request'**
  String get newRequest;

  /// No description provided for @aboutBooking.
  ///
  /// In en, this message translates to:
  /// **'Which booking is this about?'**
  String get aboutBooking;

  /// No description provided for @notBooking.
  ///
  /// In en, this message translates to:
  /// **'Not about a booking'**
  String get notBooking;

  /// No description provided for @whatHappened.
  ///
  /// In en, this message translates to:
  /// **'What happened?'**
  String get whatHappened;

  /// No description provided for @tellUsMore.
  ///
  /// In en, this message translates to:
  /// **'Tell us more'**
  String get tellUsMore;

  /// No description provided for @tellUsMorePh.
  ///
  /// In en, this message translates to:
  /// **'What happened, and what would put it right?'**
  String get tellUsMorePh;

  /// No description provided for @addPhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get addPhoto;

  /// No description provided for @addPhotoB.
  ///
  /// In en, this message translates to:
  /// **'Add a photo'**
  String get addPhotoB;

  /// No description provided for @requestNote.
  ///
  /// In en, this message translates to:
  /// **'You get a reference number and can follow the status under My requests.'**
  String get requestNote;

  /// No description provided for @reviewThanks.
  ///
  /// In en, this message translates to:
  /// **'Thank you for your review'**
  String get reviewThanks;

  /// No description provided for @rvErrAlreadyReviewed.
  ///
  /// In en, this message translates to:
  /// **'You have already reviewed this booking.'**
  String get rvErrAlreadyReviewed;

  /// No description provided for @rvErrNotCompleted.
  ///
  /// In en, this message translates to:
  /// **'You can review a booking once it is completed.'**
  String get rvErrNotCompleted;

  /// No description provided for @howDid.
  ///
  /// In en, this message translates to:
  /// **'How did {names} do?'**
  String howDid(Object names);

  /// No description provided for @rateWord1.
  ///
  /// In en, this message translates to:
  /// **'Poor'**
  String get rateWord1;

  /// No description provided for @rateWord2.
  ///
  /// In en, this message translates to:
  /// **'Not great'**
  String get rateWord2;

  /// No description provided for @rateWord3.
  ///
  /// In en, this message translates to:
  /// **'Okay'**
  String get rateWord3;

  /// No description provided for @rateWord4.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get rateWord4;

  /// No description provided for @rateWord5.
  ///
  /// In en, this message translates to:
  /// **'Excellent'**
  String get rateWord5;

  /// No description provided for @whatWentWell.
  ///
  /// In en, this message translates to:
  /// **'What went well?'**
  String get whatWentWell;

  /// No description provided for @whatToImprove.
  ///
  /// In en, this message translates to:
  /// **'What could be better?'**
  String get whatToImprove;

  /// No description provided for @writeReview.
  ///
  /// In en, this message translates to:
  /// **'Write a review'**
  String get writeReview;

  /// No description provided for @writeReviewPh.
  ///
  /// In en, this message translates to:
  /// **'Share details that would help other customers and our team'**
  String get writeReviewPh;

  /// No description provided for @lowRatingNote.
  ///
  /// In en, this message translates to:
  /// **'We\'re sorry. If something went wrong, tell us and we\'ll put it right.'**
  String get lowRatingNote;

  /// No description provided for @submitReview.
  ///
  /// In en, this message translates to:
  /// **'Submit review'**
  String get submitReview;

  /// No description provided for @nfAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get nfAll;

  /// No description provided for @nfBookings.
  ///
  /// In en, this message translates to:
  /// **'Bookings'**
  String get nfBookings;

  /// No description provided for @nfSupport.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get nfSupport;

  /// No description provided for @nfOffers.
  ///
  /// In en, this message translates to:
  /// **'Offers'**
  String get nfOffers;

  /// No description provided for @noUpdatesT.
  ///
  /// In en, this message translates to:
  /// **'You\'re all caught up'**
  String get noUpdatesT;

  /// No description provided for @noUpdatesB.
  ///
  /// In en, this message translates to:
  /// **'Booking updates and reminders appear here.'**
  String get noUpdatesB;

  /// No description provided for @manageNotifications.
  ///
  /// In en, this message translates to:
  /// **'Manage notifications'**
  String get manageNotifications;

  /// No description provided for @nWelcomeT.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Cleany'**
  String get nWelcomeT;

  /// No description provided for @nWelcomeB.
  ///
  /// In en, this message translates to:
  /// **'Your first booking is 15% off. Book in about a minute.'**
  String get nWelcomeB;

  /// No description provided for @nBookingReceivedT.
  ///
  /// In en, this message translates to:
  /// **'Booking received'**
  String get nBookingReceivedT;

  /// No description provided for @nBookingReceivedB.
  ///
  /// In en, this message translates to:
  /// **'{svc} · {when}. We will confirm it shortly.'**
  String nBookingReceivedB(Object svc, Object when);

  /// No description provided for @nBookingConfirmedT.
  ///
  /// In en, this message translates to:
  /// **'Booking confirmed'**
  String get nBookingConfirmedT;

  /// No description provided for @nBookingConfirmedB.
  ///
  /// In en, this message translates to:
  /// **'{company} confirmed your {svc} on {when}.'**
  String nBookingConfirmedB(Object company, Object svc, Object when);

  /// No description provided for @nBookingAssignedT.
  ///
  /// In en, this message translates to:
  /// **'Your team is set'**
  String get nBookingAssignedT;

  /// No description provided for @nBookingAssignedB.
  ///
  /// In en, this message translates to:
  /// **'{names} will clean on {when}.'**
  String nBookingAssignedB(Object names, Object when);

  /// No description provided for @nBookingAssignedBTech.
  ///
  /// In en, this message translates to:
  /// **'{names} will come on {when}.'**
  String nBookingAssignedBTech(Object names, Object when);

  /// No description provided for @nReminderT.
  ///
  /// In en, this message translates to:
  /// **'Coming up: {svc}'**
  String nReminderT(Object svc);

  /// No description provided for @nReminderB.
  ///
  /// In en, this message translates to:
  /// **'{when} with {names}. Please make sure the team can get in.'**
  String nReminderB(Object when, Object names);

  /// No description provided for @nJobStartedT.
  ///
  /// In en, this message translates to:
  /// **'Cleaning has started'**
  String get nJobStartedT;

  /// No description provided for @nJobStartedB.
  ///
  /// In en, this message translates to:
  /// **'{name} has started your {svc}.'**
  String nJobStartedB(Object name, Object svc);

  /// No description provided for @nJobCompletedT.
  ///
  /// In en, this message translates to:
  /// **'Your clean is complete'**
  String get nJobCompletedT;

  /// No description provided for @nJobCompletedB.
  ///
  /// In en, this message translates to:
  /// **'How did {name} do? Rate your {svc} and see the receipt.'**
  String nJobCompletedB(Object name, Object svc);

  /// No description provided for @nTeamOnWayT.
  ///
  /// In en, this message translates to:
  /// **'Your team is on the way'**
  String get nTeamOnWayT;

  /// No description provided for @nTeamOnWayB.
  ///
  /// In en, this message translates to:
  /// **'{name} is on the way for your {svc}.'**
  String nTeamOnWayB(Object name, Object svc);

  /// No description provided for @nBookingCancelledT.
  ///
  /// In en, this message translates to:
  /// **'Booking cancelled'**
  String get nBookingCancelledT;

  /// No description provided for @nBookingCancelledB.
  ///
  /// In en, this message translates to:
  /// **'{svc} on {when} is cancelled.'**
  String nBookingCancelledB(Object svc, Object when);

  /// No description provided for @nFeeNote.
  ///
  /// In en, this message translates to:
  /// **'Cancellation fee: {fee}.'**
  String nFeeNote(Object fee);

  /// No description provided for @nCancelRequestedT.
  ///
  /// In en, this message translates to:
  /// **'Cancellation request sent'**
  String get nCancelRequestedT;

  /// No description provided for @nCancelRequestedB.
  ///
  /// In en, this message translates to:
  /// **'{company} will answer your request for {svc} on {when}.'**
  String nCancelRequestedB(Object company, Object svc, Object when);

  /// No description provided for @nFeeIfAccepted.
  ///
  /// In en, this message translates to:
  /// **'If accepted, a {fee} fee applies.'**
  String nFeeIfAccepted(Object fee);

  /// No description provided for @nCancelAcceptedT.
  ///
  /// In en, this message translates to:
  /// **'Cancellation accepted'**
  String get nCancelAcceptedT;

  /// No description provided for @nCancelAcceptedB.
  ///
  /// In en, this message translates to:
  /// **'{company} cancelled your {svc} on {when}.'**
  String nCancelAcceptedB(Object company, Object svc, Object when);

  /// No description provided for @nRefundNote.
  ///
  /// In en, this message translates to:
  /// **'{amount} is on its way back to your card.'**
  String nRefundNote(Object amount);

  /// No description provided for @nCancelDeclinedT.
  ///
  /// In en, this message translates to:
  /// **'Cancellation request declined'**
  String get nCancelDeclinedT;

  /// No description provided for @nCancelDeclinedB.
  ///
  /// In en, this message translates to:
  /// **'{company} declined your request, so {svc} on {when} goes ahead. You can still reschedule.'**
  String nCancelDeclinedB(Object company, Object svc, Object when);

  /// No description provided for @nBookingRescheduledT.
  ///
  /// In en, this message translates to:
  /// **'New time requested'**
  String get nBookingRescheduledT;

  /// No description provided for @nBookingRescheduledB.
  ///
  /// In en, this message translates to:
  /// **'We\'re confirming {when}.'**
  String nBookingRescheduledB(Object when);

  /// No description provided for @nDiffMore.
  ///
  /// In en, this message translates to:
  /// **'{amount} extra charged to your card.'**
  String nDiffMore(Object amount);

  /// No description provided for @nDiffLess.
  ///
  /// In en, this message translates to:
  /// **'{amount} refunded to your card.'**
  String nDiffLess(Object amount);

  /// No description provided for @nBookingUnableT.
  ///
  /// In en, this message translates to:
  /// **'We can\'t make this time'**
  String get nBookingUnableT;

  /// No description provided for @nBookingUnableB.
  ///
  /// In en, this message translates to:
  /// **'No team at {company} is free for {when}. There\'s nothing to pay.'**
  String nBookingUnableB(Object company, Object when);

  /// No description provided for @nRefundStartedT.
  ///
  /// In en, this message translates to:
  /// **'Refund started'**
  String get nRefundStartedT;

  /// No description provided for @nRefundStartedB.
  ///
  /// In en, this message translates to:
  /// **'{amount} is on its way back to your card.'**
  String nRefundStartedB(Object amount);

  /// No description provided for @nRefundDoneT.
  ///
  /// In en, this message translates to:
  /// **'Refund complete'**
  String get nRefundDoneT;

  /// No description provided for @nRefundDoneB.
  ///
  /// In en, this message translates to:
  /// **'{amount} has been refunded to your card.'**
  String nRefundDoneB(Object amount);

  /// No description provided for @nTicketCreatedT.
  ///
  /// In en, this message translates to:
  /// **'Request {ref} received'**
  String nTicketCreatedT(Object ref);

  /// No description provided for @nTicketCreatedB.
  ///
  /// In en, this message translates to:
  /// **'Customer care will review it shortly.'**
  String get nTicketCreatedB;

  /// No description provided for @nTicketUpdateT.
  ///
  /// In en, this message translates to:
  /// **'Request {ref} in review'**
  String nTicketUpdateT(Object ref);

  /// No description provided for @nTicketUpdateB.
  ///
  /// In en, this message translates to:
  /// **'A member of our team is looking into it.'**
  String get nTicketUpdateB;

  /// No description provided for @nTicketResolvedT.
  ///
  /// In en, this message translates to:
  /// **'Request {ref} resolved'**
  String nTicketResolvedT(Object ref);

  /// No description provided for @nTicketResolvedB.
  ///
  /// In en, this message translates to:
  /// **'Tap to see what we did.'**
  String get nTicketResolvedB;

  /// No description provided for @nQuoteReceivedT.
  ///
  /// In en, this message translates to:
  /// **'Inspection request {ref}'**
  String nQuoteReceivedT(Object ref);

  /// No description provided for @nQuoteReceivedB.
  ///
  /// In en, this message translates to:
  /// **'{company} will call you to arrange a site visit: {quotes}.'**
  String nQuoteReceivedB(Object company, Object quotes);

  /// No description provided for @nQuoteUpdateT.
  ///
  /// In en, this message translates to:
  /// **'We\'re on it'**
  String get nQuoteUpdateT;

  /// No description provided for @nQuoteUpdateB.
  ///
  /// In en, this message translates to:
  /// **'{company} will call you shortly about {ref}.'**
  String nQuoteUpdateB(Object company, Object ref);

  /// No description provided for @nPromoMorningT.
  ///
  /// In en, this message translates to:
  /// **'Morning saver: 10% off'**
  String get nPromoMorningT;

  /// No description provided for @nPromoMorningB.
  ///
  /// In en, this message translates to:
  /// **'Choose the morning, Sunday to Wednesday, and save automatically.'**
  String get nPromoMorningB;

  /// No description provided for @nDeletionRequestedT.
  ///
  /// In en, this message translates to:
  /// **'Account deletion requested'**
  String get nDeletionRequestedT;

  /// No description provided for @nDeletionRequestedB.
  ///
  /// In en, this message translates to:
  /// **'We will complete it within 30 days. You can cancel from your profile.'**
  String get nDeletionRequestedB;

  /// No description provided for @nJobAssignedT.
  ///
  /// In en, this message translates to:
  /// **'New job assigned'**
  String get nJobAssignedT;

  /// No description provided for @nJobAssignedB.
  ///
  /// In en, this message translates to:
  /// **'{svc} · {when} · {area}'**
  String nJobAssignedB(Object svc, Object when, Object area);

  /// No description provided for @nJobChangedT.
  ///
  /// In en, this message translates to:
  /// **'Job rescheduled'**
  String get nJobChangedT;

  /// No description provided for @nJobChangedB.
  ///
  /// In en, this message translates to:
  /// **'{ref} has a new time. Check your schedule.'**
  String nJobChangedB(Object ref);

  /// No description provided for @nJobCancelledT.
  ///
  /// In en, this message translates to:
  /// **'Job cancelled'**
  String get nJobCancelledT;

  /// No description provided for @nJobCancelledB.
  ///
  /// In en, this message translates to:
  /// **'{ref} on {when} was cancelled.'**
  String nJobCancelledB(Object ref, Object when);

  /// No description provided for @nJobReminderT.
  ///
  /// In en, this message translates to:
  /// **'Next job in under an hour'**
  String get nJobReminderT;

  /// No description provided for @nJobReminderB.
  ///
  /// In en, this message translates to:
  /// **'{svc} at {time} · {area}'**
  String nJobReminderB(Object svc, Object time, Object area);

  /// No description provided for @nIssueAckT.
  ///
  /// In en, this message translates to:
  /// **'Supervisor notified'**
  String get nIssueAckT;

  /// No description provided for @nIssueAckB.
  ///
  /// In en, this message translates to:
  /// **'We received your report for {ref}: {type}.'**
  String nIssueAckB(Object ref, Object type);

  /// No description provided for @tabTop10.
  ///
  /// In en, this message translates to:
  /// **'Top 10'**
  String get tabTop10;

  /// No description provided for @notificationsT.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsT;

  /// No description provided for @notificationsUnread.
  ///
  /// In en, this message translates to:
  /// **'Notifications, {n} unread'**
  String notificationsUnread(Object n);

  /// No description provided for @hotline.
  ///
  /// In en, this message translates to:
  /// **'Hotline and help'**
  String get hotline;

  /// No description provided for @categoriesE.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categoriesE;

  /// No description provided for @categoriesT.
  ///
  /// In en, this message translates to:
  /// **'Cleaning or maintenance?'**
  String get categoriesT;

  /// No description provided for @featuredE.
  ///
  /// In en, this message translates to:
  /// **'Featured companies'**
  String get featuredE;

  /// No description provided for @featuredT.
  ///
  /// In en, this message translates to:
  /// **'Cleany\'s partner companies'**
  String get featuredT;

  /// No description provided for @fromRate.
  ///
  /// In en, this message translates to:
  /// **'From {v}/hr'**
  String fromRate(Object v);

  /// No description provided for @rateShort.
  ///
  /// In en, this message translates to:
  /// **'{v}/hr'**
  String rateShort(Object v);

  /// No description provided for @hourWord.
  ///
  /// In en, this message translates to:
  /// **'hr'**
  String get hourWord;

  /// No description provided for @currencyShort.
  ///
  /// In en, this message translates to:
  /// **'QAR'**
  String get currencyShort;

  /// No description provided for @freeInspection.
  ///
  /// In en, this message translates to:
  /// **'Inspection first'**
  String get freeInspection;

  /// No description provided for @inspectionFree.
  ///
  /// In en, this message translates to:
  /// **'Free inspection'**
  String get inspectionFree;

  /// No description provided for @inspectionFee.
  ///
  /// In en, this message translates to:
  /// **'Inspection {v}'**
  String inspectionFee(String v);

  /// No description provided for @quoteAfterFreeInspection.
  ///
  /// In en, this message translates to:
  /// **'Free inspection, then a quotation'**
  String get quoteAfterFreeInspection;

  /// No description provided for @companiesT.
  ///
  /// In en, this message translates to:
  /// **'Partner companies'**
  String get companiesT;

  /// No description provided for @companiesSub.
  ///
  /// In en, this message translates to:
  /// **'Book a partner from its own page.'**
  String get companiesSub;

  /// No description provided for @searchCompanies.
  ///
  /// In en, this message translates to:
  /// **'Companies'**
  String get searchCompanies;

  /// No description provided for @fCleaning.
  ///
  /// In en, this message translates to:
  /// **'Cleaning'**
  String get fCleaning;

  /// No description provided for @noCompaniesT.
  ///
  /// In en, this message translates to:
  /// **'No companies match'**
  String get noCompaniesT;

  /// No description provided for @noCompaniesB.
  ///
  /// In en, this message translates to:
  /// **'Try another search or category.'**
  String get noCompaniesB;

  /// No description provided for @coServices.
  ///
  /// In en, this message translates to:
  /// **'Services'**
  String get coServices;

  /// No description provided for @coReviews.
  ///
  /// In en, this message translates to:
  /// **'Reviews'**
  String get coReviews;

  /// No description provided for @coAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get coAbout;

  /// No description provided for @coJobs.
  ///
  /// In en, this message translates to:
  /// **'Jobs done'**
  String get coJobs;

  /// No description provided for @coRating.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get coRating;

  /// No description provided for @coConfirms.
  ///
  /// In en, this message translates to:
  /// **'Confirms in'**
  String get coConfirms;

  /// No description provided for @coConfirmsV.
  ///
  /// In en, this message translates to:
  /// **'~{n} min'**
  String coConfirmsV(Object n);

  /// No description provided for @coSince.
  ///
  /// In en, this message translates to:
  /// **'In Qatar since'**
  String get coSince;

  /// No description provided for @coLanguages.
  ///
  /// In en, this message translates to:
  /// **'Languages'**
  String get coLanguages;

  /// No description provided for @coHours.
  ///
  /// In en, this message translates to:
  /// **'Working hours'**
  String get coHours;

  /// No description provided for @coHoursV.
  ///
  /// In en, this message translates to:
  /// **'Daily 8:00 AM – 8:00 PM · Friday from 1:00 PM'**
  String get coHoursV;

  /// No description provided for @coAreas.
  ///
  /// In en, this message translates to:
  /// **'Areas'**
  String get coAreas;

  /// No description provided for @coAreasV.
  ///
  /// In en, this message translates to:
  /// **'All Cleany service areas'**
  String get coAreasV;

  /// No description provided for @coCheckedT.
  ///
  /// In en, this message translates to:
  /// **'Checked by Cleany'**
  String get coCheckedT;

  /// No description provided for @coCheckedB.
  ///
  /// In en, this message translates to:
  /// **'Trade licence and team records checked before joining. Ratings come only from customers who booked.'**
  String get coCheckedB;

  /// No description provided for @coInhouseB.
  ///
  /// In en, this message translates to:
  /// **'Employed, trained and supervised by Cleany.'**
  String get coInhouseB;

  /// No description provided for @coGroup.
  ///
  /// In en, this message translates to:
  /// **'Part of TAM Holding Group'**
  String get coGroup;

  /// No description provided for @coOffer.
  ///
  /// In en, this message translates to:
  /// **'{pct}% off {svc}'**
  String coOffer(Object pct, Object svc);

  /// No description provided for @coRatingBased.
  ///
  /// In en, this message translates to:
  /// **'Based on {n} reviews'**
  String coRatingBased(Object n);

  /// No description provided for @coYourReview.
  ///
  /// In en, this message translates to:
  /// **'Your review'**
  String get coYourReview;

  /// No description provided for @coQuoteOnly.
  ///
  /// In en, this message translates to:
  /// **'Quotes after an inspection'**
  String get coQuoteOnly;

  /// No description provided for @pickCoService.
  ///
  /// In en, this message translates to:
  /// **'Which service?'**
  String get pickCoService;

  /// No description provided for @byCompany.
  ///
  /// In en, this message translates to:
  /// **'by {name}'**
  String byCompany(Object name);

  /// No description provided for @company.
  ///
  /// In en, this message translates to:
  /// **'Company'**
  String get company;

  /// No description provided for @top10E.
  ///
  /// In en, this message translates to:
  /// **'Top 10'**
  String get top10E;

  /// No description provided for @top10T.
  ///
  /// In en, this message translates to:
  /// **'Top 10 companies'**
  String get top10T;

  /// No description provided for @top10Sub.
  ///
  /// In en, this message translates to:
  /// **'The ten best partner companies on Cleany right now.'**
  String get top10Sub;

  /// No description provided for @top10HomeT.
  ///
  /// In en, this message translates to:
  /// **'Top-rated partner companies'**
  String get top10HomeT;

  /// No description provided for @top10HowT.
  ///
  /// In en, this message translates to:
  /// **'How the ranking works:'**
  String get top10HowT;

  /// No description provided for @top10HowB.
  ///
  /// In en, this message translates to:
  /// **'companies are ranked by customer rating, number of reviews and completed jobs. A rating from a few reviews counts for less. Companies can\'t pay for a place.'**
  String get top10HowB;

  /// No description provided for @top10First.
  ///
  /// In en, this message translates to:
  /// **'Top rated'**
  String get top10First;

  /// No description provided for @top10Foot.
  ///
  /// In en, this message translates to:
  /// **'Updated as customers rate their visits. These are sample companies until real partners join through the partner application.'**
  String get top10Foot;

  /// No description provided for @top10Rank.
  ///
  /// In en, this message translates to:
  /// **'#{n} in the Top 10'**
  String top10Rank(Object n);

  /// No description provided for @rankLabel.
  ///
  /// In en, this message translates to:
  /// **'Rank {n}'**
  String rankLabel(Object n);

  /// No description provided for @seeTop10.
  ///
  /// In en, this message translates to:
  /// **'See the full Top 10'**
  String get seeTop10;

  /// No description provided for @nReviewsShort.
  ///
  /// In en, this message translates to:
  /// **'{n} reviews'**
  String nReviewsShort(Object n);

  /// No description provided for @nJobsShort.
  ///
  /// In en, this message translates to:
  /// **'{n} jobs'**
  String nJobsShort(Object n);

  /// No description provided for @allCompanies.
  ///
  /// In en, this message translates to:
  /// **'All partner companies'**
  String get allCompanies;

  /// No description provided for @ctaTop10.
  ///
  /// In en, this message translates to:
  /// **'See the Top 10'**
  String get ctaTop10;

  /// No description provided for @cleanyServices.
  ///
  /// In en, this message translates to:
  /// **'Cleany Services'**
  String get cleanyServices;

  /// No description provided for @cleanyServicesSub.
  ///
  /// In en, this message translates to:
  /// **'Cleaning and maintenance services from Cleany.'**
  String get cleanyServicesSub;

  /// No description provided for @cleanyServicesStrip.
  ///
  /// In en, this message translates to:
  /// **'Cleaning and maintenance from Cleany'**
  String get cleanyServicesStrip;

  /// No description provided for @cleanyCleaningE.
  ///
  /// In en, this message translates to:
  /// **'Cleany cleaning'**
  String get cleanyCleaningE;

  /// No description provided for @cleanyMaintE.
  ///
  /// In en, this message translates to:
  /// **'Cleany maintenance'**
  String get cleanyMaintE;

  /// No description provided for @cleaningServices.
  ///
  /// In en, this message translates to:
  /// **'Cleaning services'**
  String get cleaningServices;

  /// No description provided for @maintenanceServices.
  ///
  /// In en, this message translates to:
  /// **'Maintenance services'**
  String get maintenanceServices;

  /// No description provided for @nServicesBook.
  ///
  /// In en, this message translates to:
  /// **'{n} services · book by the hour'**
  String nServicesBook(Object n);

  /// No description provided for @nServicesInspect.
  ///
  /// In en, this message translates to:
  /// **'{n} services · inspection first'**
  String nServicesInspect(Object n);

  /// No description provided for @byCleany.
  ///
  /// In en, this message translates to:
  /// **'By Cleany'**
  String get byCleany;

  /// No description provided for @requestQuoteLong.
  ///
  /// In en, this message translates to:
  /// **'Request an inspection'**
  String get requestQuoteLong;

  /// No description provided for @maintTickNote.
  ///
  /// In en, this message translates to:
  /// **'Tick one or more services. One inspection covers them all, then you get a clear quote.'**
  String get maintTickNote;

  /// No description provided for @maintPickShort.
  ///
  /// In en, this message translates to:
  /// **'Tick services'**
  String get maintPickShort;

  /// No description provided for @requestInspectionShort.
  ///
  /// In en, this message translates to:
  /// **'Request inspection'**
  String get requestInspectionShort;

  /// No description provided for @nServicesTicked.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{{n} service} other{{n} services}}'**
  String nServicesTicked(int n);

  /// No description provided for @multiCtaT.
  ///
  /// In en, this message translates to:
  /// **'Several services in one visit'**
  String get multiCtaT;

  /// No description provided for @multiCtaB.
  ///
  /// In en, this message translates to:
  /// **'One team, one time and one total, up to {n} hours.'**
  String multiCtaB(Object n);

  /// No description provided for @sampleCompaniesNote.
  ///
  /// In en, this message translates to:
  /// **'Partner companies shown here are sample data until real companies join through the partner application.'**
  String get sampleCompaniesNote;

  /// No description provided for @fQuotes.
  ///
  /// In en, this message translates to:
  /// **'Inspection first'**
  String get fQuotes;

  /// No description provided for @coTickHint.
  ///
  /// In en, this message translates to:
  /// **'Tick one or more services. Several are done in one visit, with one total.'**
  String get coTickHint;

  /// No description provided for @coTickFirst.
  ///
  /// In en, this message translates to:
  /// **'Tick the services you want first.'**
  String get coTickFirst;

  /// No description provided for @coTickQuoteFirst.
  ///
  /// In en, this message translates to:
  /// **'Tick the services you need an inspection for.'**
  String get coTickQuoteFirst;

  /// No description provided for @chooseServices.
  ///
  /// In en, this message translates to:
  /// **'Choose services'**
  String get chooseServices;

  /// No description provided for @bookNServices.
  ///
  /// In en, this message translates to:
  /// **'Book {n} services'**
  String bookNServices(int n);

  /// No description provided for @coChangesT.
  ///
  /// In en, this message translates to:
  /// **'Changes and cancellations'**
  String get coChangesT;

  /// No description provided for @coChangesCleany.
  ///
  /// In en, this message translates to:
  /// **'Reschedule until {h} hours before the start.'**
  String coChangesCleany(Object h);

  /// No description provided for @coChangesPartner.
  ///
  /// In en, this message translates to:
  /// **'Reschedule until {r} hours before. To cancel, send a request; if the company accepts within {h} hours of the start, a {pct}% fee applies.'**
  String coChangesPartner(Object r, Object h, Object pct);

  /// No description provided for @providedBy.
  ///
  /// In en, this message translates to:
  /// **'Provided by'**
  String get providedBy;

  /// No description provided for @bookedVia.
  ///
  /// In en, this message translates to:
  /// **'Booked through Cleany'**
  String get bookedVia;

  /// No description provided for @kvDiscountProvider.
  ///
  /// In en, this message translates to:
  /// **'Company offer −{pct}%'**
  String kvDiscountProvider(Object pct);

  /// No description provided for @teamCompany.
  ///
  /// In en, this message translates to:
  /// **'{company} team'**
  String teamCompany(Object company);

  /// No description provided for @updatesSub.
  ///
  /// In en, this message translates to:
  /// **'Offers, news and tips from Cleany and its companies'**
  String get updatesSub;

  /// No description provided for @fkAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get fkAll;

  /// No description provided for @fkOffer.
  ///
  /// In en, this message translates to:
  /// **'Offers'**
  String get fkOffer;

  /// No description provided for @fkNews.
  ///
  /// In en, this message translates to:
  /// **'News'**
  String get fkNews;

  /// No description provided for @fkTip.
  ///
  /// In en, this message translates to:
  /// **'Tips'**
  String get fkTip;

  /// No description provided for @kOffer.
  ///
  /// In en, this message translates to:
  /// **'Offer'**
  String get kOffer;

  /// No description provided for @kNews.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get kNews;

  /// No description provided for @kTip.
  ///
  /// In en, this message translates to:
  /// **'Tip'**
  String get kTip;

  /// No description provided for @newBadge.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get newBadge;

  /// No description provided for @ctaCompany.
  ///
  /// In en, this message translates to:
  /// **'View company'**
  String get ctaCompany;

  /// No description provided for @ctaBook.
  ///
  /// In en, this message translates to:
  /// **'Book now'**
  String get ctaBook;

  /// No description provided for @ctaCategory.
  ///
  /// In en, this message translates to:
  /// **'See services'**
  String get ctaCategory;

  /// No description provided for @manageOffers.
  ///
  /// In en, this message translates to:
  /// **'Offer notifications'**
  String get manageOffers;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get takePhoto;

  /// No description provided for @choosePhotos.
  ///
  /// In en, this message translates to:
  /// **'Choose photos'**
  String get choosePhotos;

  /// No description provided for @photosHint.
  ///
  /// In en, this message translates to:
  /// **'Up to {max} photos. They help us understand the issue.'**
  String photosHint(Object max);

  /// No description provided for @photosCount.
  ///
  /// In en, this message translates to:
  /// **'{n} of {max} photos'**
  String photosCount(Object n, Object max);

  /// No description provided for @photoN.
  ///
  /// In en, this message translates to:
  /// **'Photo {n}'**
  String photoN(Object n);

  /// No description provided for @removePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get removePhoto;

  /// No description provided for @issuePhotos.
  ///
  /// In en, this message translates to:
  /// **'Photos of the issue'**
  String get issuePhotos;

  /// No description provided for @yourPhotos.
  ///
  /// In en, this message translates to:
  /// **'Your photos'**
  String get yourPhotos;

  /// No description provided for @contactNumber.
  ///
  /// In en, this message translates to:
  /// **'Contact number'**
  String get contactNumber;

  /// No description provided for @contactNumberQuoteCo.
  ///
  /// In en, this message translates to:
  /// **'{company} calls this number to arrange the inspection.'**
  String contactNumberQuoteCo(Object company);

  /// No description provided for @contactNumberSupport.
  ///
  /// In en, this message translates to:
  /// **'Customer care calls this number if they need more details.'**
  String get contactNumberSupport;

  /// No description provided for @companyCallsOn.
  ///
  /// In en, this message translates to:
  /// **'{company} will call you on {phone}.'**
  String companyCallsOn(Object company, Object phone);

  /// No description provided for @careCallsOn.
  ///
  /// In en, this message translates to:
  /// **'Customer care will call you on {phone} if needed.'**
  String careCallsOn(Object phone);

  /// No description provided for @contactSub.
  ///
  /// In en, this message translates to:
  /// **'Every day, 10:00 AM – 6:30 PM'**
  String get contactSub;

  /// No description provided for @callUs.
  ///
  /// In en, this message translates to:
  /// **'Call us'**
  String get callUs;

  /// No description provided for @emailUs.
  ///
  /// In en, this message translates to:
  /// **'Email us'**
  String get emailUs;

  /// No description provided for @copyNumber.
  ///
  /// In en, this message translates to:
  /// **'Copy number'**
  String get copyNumber;

  /// No description provided for @copyEmail.
  ///
  /// In en, this message translates to:
  /// **'Copy email'**
  String get copyEmail;

  /// No description provided for @sendRequestB.
  ///
  /// In en, this message translates to:
  /// **'Report an issue or ask for something, with photos'**
  String get sendRequestB;

  /// No description provided for @myRequestsB.
  ///
  /// In en, this message translates to:
  /// **'Follow what you have sent'**
  String get myRequestsB;

  /// No description provided for @payLater.
  ///
  /// In en, this message translates to:
  /// **'Pay later'**
  String get payLater;

  /// No description provided for @pmNow.
  ///
  /// In en, this message translates to:
  /// **'Pay now'**
  String get pmNow;

  /// No description provided for @pmNowB.
  ///
  /// In en, this message translates to:
  /// **'Card online, before the visit'**
  String get pmNowB;

  /// No description provided for @pmLater.
  ///
  /// In en, this message translates to:
  /// **'Pay later'**
  String get pmLater;

  /// No description provided for @pmLaterB.
  ///
  /// In en, this message translates to:
  /// **'Card to the team, or a link after'**
  String get pmLaterB;

  /// No description provided for @pmCod.
  ///
  /// In en, this message translates to:
  /// **'Cash after the visit'**
  String get pmCod;

  /// No description provided for @pmCodB.
  ///
  /// In en, this message translates to:
  /// **'Cash to the team when done'**
  String get pmCodB;

  /// No description provided for @payCod.
  ///
  /// In en, this message translates to:
  /// **'Cash after the visit'**
  String get payCod;

  /// No description provided for @payNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing to pay'**
  String get payNothing;

  /// No description provided for @payCodV.
  ///
  /// In en, this message translates to:
  /// **'Pay {v} in cash to the team when the job is done'**
  String payCodV(Object v);

  /// No description provided for @payCodHow.
  ///
  /// In en, this message translates to:
  /// **'Cash after the visit · pay the team when the job is done'**
  String get payCodHow;

  /// No description provided for @payLaterT.
  ///
  /// In en, this message translates to:
  /// **'Pay after the service'**
  String get payLaterT;

  /// No description provided for @payLaterSub.
  ///
  /// In en, this message translates to:
  /// **'Nothing is charged now. Choose how you will pay when the team has finished.'**
  String get payLaterSub;

  /// No description provided for @plDueLabel.
  ///
  /// In en, this message translates to:
  /// **'Due after the service'**
  String get plDueLabel;

  /// No description provided for @plNothingNow.
  ///
  /// In en, this message translates to:
  /// **'Nothing charged today'**
  String get plNothingNow;

  /// No description provided for @plChooseT.
  ///
  /// In en, this message translates to:
  /// **'How will you pay?'**
  String get plChooseT;

  /// No description provided for @plCard.
  ///
  /// In en, this message translates to:
  /// **'Card to the team'**
  String get plCard;

  /// No description provided for @plCardB.
  ///
  /// In en, this message translates to:
  /// **'The team brings a card machine. Tap or insert your card when they finish.'**
  String get plCardB;

  /// No description provided for @plLink.
  ///
  /// In en, this message translates to:
  /// **'Payment link'**
  String get plLink;

  /// No description provided for @plLinkB.
  ///
  /// In en, this message translates to:
  /// **'When the job is done we send a secure link to your phone and the app. Pay by card within 24 hours.'**
  String get plLinkB;

  /// No description provided for @plCodHint.
  ///
  /// In en, this message translates to:
  /// **'Paying in cash? Choose Cash after the visit on the review page.'**
  String get plCodHint;

  /// No description provided for @plHow.
  ///
  /// In en, this message translates to:
  /// **'How it works'**
  String get plHow;

  /// No description provided for @plHow1.
  ///
  /// In en, this message translates to:
  /// **'Book now. Your booking is confirmed the same way as with Pay now.'**
  String get plHow1;

  /// No description provided for @plHow2.
  ///
  /// In en, this message translates to:
  /// **'The team does the job. You pay only after they have finished.'**
  String get plHow2;

  /// No description provided for @plHow3.
  ///
  /// In en, this message translates to:
  /// **'Plans change? Reschedule from Bookings until {h} hours before the start.'**
  String plHow3(Object h);

  /// No description provided for @plHow3Any.
  ///
  /// In en, this message translates to:
  /// **'Plans change? Reschedule from Bookings.'**
  String get plHow3Any;

  /// No description provided for @plContinue.
  ///
  /// In en, this message translates to:
  /// **'Use this'**
  String get plContinue;

  /// No description provided for @payLaterHow.
  ///
  /// In en, this message translates to:
  /// **'Pay later · {how}'**
  String payLaterHow(Object how);

  /// No description provided for @payAfterV.
  ///
  /// In en, this message translates to:
  /// **'You pay {v} after the service'**
  String payAfterV(Object v);

  /// No description provided for @plChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get plChange;

  /// No description provided for @plPaidCashTeam.
  ///
  /// In en, this message translates to:
  /// **'Paid in cash to the team'**
  String get plPaidCashTeam;

  /// No description provided for @plPaidCardTeam.
  ///
  /// In en, this message translates to:
  /// **'Paid by card to the team'**
  String get plPaidCardTeam;

  /// No description provided for @payDueT.
  ///
  /// In en, this message translates to:
  /// **'Payment due'**
  String get payDueT;

  /// No description provided for @payDueB.
  ///
  /// In en, this message translates to:
  /// **'Pay {v} for this booking by card.'**
  String payDueB(Object v);

  /// No description provided for @payDueBtn.
  ///
  /// In en, this message translates to:
  /// **'Pay {v} now'**
  String payDueBtn(Object v);

  /// No description provided for @payDueDone.
  ///
  /// In en, this message translates to:
  /// **'Payment received. Thank you!'**
  String get payDueDone;

  /// No description provided for @payStepRecord.
  ///
  /// In en, this message translates to:
  /// **'Recording your payment'**
  String get payStepRecord;

  /// No description provided for @payErrNothingDue.
  ///
  /// In en, this message translates to:
  /// **'There is nothing left to pay for this booking.'**
  String get payErrNothingDue;

  /// No description provided for @linkAfterJob.
  ///
  /// In en, this message translates to:
  /// **'Payment link after the job'**
  String get linkAfterJob;

  /// No description provided for @reschedNewTotalLater.
  ///
  /// In en, this message translates to:
  /// **'New total: {v}, paid after the service.'**
  String reschedNewTotalLater(Object v);

  /// No description provided for @nDiffMoreLater.
  ///
  /// In en, this message translates to:
  /// **'The new total is {amount} higher, paid after the service.'**
  String nDiffMoreLater(Object amount);

  /// No description provided for @nDiffLessLater.
  ///
  /// In en, this message translates to:
  /// **'The new total is {amount} lower, paid after the service.'**
  String nDiffLessLater(Object amount);

  /// No description provided for @nPayLinkT.
  ///
  /// In en, this message translates to:
  /// **'Your payment link is ready'**
  String get nPayLinkT;

  /// No description provided for @nPayLinkB.
  ///
  /// In en, this message translates to:
  /// **'Pay {amount} for your {svc}. Tap to pay securely by card.'**
  String nPayLinkB(Object amount, Object svc);

  /// No description provided for @cardToCollect.
  ///
  /// In en, this message translates to:
  /// **'Take card payment after the job'**
  String get cardToCollect;

  /// No description provided for @cardCollected.
  ///
  /// In en, this message translates to:
  /// **'Card payment taken'**
  String get cardCollected;

  /// No description provided for @cardCollectedBtn.
  ///
  /// In en, this message translates to:
  /// **'Card payment taken'**
  String get cardCollectedBtn;

  /// No description provided for @takeCardT.
  ///
  /// In en, this message translates to:
  /// **'Take card payment'**
  String get takeCardT;

  /// No description provided for @takeCardB.
  ///
  /// In en, this message translates to:
  /// **'Use the card machine to take {v} from {name}.'**
  String takeCardB(Object v, Object name);

  /// No description provided for @linkNothing.
  ///
  /// In en, this message translates to:
  /// **'Customer pays by payment link after the job. Nothing to collect.'**
  String get linkNothing;

  /// No description provided for @tagCollectCard.
  ///
  /// In en, this message translates to:
  /// **'Card {v}'**
  String tagCollectCard(Object v);

  /// No description provided for @tagPayLink.
  ///
  /// In en, this message translates to:
  /// **'Pays by link'**
  String get tagPayLink;

  /// No description provided for @toCollect.
  ///
  /// In en, this message translates to:
  /// **'to collect'**
  String get toCollect;

  /// No description provided for @jiService.
  ///
  /// In en, this message translates to:
  /// **'Service'**
  String get jiService;

  /// No description provided for @jiServices.
  ///
  /// In en, this message translates to:
  /// **'Services · one visit'**
  String get jiServices;

  /// No description provided for @jiServicesInVisit.
  ///
  /// In en, this message translates to:
  /// **'{n} services in this visit'**
  String jiServicesInVisit(int n);

  /// No description provided for @jiOneChecklist.
  ///
  /// In en, this message translates to:
  /// **'One checklist covers every service in this visit.'**
  String get jiOneChecklist;

  /// No description provided for @jiLength.
  ///
  /// In en, this message translates to:
  /// **'Length'**
  String get jiLength;

  /// No description provided for @jiCustomer.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get jiCustomer;

  /// No description provided for @jiWhere.
  ///
  /// In en, this message translates to:
  /// **'Where'**
  String get jiWhere;

  /// No description provided for @jiTeam.
  ///
  /// In en, this message translates to:
  /// **'Team'**
  String get jiTeam;

  /// No description provided for @jiPayment.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get jiPayment;

  /// No description provided for @jiHasNotes.
  ///
  /// In en, this message translates to:
  /// **'Customer notes'**
  String get jiHasNotes;

  /// No description provided for @jiYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get jiYou;

  /// No description provided for @bfTitle.
  ///
  /// In en, this message translates to:
  /// **'Book a service'**
  String get bfTitle;

  /// No description provided for @bfTitleCo.
  ///
  /// In en, this message translates to:
  /// **'Book with {company}'**
  String bfTitleCo(Object company);

  /// No description provided for @bfStep.
  ///
  /// In en, this message translates to:
  /// **'Step {n} of 6'**
  String bfStep(Object n);

  /// No description provided for @bfSend.
  ///
  /// In en, this message translates to:
  /// **'Confirm booking request'**
  String get bfSend;

  /// No description provided for @bfSendPay.
  ///
  /// In en, this message translates to:
  /// **'Continue to payment'**
  String get bfSendPay;

  /// No description provided for @bfPrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get bfPrice;

  /// No description provided for @bfQuote.
  ///
  /// In en, this message translates to:
  /// **'Quotation'**
  String get bfQuote;

  /// No description provided for @bfQuoteFree.
  ///
  /// In en, this message translates to:
  /// **'A technician visits first, then you get a quotation'**
  String get bfQuoteFree;

  /// No description provided for @bfAcctNote.
  ///
  /// In en, this message translates to:
  /// **'From your account. Changes here apply to this booking only.'**
  String get bfAcctNote;

  /// No description provided for @bfPickCat.
  ///
  /// In en, this message translates to:
  /// **'What do you need?'**
  String get bfPickCat;

  /// No description provided for @bfGrpCleaning.
  ///
  /// In en, this message translates to:
  /// **'Cleaning'**
  String get bfGrpCleaning;

  /// No description provided for @bfGrpMaint.
  ///
  /// In en, this message translates to:
  /// **'Maintenance and repairs'**
  String get bfGrpMaint;

  /// No description provided for @bfGrpMore.
  ///
  /// In en, this message translates to:
  /// **'Facility and support'**
  String get bfGrpMore;

  /// No description provided for @bfTypesMulti.
  ///
  /// In en, this message translates to:
  /// **'Choose one or more. One team does them all in one visit.'**
  String get bfTypesMulti;

  /// No description provided for @bfTypesMultiQ.
  ///
  /// In en, this message translates to:
  /// **'Choose one or more. One request, one quotation.'**
  String get bfTypesMultiQ;

  /// No description provided for @bfTypesMax.
  ///
  /// In en, this message translates to:
  /// **'Up to {n} in one request'**
  String bfTypesMax(Object n);

  /// No description provided for @bfRate.
  ///
  /// In en, this message translates to:
  /// **'{v} per worker-hour'**
  String bfRate(Object v);

  /// No description provided for @bfRateFrom.
  ///
  /// In en, this message translates to:
  /// **'From {v} per worker-hour'**
  String bfRateFrom(Object v);

  /// No description provided for @bfByQuote.
  ///
  /// In en, this message translates to:
  /// **'Priced by quotation'**
  String get bfByQuote;

  /// No description provided for @bfCatChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get bfCatChange;

  /// No description provided for @bfOnlyPartner.
  ///
  /// In en, this message translates to:
  /// **'{company} offers these services'**
  String bfOnlyPartner(Object company);

  /// No description provided for @bfPropertyT.
  ///
  /// In en, this message translates to:
  /// **'The place'**
  String get bfPropertyT;

  /// No description provided for @bfLocationT.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get bfLocationT;

  /// No description provided for @addAddressBtn.
  ///
  /// In en, this message translates to:
  /// **'Add address'**
  String get addAddressBtn;

  /// No description provided for @bfAddrNeeded.
  ///
  /// In en, this message translates to:
  /// **'Add your address to continue.'**
  String get bfAddrNeeded;

  /// No description provided for @bfAddrIncomplete.
  ///
  /// In en, this message translates to:
  /// **'This address is missing some details. Change it or edit it in your addresses.'**
  String get bfAddrIncomplete;

  /// No description provided for @addrChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get addrChange;

  /// No description provided for @bfAreaPick.
  ///
  /// In en, this message translates to:
  /// **'Choose the area'**
  String get bfAreaPick;

  /// No description provided for @bfAreaSub.
  ///
  /// In en, this message translates to:
  /// **'Areas Cleany covers'**
  String get bfAreaSub;

  /// No description provided for @bfLocFail.
  ///
  /// In en, this message translates to:
  /// **'Your location isn\'t available here. Paste a Google Maps link instead.'**
  String get bfLocFail;

  /// No description provided for @bfLocOk.
  ///
  /// In en, this message translates to:
  /// **'Your location was added'**
  String get bfLocOk;

  /// No description provided for @bfLocFinding.
  ///
  /// In en, this message translates to:
  /// **'Finding you…'**
  String get bfLocFinding;

  /// No description provided for @bfAccessChips.
  ///
  /// In en, this message translates to:
  /// **'Common instructions'**
  String get bfAccessChips;

  /// No description provided for @bfWhenT.
  ///
  /// In en, this message translates to:
  /// **'Date and time of day'**
  String get bfWhenT;

  /// No description provided for @bfOpen.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get bfOpen;

  /// No description provided for @bfNoTeamShort.
  ///
  /// In en, this message translates to:
  /// **'No team'**
  String get bfNoTeamShort;

  /// No description provided for @bfNoTeamDays.
  ///
  /// In en, this message translates to:
  /// **'No team is free for these services on these days.'**
  String get bfNoTeamDays;

  /// No description provided for @bfNoTeamOthers.
  ///
  /// In en, this message translates to:
  /// **'Another company may have times.'**
  String get bfNoTeamOthers;

  /// No description provided for @bfOtherCompanies.
  ///
  /// In en, this message translates to:
  /// **'See other companies'**
  String get bfOtherCompanies;

  /// No description provided for @bfDiscardT.
  ///
  /// In en, this message translates to:
  /// **'Discard your answers?'**
  String get bfDiscardT;

  /// No description provided for @bfDiscardB.
  ///
  /// In en, this message translates to:
  /// **'You’ll leave the booking form and what you entered won’t be kept.'**
  String get bfDiscardB;

  /// No description provided for @bfDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get bfDiscard;

  /// No description provided for @bfKeepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get bfKeepEditing;

  /// No description provided for @bfQuoteAcceptT.
  ///
  /// In en, this message translates to:
  /// **'Accept this quotation?'**
  String get bfQuoteAcceptT;

  /// No description provided for @bfQuoteAcceptB.
  ///
  /// In en, this message translates to:
  /// **'{amount}, paid in cash to the team after the visit.'**
  String bfQuoteAcceptB(Object amount);

  /// No description provided for @bfConfirmNoteCo.
  ///
  /// In en, this message translates to:
  /// **'{company} confirms the exact arrival time within your time of day.'**
  String bfConfirmNoteCo(Object company);

  /// No description provided for @roleLead.
  ///
  /// In en, this message translates to:
  /// **'Team lead'**
  String get roleLead;

  /// No description provided for @roleCleaner.
  ///
  /// In en, this message translates to:
  /// **'Cleaner'**
  String get roleCleaner;

  /// No description provided for @roleTech.
  ///
  /// In en, this message translates to:
  /// **'Technician'**
  String get roleTech;

  /// No description provided for @bfFull.
  ///
  /// In en, this message translates to:
  /// **'Full'**
  String get bfFull;

  /// No description provided for @bfClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get bfClosed;

  /// No description provided for @bfSoon.
  ///
  /// In en, this message translates to:
  /// **'Too soon'**
  String get bfSoon;

  /// No description provided for @bfEarliest.
  ///
  /// In en, this message translates to:
  /// **'Earliest: {when}'**
  String bfEarliest(Object when);

  /// No description provided for @bfEarliestNone.
  ///
  /// In en, this message translates to:
  /// **'No team is free in the next {n} days. Pick a date instead.'**
  String bfEarliestNone(Object n);

  /// No description provided for @bfTooLong.
  ///
  /// In en, this message translates to:
  /// **'Too long for one visit with {company}. Choose fewer services or another company.'**
  String bfTooLong(String company);

  /// No description provided for @bfAltAdd.
  ///
  /// In en, this message translates to:
  /// **'Add an alternative date'**
  String get bfAltAdd;

  /// No description provided for @bfAltRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove the alternative date'**
  String get bfAltRemove;

  /// No description provided for @bfAltNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get bfAltNone;

  /// No description provided for @bfMorningOffer.
  ///
  /// In en, this message translates to:
  /// **'−{pct}% {days} mornings'**
  String bfMorningOffer(Object pct, Object days);

  /// No description provided for @bfHoursEach.
  ///
  /// In en, this message translates to:
  /// **'Hours for each service'**
  String get bfHoursEach;

  /// No description provided for @bfHoursReset.
  ///
  /// In en, this message translates to:
  /// **'Use the estimate'**
  String get bfHoursReset;

  /// No description provided for @bfHEstimated.
  ///
  /// In en, this message translates to:
  /// **'estimated'**
  String get bfHEstimated;

  /// No description provided for @bfHYours.
  ///
  /// In en, this message translates to:
  /// **'your choice'**
  String get bfHYours;

  /// No description provided for @bfWorkersRec.
  ///
  /// In en, this message translates to:
  /// **'Cleany suggests {n}'**
  String bfWorkersRec(Object n);

  /// No description provided for @bfAttachVideo.
  ///
  /// In en, this message translates to:
  /// **'Add a video'**
  String get bfAttachVideo;

  /// No description provided for @bfAttachCount.
  ///
  /// In en, this message translates to:
  /// **'{n} of {max} photos'**
  String bfAttachCount(Object n, Object max);

  /// No description provided for @bfAttachHint.
  ///
  /// In en, this message translates to:
  /// **'Up to {max} photos.'**
  String bfAttachHint(Object max);

  /// No description provided for @bfVideoBig.
  ///
  /// In en, this message translates to:
  /// **'That video is over {mb} MB. Try a shorter clip.'**
  String bfVideoBig(Object mb);

  /// No description provided for @bfVideoLabel.
  ///
  /// In en, this message translates to:
  /// **'Video · {size}'**
  String bfVideoLabel(Object size);

  /// No description provided for @bfEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get bfEdit;

  /// No description provided for @bfQuoteReasonType.
  ///
  /// In en, this message translates to:
  /// **'This service is priced after an inspection or a review of your details.'**
  String get bfQuoteReasonType;

  /// No description provided for @bfQuoteReasonChosen.
  ///
  /// In en, this message translates to:
  /// **'You asked for a quotation. We review your details, then send it to you to accept.'**
  String get bfQuoteReasonChosen;

  /// No description provided for @bfPayCardHow.
  ///
  /// In en, this message translates to:
  /// **'How you pay by card'**
  String get bfPayCardHow;

  /// No description provided for @bfPayOnlineNow.
  ///
  /// In en, this message translates to:
  /// **'Paid now by card. Refunded in full if Cleany can\'t come.'**
  String get bfPayOnlineNow;

  /// No description provided for @bfPayOnlineQuote.
  ///
  /// In en, this message translates to:
  /// **'Paid by card when you accept the quotation.'**
  String get bfPayOnlineQuote;

  /// No description provided for @bfPayCashB.
  ///
  /// In en, this message translates to:
  /// **'{v} in cash to the team when the job is done.'**
  String bfPayCashB(Object v);

  /// No description provided for @bfPayCashQuote.
  ///
  /// In en, this message translates to:
  /// **'The quoted amount, in cash to the team when the job is done.'**
  String get bfPayCashQuote;

  /// No description provided for @bfTermsRead.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get bfTermsRead;

  /// No description provided for @bfPrivacyRead.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get bfPrivacyRead;

  /// No description provided for @bfErrFix.
  ///
  /// In en, this message translates to:
  /// **'Please check the highlighted answers.'**
  String get bfErrFix;

  /// No description provided for @bfERequired.
  ///
  /// In en, this message translates to:
  /// **'Please fill this in'**
  String get bfERequired;

  /// No description provided for @bfEPhone.
  ///
  /// In en, this message translates to:
  /// **'Enter a Qatar mobile number (8 digits)'**
  String get bfEPhone;

  /// No description provided for @bfEEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address'**
  String get bfEEmail;

  /// No description provided for @bfEShort.
  ///
  /// In en, this message translates to:
  /// **'Tell us a little more (at least {n} characters)'**
  String bfEShort(Object n);

  /// No description provided for @bfETooBig.
  ///
  /// In en, this message translates to:
  /// **'Up to {n}'**
  String bfETooBig(Object n);

  /// No description provided for @bfETooLong.
  ///
  /// In en, this message translates to:
  /// **'Up to {n} characters'**
  String bfETooLong(Object n);

  /// No description provided for @bfENumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a number'**
  String get bfENumber;

  /// No description provided for @bfEPast.
  ///
  /// In en, this message translates to:
  /// **'Choose today or a later date'**
  String get bfEPast;

  /// No description provided for @bfEFar.
  ///
  /// In en, this message translates to:
  /// **'Choose a date within {n} days'**
  String bfEFar(Object n);

  /// No description provided for @bfEClosed.
  ///
  /// In en, this message translates to:
  /// **'Choose another date or time of day'**
  String get bfEClosed;

  /// No description provided for @bfESame.
  ///
  /// In en, this message translates to:
  /// **'Choose a different day from your preferred date'**
  String get bfESame;

  /// No description provided for @bfEMap.
  ///
  /// In en, this message translates to:
  /// **'Paste a Google Maps link'**
  String get bfEMap;

  /// No description provided for @bfETooMany.
  ///
  /// In en, this message translates to:
  /// **'Choose up to {n}'**
  String bfETooMany(Object n);

  /// No description provided for @bfEConsent.
  ///
  /// In en, this message translates to:
  /// **'Please agree to continue'**
  String get bfEConsent;

  /// No description provided for @bfESlotTaken.
  ///
  /// In en, this message translates to:
  /// **'That time of day just filled up. Please choose another.'**
  String get bfESlotTaken;

  /// No description provided for @bfENotOffered.
  ///
  /// In en, this message translates to:
  /// **'This company does not offer one of the services you chose.'**
  String get bfENotOffered;

  /// No description provided for @bfEPriceChanged.
  ///
  /// In en, this message translates to:
  /// **'The price changed. Please check it and pay again.'**
  String get bfEPriceChanged;

  /// No description provided for @bfENoTimes.
  ///
  /// In en, this message translates to:
  /// **'No team is free soon. Please choose a date.'**
  String get bfENoTimes;

  /// No description provided for @bfEOutsideArea.
  ///
  /// In en, this message translates to:
  /// **'This address is outside the areas Cleany covers.'**
  String get bfEOutsideArea;

  /// No description provided for @bfSentE.
  ///
  /// In en, this message translates to:
  /// **'Request received'**
  String get bfSentE;

  /// No description provided for @bfSentTEst.
  ///
  /// In en, this message translates to:
  /// **'We\'re confirming your time'**
  String get bfSentTEst;

  /// No description provided for @bfSentTQuote.
  ///
  /// In en, this message translates to:
  /// **'Your quotation is on its way'**
  String get bfSentTQuote;

  /// No description provided for @bfSentBEst.
  ///
  /// In en, this message translates to:
  /// **'Sent to {company} for {when}.'**
  String bfSentBEst(Object company, Object when);

  /// No description provided for @bfSentBQuote.
  ///
  /// In en, this message translates to:
  /// **'We review your details and photos, then send you a quotation to accept in the app.'**
  String get bfSentBQuote;

  /// No description provided for @bfSsTimeRun.
  ///
  /// In en, this message translates to:
  /// **'Confirming the arrival time'**
  String get bfSsTimeRun;

  /// No description provided for @bfSsTimeDone.
  ///
  /// In en, this message translates to:
  /// **'Arriving {time}, {date}'**
  String bfSsTimeDone(Object time, Object date);

  /// No description provided for @bfSsReview.
  ///
  /// In en, this message translates to:
  /// **'Reviewing your request'**
  String get bfSsReview;

  /// No description provided for @bfSsQuoteRun.
  ///
  /// In en, this message translates to:
  /// **'Preparing your quotation'**
  String get bfSsQuoteRun;

  /// No description provided for @bfSsQuoteDone.
  ///
  /// In en, this message translates to:
  /// **'Quotation ready: {v}'**
  String bfSsQuoteDone(Object v);

  /// No description provided for @bfSsTeam.
  ///
  /// In en, this message translates to:
  /// **'Assigning a team'**
  String get bfSsTeam;

  /// No description provided for @bfQuoteT.
  ///
  /// In en, this message translates to:
  /// **'Your quotation'**
  String get bfQuoteT;

  /// No description provided for @bfQuoteValid.
  ///
  /// In en, this message translates to:
  /// **'Valid until {date}'**
  String bfQuoteValid(Object date);

  /// No description provided for @bfQuoteExpired.
  ///
  /// In en, this message translates to:
  /// **'This quotation has expired. Send a new request or call us.'**
  String get bfQuoteExpired;

  /// No description provided for @bfQuoteAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept quotation'**
  String get bfQuoteAccept;

  /// No description provided for @bfQuoteAcceptPay.
  ///
  /// In en, this message translates to:
  /// **'Accept and pay {v}'**
  String bfQuoteAcceptPay(Object v);

  /// No description provided for @bfQuoteDecline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get bfQuoteDecline;

  /// No description provided for @bfQuoteNoteInspection.
  ///
  /// In en, this message translates to:
  /// **'The technician confirms the work on site before starting.'**
  String get bfQuoteNoteInspection;

  /// No description provided for @bfQuoteNoteReview.
  ///
  /// In en, this message translates to:
  /// **'Based on your details and photos.'**
  String get bfQuoteNoteReview;

  /// No description provided for @bfQuotePayHow.
  ///
  /// In en, this message translates to:
  /// **'You pay: {how}'**
  String bfQuotePayHow(Object how);

  /// No description provided for @bfQuoteMaterials.
  ///
  /// In en, this message translates to:
  /// **'Cleaning materials'**
  String get bfQuoteMaterials;

  /// No description provided for @bfQuoteDeclineT.
  ///
  /// In en, this message translates to:
  /// **'Decline this quotation?'**
  String get bfQuoteDeclineT;

  /// No description provided for @bfQuoteDeclineB.
  ///
  /// In en, this message translates to:
  /// **'Your request closes. You can send a new one any time.'**
  String get bfQuoteDeclineB;

  /// No description provided for @bfQuoteDeclineWhy.
  ///
  /// In en, this message translates to:
  /// **'Anything to add?'**
  String get bfQuoteDeclineWhy;

  /// No description provided for @bfQdPrice.
  ///
  /// In en, this message translates to:
  /// **'Too expensive'**
  String get bfQdPrice;

  /// No description provided for @bfQdTime.
  ///
  /// In en, this message translates to:
  /// **'The timing no longer works'**
  String get bfQdTime;

  /// No description provided for @bfQdOtherCo.
  ///
  /// In en, this message translates to:
  /// **'Going with someone else'**
  String get bfQdOtherCo;

  /// No description provided for @bfQdNotNeeded.
  ///
  /// In en, this message translates to:
  /// **'No longer needed'**
  String get bfQdNotNeeded;

  /// No description provided for @bfNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get bfNotNow;

  /// No description provided for @bfQuoteTotal.
  ///
  /// In en, this message translates to:
  /// **'Quotation total'**
  String get bfQuoteTotal;

  /// No description provided for @bfOpenMap.
  ///
  /// In en, this message translates to:
  /// **'Open in Google Maps'**
  String get bfOpenMap;

  /// No description provided for @bfTimeOnSite.
  ///
  /// In en, this message translates to:
  /// **'About {h} on site'**
  String bfTimeOnSite(Object h);

  /// No description provided for @bfBilling.
  ///
  /// In en, this message translates to:
  /// **'Billing'**
  String get bfBilling;

  /// No description provided for @coErrQuoteExpired.
  ///
  /// In en, this message translates to:
  /// **'This quotation has expired. Send a new request or call us.'**
  String get coErrQuoteExpired;

  /// No description provided for @coErrNoQuote.
  ///
  /// In en, this message translates to:
  /// **'This quotation is no longer open.'**
  String get coErrNoQuote;

  /// No description provided for @bfQuoteAcceptedToast.
  ///
  /// In en, this message translates to:
  /// **'Quotation accepted. We\'re confirming your time.'**
  String get bfQuoteAcceptedToast;

  /// No description provided for @bfQuoteDeclinedToast.
  ///
  /// In en, this message translates to:
  /// **'Quotation declined'**
  String get bfQuoteDeclinedToast;

  /// No description provided for @bfQuoteWaiting.
  ///
  /// In en, this message translates to:
  /// **'{company} is preparing your quotation.'**
  String bfQuoteWaiting(Object company);

  /// No description provided for @bfQuoteDeclinedNote.
  ///
  /// In en, this message translates to:
  /// **'You declined this quotation.'**
  String get bfQuoteDeclinedNote;

  /// No description provided for @bfPreferred.
  ///
  /// In en, this message translates to:
  /// **'Preferred: {when}'**
  String bfPreferred(Object when);

  /// No description provided for @bfAltLine.
  ///
  /// In en, this message translates to:
  /// **'Alternative date: {date}'**
  String bfAltLine(Object date);

  /// No description provided for @bfArrival.
  ///
  /// In en, this message translates to:
  /// **'Arrives {time} · about {h}'**
  String bfArrival(Object time, Object h);

  /// No description provided for @bfConfirming.
  ///
  /// In en, this message translates to:
  /// **'{company} is confirming the exact arrival time.'**
  String bfConfirming(Object company);

  /// No description provided for @bfConfirmedAlt.
  ///
  /// In en, this message translates to:
  /// **'Your preferred day was full, so {company} used your alternative date.'**
  String bfConfirmedAlt(Object company);

  /// No description provided for @bfAnswers.
  ///
  /// In en, this message translates to:
  /// **'Your answers'**
  String get bfAnswers;

  /// No description provided for @bfRepeats.
  ///
  /// In en, this message translates to:
  /// **'Repeats: {f}'**
  String bfRepeats(Object f);

  /// No description provided for @bfRecurringNote.
  ///
  /// In en, this message translates to:
  /// **'{company} confirms each visit of a recurring booking with you.'**
  String bfRecurringNote(Object company);

  /// No description provided for @bfAttachments.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get bfAttachments;

  /// No description provided for @bfCompanyLine.
  ///
  /// In en, this message translates to:
  /// **'{company} · VAT {tax}'**
  String bfCompanyLine(Object company, Object tax);

  /// No description provided for @bfTeamCompany.
  ///
  /// In en, this message translates to:
  /// **'{company} sends its team for this visit.'**
  String bfTeamCompany(Object company);

  /// No description provided for @bfEstLabel.
  ///
  /// In en, this message translates to:
  /// **'Estimated'**
  String get bfEstLabel;

  /// No description provided for @bfNewWindow.
  ///
  /// In en, this message translates to:
  /// **'New time of day'**
  String get bfNewWindow;

  /// No description provided for @bfReschedNote.
  ///
  /// In en, this message translates to:
  /// **'{company} confirms the exact arrival time again. The price stays the same.'**
  String bfReschedNote(Object company);

  /// No description provided for @bfReschedCurrent.
  ///
  /// In en, this message translates to:
  /// **'Now: {when}'**
  String bfReschedCurrent(Object when);

  /// No description provided for @bfReschedToast.
  ///
  /// In en, this message translates to:
  /// **'New time requested. We\'ll confirm the arrival time.'**
  String get bfReschedToast;

  /// No description provided for @bfNextWindow.
  ///
  /// In en, this message translates to:
  /// **'{day} · {window}'**
  String bfNextWindow(Object day, Object window);

  /// No description provided for @bfBookAgain.
  ///
  /// In en, this message translates to:
  /// **'Book again'**
  String get bfBookAgain;

  /// No description provided for @bfUnitsLabel.
  ///
  /// In en, this message translates to:
  /// **'units'**
  String get bfUnitsLabel;

  /// No description provided for @coOfferCat.
  ///
  /// In en, this message translates to:
  /// **'{pct}% off with this company'**
  String coOfferCat(Object pct);

  /// No description provided for @coCatHint.
  ///
  /// In en, this message translates to:
  /// **'Choose a service. You pick the exact types, the date and the time of day in the booking form.'**
  String get coCatHint;

  /// No description provided for @catCleaningSub.
  ///
  /// In en, this message translates to:
  /// **'An estimated price from your property, then the company confirms the time'**
  String get catCleaningSub;

  /// No description provided for @catCleaningNote.
  ///
  /// In en, this message translates to:
  /// **'Tick several types of one service: one team does them in one visit, with one total.'**
  String get catCleaningNote;

  /// No description provided for @catMaintNote.
  ///
  /// In en, this message translates to:
  /// **'Describe the problem and add photos. You get a quotation, and nothing is done before you accept it.'**
  String get catMaintNote;

  /// No description provided for @stReceived.
  ///
  /// In en, this message translates to:
  /// **'Request received'**
  String get stReceived;

  /// No description provided for @stUpdated.
  ///
  /// In en, this message translates to:
  /// **'Updated'**
  String get stUpdated;

  /// No description provided for @stLongUpdated.
  ///
  /// In en, this message translates to:
  /// **'{company} updated this booking. Pull down to see the latest.'**
  String stLongUpdated(Object company);

  /// No description provided for @stReviewing.
  ///
  /// In en, this message translates to:
  /// **'Under review'**
  String get stReviewing;

  /// No description provided for @stQuoteSent.
  ///
  /// In en, this message translates to:
  /// **'Quotation sent'**
  String get stQuoteSent;

  /// No description provided for @stQuoteAccepted.
  ///
  /// In en, this message translates to:
  /// **'Quotation accepted'**
  String get stQuoteAccepted;

  /// No description provided for @stQuoteDeclined.
  ///
  /// In en, this message translates to:
  /// **'Quotation declined'**
  String get stQuoteDeclined;

  /// No description provided for @stLongReceived.
  ///
  /// In en, this message translates to:
  /// **'We have your request. {company} is confirming the exact arrival time.'**
  String stLongReceived(Object company);

  /// No description provided for @stLongReviewing.
  ///
  /// In en, this message translates to:
  /// **'{company} is checking your details.'**
  String stLongReviewing(Object company);

  /// No description provided for @stLongQuoteSent.
  ///
  /// In en, this message translates to:
  /// **'Your quotation is ready. Accept it to go ahead.'**
  String get stLongQuoteSent;

  /// No description provided for @stLongQuoteAccepted.
  ///
  /// In en, this message translates to:
  /// **'Thank you. We\'re confirming the date and time.'**
  String get stLongQuoteAccepted;

  /// No description provided for @stLongQuoteDeclined.
  ///
  /// In en, this message translates to:
  /// **'You declined the quotation. Send a new request any time.'**
  String get stLongQuoteDeclined;

  /// No description provided for @tlReceived.
  ///
  /// In en, this message translates to:
  /// **'Request received'**
  String get tlReceived;

  /// No description provided for @tlReview.
  ///
  /// In en, this message translates to:
  /// **'Reviewed by {company}'**
  String tlReview(Object company);

  /// No description provided for @tlQuote.
  ///
  /// In en, this message translates to:
  /// **'Quotation'**
  String get tlQuote;

  /// No description provided for @tlQuoteAccepted.
  ///
  /// In en, this message translates to:
  /// **'Quotation accepted'**
  String get tlQuoteAccepted;

  /// No description provided for @tlConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Arrival time confirmed'**
  String get tlConfirmed;

  /// No description provided for @tlAssigned.
  ///
  /// In en, this message translates to:
  /// **'Team assigned'**
  String get tlAssigned;

  /// No description provided for @tlInProgress.
  ///
  /// In en, this message translates to:
  /// **'Work in progress'**
  String get tlInProgress;

  /// No description provided for @tlCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get tlCompleted;

  /// No description provided for @tlWait.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get tlWait;

  /// No description provided for @tlRescheduled.
  ///
  /// In en, this message translates to:
  /// **'date changed'**
  String get tlRescheduled;

  /// No description provided for @tlNowReviewing.
  ///
  /// In en, this message translates to:
  /// **'{company} is checking your details.'**
  String tlNowReviewing(Object company);

  /// No description provided for @tlNowQuote.
  ///
  /// In en, this message translates to:
  /// **'{company} is preparing your quotation.'**
  String tlNowQuote(Object company);

  /// No description provided for @tlNowAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept the quotation to go ahead.'**
  String get tlNowAccept;

  /// No description provided for @tlNowConfirm.
  ///
  /// In en, this message translates to:
  /// **'{company} is choosing the exact arrival time.'**
  String tlNowConfirm(Object company);

  /// No description provided for @tlArrives.
  ///
  /// In en, this message translates to:
  /// **'Arrives {when}'**
  String tlArrives(String when);

  /// No description provided for @tlNowAssign.
  ///
  /// In en, this message translates to:
  /// **'{company} is assigning your team.'**
  String tlNowAssign(Object company);

  /// No description provided for @tlNowOwnTeam.
  ///
  /// In en, this message translates to:
  /// **'{company} sends its own team on the day.'**
  String tlNowOwnTeam(Object company);

  /// No description provided for @tlNowWorking.
  ///
  /// In en, this message translates to:
  /// **'Under way now.'**
  String get tlNowWorking;

  /// No description provided for @nRequestReceivedT.
  ///
  /// In en, this message translates to:
  /// **'Booking request {ref} received'**
  String nRequestReceivedT(Object ref);

  /// No description provided for @nRequestReceivedB.
  ///
  /// In en, this message translates to:
  /// **'{svc} · {when}. {company} confirms the exact arrival time shortly.'**
  String nRequestReceivedB(Object svc, Object when, Object company);

  /// No description provided for @nRequestReceivedBQuote.
  ///
  /// In en, this message translates to:
  /// **'{svc}. {company} reviews your details and sends you a quotation.'**
  String nRequestReceivedBQuote(Object svc, Object company);

  /// No description provided for @nTimeConfirmedT.
  ///
  /// In en, this message translates to:
  /// **'Arrival time confirmed'**
  String get nTimeConfirmedT;

  /// No description provided for @nTimeConfirmedB.
  ///
  /// In en, this message translates to:
  /// **'{company} arrives {when} for your {svc}.'**
  String nTimeConfirmedB(Object company, Object when, Object svc);

  /// No description provided for @nQuoteReadyT.
  ///
  /// In en, this message translates to:
  /// **'Your quotation is ready'**
  String get nQuoteReadyT;

  /// No description provided for @nQuoteReadyB.
  ///
  /// In en, this message translates to:
  /// **'{svc}: {amount}. Open the booking to accept or decline.'**
  String nQuoteReadyB(Object svc, Object amount);

  /// No description provided for @nQuoteAcceptedT.
  ///
  /// In en, this message translates to:
  /// **'Quotation accepted'**
  String get nQuoteAcceptedT;

  /// No description provided for @nQuoteAcceptedB.
  ///
  /// In en, this message translates to:
  /// **'{amount} for {svc}. We\'re confirming the arrival time.'**
  String nQuoteAcceptedB(Object amount, Object svc);

  /// No description provided for @nQuoteDeclinedT.
  ///
  /// In en, this message translates to:
  /// **'Quotation declined'**
  String get nQuoteDeclinedT;

  /// No description provided for @nQuoteDeclinedB.
  ///
  /// In en, this message translates to:
  /// **'{ref} is closed. Send a new request any time.'**
  String nQuoteDeclinedB(Object ref);

  /// No description provided for @heroSearch.
  ///
  /// In en, this message translates to:
  /// **'Search for a service or company'**
  String get heroSearch;

  /// No description provided for @showE.
  ///
  /// In en, this message translates to:
  /// **'Cleany services'**
  String get showE;

  /// No description provided for @showT.
  ///
  /// In en, this message translates to:
  /// **'Cleaning and maintenance'**
  String get showT;

  /// No description provided for @showCleaning.
  ///
  /// In en, this message translates to:
  /// **'Cleaning'**
  String get showCleaning;

  /// No description provided for @showMaint.
  ///
  /// In en, this message translates to:
  /// **'Maintenance'**
  String get showMaint;

  /// No description provided for @showSlide.
  ///
  /// In en, this message translates to:
  /// **'Slide {n} of {total}'**
  String showSlide(Object n, Object total);

  /// No description provided for @showBook.
  ///
  /// In en, this message translates to:
  /// **'Book'**
  String get showBook;

  /// No description provided for @showQuote.
  ///
  /// In en, this message translates to:
  /// **'A technician visits first, then you get a quotation'**
  String get showQuote;

  /// No description provided for @catsE.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get catsE;

  /// No description provided for @catsT.
  ///
  /// In en, this message translates to:
  /// **'What do you need?'**
  String get catsT;

  /// No description provided for @catsNCo.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{Cleany} =1{Cleany and 1 company} other{Cleany and {n} companies}}'**
  String catsNCo(int n, Object Cleany);

  /// No description provided for @kcFromCleany.
  ///
  /// In en, this message translates to:
  /// **'From Cleany'**
  String get kcFromCleany;

  /// No description provided for @kcFromPartners.
  ///
  /// In en, this message translates to:
  /// **'From partner companies'**
  String get kcFromPartners;

  /// No description provided for @kcPartnersNone.
  ///
  /// In en, this message translates to:
  /// **'Only Cleany offers this service for now.'**
  String get kcPartnersNone;

  /// No description provided for @kcBookCleany.
  ///
  /// In en, this message translates to:
  /// **'Book with Cleany'**
  String get kcBookCleany;

  /// No description provided for @kcBookCo.
  ///
  /// In en, this message translates to:
  /// **'Book'**
  String get kcBookCo;

  /// No description provided for @kcPriceEst.
  ///
  /// In en, this message translates to:
  /// **'Estimated price as you book, from {v} per worker-hour'**
  String kcPriceEst(Object v);

  /// No description provided for @kcPriceQuote.
  ///
  /// In en, this message translates to:
  /// **'A technician visits first, then a quotation to accept'**
  String get kcPriceQuote;

  /// No description provided for @kcPriceSurvey.
  ///
  /// In en, this message translates to:
  /// **'Site survey, then a proposal'**
  String get kcPriceSurvey;

  /// No description provided for @kcTypes.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{{n} service} other{{n} services}}'**
  String kcTypes(int n);

  /// No description provided for @allServicesT.
  ///
  /// In en, this message translates to:
  /// **'All Cleany services'**
  String get allServicesT;

  /// No description provided for @gtkContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue to booking'**
  String get gtkContinue;

  /// No description provided for @gtkEstT.
  ///
  /// In en, this message translates to:
  /// **'An estimated price as you go'**
  String get gtkEstT;

  /// No description provided for @gtkEstB.
  ///
  /// In en, this message translates to:
  /// **'From the size, rooms and bathrooms, from {v} per worker-hour. You can ask for a quotation instead.'**
  String gtkEstB(Object v);

  /// No description provided for @gtkMatT.
  ///
  /// In en, this message translates to:
  /// **'Cleaning materials are optional'**
  String get gtkMatT;

  /// No description provided for @gtkMatB.
  ///
  /// In en, this message translates to:
  /// **'Use your own, or the team brings them for {v} per worker-hour.'**
  String gtkMatB(Object v);

  /// No description provided for @gtkQuoteT.
  ///
  /// In en, this message translates to:
  /// **'A technician visits first, then you get a quotation'**
  String get gtkQuoteT;

  /// No description provided for @gtkQuoteB.
  ///
  /// In en, this message translates to:
  /// **'Describe the job and add photos. Nothing is done before you accept the quotation.'**
  String get gtkQuoteB;

  /// No description provided for @gtkSurveyT.
  ///
  /// In en, this message translates to:
  /// **'A site survey, then a proposal'**
  String get gtkSurveyT;

  /// No description provided for @gtkSurveyB.
  ///
  /// In en, this message translates to:
  /// **'For one-time work or a monthly or yearly contract. The scope is agreed with you first.'**
  String get gtkSurveyB;

  /// No description provided for @gtkPhotosT.
  ///
  /// In en, this message translates to:
  /// **'Photos help'**
  String get gtkPhotosT;

  /// No description provided for @gtkPhotosB.
  ///
  /// In en, this message translates to:
  /// **'Add up to {n} photos of the place or the problem.'**
  String gtkPhotosB(Object n);

  /// No description provided for @gtkTimeT.
  ///
  /// In en, this message translates to:
  /// **'You choose the time of day'**
  String get gtkTimeT;

  /// No description provided for @gtkTimeB.
  ///
  /// In en, this message translates to:
  /// **'Morning, afternoon or evening. {company} confirms the exact arrival time.'**
  String gtkTimeB(Object company);

  /// No description provided for @gtkPartnerT.
  ///
  /// In en, this message translates to:
  /// **'{company} team'**
  String gtkPartnerT(Object company);

  /// No description provided for @gtkPartnerCancelT.
  ///
  /// In en, this message translates to:
  /// **'Changes and cancellation'**
  String get gtkPartnerCancelT;

  /// No description provided for @gtkPartnerCancelB.
  ///
  /// In en, this message translates to:
  /// **'Reschedule until {r} hours before. Cancellation is by request: free until {h} hours before, {pct}% after that.'**
  String gtkPartnerCancelB(Object r, Object h, Object pct);

  /// No description provided for @gtkTipResidentialCleaning.
  ///
  /// In en, this message translates to:
  /// **'Tell us about pets and fragile items, so the team comes prepared.'**
  String get gtkTipResidentialCleaning;

  /// No description provided for @gtkTipCommercialCleaning.
  ///
  /// In en, this message translates to:
  /// **'Visits can be in the evening, after your opening hours.'**
  String get gtkTipCommercialCleaning;

  /// No description provided for @gtkTipDeepCleaning.
  ///
  /// In en, this message translates to:
  /// **'Deep cleaning takes longer: allow at least 3 hours, and empty the cupboards to be cleaned.'**
  String get gtkTipDeepCleaning;

  /// No description provided for @gtkTipOfficeCleaning.
  ///
  /// In en, this message translates to:
  /// **'Cleaning can be set before or after working hours.'**
  String get gtkTipOfficeCleaning;

  /// No description provided for @gtkTipFacilityManagement.
  ///
  /// In en, this message translates to:
  /// **'Share the floor plans or a list of the facilities if you have them.'**
  String get gtkTipFacilityManagement;

  /// No description provided for @gtkTipAcMaintenance.
  ///
  /// In en, this message translates to:
  /// **'Count the AC units to be checked and note any error code on the display.'**
  String get gtkTipAcMaintenance;

  /// No description provided for @gtkTipElectricalMaintenance.
  ///
  /// In en, this message translates to:
  /// **'If there is a burning smell or sparks, switch off the main breaker and choose Urgent.'**
  String get gtkTipElectricalMaintenance;

  /// No description provided for @gtkTipPlumbing.
  ///
  /// In en, this message translates to:
  /// **'For a leak, close the water valve until the plumber arrives.'**
  String get gtkTipPlumbing;

  /// No description provided for @gtkTipGeneralRepairs.
  ///
  /// In en, this message translates to:
  /// **'Photos of the damage help the team bring the right tools and materials.'**
  String get gtkTipGeneralRepairs;

  /// No description provided for @gtkTipPestControl.
  ///
  /// In en, this message translates to:
  /// **'Keep children, pets and food away from treated rooms for a few hours.'**
  String get gtkTipPestControl;

  /// No description provided for @gtkTipOtherServices.
  ///
  /// In en, this message translates to:
  /// **'Tell us what you need in a few words; we come back to you with the details.'**
  String get gtkTipOtherServices;

  /// No description provided for @naPopE.
  ///
  /// In en, this message translates to:
  /// **'Next free times'**
  String get naPopE;

  /// No description provided for @naPopT.
  ///
  /// In en, this message translates to:
  /// **'Book {svc} soon?'**
  String naPopT(Object svc);

  /// No description provided for @naPopB.
  ///
  /// In en, this message translates to:
  /// **'Free times of day in the next {n} days.'**
  String naPopB(Object n);

  /// No description provided for @naPopBook.
  ///
  /// In en, this message translates to:
  /// **'Book this time'**
  String get naPopBook;

  /// No description provided for @naPopOffer.
  ///
  /// In en, this message translates to:
  /// **'−{pct}% mornings'**
  String naPopOffer(Object pct);

  /// No description provided for @tabSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get tabSearch;

  /// No description provided for @searchT.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get searchT;

  /// No description provided for @searchPh.
  ///
  /// In en, this message translates to:
  /// **'Services, categories or companies'**
  String get searchPh;

  /// No description provided for @searchClear.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get searchClear;

  /// No description provided for @searchRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent searches'**
  String get searchRecent;

  /// No description provided for @searchRecentClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get searchRecentClear;

  /// No description provided for @searchPopular.
  ///
  /// In en, this message translates to:
  /// **'Popular searches'**
  String get searchPopular;

  /// No description provided for @searchBrowse.
  ///
  /// In en, this message translates to:
  /// **'Browse categories'**
  String get searchBrowse;

  /// No description provided for @searchServices.
  ///
  /// In en, this message translates to:
  /// **'Services'**
  String get searchServices;

  /// No description provided for @searchCategories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get searchCategories;

  /// No description provided for @searchNoneT.
  ///
  /// In en, this message translates to:
  /// **'Nothing found for “{q}”'**
  String searchNoneT(Object q);

  /// No description provided for @searchNoneB.
  ///
  /// In en, this message translates to:
  /// **'Try another word, such as cleaning, AC or a company name, or browse the categories.'**
  String get searchNoneB;

  /// No description provided for @searchByPartners.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{By {n} partner company} other{By {n} partner companies}}'**
  String searchByPartners(int n);

  /// No description provided for @inboxNotifs.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get inboxNotifs;

  /// No description provided for @inboxUpdates.
  ///
  /// In en, this message translates to:
  /// **'Offers and news'**
  String get inboxUpdates;

  /// No description provided for @bkTabUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get bkTabUpcoming;

  /// No description provided for @bkTabActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get bkTabActive;

  /// No description provided for @bkTabPast.
  ///
  /// In en, this message translates to:
  /// **'Past'**
  String get bkTabPast;

  /// No description provided for @noActiveT.
  ///
  /// In en, this message translates to:
  /// **'Nothing under way right now'**
  String get noActiveT;

  /// No description provided for @noActiveB.
  ///
  /// In en, this message translates to:
  /// **'On the day of a visit, once your team is assigned, on the way or at work, it shows here.'**
  String get noActiveB;

  /// No description provided for @bkArrived.
  ///
  /// In en, this message translates to:
  /// **'Team arrived'**
  String get bkArrived;

  /// No description provided for @bkToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get bkToday;

  /// No description provided for @demoJumpNext.
  ///
  /// In en, this message translates to:
  /// **'Jump to my next visit'**
  String get demoJumpNext;

  /// No description provided for @demoJumpNextB.
  ///
  /// In en, this message translates to:
  /// **'Moves the demo clock to 10 minutes before your next confirmed visit.'**
  String get demoJumpNextB;

  /// No description provided for @demoNoNext.
  ///
  /// In en, this message translates to:
  /// **'No confirmed visit to jump to yet.'**
  String get demoNoNext;

  /// No description provided for @tabShop.
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get tabShop;

  /// No description provided for @tabShopNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get tabShopNew;

  /// No description provided for @heroSearchShop.
  ///
  /// In en, this message translates to:
  /// **'Search for a service or product'**
  String get heroSearchShop;

  /// No description provided for @searchPhShop.
  ///
  /// In en, this message translates to:
  /// **'Services, products or companies'**
  String get searchPhShop;

  /// No description provided for @searchProducts.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get searchProducts;

  /// No description provided for @searchShopCats.
  ///
  /// In en, this message translates to:
  /// **'Shop categories'**
  String get searchShopCats;

  /// No description provided for @shopT.
  ///
  /// In en, this message translates to:
  /// **'Cleany Shop'**
  String get shopT;

  /// No description provided for @shopSub.
  ///
  /// In en, this message translates to:
  /// **'Everything your home needs to stay fresh.'**
  String get shopSub;

  /// No description provided for @spBannerE.
  ///
  /// In en, this message translates to:
  /// **'New on Cleany'**
  String get spBannerE;

  /// No description provided for @spBannerT1.
  ///
  /// In en, this message translates to:
  /// **'Meet'**
  String get spBannerT1;

  /// No description provided for @spShopNow.
  ///
  /// In en, this message translates to:
  /// **'Shop now'**
  String get spShopNow;

  /// No description provided for @spSearchPh.
  ///
  /// In en, this message translates to:
  /// **'Search products'**
  String get spSearchPh;

  /// No description provided for @spSearchT.
  ///
  /// In en, this message translates to:
  /// **'Search the shop'**
  String get spSearchT;

  /// No description provided for @spSearchNoneB.
  ///
  /// In en, this message translates to:
  /// **'Try another word, or browse the categories.'**
  String get spSearchNoneB;

  /// No description provided for @spCollection.
  ///
  /// In en, this message translates to:
  /// **'The Cleany Collection'**
  String get spCollection;

  /// No description provided for @spFreeOver.
  ///
  /// In en, this message translates to:
  /// **'Free delivery over {v}'**
  String spFreeOver(Object v);

  /// No description provided for @spByCat.
  ///
  /// In en, this message translates to:
  /// **'Shop by category'**
  String get spByCat;

  /// No description provided for @spBest.
  ///
  /// In en, this message translates to:
  /// **'Best sellers'**
  String get spBest;

  /// No description provided for @spAll.
  ///
  /// In en, this message translates to:
  /// **'All products'**
  String get spAll;

  /// No description provided for @spYourOrders.
  ///
  /// In en, this message translates to:
  /// **'Your orders'**
  String get spYourOrders;

  /// No description provided for @spCategories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get spCategories;

  /// No description provided for @spProducts.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get spProducts;

  /// No description provided for @spTrack.
  ///
  /// In en, this message translates to:
  /// **'Track'**
  String get spTrack;

  /// No description provided for @spOrdersInProgress.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 order in progress} other{{n} orders in progress}}'**
  String spOrdersInProgress(int n);

  /// No description provided for @spBrowse.
  ///
  /// In en, this message translates to:
  /// **'Browse the shop'**
  String get spBrowse;

  /// No description provided for @spClosedT.
  ///
  /// In en, this message translates to:
  /// **'The shop is closed for now'**
  String get spClosedT;

  /// No description provided for @spClosedB.
  ///
  /// In en, this message translates to:
  /// **'Cleany Shop opens again soon. Your orders are in Profile › My orders.'**
  String get spClosedB;

  /// No description provided for @spCart.
  ///
  /// In en, this message translates to:
  /// **'Your cart'**
  String get spCart;

  /// No description provided for @spCartN.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Your cart, 1 item} other{Your cart, {n} items}}'**
  String spCartN(int n);

  /// No description provided for @spAddName.
  ///
  /// In en, this message translates to:
  /// **'Add {name} to the cart'**
  String spAddName(Object name);

  /// No description provided for @spAdded.
  ///
  /// In en, this message translates to:
  /// **'{name} added to your cart'**
  String spAdded(Object name);

  /// No description provided for @spRemoved.
  ///
  /// In en, this message translates to:
  /// **'{name} removed'**
  String spRemoved(Object name);

  /// No description provided for @spIn.
  ///
  /// In en, this message translates to:
  /// **'In stock'**
  String get spIn;

  /// No description provided for @spInWhen.
  ///
  /// In en, this message translates to:
  /// **'In stock · delivered {when}'**
  String spInWhen(Object when);

  /// No description provided for @spLeft.
  ///
  /// In en, this message translates to:
  /// **'Only {n} left'**
  String spLeft(Object n);

  /// No description provided for @spOut.
  ///
  /// In en, this message translates to:
  /// **'Out of stock'**
  String get spOut;

  /// No description provided for @spOutNote.
  ///
  /// In en, this message translates to:
  /// **'This product is out of stock. It comes back soon.'**
  String get spOutNote;

  /// No description provided for @spHow.
  ///
  /// In en, this message translates to:
  /// **'How to use'**
  String get spHow;

  /// No description provided for @spQty.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get spQty;

  /// No description provided for @spInCart.
  ///
  /// In en, this message translates to:
  /// **'{n} already in your cart'**
  String spInCart(Object n);

  /// No description provided for @spRelated.
  ///
  /// In en, this message translates to:
  /// **'You may also like'**
  String get spRelated;

  /// No description provided for @spAddCart.
  ///
  /// In en, this message translates to:
  /// **'Add to cart · {v}'**
  String spAddCart(Object v);

  /// No description provided for @spMaxInCart.
  ///
  /// In en, this message translates to:
  /// **'All we have is in your cart'**
  String get spMaxInCart;

  /// No description provided for @spCartEmptyT.
  ///
  /// In en, this message translates to:
  /// **'Your cart is empty'**
  String get spCartEmptyT;

  /// No description provided for @spCartEmptyB.
  ///
  /// In en, this message translates to:
  /// **'Add the products your home needs. We deliver them to your door.'**
  String get spCartEmptyB;

  /// No description provided for @spToFree.
  ///
  /// In en, this message translates to:
  /// **'Add {v} more for free delivery'**
  String spToFree(Object v);

  /// No description provided for @spFreeYes.
  ///
  /// In en, this message translates to:
  /// **'Free delivery on this order'**
  String get spFreeYes;

  /// No description provided for @spDelivery.
  ///
  /// In en, this message translates to:
  /// **'Delivery'**
  String get spDelivery;

  /// No description provided for @spFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get spFree;

  /// No description provided for @spFeeNote.
  ///
  /// In en, this message translates to:
  /// **'Delivery is {fee}, free from {v} of products. Prices are checked again when you place the order.'**
  String spFeeNote(Object fee, Object v);

  /// No description provided for @spCheckout.
  ///
  /// In en, this message translates to:
  /// **'Checkout'**
  String get spCheckout;

  /// No description provided for @spYourCart.
  ///
  /// In en, this message translates to:
  /// **'Your cart'**
  String get spYourCart;

  /// No description provided for @spNoWindows.
  ///
  /// In en, this message translates to:
  /// **'No delivery times this week'**
  String get spNoWindows;

  /// No description provided for @spPickAddress.
  ///
  /// In en, this message translates to:
  /// **'Choose an address below'**
  String get spPickAddress;

  /// No description provided for @spDay.
  ///
  /// In en, this message translates to:
  /// **'Delivery day'**
  String get spDay;

  /// No description provided for @spWindow.
  ///
  /// In en, this message translates to:
  /// **'Delivery time'**
  String get spWindow;

  /// No description provided for @spWinOpen.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get spWinOpen;

  /// No description provided for @spWinShut.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get spWinShut;

  /// No description provided for @spWinFri.
  ///
  /// In en, this message translates to:
  /// **'From {time}'**
  String spWinFri(Object time);

  /// No description provided for @spWinFriday.
  ///
  /// In en, this message translates to:
  /// **'On Fridays we deliver from {time}.'**
  String spWinFriday(Object time);

  /// No description provided for @spWinClosed.
  ///
  /// In en, this message translates to:
  /// **'Orders for this time have closed. Please pick another time.'**
  String get spWinClosed;

  /// No description provided for @spWithVisit.
  ///
  /// In en, this message translates to:
  /// **'With your next Cleany visit'**
  String get spWithVisit;

  /// No description provided for @spWithVisitB.
  ///
  /// In en, this message translates to:
  /// **'{when} · the team brings it at {time}'**
  String spWithVisitB(Object when, Object time);

  /// No description provided for @spWithVisitWhen.
  ///
  /// In en, this message translates to:
  /// **'With your visit · {when}'**
  String spWithVisitWhen(Object when);

  /// No description provided for @spAddress.
  ///
  /// In en, this message translates to:
  /// **'Deliver to'**
  String get spAddress;

  /// No description provided for @spVisitAddress.
  ///
  /// In en, this message translates to:
  /// **'The team brings it to your visit at {addr}.'**
  String spVisitAddress(Object addr);

  /// No description provided for @spPayment.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get spPayment;

  /// No description provided for @spPayOnline.
  ///
  /// In en, this message translates to:
  /// **'Online payment'**
  String get spPayOnline;

  /// No description provided for @spPayCard.
  ///
  /// In en, this message translates to:
  /// **'Card on delivery'**
  String get spPayCard;

  /// No description provided for @spPayCash.
  ///
  /// In en, this message translates to:
  /// **'Cash on delivery'**
  String get spPayCash;

  /// No description provided for @spPayOnlineB.
  ///
  /// In en, this message translates to:
  /// **'Pay by card now. Cleany confirms the payment with the bank before placing your order.'**
  String get spPayOnlineB;

  /// No description provided for @spPayCardB.
  ///
  /// In en, this message translates to:
  /// **'Pay by card to the driver when your order arrives.'**
  String get spPayCardB;

  /// No description provided for @spPayCardVisitB.
  ///
  /// In en, this message translates to:
  /// **'Pay by card to your team when they bring your order.'**
  String get spPayCardVisitB;

  /// No description provided for @spPayCashB.
  ///
  /// In en, this message translates to:
  /// **'Pay in cash when your order arrives.'**
  String get spPayCashB;

  /// No description provided for @spPlace.
  ///
  /// In en, this message translates to:
  /// **'Place order · {v}'**
  String spPlace(Object v);

  /// No description provided for @spPayT.
  ///
  /// In en, this message translates to:
  /// **'Pay for your order'**
  String get spPayT;

  /// No description provided for @spPaySub.
  ///
  /// In en, this message translates to:
  /// **'Cleany Shop · {n}'**
  String spPaySub(Object n);

  /// No description provided for @spPayStep.
  ///
  /// In en, this message translates to:
  /// **'Placing your order'**
  String get spPayStep;

  /// No description provided for @spELeft.
  ///
  /// In en, this message translates to:
  /// **'Only {n} left in stock.'**
  String spELeft(Object n);

  /// No description provided for @spEOut.
  ///
  /// In en, this message translates to:
  /// **'This product is out of stock.'**
  String get spEOut;

  /// No description provided for @spEMaxQty.
  ///
  /// In en, this message translates to:
  /// **'You can order up to {n} of one product.'**
  String spEMaxQty(Object n);

  /// No description provided for @spEShopClosed.
  ///
  /// In en, this message translates to:
  /// **'The shop is closed for now.'**
  String get spEShopClosed;

  /// No description provided for @spEPriceChanged.
  ///
  /// In en, this message translates to:
  /// **'The total changed. Check it and place the order again.'**
  String get spEPriceChanged;

  /// No description provided for @spEWindowClosed.
  ///
  /// In en, this message translates to:
  /// **'That delivery time has closed. Choose another one.'**
  String get spEWindowClosed;

  /// No description provided for @spEVisitUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Your visit changed. Choose a delivery time instead.'**
  String get spEVisitUnavailable;

  /// No description provided for @spECartEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your cart is empty.'**
  String get spECartEmpty;

  /// No description provided for @spETooLate.
  ///
  /// In en, this message translates to:
  /// **'Your order is already packed, so it can no longer be cancelled.'**
  String get spETooLate;

  /// No description provided for @spENoAddress.
  ///
  /// In en, this message translates to:
  /// **'Choose where to deliver your order.'**
  String get spENoAddress;

  /// No description provided for @spEOutsideArea.
  ///
  /// In en, this message translates to:
  /// **'Cleany doesn\'t deliver to this address yet.'**
  String get spEOutsideArea;

  /// No description provided for @spECardDeclined.
  ///
  /// In en, this message translates to:
  /// **'Your bank declined this card. Try another card, or pay on delivery.'**
  String get spECardDeclined;

  /// No description provided for @spECardInvalid.
  ///
  /// In en, this message translates to:
  /// **'Check the card number.'**
  String get spECardInvalid;

  /// No description provided for @coErrOutOfStock.
  ///
  /// In en, this message translates to:
  /// **'A product in your cart is no longer in stock. Check your cart.'**
  String get coErrOutOfStock;

  /// No description provided for @coErrPriceChanged.
  ///
  /// In en, this message translates to:
  /// **'The total changed. Check it and place the order again.'**
  String get coErrPriceChanged;

  /// No description provided for @coErrWindowClosed.
  ///
  /// In en, this message translates to:
  /// **'That delivery time has closed. Choose another one.'**
  String get coErrWindowClosed;

  /// No description provided for @coErrVisitUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Your visit changed. Choose a delivery time instead.'**
  String get coErrVisitUnavailable;

  /// No description provided for @coErrCartEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your cart is empty.'**
  String get coErrCartEmpty;

  /// No description provided for @coErrShopClosed.
  ///
  /// In en, this message translates to:
  /// **'The shop is closed for now.'**
  String get coErrShopClosed;

  /// No description provided for @spPlacedT.
  ///
  /// In en, this message translates to:
  /// **'Order placed'**
  String get spPlacedT;

  /// No description provided for @spPlacedB.
  ///
  /// In en, this message translates to:
  /// **'It arrives {when}. We let you know when it is on its way.'**
  String spPlacedB(Object when);

  /// No description provided for @spPlacedBVisit.
  ///
  /// In en, this message translates to:
  /// **'Your team brings it to your visit on {when} at {time}.'**
  String spPlacedBVisit(Object when, Object time);

  /// No description provided for @spPayCashDue.
  ///
  /// In en, this message translates to:
  /// **'Cash on delivery'**
  String get spPayCashDue;

  /// No description provided for @spPayCardDue.
  ///
  /// In en, this message translates to:
  /// **'Card on delivery'**
  String get spPayCardDue;

  /// No description provided for @spTrackOrder.
  ///
  /// In en, this message translates to:
  /// **'Track order'**
  String get spTrackOrder;

  /// No description provided for @spKeepShopping.
  ///
  /// In en, this message translates to:
  /// **'Keep shopping'**
  String get spKeepShopping;

  /// No description provided for @spMyOrders.
  ///
  /// In en, this message translates to:
  /// **'My orders'**
  String get spMyOrders;

  /// No description provided for @spMyOrdersB.
  ///
  /// In en, this message translates to:
  /// **'Your Cleany Shop orders.'**
  String get spMyOrdersB;

  /// No description provided for @spOrdersNoneT.
  ///
  /// In en, this message translates to:
  /// **'No orders yet'**
  String get spOrdersNoneT;

  /// No description provided for @spOrdersNoneB.
  ///
  /// In en, this message translates to:
  /// **'Your Cleany Shop orders appear here.'**
  String get spOrdersNoneB;

  /// No description provided for @spOrderNone.
  ///
  /// In en, this message translates to:
  /// **'This order is not in your account'**
  String get spOrderNone;

  /// No description provided for @spDeliveredOn.
  ///
  /// In en, this message translates to:
  /// **'Delivered {when}'**
  String spDeliveredOn(Object when);

  /// No description provided for @spCancelledOn.
  ///
  /// In en, this message translates to:
  /// **'Cancelled {when}'**
  String spCancelledOn(Object when);

  /// No description provided for @spStPlaced.
  ///
  /// In en, this message translates to:
  /// **'Order placed'**
  String get spStPlaced;

  /// No description provided for @spStUpdated.
  ///
  /// In en, this message translates to:
  /// **'Order updated'**
  String get spStUpdated;

  /// No description provided for @spStConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Order confirmed'**
  String get spStConfirmed;

  /// No description provided for @spStPacked.
  ///
  /// In en, this message translates to:
  /// **'Packed'**
  String get spStPacked;

  /// No description provided for @spStOutForDelivery.
  ///
  /// In en, this message translates to:
  /// **'Out for delivery'**
  String get spStOutForDelivery;

  /// No description provided for @spStDelivered.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get spStDelivered;

  /// No description provided for @spStCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get spStCancelled;

  /// No description provided for @spStWithTeam.
  ///
  /// In en, this message translates to:
  /// **'With your Cleany team'**
  String get spStWithTeam;

  /// No description provided for @spStDeliveredVisit.
  ///
  /// In en, this message translates to:
  /// **'Delivered at your visit'**
  String get spStDeliveredVisit;

  /// No description provided for @spOnWay.
  ///
  /// In en, this message translates to:
  /// **'On its way'**
  String get spOnWay;

  /// No description provided for @spOrderRef.
  ///
  /// In en, this message translates to:
  /// **'Order {ref}'**
  String spOrderRef(Object ref);

  /// No description provided for @spEta.
  ///
  /// In en, this message translates to:
  /// **'Arriving {when}'**
  String spEta(Object when);

  /// No description provided for @spEtaB.
  ///
  /// In en, this message translates to:
  /// **'Delivered to {where}'**
  String spEtaB(Object where);

  /// No description provided for @spEtaVisit.
  ///
  /// In en, this message translates to:
  /// **'With your visit {when} at {time}'**
  String spEtaVisit(Object when, Object time);

  /// No description provided for @spEtaVisitB.
  ///
  /// In en, this message translates to:
  /// **'Your Cleany team brings it to {where}'**
  String spEtaVisitB(Object where);

  /// No description provided for @spEtaLate.
  ///
  /// In en, this message translates to:
  /// **'Running late: on its way as soon as possible'**
  String get spEtaLate;

  /// No description provided for @spEtaDelivered.
  ///
  /// In en, this message translates to:
  /// **'Delivered {when}'**
  String spEtaDelivered(Object when);

  /// No description provided for @spEtaCancelled.
  ///
  /// In en, this message translates to:
  /// **'This order was cancelled'**
  String get spEtaCancelled;

  /// No description provided for @spTlPaid.
  ///
  /// In en, this message translates to:
  /// **'paid online'**
  String get spTlPaid;

  /// No description provided for @spTlDue.
  ///
  /// In en, this message translates to:
  /// **'pay on delivery'**
  String get spTlDue;

  /// No description provided for @spTlPackedSoon.
  ///
  /// In en, this message translates to:
  /// **'At the Cleany warehouse'**
  String get spTlPackedSoon;

  /// No description provided for @spTlOutWhen.
  ///
  /// In en, this message translates to:
  /// **'The driver sets off {when}'**
  String spTlOutWhen(Object when);

  /// No description provided for @spTlRunningLate.
  ///
  /// In en, this message translates to:
  /// **'Running late'**
  String get spTlRunningLate;

  /// No description provided for @spTlWithTeam.
  ///
  /// In en, this message translates to:
  /// **'Your team picks it up for the visit {when}'**
  String spTlWithTeam(Object when);

  /// No description provided for @spTlAtVisit.
  ///
  /// In en, this message translates to:
  /// **'{when}'**
  String spTlAtVisit(Object when);

  /// No description provided for @spMovedNote.
  ///
  /// In en, this message translates to:
  /// **'Your visit {ref} was cancelled, so your order now arrives {when}.'**
  String spMovedNote(Object ref, Object when);

  /// No description provided for @spPaidOnline.
  ///
  /// In en, this message translates to:
  /// **'Paid online'**
  String get spPaidOnline;

  /// No description provided for @spPaidCash.
  ///
  /// In en, this message translates to:
  /// **'Paid in cash on delivery'**
  String get spPaidCash;

  /// No description provided for @spPaidCard.
  ///
  /// In en, this message translates to:
  /// **'Paid by card on delivery'**
  String get spPaidCard;

  /// No description provided for @spPayVoid.
  ///
  /// In en, this message translates to:
  /// **'Nothing to pay'**
  String get spPayVoid;

  /// No description provided for @spRefunded.
  ///
  /// In en, this message translates to:
  /// **'{v} refunded to your card'**
  String spRefunded(Object v);

  /// No description provided for @spCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel order'**
  String get spCancel;

  /// No description provided for @spCancelT.
  ///
  /// In en, this message translates to:
  /// **'Cancel this order?'**
  String get spCancelT;

  /// No description provided for @spCancelB.
  ///
  /// In en, this message translates to:
  /// **'Your order is not packed yet, so you can cancel it at no cost.'**
  String get spCancelB;

  /// No description provided for @spCancelBRefund.
  ///
  /// In en, this message translates to:
  /// **'Your order is not packed yet. We refund {v} to your card.'**
  String spCancelBRefund(Object v);

  /// No description provided for @spCancelYes.
  ///
  /// In en, this message translates to:
  /// **'Cancel order'**
  String get spCancelYes;

  /// No description provided for @spCancelNo.
  ///
  /// In en, this message translates to:
  /// **'Keep my order'**
  String get spCancelNo;

  /// No description provided for @spCancelledToast.
  ///
  /// In en, this message translates to:
  /// **'Order cancelled'**
  String get spCancelledToast;

  /// No description provided for @spBuyAgain.
  ///
  /// In en, this message translates to:
  /// **'Buy again'**
  String get spBuyAgain;

  /// No description provided for @spAgainDone.
  ///
  /// In en, this message translates to:
  /// **'{n} added to your cart'**
  String spAgainDone(Object n);

  /// No description provided for @spHelp.
  ///
  /// In en, this message translates to:
  /// **'Help with this order'**
  String get spHelp;

  /// No description provided for @spReceipt.
  ///
  /// In en, this message translates to:
  /// **'Receipt'**
  String get spReceipt;

  /// No description provided for @spRPlaced.
  ///
  /// In en, this message translates to:
  /// **'Placed'**
  String get spRPlaced;

  /// No description provided for @spRPayment.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get spRPayment;

  /// No description provided for @spRStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get spRStatus;

  /// No description provided for @spRNo.
  ///
  /// In en, this message translates to:
  /// **'Receipt no.'**
  String get spRNo;

  /// No description provided for @spRTo.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get spRTo;

  /// No description provided for @spRPayPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get spRPayPaid;

  /// No description provided for @spRPayDue.
  ///
  /// In en, this message translates to:
  /// **'Due on delivery'**
  String get spRPayDue;

  /// No description provided for @spRPayCollected.
  ///
  /// In en, this message translates to:
  /// **'Paid on delivery'**
  String get spRPayCollected;

  /// No description provided for @spRPayRefunded.
  ///
  /// In en, this message translates to:
  /// **'Refunded'**
  String get spRPayRefunded;

  /// No description provided for @spRPayVoid.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get spRPayVoid;

  /// No description provided for @spFreshT.
  ///
  /// In en, this message translates to:
  /// **'Keep it fresh between visits'**
  String get spFreshT;

  /// No description provided for @spFreshB.
  ///
  /// In en, this message translates to:
  /// **'The products our team uses, delivered to your door.'**
  String get spFreshB;

  /// No description provided for @spFreshGo.
  ///
  /// In en, this message translates to:
  /// **'Shop essentials'**
  String get spFreshGo;

  /// No description provided for @gateTShop.
  ///
  /// In en, this message translates to:
  /// **'Sign in to place your order'**
  String get gateTShop;

  /// No description provided for @gateShop1.
  ///
  /// In en, this message translates to:
  /// **'Your cart is kept'**
  String get gateShop1;

  /// No description provided for @gateShop2.
  ///
  /// In en, this message translates to:
  /// **'Delivery to your saved addresses'**
  String get gateShop2;

  /// No description provided for @nfShop.
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get nfShop;

  /// No description provided for @nShopPlacedT.
  ///
  /// In en, this message translates to:
  /// **'Order placed'**
  String get nShopPlacedT;

  /// No description provided for @nShopPlacedB.
  ///
  /// In en, this message translates to:
  /// **'{ref} arrives {when}.'**
  String nShopPlacedB(Object ref, Object when);

  /// No description provided for @nShopPlacedBVisit.
  ///
  /// In en, this message translates to:
  /// **'{ref} comes with your visit {when}.'**
  String nShopPlacedBVisit(Object ref, Object when);

  /// No description provided for @nShopPackedT.
  ///
  /// In en, this message translates to:
  /// **'Your order is packed'**
  String get nShopPackedT;

  /// No description provided for @nShopPackedB.
  ///
  /// In en, this message translates to:
  /// **'{ref} is ready. It arrives {when}.'**
  String nShopPackedB(Object ref, Object when);

  /// No description provided for @nShopPackedBVisit.
  ///
  /// In en, this message translates to:
  /// **'{ref} is ready for your team to bring {when}.'**
  String nShopPackedBVisit(Object ref, Object when);

  /// No description provided for @nShopOutT.
  ///
  /// In en, this message translates to:
  /// **'Your order is on its way'**
  String get nShopOutT;

  /// No description provided for @nShopOutTVisit.
  ///
  /// In en, this message translates to:
  /// **'Your team has your order'**
  String get nShopOutTVisit;

  /// No description provided for @nShopOutB.
  ///
  /// In en, this message translates to:
  /// **'Arriving {when}.'**
  String nShopOutB(Object when);

  /// No description provided for @nShopOutBVisit.
  ///
  /// In en, this message translates to:
  /// **'They bring {ref} to your visit.'**
  String nShopOutBVisit(Object ref);

  /// No description provided for @nShopDeliveredT.
  ///
  /// In en, this message translates to:
  /// **'Your order was delivered'**
  String get nShopDeliveredT;

  /// No description provided for @nShopDeliveredB.
  ///
  /// In en, this message translates to:
  /// **'{ref} was delivered. Enjoy your fresh home.'**
  String nShopDeliveredB(Object ref);

  /// No description provided for @nShopCancelledT.
  ///
  /// In en, this message translates to:
  /// **'Order cancelled'**
  String get nShopCancelledT;

  /// No description provided for @nShopCancelledB.
  ///
  /// In en, this message translates to:
  /// **'{ref} is cancelled.'**
  String nShopCancelledB(Object ref);

  /// No description provided for @nShopRefundNote.
  ///
  /// In en, this message translates to:
  /// **'{amount} goes back to your card.'**
  String nShopRefundNote(Object amount);

  /// No description provided for @nShopMovedT.
  ///
  /// In en, this message translates to:
  /// **'Your delivery moved'**
  String get nShopMovedT;

  /// No description provided for @nShopMovedB.
  ///
  /// In en, this message translates to:
  /// **'Your visit was cancelled, so {ref} now arrives {when}.'**
  String nShopMovedB(Object ref, Object when);

  /// No description provided for @dcShop.
  ///
  /// In en, this message translates to:
  /// **'Cleany Shop'**
  String get dcShop;

  /// No description provided for @dcShopOn.
  ///
  /// In en, this message translates to:
  /// **'Shop tab'**
  String get dcShopOn;

  /// No description provided for @dcShopBanner.
  ///
  /// In en, this message translates to:
  /// **'Home banner'**
  String get dcShopBanner;

  /// No description provided for @dcShopFee.
  ///
  /// In en, this message translates to:
  /// **'Delivery fee'**
  String get dcShopFee;

  /// No description provided for @dcShopFree.
  ///
  /// In en, this message translates to:
  /// **'Free from'**
  String get dcShopFree;

  /// No description provided for @dcShopOrder.
  ///
  /// In en, this message translates to:
  /// **'Latest order'**
  String get dcShopOrder;

  /// No description provided for @dcShopNone.
  ///
  /// In en, this message translates to:
  /// **'No orders yet. Place one in the app.'**
  String get dcShopNone;

  /// No description provided for @dcShopTo.
  ///
  /// In en, this message translates to:
  /// **'Move to'**
  String get dcShopTo;

  /// No description provided for @dcShopPacked.
  ///
  /// In en, this message translates to:
  /// **'Packed'**
  String get dcShopPacked;

  /// No description provided for @dcShopOut.
  ///
  /// In en, this message translates to:
  /// **'Out'**
  String get dcShopOut;

  /// No description provided for @dcShopDelivered.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get dcShopDelivered;

  /// No description provided for @dcShopJump.
  ///
  /// In en, this message translates to:
  /// **'Jump to the delivery time'**
  String get dcShopJump;

  /// No description provided for @dcShopStock.
  ///
  /// In en, this message translates to:
  /// **'Stock'**
  String get dcShopStock;

  /// No description provided for @dcShopMarkOut.
  ///
  /// In en, this message translates to:
  /// **'Mark out of stock'**
  String get dcShopMarkOut;

  /// No description provided for @dcShopRestock.
  ///
  /// In en, this message translates to:
  /// **'Back in stock'**
  String get dcShopRestock;

  /// No description provided for @dcShopDone.
  ///
  /// In en, this message translates to:
  /// **'Order moved on'**
  String get dcShopDone;

  /// No description provided for @stLongAssigned.
  ///
  /// In en, this message translates to:
  /// **'{names} will arrive at {time}.'**
  String stLongAssigned(Object names, Object time);

  /// No description provided for @stLongAssignedTeam.
  ///
  /// In en, this message translates to:
  /// **'Your team arrives at {time}.'**
  String stLongAssignedTeam(Object time);

  /// No description provided for @coFeatured.
  ///
  /// In en, this message translates to:
  /// **'Featured company'**
  String get coFeatured;

  /// No description provided for @coNotListed.
  ///
  /// In en, this message translates to:
  /// **'This company is not taking bookings on Cleany right now.'**
  String get coNotListed;

  /// No description provided for @pwRulesHint.
  ///
  /// In en, this message translates to:
  /// **'8 to 72 characters, with an upper and a lower case letter, a number and a symbol.'**
  String get pwRulesHint;

  /// No description provided for @delNowB.
  ///
  /// In en, this message translates to:
  /// **'Your account is deleted straight away: you\'re signed out on every device and can\'t sign in with it again.'**
  String get delNowB;

  /// No description provided for @delNowConfirm.
  ///
  /// In en, this message translates to:
  /// **'I understand this can\'t be undone.'**
  String get delNowConfirm;

  /// No description provided for @delNowPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your password to confirm.'**
  String get delNowPasswordHint;

  /// No description provided for @delReasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Why are you leaving? (optional)'**
  String get delReasonLabel;

  /// No description provided for @deleteNow.
  ///
  /// In en, this message translates to:
  /// **'Delete my account'**
  String get deleteNow;

  /// No description provided for @accountDeleted.
  ///
  /// In en, this message translates to:
  /// **'Your account has been deleted'**
  String get accountDeleted;

  /// No description provided for @changeEmailT.
  ///
  /// In en, this message translates to:
  /// **'Change your email'**
  String get changeEmailT;

  /// No description provided for @changePhoneT.
  ///
  /// In en, this message translates to:
  /// **'Change your mobile number'**
  String get changePhoneT;

  /// No description provided for @newEmail.
  ///
  /// In en, this message translates to:
  /// **'New email'**
  String get newEmail;

  /// No description provided for @newMobile.
  ///
  /// In en, this message translates to:
  /// **'New mobile number'**
  String get newMobile;

  /// No description provided for @codeSentToDest.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code we sent to {dest}.'**
  String codeSentToDest(String dest);

  /// No description provided for @emailUpdated.
  ///
  /// In en, this message translates to:
  /// **'Email updated'**
  String get emailUpdated;

  /// No description provided for @phoneUpdated.
  ///
  /// In en, this message translates to:
  /// **'Mobile number updated'**
  String get phoneUpdated;

  /// No description provided for @contactChangeHint.
  ///
  /// In en, this message translates to:
  /// **'We\'ll send a code to confirm the new one.'**
  String get contactChangeHint;

  /// No description provided for @lastSeenOn.
  ///
  /// In en, this message translates to:
  /// **'Last seen {date}'**
  String lastSeenOn(String date);

  /// No description provided for @devicesNote.
  ///
  /// In en, this message translates to:
  /// **'Changing your password signs out your other devices.'**
  String get devicesNote;

  /// No description provided for @npApiEmpty.
  ///
  /// In en, this message translates to:
  /// **'There\'s nothing to switch off right now. Messages about your bookings and account always reach you.'**
  String get npApiEmpty;

  /// No description provided for @feedbackT.
  ///
  /// In en, this message translates to:
  /// **'Send feedback'**
  String get feedbackT;

  /// No description provided for @feedbackSub.
  ///
  /// In en, this message translates to:
  /// **'Tell us what works and what doesn\'t.'**
  String get feedbackSub;

  /// No description provided for @fbIssue.
  ///
  /// In en, this message translates to:
  /// **'Report an issue'**
  String get fbIssue;

  /// No description provided for @fbImprovement.
  ///
  /// In en, this message translates to:
  /// **'Suggest an improvement'**
  String get fbImprovement;

  /// No description provided for @fbGeneral.
  ///
  /// In en, this message translates to:
  /// **'General feedback'**
  String get fbGeneral;

  /// No description provided for @fbPh.
  ///
  /// In en, this message translates to:
  /// **'What would you like to tell us?'**
  String get fbPh;

  /// No description provided for @fbTooShort.
  ///
  /// In en, this message translates to:
  /// **'Write at least 10 characters.'**
  String get fbTooShort;

  /// No description provided for @fbSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get fbSend;

  /// No description provided for @fbThanks.
  ///
  /// In en, this message translates to:
  /// **'Thanks, we\'ve got your feedback'**
  String get fbThanks;

  /// No description provided for @faqEmptyT.
  ///
  /// In en, this message translates to:
  /// **'No questions yet'**
  String get faqEmptyT;

  /// No description provided for @faqEmptyB.
  ///
  /// In en, this message translates to:
  /// **'Our team is still writing the answers. Contact us and we\'ll help you directly.'**
  String get faqEmptyB;

  /// No description provided for @contactTips.
  ///
  /// In en, this message translates to:
  /// **'For a faster reply'**
  String get contactTips;

  /// No description provided for @legalAcceptT.
  ///
  /// In en, this message translates to:
  /// **'Please review our updated terms'**
  String get legalAcceptT;

  /// No description provided for @legalAcceptB.
  ///
  /// In en, this message translates to:
  /// **'Accept the documents below to keep using Cleany.'**
  String get legalAcceptB;

  /// No description provided for @legalAccept.
  ///
  /// In en, this message translates to:
  /// **'I accept'**
  String get legalAccept;

  /// No description provided for @legalRead.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get legalRead;

  /// No description provided for @reqUnavailableT.
  ///
  /// In en, this message translates to:
  /// **'Requests aren\'t available yet'**
  String get reqUnavailableT;

  /// No description provided for @reqUnavailableB.
  ///
  /// In en, this message translates to:
  /// **'For now, write to us by email or send us feedback and we\'ll take it from there.'**
  String get reqUnavailableB;

  /// No description provided for @rateUnavailableT.
  ///
  /// In en, this message translates to:
  /// **'Ratings aren\'t available yet'**
  String get rateUnavailableT;

  /// No description provided for @rateUnavailableB.
  ///
  /// In en, this message translates to:
  /// **'Thanks for wanting to tell us. You can send us feedback in the meantime.'**
  String get rateUnavailableB;

  /// No description provided for @updateT.
  ///
  /// In en, this message translates to:
  /// **'A new version of Cleany'**
  String get updateT;

  /// No description provided for @updateRequiredT.
  ///
  /// In en, this message translates to:
  /// **'Please update Cleany'**
  String get updateRequiredT;

  /// No description provided for @updateRequiredB.
  ///
  /// In en, this message translates to:
  /// **'This version of the app is no longer supported. Update it to keep booking.'**
  String get updateRequiredB;

  /// No description provided for @updateAvailableB.
  ///
  /// In en, this message translates to:
  /// **'A newer version is ready, with the latest improvements.'**
  String get updateAvailableB;

  /// No description provided for @updateNow.
  ///
  /// In en, this message translates to:
  /// **'Update now'**
  String get updateNow;

  /// No description provided for @updateEyebrow.
  ///
  /// In en, this message translates to:
  /// **'New version'**
  String get updateEyebrow;

  /// No description provided for @updateLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get updateLater;

  /// No description provided for @updateFreeNote.
  ///
  /// In en, this message translates to:
  /// **'Free from your app store'**
  String get updateFreeNote;

  /// No description provided for @updateBenefitBooking.
  ///
  /// In en, this message translates to:
  /// **'A smoother way to book'**
  String get updateBenefitBooking;

  /// No description provided for @updateBenefitSpeed.
  ///
  /// In en, this message translates to:
  /// **'Faster and more reliable'**
  String get updateBenefitSpeed;

  /// No description provided for @updateBenefitSecurity.
  ///
  /// In en, this message translates to:
  /// **'The latest security fixes'**
  String get updateBenefitSecurity;

  /// No description provided for @chooseLocationT.
  ///
  /// In en, this message translates to:
  /// **'Choose your location'**
  String get chooseLocationT;

  /// No description provided for @chooseLocationEmptyB.
  ///
  /// In en, this message translates to:
  /// **'Add your address so we can show the services and times available in your area.'**
  String get chooseLocationEmptyB;

  /// No description provided for @showAllAddresses.
  ///
  /// In en, this message translates to:
  /// **'Show all my addresses'**
  String get showAllAddresses;

  /// No description provided for @addNewAddress.
  ///
  /// In en, this message translates to:
  /// **'Add new address'**
  String get addNewAddress;

  /// No description provided for @addrSetDefault.
  ///
  /// In en, this message translates to:
  /// **'Set as default'**
  String get addrSetDefault;

  /// No description provided for @addrMenuEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get addrMenuEdit;

  /// No description provided for @addrMenuDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get addrMenuDelete;

  /// No description provided for @addrMore.
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get addrMore;

  /// No description provided for @ctaUrl.
  ///
  /// In en, this message translates to:
  /// **'Read more'**
  String get ctaUrl;

  /// No description provided for @tkConversation.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get tkConversation;

  /// No description provided for @tkFromCleany.
  ///
  /// In en, this message translates to:
  /// **'Cleany'**
  String get tkFromCleany;

  /// No description provided for @tkFromYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get tkFromYou;

  /// No description provided for @tkNoMessages.
  ///
  /// In en, this message translates to:
  /// **'No replies yet. Cleany\'s team will write to you here.'**
  String get tkNoMessages;

  /// No description provided for @tkReplyPh.
  ///
  /// In en, this message translates to:
  /// **'Write to Cleany\'s team'**
  String get tkReplyPh;

  /// No description provided for @tkReplySend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get tkReplySend;

  /// No description provided for @tkReplyReopens.
  ///
  /// In en, this message translates to:
  /// **'Writing again opens this request again.'**
  String get tkReplyReopens;

  /// No description provided for @tkNewReply.
  ///
  /// In en, this message translates to:
  /// **'New reply'**
  String get tkNewReply;

  /// No description provided for @errPasswordSame.
  ///
  /// In en, this message translates to:
  /// **'Choose a new password different from your current one.'**
  String get errPasswordSame;

  /// No description provided for @phoneAdd.
  ///
  /// In en, this message translates to:
  /// **'Add your mobile number'**
  String get phoneAdd;

  /// No description provided for @phoneAddHint.
  ///
  /// In en, this message translates to:
  /// **'We\'ll text you a 6-digit code to verify it.'**
  String get phoneAddHint;

  /// No description provided for @contactLockedHint.
  ///
  /// In en, this message translates to:
  /// **'Verified. It can\'t be changed in the app; contact support if it needs to change.'**
  String get contactLockedHint;

  /// No description provided for @phoneUseOther.
  ///
  /// In en, this message translates to:
  /// **'Use a different number'**
  String get phoneUseOther;

  /// No description provided for @mapSearchT.
  ///
  /// In en, this message translates to:
  /// **'Find your address'**
  String get mapSearchT;

  /// No description provided for @mapSearchPh.
  ///
  /// In en, this message translates to:
  /// **'Search a building, street or area'**
  String get mapSearchPh;

  /// No description provided for @mapDragHint.
  ///
  /// In en, this message translates to:
  /// **'Search, or move the map until the pin is on your door.'**
  String get mapDragHint;

  /// No description provided for @mapFinding.
  ///
  /// In en, this message translates to:
  /// **'Finding the address…'**
  String get mapFinding;

  /// No description provided for @mapNoResults.
  ///
  /// In en, this message translates to:
  /// **'No places found in Qatar'**
  String get mapNoResults;

  /// No description provided for @mapMyLocation.
  ///
  /// In en, this message translates to:
  /// **'My location'**
  String get mapMyLocation;

  /// No description provided for @mapLocationOff.
  ///
  /// In en, this message translates to:
  /// **'Turn on location access to use where you are.'**
  String get mapLocationOff;

  /// No description provided for @mapOutside.
  ///
  /// In en, this message translates to:
  /// **'We don\'t serve this spot yet. Move the pin to an address in an area we cover.'**
  String get mapOutside;

  /// No description provided for @mapPinNeeded.
  ///
  /// In en, this message translates to:
  /// **'Place the pin on your address on the map.'**
  String get mapPinNeeded;

  /// No description provided for @locOffT.
  ///
  /// In en, this message translates to:
  /// **'Location is off'**
  String get locOffT;

  /// No description provided for @locOffMsg.
  ///
  /// In en, this message translates to:
  /// **'Turn on location services so the map can open where you are.'**
  String get locOffMsg;

  /// No description provided for @locBlockedT.
  ///
  /// In en, this message translates to:
  /// **'Allow location access'**
  String get locBlockedT;

  /// No description provided for @locBlockedMsg.
  ///
  /// In en, this message translates to:
  /// **'Location access for Cleany is turned off. Allow it in Settings so the map can open where you are and place your address correctly.'**
  String get locBlockedMsg;

  /// No description provided for @openSettings.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get openSettings;

  /// No description provided for @notNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNow;

  /// No description provided for @addrMakeDefault.
  ///
  /// In en, this message translates to:
  /// **'Default address'**
  String get addrMakeDefault;

  /// No description provided for @addrMakeDefaultSub.
  ///
  /// In en, this message translates to:
  /// **'Use this address first when you book.'**
  String get addrMakeDefaultSub;

  /// No description provided for @addrIsDefault.
  ///
  /// In en, this message translates to:
  /// **'This is your default. Make another address the default to change it.'**
  String get addrIsDefault;

  /// No description provided for @emailAddHint.
  ///
  /// In en, this message translates to:
  /// **'Your mobile is verified. Now we\'ll email you a 6-digit code to verify your email.'**
  String get emailAddHint;

  /// No description provided for @emailUseOther.
  ///
  /// In en, this message translates to:
  /// **'Use a different email'**
  String get emailUseOther;

  /// No description provided for @emailAfterMobileHint.
  ///
  /// In en, this message translates to:
  /// **'We\'ll email you a code to verify it after your mobile.'**
  String get emailAfterMobileHint;

  /// No description provided for @emailAdd.
  ///
  /// In en, this message translates to:
  /// **'Add your email'**
  String get emailAdd;

  /// No description provided for @emailAddProfileHint.
  ///
  /// In en, this message translates to:
  /// **'We\'ll email you a 6-digit code to verify it.'**
  String get emailAddProfileHint;

  /// No description provided for @spBestSeller.
  ///
  /// In en, this message translates to:
  /// **'Best Seller'**
  String get spBestSeller;

  /// No description provided for @spLess.
  ///
  /// In en, this message translates to:
  /// **'One less'**
  String get spLess;

  /// No description provided for @spMore.
  ///
  /// In en, this message translates to:
  /// **'One more'**
  String get spMore;

  /// No description provided for @spInCartNow.
  ///
  /// In en, this message translates to:
  /// **'In your cart'**
  String get spInCartNow;

  /// No description provided for @spViewCart.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{View cart · 1 item} other{View cart · {n} items}}'**
  String spViewCart(int n);

  /// No description provided for @removeAddressT.
  ///
  /// In en, this message translates to:
  /// **'Remove this address?'**
  String get removeAddressT;

  /// No description provided for @removeAddressB.
  ///
  /// In en, this message translates to:
  /// **'It won\'t be offered when you book. Bookings already made keep their address.'**
  String get removeAddressB;

  /// No description provided for @multiCtaBNoMax.
  ///
  /// In en, this message translates to:
  /// **'One team, one time and one total.'**
  String get multiCtaBNoMax;

  /// No description provided for @gtkMultiBNoMax.
  ///
  /// In en, this message translates to:
  /// **'Book several Cleany services together: one team, one time and one total.'**
  String get gtkMultiBNoMax;

  /// No description provided for @gtkSuppliesBNoRate.
  ///
  /// In en, this message translates to:
  /// **'Use your own, or ask the team to bring products and equipment. The price shows in your estimate.'**
  String get gtkSuppliesBNoRate;

  /// No description provided for @gtkCancelBNoHours.
  ///
  /// In en, this message translates to:
  /// **'Reschedule from Bookings before the start.'**
  String get gtkCancelBNoHours;

  /// No description provided for @gtkPartnerCancelBNoHours.
  ///
  /// In en, this message translates to:
  /// **'Reschedule from Bookings before the start. Cancellation is by request; your booking shows any fee before you send it.'**
  String get gtkPartnerCancelBNoHours;

  /// No description provided for @coChangesCleanyNoHours.
  ///
  /// In en, this message translates to:
  /// **'Reschedule from Bookings before the start.'**
  String get coChangesCleanyNoHours;

  /// No description provided for @coChangesPartnerNoHours.
  ///
  /// In en, this message translates to:
  /// **'Reschedule from Bookings before the start. To cancel, send a request; your booking shows any fee before you send it.'**
  String get coChangesPartnerNoHours;

  /// No description provided for @reschedLateNoHours.
  ///
  /// In en, this message translates to:
  /// **'It\'s too close to the start to change it here. Customer care can help.'**
  String get reschedLateNoHours;

  /// No description provided for @policyPartnerFreeNoPct.
  ///
  /// In en, this message translates to:
  /// **'To cancel, send {company} a request. Accepted before {when}: no fee. After that, a fee may apply.'**
  String policyPartnerFreeNoPct(Object company, Object when);

  /// No description provided for @crFeeAmount.
  ///
  /// In en, this message translates to:
  /// **'If {company} accepts, a fee of {fee} applies.'**
  String crFeeAmount(Object company, Object fee);

  /// No description provided for @vatLabel.
  ///
  /// In en, this message translates to:
  /// **'VAT'**
  String get vatLabel;

  /// No description provided for @dayStartsAt.
  ///
  /// In en, this message translates to:
  /// **'Visits start at {time} on this day.'**
  String dayStartsAt(Object time);

  /// No description provided for @errCodeExpired.
  ///
  /// In en, this message translates to:
  /// **'That code has expired. Tap Resend code for a new one.'**
  String get errCodeExpired;

  /// No description provided for @emailNotVerified.
  ///
  /// In en, this message translates to:
  /// **'Not verified'**
  String get emailNotVerified;

  /// No description provided for @emailVerifyHint.
  ///
  /// In en, this message translates to:
  /// **'We sent a code to this email. Enter it to confirm your email, or send a new one.'**
  String get emailVerifyHint;

  /// No description provided for @emailEnterCode.
  ///
  /// In en, this message translates to:
  /// **'Enter code'**
  String get emailEnterCode;

  /// No description provided for @emailSendAgain.
  ///
  /// In en, this message translates to:
  /// **'Send email again'**
  String get emailSendAgain;

  /// No description provided for @emailSentAgain.
  ///
  /// In en, this message translates to:
  /// **'We\'ve sent a new code to {email}.'**
  String emailSentAgain(String email);

  /// No description provided for @confirmEmailT.
  ///
  /// In en, this message translates to:
  /// **'Confirm your email'**
  String get confirmEmailT;

  /// No description provided for @emailConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Email confirmed'**
  String get emailConfirmed;

  /// No description provided for @emailResendWait.
  ///
  /// In en, this message translates to:
  /// **'We\'ve just sent it. You can send it again in {s} seconds.'**
  String emailResendWait(int s);

  /// No description provided for @bfNoTeam.
  ///
  /// In en, this message translates to:
  /// **'No team free then'**
  String get bfNoTeam;

  /// No description provided for @maintenanceT.
  ///
  /// In en, this message translates to:
  /// **'Cleany is under maintenance'**
  String get maintenanceT;

  /// No description provided for @bfFreqWish.
  ///
  /// In en, this message translates to:
  /// **'{f}: the company will confirm'**
  String bfFreqWish(String f);

  /// No description provided for @bfFreqWishNote.
  ///
  /// In en, this message translates to:
  /// **'This books one visit. {company} will contact you to arrange the repeat visits.'**
  String bfFreqWishNote(String company);

  /// No description provided for @bfUploading.
  ///
  /// In en, this message translates to:
  /// **'Sending photos: {n} of {total} · {pct}%'**
  String bfUploading(int n, int total, int pct);

  /// No description provided for @bfUploadFailed.
  ///
  /// In en, this message translates to:
  /// **'Your request was sent, but {n, plural, =1{1 file} other{{n} files}} couldn\'t be uploaded.'**
  String bfUploadFailed(int n);

  /// No description provided for @bfImageBig.
  ///
  /// In en, this message translates to:
  /// **'A photo can be up to {mb} MB.'**
  String bfImageBig(int mb);

  /// No description provided for @bfFilesBig.
  ///
  /// In en, this message translates to:
  /// **'Photos together can be up to {mb} MB.'**
  String bfFilesBig(int mb);

  /// No description provided for @quoteIssue.
  ///
  /// In en, this message translates to:
  /// **'Issue found'**
  String get quoteIssue;

  /// No description provided for @quoteWork.
  ///
  /// In en, this message translates to:
  /// **'Work to do'**
  String get quoteWork;

  /// No description provided for @quoteMaterials.
  ///
  /// In en, this message translates to:
  /// **'Materials'**
  String get quoteMaterials;

  /// No description provided for @quoteParts.
  ///
  /// In en, this message translates to:
  /// **'Parts'**
  String get quoteParts;

  /// No description provided for @quoteLabour.
  ///
  /// In en, this message translates to:
  /// **'Labour'**
  String get quoteLabour;

  /// No description provided for @quoteTakes.
  ///
  /// In en, this message translates to:
  /// **'Time needed'**
  String get quoteTakes;

  /// No description provided for @daysN.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 day} other{{n} days}}'**
  String daysN(int n);

  /// No description provided for @quoteExpiredT.
  ///
  /// In en, this message translates to:
  /// **'Quotation expired'**
  String get quoteExpiredT;

  /// No description provided for @quoteExpiredB.
  ///
  /// In en, this message translates to:
  /// **'It can\'t be accepted any more. {company} can send you a new one.'**
  String quoteExpiredB(String company);

  /// No description provided for @priceBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Price breakdown'**
  String get priceBreakdown;

  /// No description provided for @kvSubtotal.
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get kvSubtotal;

  /// No description provided for @kvDiscount.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get kvDiscount;

  /// No description provided for @payCollectedOf.
  ///
  /// In en, this message translates to:
  /// **'Collected {v} of {total}'**
  String payCollectedOf(String v, String total);

  /// No description provided for @dueOutstandingB.
  ///
  /// In en, this message translates to:
  /// **'{v} is still owed for this visit. Pay it to the team or contact the company.'**
  String dueOutstandingB(String v);

  /// No description provided for @dueLateFeeB.
  ///
  /// In en, this message translates to:
  /// **'A late cancellation fee of {v} is owed.'**
  String dueLateFeeB(String v);

  /// No description provided for @dueBy.
  ///
  /// In en, this message translates to:
  /// **'Due by {date}'**
  String dueBy(String date);

  /// No description provided for @inspectionT.
  ///
  /// In en, this message translates to:
  /// **'Site inspection'**
  String get inspectionT;

  /// No description provided for @finishPhotosT.
  ///
  /// In en, this message translates to:
  /// **'Photos of the finished work'**
  String get finishPhotosT;

  /// No description provided for @videoLabel.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get videoLabel;

  /// No description provided for @cancelYourReason.
  ///
  /// In en, this message translates to:
  /// **'Your reason: {r}'**
  String cancelYourReason(String r);

  /// No description provided for @cancelCompanyNote.
  ///
  /// In en, this message translates to:
  /// **'{company}\'s note: {note}'**
  String cancelCompanyNote(String company, String note);

  /// No description provided for @cancelReasonLine.
  ///
  /// In en, this message translates to:
  /// **'Reason: {r}'**
  String cancelReasonLine(String r);

  /// No description provided for @rateUntil.
  ///
  /// In en, this message translates to:
  /// **'You can rate this visit until {date}.'**
  String rateUntil(String date);

  /// No description provided for @stVisitApproval.
  ///
  /// In en, this message translates to:
  /// **'Site visit to approve'**
  String get stVisitApproval;

  /// No description provided for @stVisitApproved.
  ///
  /// In en, this message translates to:
  /// **'Site visit approved'**
  String get stVisitApproved;

  /// No description provided for @stVisitScheduled.
  ///
  /// In en, this message translates to:
  /// **'Site visit booked'**
  String get stVisitScheduled;

  /// No description provided for @stInspected.
  ///
  /// In en, this message translates to:
  /// **'Inspected'**
  String get stInspected;

  /// No description provided for @stLongVisitApproval.
  ///
  /// In en, this message translates to:
  /// **'{company} offers a site visit. Approve it to go on.'**
  String stLongVisitApproval(String company);

  /// No description provided for @stLongVisitApproved.
  ///
  /// In en, this message translates to:
  /// **'{company} will book the site visit and tell you when.'**
  String stLongVisitApproved(String company);

  /// No description provided for @stLongVisitScheduled.
  ///
  /// In en, this message translates to:
  /// **'{company} booked a site visit to see the work and prepare your quotation.'**
  String stLongVisitScheduled(String company);

  /// No description provided for @stLongInspected.
  ///
  /// In en, this message translates to:
  /// **'The technician inspected the work. {company} is preparing your quotation.'**
  String stLongInspected(String company);

  /// No description provided for @tlVisitBooked.
  ///
  /// In en, this message translates to:
  /// **'Site visit booked'**
  String get tlVisitBooked;

  /// No description provided for @tlInspected.
  ///
  /// In en, this message translates to:
  /// **'Inspection done'**
  String get tlInspected;

  /// No description provided for @tlInspection.
  ///
  /// In en, this message translates to:
  /// **'Inspection'**
  String get tlInspection;

  /// No description provided for @tlNowVisit.
  ///
  /// In en, this message translates to:
  /// **'{company} will book a site visit'**
  String tlNowVisit(String company);

  /// No description provided for @tlNowInspected.
  ///
  /// In en, this message translates to:
  /// **'{company} is preparing your quotation'**
  String tlNowInspected(String company);

  /// No description provided for @siteVisitT.
  ///
  /// In en, this message translates to:
  /// **'Site visit'**
  String get siteVisitT;

  /// No description provided for @siteVisitTech.
  ///
  /// In en, this message translates to:
  /// **'Technician: {name}'**
  String siteVisitTech(String name);

  /// No description provided for @bfNotesTooLong.
  ///
  /// In en, this message translates to:
  /// **'Your instructions and access notes together can be up to {n} characters. Please shorten them.'**
  String bfNotesTooLong(int n);

  /// No description provided for @upErrTooMany.
  ///
  /// In en, this message translates to:
  /// **'This request already has as many files as it can take.'**
  String get upErrTooMany;

  /// No description provided for @upErrPhotoBig.
  ///
  /// In en, this message translates to:
  /// **'This photo is too large.'**
  String get upErrPhotoBig;

  /// No description provided for @upErrVideoBig.
  ///
  /// In en, this message translates to:
  /// **'This video is too large.'**
  String get upErrVideoBig;

  /// No description provided for @upErrTotalBig.
  ///
  /// In en, this message translates to:
  /// **'The files together are too large.'**
  String get upErrTotalBig;

  /// No description provided for @upErrType.
  ///
  /// In en, this message translates to:
  /// **'This kind of file can\'t be sent. Use a JPG, PNG or WebP photo.'**
  String get upErrType;

  /// No description provided for @upErrClosed.
  ///
  /// In en, this message translates to:
  /// **'Files can\'t be added once the work has started.'**
  String get upErrClosed;

  /// No description provided for @upErrFailed.
  ///
  /// In en, this message translates to:
  /// **'It couldn\'t be sent. Check your connection and try again.'**
  String get upErrFailed;

  /// No description provided for @upFailedT.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 file wasn\'t sent} other{{n} files weren\'t sent}}'**
  String upFailedT(int n);

  /// No description provided for @upRetry.
  ///
  /// In en, this message translates to:
  /// **'Send again'**
  String get upRetry;

  /// No description provided for @upSent.
  ///
  /// In en, this message translates to:
  /// **'Files sent'**
  String get upSent;

  /// No description provided for @photoUnreadable.
  ///
  /// In en, this message translates to:
  /// **'This photo\'s format can\'t be read. Choose another photo.'**
  String get photoUnreadable;

  /// No description provided for @mbN.
  ///
  /// In en, this message translates to:
  /// **'{n} MB'**
  String mbN(String n);

  /// No description provided for @addrAccessNotes.
  ///
  /// In en, this message translates to:
  /// **'Access notes'**
  String get addrAccessNotes;

  /// No description provided for @addrAccessNotesHint.
  ///
  /// In en, this message translates to:
  /// **'Shown to the team on every visit to this address.'**
  String get addrAccessNotesHint;

  /// No description provided for @bfTeamBringsIt.
  ///
  /// In en, this message translates to:
  /// **'The team brings it'**
  String get bfTeamBringsIt;

  /// No description provided for @bfTeamBringsThem.
  ///
  /// In en, this message translates to:
  /// **'The team brings them'**
  String get bfTeamBringsThem;

  /// No description provided for @mediaAddT.
  ///
  /// In en, this message translates to:
  /// **'Add a photo'**
  String get mediaAddT;

  /// No description provided for @mediaCamera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get mediaCamera;

  /// No description provided for @mediaGallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get mediaGallery;

  /// No description provided for @mediaVideo.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get mediaVideo;

  /// No description provided for @mediaCount.
  ///
  /// In en, this message translates to:
  /// **'{n} of {max}'**
  String mediaCount(int n, int max);

  /// No description provided for @mediaMaxReached.
  ///
  /// In en, this message translates to:
  /// **'Up to {max}: only the first ones were added.'**
  String mediaMaxReached(int max);

  /// No description provided for @spDriverOnWay.
  ///
  /// In en, this message translates to:
  /// **'{name} is on the way'**
  String spDriverOnWay(Object name);

  /// No description provided for @spDriverNamed.
  ///
  /// In en, this message translates to:
  /// **'Driver: {name}'**
  String spDriverNamed(String name);

  /// No description provided for @spDriverEta.
  ///
  /// In en, this message translates to:
  /// **'{name} is on the way · about {min} min'**
  String spDriverEta(Object name, Object min);

  /// No description provided for @spEtaByDriver.
  ///
  /// In en, this message translates to:
  /// **'Delivered by {name} to {where}'**
  String spEtaByDriver(Object name, Object where);

  /// No description provided for @spDeliveryPhotos.
  ///
  /// In en, this message translates to:
  /// **'Delivery photos'**
  String get spDeliveryPhotos;

  /// No description provided for @spPayDue.
  ///
  /// In en, this message translates to:
  /// **'Payment due {v}'**
  String spPayDue(Object v);

  /// No description provided for @spPayDueCash.
  ///
  /// In en, this message translates to:
  /// **'Payment due {v} in cash'**
  String spPayDueCash(Object v);

  /// No description provided for @spCancelReason.
  ///
  /// In en, this message translates to:
  /// **'Reason: {reason}'**
  String spCancelReason(Object reason);

  /// No description provided for @spCancelledByYou.
  ///
  /// In en, this message translates to:
  /// **'Cancelled by you'**
  String get spCancelledByYou;

  /// No description provided for @spCancelledByCleany.
  ///
  /// In en, this message translates to:
  /// **'Cancelled by Cleany'**
  String get spCancelledByCleany;

  /// No description provided for @crAcceptedNoTime.
  ///
  /// In en, this message translates to:
  /// **'{company} accepted your request.'**
  String crAcceptedNoTime(Object company);

  /// No description provided for @reschedCancelPending.
  ///
  /// In en, this message translates to:
  /// **'You can reschedule once {company} answers your cancellation request.'**
  String reschedCancelPending(Object company);

  /// No description provided for @reschedClosed.
  ///
  /// In en, this message translates to:
  /// **'This booking can\'t be rescheduled at this stage. Customer care can help.'**
  String get reschedClosed;

  /// No description provided for @spEAlreadyCancelled.
  ///
  /// In en, this message translates to:
  /// **'This order is already cancelled.'**
  String get spEAlreadyCancelled;

  /// No description provided for @spECardOff.
  ///
  /// In en, this message translates to:
  /// **'Card payment isn\'t available right now. Please pay in cash.'**
  String get spECardOff;

  /// No description provided for @payShopOrder.
  ///
  /// In en, this message translates to:
  /// **'Cleany Shop order'**
  String get payShopOrder;

  /// No description provided for @rcptPaidParts.
  ///
  /// In en, this message translates to:
  /// **'Paid in {n} parts'**
  String rcptPaidParts(Object n);

  /// No description provided for @gatePay.
  ///
  /// In en, this message translates to:
  /// **'Pay: {methods}'**
  String gatePay(Object methods);

  /// No description provided for @noneAvailableNoDays.
  ///
  /// In en, this message translates to:
  /// **'No free times found'**
  String get noneAvailableNoDays;

  /// No description provided for @spMovedNoteFree.
  ///
  /// In en, this message translates to:
  /// **'Your visit {ref} was cancelled, so your order now arrives {when}, still with free delivery.'**
  String spMovedNoteFree(Object ref, Object when);

  /// No description provided for @msListT.
  ///
  /// In en, this message translates to:
  /// **'Shops'**
  String get msListT;

  /// No description provided for @msListSub.
  ///
  /// In en, this message translates to:
  /// **'Cleaning and home supplies from shops you trust.'**
  String get msListSub;

  /// No description provided for @msSearchPh.
  ///
  /// In en, this message translates to:
  /// **'Search shops and products'**
  String get msSearchPh;

  /// No description provided for @msSearchIn.
  ///
  /// In en, this message translates to:
  /// **'Search in {shop}'**
  String msSearchIn(Object shop);

  /// No description provided for @msAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get msAll;

  /// No description provided for @msFeatured.
  ///
  /// In en, this message translates to:
  /// **'Featured'**
  String get msFeatured;

  /// No description provided for @msAllShops.
  ///
  /// In en, this message translates to:
  /// **'All stores'**
  String get msAllShops;

  /// No description provided for @msShopsN.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 shop} other{{n} shops}}'**
  String msShopsN(int n);

  /// No description provided for @msEta.
  ///
  /// In en, this message translates to:
  /// **'{min}–{max} min'**
  String msEta(int min, int max);

  /// No description provided for @msFreeDelivery.
  ///
  /// In en, this message translates to:
  /// **'Free delivery'**
  String get msFreeDelivery;

  /// No description provided for @msFee.
  ///
  /// In en, this message translates to:
  /// **'Delivery {fee}'**
  String msFee(Object fee);

  /// No description provided for @msFreeOver.
  ///
  /// In en, this message translates to:
  /// **'Free delivery over {amount}'**
  String msFreeOver(Object amount);

  /// No description provided for @msMinOrder.
  ///
  /// In en, this message translates to:
  /// **'Min. order {amount}'**
  String msMinOrder(Object amount);

  /// No description provided for @msOpensAt.
  ///
  /// In en, this message translates to:
  /// **'Opens {time}'**
  String msOpensAt(Object time);

  /// No description provided for @msClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get msClosed;

  /// No description provided for @msClosedNote.
  ///
  /// In en, this message translates to:
  /// **'{shop} is closed now. You can browse and fill your basket; ordering opens at {time}.'**
  String msClosedNote(Object shop, Object time);

  /// No description provided for @msClosedNoteNoTime.
  ///
  /// In en, this message translates to:
  /// **'{shop} is closed now. You can browse and fill your basket.'**
  String msClosedNoteNoTime(Object shop);

  /// No description provided for @msEmptyT.
  ///
  /// In en, this message translates to:
  /// **'No shops yet'**
  String get msEmptyT;

  /// No description provided for @msEmptyB.
  ///
  /// In en, this message translates to:
  /// **'Shops will show here as they join Cleany.'**
  String get msEmptyB;

  /// No description provided for @msNoMatchT.
  ///
  /// In en, this message translates to:
  /// **'No shops match'**
  String get msNoMatchT;

  /// No description provided for @msNoMatchB.
  ///
  /// In en, this message translates to:
  /// **'Try another filter.'**
  String get msNoMatchB;

  /// No description provided for @msNewBasketT.
  ///
  /// In en, this message translates to:
  /// **'Start a new basket?'**
  String get msNewBasketT;

  /// No description provided for @msNewBasketB.
  ///
  /// In en, this message translates to:
  /// **'Your basket has items from {shop}. Adding this item will clear it.'**
  String msNewBasketB(Object shop);

  /// No description provided for @msNewBasketReorderB.
  ///
  /// In en, this message translates to:
  /// **'Your basket has items from {shop}. Ordering this again will clear it.'**
  String msNewBasketReorderB(Object shop);

  /// No description provided for @msOneShopNote.
  ///
  /// In en, this message translates to:
  /// **'A basket holds items from one shop at a time.'**
  String get msOneShopNote;

  /// No description provided for @msClearAdd.
  ///
  /// In en, this message translates to:
  /// **'Clear basket and add'**
  String get msClearAdd;

  /// No description provided for @msClearReorder.
  ///
  /// In en, this message translates to:
  /// **'Clear basket and reorder'**
  String get msClearReorder;

  /// No description provided for @msKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep my basket'**
  String get msKeep;

  /// No description provided for @msAnotherShop.
  ///
  /// In en, this message translates to:
  /// **'another shop'**
  String get msAnotherShop;

  /// No description provided for @msViewBasket.
  ///
  /// In en, this message translates to:
  /// **'View basket'**
  String get msViewBasket;

  /// No description provided for @msAddMore.
  ///
  /// In en, this message translates to:
  /// **'Add {amount} more to order'**
  String msAddMore(Object amount);

  /// No description provided for @msFromShop.
  ///
  /// In en, this message translates to:
  /// **'From {shop}'**
  String msFromShop(Object shop);

  /// No description provided for @msItemsN.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 item} other{{n} items}}'**
  String msItemsN(int n);

  /// No description provided for @msSearchT.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get msSearchT;

  /// No description provided for @msRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent searches'**
  String get msRecent;

  /// No description provided for @msClearRecent.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get msClearRecent;

  /// No description provided for @msShops.
  ///
  /// In en, this message translates to:
  /// **'Shops'**
  String get msShops;

  /// No description provided for @msProducts.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get msProducts;

  /// No description provided for @msNoResultsT.
  ///
  /// In en, this message translates to:
  /// **'No results for “{q}”'**
  String msNoResultsT(Object q);

  /// No description provided for @msNoResultsB.
  ///
  /// In en, this message translates to:
  /// **'Check the spelling, or try one of these:'**
  String get msNoResultsB;

  /// No description provided for @msTypeMore.
  ///
  /// In en, this message translates to:
  /// **'Type at least 2 letters.'**
  String get msTypeMore;

  /// No description provided for @msOffPct.
  ///
  /// In en, this message translates to:
  /// **'−{n}%'**
  String msOffPct(int n);

  /// No description provided for @msCartOther.
  ///
  /// In en, this message translates to:
  /// **'Your basket has items from another shop.'**
  String get msCartOther;

  /// No description provided for @msEMinOrder.
  ///
  /// In en, this message translates to:
  /// **'This shop’s minimum order is {amount}.'**
  String msEMinOrder(Object amount);

  /// No description provided for @msBasketFrom.
  ///
  /// In en, this message translates to:
  /// **'Your basket from {shop}'**
  String msBasketFrom(Object shop);

  /// No description provided for @msPromo.
  ///
  /// In en, this message translates to:
  /// **'Offer'**
  String get msPromo;

  /// No description provided for @msOpenShop.
  ///
  /// In en, this message translates to:
  /// **'Open {shop}'**
  String msOpenShop(Object shop);

  /// No description provided for @msDeliverTo.
  ///
  /// In en, this message translates to:
  /// **'Deliver to'**
  String get msDeliverTo;

  /// No description provided for @msSetAddress.
  ///
  /// In en, this message translates to:
  /// **'Set your address'**
  String get msSetAddress;

  /// No description provided for @msSearchAllPh.
  ///
  /// In en, this message translates to:
  /// **'Search detergents, brands, stores…'**
  String get msSearchAllPh;

  /// No description provided for @msBigBrands.
  ///
  /// In en, this message translates to:
  /// **'Big brands near you'**
  String get msBigBrands;

  /// No description provided for @msFilterOffers.
  ///
  /// In en, this message translates to:
  /// **'Offers'**
  String get msFilterOffers;

  /// No description provided for @msFilterFast.
  ///
  /// In en, this message translates to:
  /// **'Under 30 mins'**
  String get msFilterFast;

  /// No description provided for @msOpenNow.
  ///
  /// In en, this message translates to:
  /// **'{n} open now'**
  String msOpenNow(int n);

  /// No description provided for @msBranchKm.
  ///
  /// In en, this message translates to:
  /// **'{branch} branch · {km} km'**
  String msBranchKm(Object branch, Object km);

  /// No description provided for @msBranchOnly.
  ///
  /// In en, this message translates to:
  /// **'{branch} branch'**
  String msBranchOnly(Object branch);

  /// No description provided for @msServing.
  ///
  /// In en, this message translates to:
  /// **'{branch} branch · serving your area'**
  String msServing(Object branch);

  /// No description provided for @msOpensTomorrowAt.
  ///
  /// In en, this message translates to:
  /// **'Opens tomorrow at {time}'**
  String msOpensTomorrowAt(Object time);

  /// No description provided for @msOpensAtTime.
  ///
  /// In en, this message translates to:
  /// **'Opens at {time}'**
  String msOpensAtTime(Object time);

  /// No description provided for @msDeliveryTime.
  ///
  /// In en, this message translates to:
  /// **'Delivery time'**
  String get msDeliveryTime;

  /// No description provided for @msDeliveryFeeT.
  ///
  /// In en, this message translates to:
  /// **'Delivery fee'**
  String get msDeliveryFeeT;

  /// No description provided for @msMinOrderT.
  ///
  /// In en, this message translates to:
  /// **'Min. order'**
  String get msMinOrderT;

  /// No description provided for @msFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get msFree;

  /// No description provided for @msNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get msNone;

  /// No description provided for @msShopByCats.
  ///
  /// In en, this message translates to:
  /// **'Shop by categories'**
  String get msShopByCats;

  /// No description provided for @msBestNear.
  ///
  /// In en, this message translates to:
  /// **'Best sellers near you'**
  String get msBestNear;

  /// No description provided for @msSortBy.
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get msSortBy;

  /// No description provided for @msSortRecommended.
  ///
  /// In en, this message translates to:
  /// **'Featured'**
  String get msSortRecommended;

  /// No description provided for @msSortPriceAsc.
  ///
  /// In en, this message translates to:
  /// **'Price: low to high'**
  String get msSortPriceAsc;

  /// No description provided for @msSortPriceDesc.
  ///
  /// In en, this message translates to:
  /// **'Price: high to low'**
  String get msSortPriceDesc;

  /// No description provided for @msSortName.
  ///
  /// In en, this message translates to:
  /// **'Name: A–Z'**
  String get msSortName;

  /// No description provided for @msSortBestSellers.
  ///
  /// In en, this message translates to:
  /// **'Best sellers'**
  String get msSortBestSellers;

  /// No description provided for @msSortNewest.
  ///
  /// In en, this message translates to:
  /// **'Newest'**
  String get msSortNewest;

  /// No description provided for @msBestSellerTag.
  ///
  /// In en, this message translates to:
  /// **'Best seller'**
  String get msBestSellerTag;

  /// No description provided for @msViewCart.
  ///
  /// In en, this message translates to:
  /// **'View cart'**
  String get msViewCart;

  /// No description provided for @msCartT.
  ///
  /// In en, this message translates to:
  /// **'Cart'**
  String get msCartT;

  /// No description provided for @msPaySummary.
  ///
  /// In en, this message translates to:
  /// **'Payment summary'**
  String get msPaySummary;

  /// No description provided for @msCartTotal.
  ///
  /// In en, this message translates to:
  /// **'Cart total'**
  String get msCartTotal;

  /// No description provided for @msDiscount.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get msDiscount;

  /// No description provided for @msTotalAmount.
  ///
  /// In en, this message translates to:
  /// **'Total amount'**
  String get msTotalAmount;

  /// No description provided for @msCheckoutBtn.
  ///
  /// In en, this message translates to:
  /// **'Checkout'**
  String get msCheckoutBtn;

  /// No description provided for @msFeeHelp.
  ///
  /// In en, this message translates to:
  /// **'About the delivery fee'**
  String get msFeeHelp;

  /// No description provided for @msReadFees.
  ///
  /// In en, this message translates to:
  /// **'Read about fees'**
  String get msReadFees;

  /// No description provided for @msGotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get msGotIt;

  /// No description provided for @msDeliverToKind.
  ///
  /// In en, this message translates to:
  /// **'Deliver to · {kind}'**
  String msDeliverToKind(Object kind);

  /// No description provided for @msChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get msChange;

  /// No description provided for @msDelivery.
  ///
  /// In en, this message translates to:
  /// **'Delivery'**
  String get msDelivery;

  /// No description provided for @msArriving.
  ///
  /// In en, this message translates to:
  /// **'Arriving in {min}–{max} mins'**
  String msArriving(int min, int max);

  /// No description provided for @msPayWith.
  ///
  /// In en, this message translates to:
  /// **'Pay with'**
  String get msPayWith;

  /// No description provided for @msCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get msCash;

  /// No description provided for @msCashSub.
  ///
  /// In en, this message translates to:
  /// **'Pay the rider on delivery'**
  String get msCashSub;

  /// No description provided for @msPlaceOrder.
  ///
  /// In en, this message translates to:
  /// **'Place order'**
  String get msPlaceOrder;

  /// No description provided for @msSearchingAll.
  ///
  /// In en, this message translates to:
  /// **'Searching all stores'**
  String get msSearchingAll;

  /// No description provided for @msSearchingIn.
  ///
  /// In en, this message translates to:
  /// **'Searching only in {name}'**
  String msSearchingIn(Object name);

  /// No description provided for @msStoreH.
  ///
  /// In en, this message translates to:
  /// **'Store'**
  String get msStoreH;

  /// No description provided for @msItemsFrom.
  ///
  /// In en, this message translates to:
  /// **'Items from {store}'**
  String msItemsFrom(Object store);

  /// No description provided for @msOtherMarts.
  ///
  /// In en, this message translates to:
  /// **'Other marts near you'**
  String get msOtherMarts;

  /// No description provided for @msFoundIn.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Found in 1 store near you} other{Found in {n} stores near you}}'**
  String msFoundIn(int n);

  /// No description provided for @msViewStore.
  ///
  /// In en, this message translates to:
  /// **'View store'**
  String get msViewStore;

  /// No description provided for @msBranchT.
  ///
  /// In en, this message translates to:
  /// **'Switch to the {branch} branch?'**
  String msBranchT(Object branch);

  /// No description provided for @msBranchB.
  ///
  /// In en, this message translates to:
  /// **'{store} {old} doesn\'t deliver to this address. Your cart will be cleared and you\'ll shop from the {branch} branch.'**
  String msBranchB(Object store, Object old, Object branch);

  /// No description provided for @msBranchGoneT.
  ///
  /// In en, this message translates to:
  /// **'Change the delivery address?'**
  String get msBranchGoneT;

  /// No description provided for @msBranchGoneB.
  ///
  /// In en, this message translates to:
  /// **'{store} doesn\'t deliver to this address. Your cart will be cleared.'**
  String msBranchGoneB(Object store);

  /// No description provided for @msBranchYes.
  ///
  /// In en, this message translates to:
  /// **'Clear cart and switch'**
  String get msBranchYes;

  /// No description provided for @msBranchNo.
  ///
  /// In en, this message translates to:
  /// **'Keep current address'**
  String get msBranchNo;

  /// No description provided for @msAddressT.
  ///
  /// In en, this message translates to:
  /// **'Delivery address'**
  String get msAddressT;

  /// No description provided for @msAddAddress.
  ///
  /// In en, this message translates to:
  /// **'Add a new address'**
  String get msAddAddress;

  /// No description provided for @msCartEmptyB.
  ///
  /// In en, this message translates to:
  /// **'Add items from a store to see them here.'**
  String get msCartEmptyB;

  /// No description provided for @msBrowseStores.
  ///
  /// In en, this message translates to:
  /// **'Browse stores'**
  String get msBrowseStores;

  /// No description provided for @trkHeadingStore.
  ///
  /// In en, this message translates to:
  /// **'Heading to store'**
  String get trkHeadingStore;

  /// No description provided for @trkHeadingYou.
  ///
  /// In en, this message translates to:
  /// **'Heading to you'**
  String get trkHeadingYou;

  /// No description provided for @trkArrivesIn.
  ///
  /// In en, this message translates to:
  /// **'Arrives in {n} min'**
  String trkArrivesIn(int n);

  /// No description provided for @trkAccepted.
  ///
  /// In en, this message translates to:
  /// **'Order accepted'**
  String get trkAccepted;

  /// No description provided for @trkPacking.
  ///
  /// In en, this message translates to:
  /// **'Packing your order'**
  String get trkPacking;

  /// No description provided for @trkPickedUp.
  ///
  /// In en, this message translates to:
  /// **'Picked up'**
  String get trkPickedUp;

  /// No description provided for @trkEta.
  ///
  /// In en, this message translates to:
  /// **'Estimated arrival {range}'**
  String trkEta(Object range);

  /// No description provided for @trkEtaUpdated.
  ///
  /// In en, this message translates to:
  /// **'Updated arrival {range}'**
  String trkEtaUpdated(Object range);

  /// No description provided for @trkEtaOriginal.
  ///
  /// In en, this message translates to:
  /// **'Originally {range}'**
  String trkEtaOriginal(Object range);

  /// No description provided for @trkStepAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get trkStepAccepted;

  /// No description provided for @trkStepPacking.
  ///
  /// In en, this message translates to:
  /// **'Packing'**
  String get trkStepPacking;

  /// No description provided for @trkStepOnWay.
  ///
  /// In en, this message translates to:
  /// **'On the way'**
  String get trkStepOnWay;

  /// No description provided for @trkStepDelivered.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get trkStepDelivered;

  /// No description provided for @trkCall.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get trkCall;

  /// No description provided for @trkCallName.
  ///
  /// In en, this message translates to:
  /// **'Call {name}'**
  String trkCallName(Object name);

  /// No description provided for @trkDeliverTo.
  ///
  /// In en, this message translates to:
  /// **'Deliver to {label}'**
  String trkDeliverTo(Object label);

  /// No description provided for @trkMoreItems.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 more item} other{{n} more items}}'**
  String trkMoreItems(int n);

  /// No description provided for @trkFewerItems.
  ///
  /// In en, this message translates to:
  /// **'Show fewer'**
  String get trkFewerItems;

  /// No description provided for @trkOrderSummary.
  ///
  /// In en, this message translates to:
  /// **'Order summary'**
  String get trkOrderSummary;

  /// No description provided for @trkRecenter.
  ///
  /// In en, this message translates to:
  /// **'Recenter the map'**
  String get trkRecenter;

  /// No description provided for @trkPaidCash.
  ///
  /// In en, this message translates to:
  /// **'Cash on delivery'**
  String get trkPaidCash;

  /// No description provided for @trkCourier.
  ///
  /// In en, this message translates to:
  /// **'Your courier'**
  String get trkCourier;

  /// No description provided for @msNotHere.
  ///
  /// In en, this message translates to:
  /// **'Doesn\'t deliver to your address'**
  String get msNotHere;

  /// No description provided for @msNowClosed.
  ///
  /// In en, this message translates to:
  /// **'The store is closed now: ordering opens when it opens.'**
  String get msNowClosed;

  /// No description provided for @msNowNotHere.
  ///
  /// In en, this message translates to:
  /// **'This store doesn\'t deliver to your address.'**
  String get msNowNotHere;

  /// No description provided for @msNowNotOffered.
  ///
  /// In en, this message translates to:
  /// **'This store doesn\'t deliver right away.'**
  String get msNowNotOffered;

  /// No description provided for @rtReturnItems.
  ///
  /// In en, this message translates to:
  /// **'Return items'**
  String get rtReturnItems;

  /// No description provided for @rtWhich.
  ///
  /// In en, this message translates to:
  /// **'Which items?'**
  String get rtWhich;

  /// No description provided for @rtWhy.
  ///
  /// In en, this message translates to:
  /// **'What\'s wrong?'**
  String get rtWhy;

  /// No description provided for @rtPhotos.
  ///
  /// In en, this message translates to:
  /// **'Photos of the problem'**
  String get rtPhotos;

  /// No description provided for @rtPhotosNeeded.
  ///
  /// In en, this message translates to:
  /// **'Add at least one photo.'**
  String get rtPhotosNeeded;

  /// No description provided for @rtNote.
  ///
  /// In en, this message translates to:
  /// **'Anything to add? (optional)'**
  String get rtNote;

  /// No description provided for @rtSubmit.
  ///
  /// In en, this message translates to:
  /// **'Send return request'**
  String get rtSubmit;

  /// No description provided for @rtSent.
  ///
  /// In en, this message translates to:
  /// **'Return requested'**
  String get rtSent;

  /// No description provided for @rtMyReturns.
  ///
  /// In en, this message translates to:
  /// **'My returns'**
  String get rtMyReturns;

  /// No description provided for @rtNoneT.
  ///
  /// In en, this message translates to:
  /// **'No returns'**
  String get rtNoneT;

  /// No description provided for @rtNoneB.
  ///
  /// In en, this message translates to:
  /// **'Returns you ask for show here.'**
  String get rtNoneB;

  /// No description provided for @rtMoneyBack.
  ///
  /// In en, this message translates to:
  /// **'Money back'**
  String get rtMoneyBack;

  /// No description provided for @rtMoneyCash.
  ///
  /// In en, this message translates to:
  /// **'In cash, when the items are collected'**
  String get rtMoneyCash;

  /// No description provided for @rtDeliveryBack.
  ///
  /// In en, this message translates to:
  /// **'Includes the delivery fee {amount}'**
  String rtDeliveryBack(Object amount);

  /// No description provided for @rtShopDecision.
  ///
  /// In en, this message translates to:
  /// **'The shop\'s answer'**
  String get rtShopDecision;

  /// No description provided for @rtCleanyDecision.
  ///
  /// In en, this message translates to:
  /// **'Cleany\'s decision'**
  String get rtCleanyDecision;

  /// No description provided for @rtWithCleany.
  ///
  /// In en, this message translates to:
  /// **'Cleany is reviewing it.'**
  String get rtWithCleany;

  /// No description provided for @rtEscalate.
  ///
  /// In en, this message translates to:
  /// **'Ask Cleany to review'**
  String get rtEscalate;

  /// No description provided for @rtEscalateUntil.
  ///
  /// In en, this message translates to:
  /// **'You can ask Cleany until {date}.'**
  String rtEscalateUntil(Object date);

  /// No description provided for @rtEscalateNote.
  ///
  /// In en, this message translates to:
  /// **'Tell us why (optional)'**
  String get rtEscalateNote;

  /// No description provided for @rtEscalated.
  ///
  /// In en, this message translates to:
  /// **'Sent to Cleany'**
  String get rtEscalated;

  /// No description provided for @rtCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel return'**
  String get rtCancel;

  /// No description provided for @rtCancelT.
  ///
  /// In en, this message translates to:
  /// **'Cancel this return?'**
  String get rtCancelT;

  /// No description provided for @rtCancelB.
  ///
  /// In en, this message translates to:
  /// **'The items stay with you and nothing is refunded.'**
  String get rtCancelB;

  /// No description provided for @rtKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get rtKeep;

  /// No description provided for @rtCancelled.
  ///
  /// In en, this message translates to:
  /// **'Return cancelled'**
  String get rtCancelled;

  /// No description provided for @rtCollector.
  ///
  /// In en, this message translates to:
  /// **'Collected by {name}'**
  String rtCollector(Object name);

  /// No description provided for @rtUpdates.
  ///
  /// In en, this message translates to:
  /// **'Updates'**
  String get rtUpdates;

  /// No description provided for @rtUntil.
  ///
  /// In en, this message translates to:
  /// **'Returns possible until {date}'**
  String rtUntil(Object date);

  /// No description provided for @rtPickItems.
  ///
  /// In en, this message translates to:
  /// **'Choose at least one item.'**
  String get rtPickItems;

  /// No description provided for @rtPickReason.
  ///
  /// In en, this message translates to:
  /// **'Choose a reason.'**
  String get rtPickReason;

  /// No description provided for @rtReturnRef.
  ///
  /// In en, this message translates to:
  /// **'Return {ref}'**
  String rtReturnRef(Object ref);

  /// No description provided for @srAboutOrder.
  ///
  /// In en, this message translates to:
  /// **'Which order'**
  String get srAboutOrder;

  /// No description provided for @srChooseOrder.
  ///
  /// In en, this message translates to:
  /// **'Choose the order'**
  String get srChooseOrder;

  /// No description provided for @srNoOrders.
  ///
  /// In en, this message translates to:
  /// **'No Cleany Shop orders yet.'**
  String get srNoOrders;

  /// No description provided for @msSearchStoresPh.
  ///
  /// In en, this message translates to:
  /// **'Search stores'**
  String get msSearchStoresPh;

  /// No description provided for @msClosesAt.
  ///
  /// In en, this message translates to:
  /// **'Closes at {time}'**
  String msClosesAt(Object time);

  /// No description provided for @msOpenUntil.
  ///
  /// In en, this message translates to:
  /// **'Open · until {time}'**
  String msOpenUntil(Object time);

  /// No description provided for @msOpenShort.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get msOpenShort;

  /// No description provided for @msClosedOpens.
  ///
  /// In en, this message translates to:
  /// **'Closed · opens {when}'**
  String msClosedOpens(Object when);

  /// No description provided for @msClosedNowOpens.
  ///
  /// In en, this message translates to:
  /// **'Closed now · opens {when}'**
  String msClosedNowOpens(Object when);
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
