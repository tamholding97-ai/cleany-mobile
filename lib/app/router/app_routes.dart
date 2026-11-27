/// Every customer route's path. Features own their `GoRoute`s (`features/<name>/<name>_routes.dart`); only the paths are shared, so a page can link to another feature without importing it.
abstract final class AppRoutes {
  /// Where the app starts while it works out who's here; never stays.
  static const start = '/';

  // ---- tabs ----
  static const searchTab = '/search';
  static const bookingsTab = '/bookings';
  static const profileTab = '/profile';
  static const shopTab = '/shop';
  static const homeTab = '/home';

  // ---- signed out ----
  static const welcome = '/welcome';

  // ---- pushed over the tabs ----
  static const signIn = '/sign-in';
  static const signUp = '/sign-up';
  static const verify = '/verify';
  static const forgot = '/forgot';
  static const authGate = '/auth-gate';
  static const services = '/services';
  static const service = '/services/:id';
  static const maintenance = '/maintenance';
  static const companies = '/companies';
  static const company = '/companies/:id';
  static const categories = '/categories';
  static const category = '/categories/:id';
  static const kitCategory = '/kit-categories/:key';
  static const bookCustomer = '/book/customer';
  static const bookService = '/book/service';
  static const bookProperty = '/book/property';
  static const bookSchedule = '/book/schedule';
  static const bookExtras = '/book/extras';
  static const bookReview = '/book/review';
  static const bookSent = '/book/sent/:id';
  static const addressForm = '/address-form';

  /// A new address that becomes the default.
  static const addressFormDefault = '$addressForm?default=1';
  static const payLater = '/pay-later';
  static const booking = '/bookings/:id';
  static const reschedule = '/bookings/:id/reschedule';
  static const receipt = '/receipts/:id';
  static const personal = '/profile/personal';
  static const addresses = '/profile/addresses';
  static const payments = '/profile/payments';
  static const security = '/profile/security';
  static const notifPrefs = '/profile/notifications';
  static const deleteAccount = '/profile/delete';
  static const help = '/help';
  static const tickets = '/tickets';
  static const newTicket = '/tickets/new';
  static const ticket = '/tickets/:id';
  static const rate = '/rate/:id';
  static const notifications = '/notifications';
  static const updates = '/updates';
  static const shopCategory = '/shop/category/:key';
  static const product = '/shop/product/:id';
  static const shopSearch = '/shop/search';

  /// One shop of several (`/shop/stores`).
  static const shopStore = '/shop/store/:id';

  /// Search across the shops, or one shop's (`?store=`).
  static const shopFind = '/shop/find';

  /// Every store (or the big brands) in a grid, with search.
  static const shopStoresAllPath = '/shop/stores/all';

  /// Returns of Shop orders.
  static const shopReturns = '/shop/returns';
  static const shopReturn = '/shop/returns/:id';
  static const shopReturnNew = '/shop/orders/:id/return';
  static const cart = '/shop/cart';
  static const checkout = '/shop/checkout';
  static const orderPlaced = '/shop/placed/:id';
  static const shopOrders = '/shop/orders';
  static const shopOrder = '/shop/orders/:id';

  // ---- with parameters ----
  static String serviceOf(String id) => '/services/$id';
  static String companyOf(String id) => '/companies/$id';
  static String categoryOf(String id) => '/categories/$id';
  static String kitCategoryOf(String key) => '/kit-categories/$key';
  static String bookSentOf(String id) => '/book/sent/$id';
  static String bookingOf(String id) => '/bookings/$id';
  static String rescheduleOf(String id) => '/bookings/$id/reschedule';
  static String receiptOf(String id) => '/receipts/$id';
  static String ticketOf(String id) => '/tickets/$id';
  static String rateOf(String id) => '/rate/$id';
  static String shopCategoryOf(String key) => '/shop/category/$key';
  static String productOf(String id) => '/shop/product/$id';
  static String shopStoreOf(String id) => '/shop/store/$id';
  static String shopReturnOf(String id) => '/shop/returns/$id';
  static String shopStoresAll({bool bigBrand = false}) =>
      bigBrand ? '$shopStoresAllPath?brands=1' : shopStoresAllPath;
  static String shopReturnNewOf(String orderId) =>
      '/shop/orders/$orderId/return';
  static String shopFindIn(String? store) =>
      store == null ? shopFind : '$shopFind?store=$store';
  static String orderPlacedOf(String id) => '/shop/placed/$id';
  static String shopOrderOf(String id) => '/shop/orders/$id';
}
