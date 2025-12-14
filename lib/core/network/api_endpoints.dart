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
  static String getStatesByCountryId(int countryId) =>
      '/api/app/Common/GetStatesByCountryId/$countryId';
  static const String getFaqs = '/api/app/Common/GetFaqs';
  static const String calculateMetalPrice =
      '/api/app/Common/CalculateMetalPrice';

  // Category
  static const String getAllCategories = '/api/app/Category/GetAllCategories';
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
  static const String cartUpdateItem = '/api/app/ShoppingCart/UpdateCartItem';
  static String cartRemove(int cartItemId) =>
      '/api/app/ShoppingCart/RemoveFromCart/$cartItemId';
  static const String cartClear = '/api/app/ShoppingCart/ClearCart';

  // Customer
  static const String getCustomerInfo = '/api/app/Customer/GetCustomerInfo';
  static const String updateCustomerInfo =
      '/api/app/Customer/UpdateCustomerInfo';
  static const String getAddresses = '/api/app/Customer/GetAddresses';
  static const String addAddress = '/api/app/Customer/AddAddress';
  static const String updateAddress = '/api/app/Customer/UpdateAddress';
  static String deleteAddress(int id) =>
      '/api/app/Customer/DeleteAddress/$id';

  // Product Reviews
  static String getProductReviews(int productId) =>
      '/api/app/Product/GetProductReviews/$productId';
  static const String addProductReview = '/api/app/Product/AddProductReview';
  static const String setProductReviewHelpfulness =
      '/api/app/Product/SetProductReviewHelpfulness';
}
