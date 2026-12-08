class Api {
  // Auth & User
  static const login = '/auth/login';
  static const register = '/auth/register';
  static const me = '/users/me';
  // Catalog (public)
  static const categories = '/catalog/categories';
  static const products = '/catalog/products';
  static String product(String id) => '/catalog/products/$id';
  // Cart
  static const cart = '/cart';
  static const cartItems = '/cart/items';
  static String cartItem(String id) => '/cart/items/$id';
  // Orders
  static const orders = '/orders';
  static String order(String id) => '/orders/$id';
  static String orderStatus(String id) => '/orders/$id/status';
  static String orderCancel(String id) => '/orders/$id/cancel';
  static String orderRating(String id) => '/orders/$id/rating';
  // Wallet
  static const wallet = '/wallet';
  static const topup = '/wallet/topup';
  static const withdraw = '/wallet/withdraw';
  // Courier
  static const courierStatus = '/courier/status';
  static const courierProfile = '/courier/profile';
  static const courierStats = '/courier/stats';
  static String acceptOffer(String id) => '/courier/offers/$id/accept';
  static String declineOffer(String id) => '/courier/offers/$id/decline';
  static String verifyCode(String id) => '/courier/orders/$id/verify-code';
  static String pod(String id) => '/courier/orders/$id/pod';
  static String issue(String id) => '/courier/orders/$id/issues';
  // Owner
  static const ownerDashboard = '/owner/dashboard';
  static const ownerRevenue = '/owner/dashboard/revenue';
  static const ownerRecent = '/owner/dashboard/recent-orders';
  static const ownerProducts = '/owner/products';
  static const ownerLowStock = '/owner/products/low-stock';
  static String ownerProduct(String id) => '/owner/products/$id';
  static const ownerOrders = '/owner/orders';
  static String ownerOrder(String id) => '/owner/orders/$id';
  static String ownerOrderStatus(String id) => '/owner/orders/$id/status';
  static String ownerOrderPayment(String id) => '/owner/orders/$id/payment';
  static String ownerAssign(String id) => '/owner/orders/$id/assign-courier';
  static const ownerUsers = '/owner/users';
  static String ownerUserRole(String id) => '/owner/users/$id/role';
  static String ownerUserStatus(String id) => '/owner/users/$id/status';
}