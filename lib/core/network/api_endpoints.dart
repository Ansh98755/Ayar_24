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
  static String getStatesByCountryId(
    int countryId, {
    bool addSelectStateItem = false,
  }) {
    return '/api/app/Common/GetStatesByCountryId?countryId=$countryId&addSelectStateItem=$addSelectStateItem';
  }

  static const String getFaqs = '/api/app/Common/GetFaqs';
  static const String getStaticPages = '/api/app/Common/GetStaticPages';
  static const String calculateMetalPrice =
      '/api/app/Common/CalculateMetalPrice';
  static const String uploadDocument = '/api/app/Common/UploadDocument';
  static const String getAllBanks = '/api/app/Common/GetAllBanks';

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
  static const String getKycStatus = '/api/app/Customer/GetKYCStatus';
  static const String updateCustomerInfo =
      '/api/app/Customer/UpdateCustomerInfo';
  static const String updateCustomerProfilePicture =
      '/api/app/Customer/UpdateCustomerProfilePicture';
  static const String getAddresses = '/api/app/Customer/GetAddresses';
  static const String addAddress = '/api/app/Customer/AddAddress';
  static const String updateAddress = '/api/app/Customer/UpdateAddress';
  static String deleteAddress(int id) => '/api/app/Customer/DeleteAddress/$id';
  static const String companyBankAccounts =
      '/api/app/Customer/CompanyBankAccounts';
  static const String registerDevice = '/api/app/Customer/RegisterDevice';
  static const String getDevices = '/api/app/Customer/GetDevices';
  static String logOut(String deviceId) =>
      '/api/app/Customer/LogOut/${Uri.encodeComponent(deviceId)}';
  static String uploadCivilId(String civilId) =>
      '/api/app/Customer/UploadCivilId?civilId=${Uri.encodeComponent(civilId)}';

  // Product Reviews
  static const String getProductReviews = '/api/app/Product/GetProductReviews';
  static const String addProductReview = '/api/app/Product/AddProductReview';
  static const String setProductReviewHelpfulness =
      '/api/app/Product/SetProductReviewHelpfulness';
  static String getProductDetails(int productId) =>
      '/api/app/Product/GetProductDetails?productId=$productId';
  static const String productDetailsAttributeChange =
      '/api/app/Product/ProductDetailsAttributeChange';

  // Checkout
  static const String checkoutGet = '/api/app/Checkout/GetCheckout';
  static const String checkoutSaveBillingAddress =
      '/api/app/Checkout/SaveBillingAddress';
  static const String checkoutGetShippingAddress =
      '/api/app/Checkout/GetShippingAddress';
  static const String checkoutSaveShippingAddress =
      '/api/app/Checkout/SaveShippingAddress';
  static const String checkoutGetShippingMethods =
      '/api/app/Checkout/GetShippingMethods';
  static const String checkoutSaveShippingMethod =
      '/api/app/Checkout/SaveShippingMethod';
  static const String checkoutGetPaymentMethods =
      '/api/app/Checkout/GetPaymentMethods';
  static const String checkoutSavePaymentMethod =
      '/api/app/Checkout/SavePaymentMethod';
  static const String checkoutConfirmOrder = '/api/app/Checkout/ConfirmOrder';

  // Vault
  static const String vaultGet = '/api/app/Vault/GetVault';
  static const String vaultGetLiveMetalPrice =
      '/api/app/Vault/GetLiveMetalPrice';
  static const String vaultBuyGold = '/api/app/Vault/BuyGold';
  static const String vaultSellGold = '/api/app/Vault/SellGold';
  static const String vaultBuySilver = '/api/app/Vault/BuySilver';
  static const String vaultSellSilver = '/api/app/Vault/SellSilver';
  static const String vaultAddFund = '/api/app/Vault/AddFund';
  static const String vaultWithdrawFund = '/api/app/Vault/WithdrawFund';
  static const String vaultCheckPaymentStatus =
      '/api/app/Vault/CheckPaymentStatus';
  static const String vaultGetCustomerBankAccounts =
      '/api/app/Vault/GetCustomerBankAccounts';
  static const String vaultGetPaymentOptions =
      '/api/app/Vault/GetPaymentOptions';
  static const String vaultGetTransactions = '/api/app/Vault/GetTransactions';
  static const String vaultSendOtp = '/api/app/Vault/SendVaultOTP';

  // GoldGPT Chat
  static const String goldGptChat = '/api/chat';
  static const String goldGptChatHistory = '/api/chat/history';
  static String goldGptChatSession(String sessionId) =>
      '/api/chat/session/$sessionId';

  // Order
  static const String getCustomerOrders = '/api/app/Order/CustomerOrders';
  static String getOrderDetails(int orderId) =>
      '/api/app/Order/OrderDetails?orderId=$orderId';
}
