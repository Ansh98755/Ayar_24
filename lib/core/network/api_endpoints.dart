/// Central definition of backend API endpoints.
///
/// All paths here are relative to the `baseUrl` configured in `dio_client.dart`.
class ApiEndpoints {
  // Authentication
  static const String sendOtp = '/api/app/Authentication/SendOTP';
  static const String verifyOtp = '/api/app/Authentication/VerifyOTP';
  static const String login = '/api/app/Authentication/Login';
  static const String validateToken = '/api/app/Authentication/ValidateToken';
  static const String currentCustomer =
      '/api/app/Authentication/CurrentCustomer';

  // Common / Language
  static const String getAllLanguages = '/api/app/Common/GetAllLanguages';
  static const String currentLanguage = '/api/app/Common/Current';
  static String setLanguage(int id) => '/api/app/Common/SetLanguage/$id';
  static const String getAllCountries = '/api/app/Common/GetAllCountries';

  // Category
  static const String getAllCategories =
      '/api/app/Category/GetAllCategories';
  static String getCategory(int id) => '/api/app/Category/GetCategory/$id';
  static String getCategoriesByParent(int parentId) =>
      '/api/app/Category/parent/$parentId';
  static String getCategoryProducts(int categoryId) =>
      '/api/app/Category/$categoryId/products';

  // Home / Quick Buy
  static const String quickBuyCategories =
      '/api/app/Home/GetQuickBuyCategories';
  static const String getLatestMetalPrices =
      '/api/app/Home/GetLatestMetalPrices';
  static const String getMetalPriceHistory =
      '/api/app/Home/GetMetalPriceHistory';

  // Shopping Cart
  static const String cartGet = '/api/app/ShoppingCart/GetCart';
  static const String cartSummary = '/api/app/ShoppingCart/GetCartSummary';
  static const String cartAdd = '/api/app/ShoppingCart/AddToCart';
  static const String cartUpdateItem =
      '/api/app/ShoppingCart/UpdateCartItem';
  static String cartRemove(int cartItemId) =>
      '/api/app/ShoppingCart/RemoveFromCart/$cartItemId';
  static const String cartClear = '/api/app/ShoppingCart/ClearCart';
}
