class Routes {
  static const homeScreen = '/homeScreen';
  static const shopScreen = '/shopScreen';
  static const aboutScreen = '/aboutScreen';
  static const contactScreen = '/contactScreen';
  static const loginScreen = '/loginScreen';
  static const productScreen = '/productScreen';
  static const bagScreen = '/bagScreen';
  static const checkoutScreen = '/checkoutScreen';
  static const ordersScreen = '/ordersScreen';
  static const stockScreen = '/stockScreen';
  static const teamScreen = '/teamScreen';
  static const deliveriesScreen = '/deliveriesScreen';
  static const wishlistScreen = '/wishlistScreen';
  static const bulkAddScreen = '/bulkAddScreen';
  static const returnsScreen = '/returnsScreen';
  static const careScreen = '/careScreen';
  static const privacyScreen = '/privacyScreen';
  static const myOrdersScreen = '/myOrdersScreen';
  static const trackScreen = '/trackScreen';

  /// The id is in the address, so the page still works after a refresh.
  static String product(int id) => '$productScreen?id=$id';
}