import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';

class ProfileAddress {
  const ProfileAddress({
    required this.label,
    required this.name,
    required this.phone,
    required this.addressLines,
    this.isDefault = false,
  });

  final String label;
  final String name;
  final String phone;
  final List<String> addressLines;
  final bool isDefault;
}

class PersonalBankAccount {
  const PersonalBankAccount({
    required this.accountHolder,
    required this.bankName,
    required this.accountNumber,
    required this.iban,
    this.isPrimary = false,
  });

  final String accountHolder;
  final String bankName;
  final String accountNumber;
  final String iban;
  final bool isPrimary;
}

class AyarBankAccount {
  const AyarBankAccount({
    required this.title,
    required this.bankName,
    required this.beneficiary,
    required this.accountNumber,
    required this.iban,
    required this.swiftCode,
  });

  final String title;
  final String bankName;
  final String beneficiary;
  final String accountNumber;
  final String iban;
  final String swiftCode;
}

class DeliveryDelegateInfo {
  const DeliveryDelegateInfo({required this.name, required this.contact});

  final String name;
  final String contact;
}

class OrderHistoryEntry {
  const OrderHistoryEntry({
    required this.productName,
    required this.orderId,
    required this.fulfillmentType,
    required this.statusLabel,
    required this.statusColor,
  });

  final String productName;
  final String orderId;
  final String fulfillmentType;
  final String statusLabel;
  final Color statusColor;
}

class FaqEntry {
  const FaqEntry({required this.question, required this.answer});

  final String question;
  final String answer;
}

class TermsSection {
  const TermsSection({required this.title, required this.paragraphs});

  final String title;
  final List<String> paragraphs;
}

class MetalPriceTier {
  const MetalPriceTier({
    required this.karatLabel,
    required this.buyPrice,
    required this.sellPrice,
    this.trendingUp = true,
  });

  final String karatLabel;
  final double buyPrice;
  final double sellPrice;
  final bool trendingUp;
}

const List<ProfileAddress> kProfileAddresses = [
  ProfileAddress(
    label: 'Personal / Default Address',
    name: 'Mufaddal Hakim',
    phone: '+965 5123 7079',
    addressLines: [
      '194 Street, Al-Assema Governorate, Kuwait City',
      'Block 4, St. 193',
      'House No.: 3, Apartment 2',
      '2nd Floor, Jadda Xyz',
    ],
    isDefault: true,
  ),
  ProfileAddress(
    label: 'House Address',
    name: 'Mufaddal Hakim',
    phone: '+965 5123 7079',
    addressLines: [
      '194 Street, Al-Assema Governorate, Kuwait City',
      'Block 4, St. 193',
      'House No.: 3, Apartment 2',
      '2nd Floor, Jadda Xyz',
    ],
  ),
];

const List<PersonalBankAccount> kPersonalBankAccounts = [
  PersonalBankAccount(
    accountHolder: 'Mufaddal Hakim',
    bankName: 'Central Bank Of Kuwait',
    accountNumber: '1234567890',
    iban: 'KW1234567890987654321',
    isPrimary: true,
  ),
  PersonalBankAccount(
    accountHolder: 'Mufaddal Hakim',
    bankName: 'Central Bank Of Kuwait',
    accountNumber: '1234567890',
    iban: 'KW1234567890987654321',
  ),
  PersonalBankAccount(
    accountHolder: 'Mufaddal Hakim',
    bankName: 'Central Bank Of Kuwait',
    accountNumber: '1234567890',
    iban: 'KW1234567890987654321',
  ),
];

const List<AyarBankAccount> kAyarBankAccounts = [
  AyarBankAccount(
    title: 'AlTiber AlKuwaiti Bank Account',
    bankName: 'Central Bank of Kuwait',
    beneficiary: 'AlTiber AlKuwaiti for Premium Watch',
    accountNumber: '123454321',
    iban: 'KW12345678900987654321',
    swiftCode: '1234567890',
  ),
  AyarBankAccount(
    title: 'AlTiber AlKuwaiti Bank Account',
    bankName: 'Central Bank of Kuwait',
    beneficiary: 'AlTiber AlKuwaiti for Premium Watch',
    accountNumber: '123454321',
    iban: 'KW12345678900987654321',
    swiftCode: '1234567890',
  ),
];

const List<DeliveryDelegateInfo> kDeliveryDelegates = [
  DeliveryDelegateInfo(name: 'Joseph', contact: '123456789'),
  DeliveryDelegateInfo(name: 'Joseph', contact: '123456789'),
  DeliveryDelegateInfo(name: 'Joseph', contact: '123456789'),
];

const List<OrderHistoryEntry> kOrderHistory = [
  OrderHistoryEntry(
    productName: 'Pearl Bangles | 18K',
    orderId: '#52035',
    fulfillmentType: 'Pickup',
    statusLabel: 'Order Received',
    statusColor: AyarTheme.warning,
  ),
  OrderHistoryEntry(
    productName: 'Pearl Bangles | 18K',
    orderId: '#52035',
    fulfillmentType: 'Pickup',
    statusLabel: 'Delivered',
    statusColor: AyarTheme.success,
  ),
  OrderHistoryEntry(
    productName: 'Pearl Bangles | 18K',
    orderId: '#52035',
    fulfillmentType: 'Pickup',
    statusLabel: 'Delivered',
    statusColor: AyarTheme.success,
  ),
];

const List<FaqEntry> kFaqEntries = [
  FaqEntry(
    question: 'What is Ayar 24?',
    answer:
        'Ayar 24 is a premium platform where you can trade certified gold, order bespoke jewellery, and track real-time market trends from a single secure wallet.',
  ),
  FaqEntry(
    question: 'How can I trade on Ayar 24?',
    answer:
        'Create an account, complete tier verification, add a bank account, and start buying or selling gold instantly with transparent live pricing.',
  ),
];

const List<TermsSection> kTermsSections = [
  TermsSection(
    title: '1. Introduction',
    paragraphs: [
      'Welcome to Ayar-24, a platform operated by AlTiber AlKuwaiti and developed by CCM Kuwait. By accessing our website or mobile application you agree to comply with our Terms & Conditions.',
    ],
  ),
  TermsSection(
    title: '2. Services',
    paragraphs: [
      'Ayar-24 provides you with the ability to purchase and trade certified gold and jewellery online, view real-time gold prices, and interact with GoldGPT for market-ready insights.',
      'All transactions are processed in Kuwaiti Dinar (KWD) and remain subject to availability plus market fluctuations.',
    ],
  ),
  TermsSection(
    title: '3. Eligibility',
    paragraphs: [
      'You must be at least 18 years old and comply with local regulations to use our trading and purchasing services. Registered businesses must supply the required verification documents.',
    ],
  ),
];

const List<TermsSection> kPrivacySections = [
  TermsSection(
    title: 'Data Collection',
    paragraphs: [
      'We collect basic profile details, device identifiers, and in-app activity solely to keep your account secure and personalize your Ayar24 experience.',
      'Payment information is tokenized and never stored on your device.',
    ],
  ),
  TermsSection(
    title: 'Usage',
    paragraphs: [
      'Your information is used to process orders, deliver notifications, and improve customer support.',
      'Aggregated metrics may be used internally for product research.',
    ],
  ),
  TermsSection(
    title: 'Control',
    paragraphs: [
      'You can update personal data, request exports, or delete your account by contacting support@ayar24.com.',
      'Continuing to use the app constitutes acceptance of this privacy policy.',
    ],
  ),
];

const List<String> kAboutUsParagraphs = [
  'Ayar-24 Mobile App brings the brilliance of gold and the power of technology together in your hands. Designed under AlTiber AlKuwaiti, this app lets you trade gold, shop exquisite jewellery, and track live prices, all in real-time.',
  'With a simple, user-friendly interface, you can manage your gold wallet, buy or sell gold instantly, and enjoy a smooth checkout for your favourite jewellery pieces.',
  'The app also features GoldGPT, an AI assistant that provides expert guidance on market trends, investment timing, and even helps you visualize jewellery designs.',
  'Every price refreshes automatically every 15 seconds, keeping you connected to the real global gold market.',
  'Whether you\'re an investor or a jewellery lover, Ayar-24 offers a secure, transparent, and intelligent way to experience gold in the digital era.',
];

const List<MetalPriceTier> kGoldPriceTiers = [
  MetalPriceTier(karatLabel: '24K', buyPrice: 43.5, sellPrice: 43.5),
  MetalPriceTier(karatLabel: '22K', buyPrice: 43.5, sellPrice: 43.5),
  MetalPriceTier(karatLabel: '21K', buyPrice: 43.5, sellPrice: 43.5),
  MetalPriceTier(karatLabel: '18K', buyPrice: 43.5, sellPrice: 43.5),
];

const List<MetalPriceTier> kSilverPriceTiers = [
  MetalPriceTier(karatLabel: 'Silver 1', buyPrice: 12.2, sellPrice: 11.8),
  MetalPriceTier(
    karatLabel: 'Silver 2',
    buyPrice: 12.2,
    sellPrice: 11.8,
    trendingUp: false,
  ),
  MetalPriceTier(karatLabel: 'Silver 3', buyPrice: 12.2, sellPrice: 11.8),
  MetalPriceTier(
    karatLabel: 'Silver 4',
    buyPrice: 12.2,
    sellPrice: 11.8,
    trendingUp: false,
  ),
];

const double kGoldPricePerOunce = 4351.221;
const double kSilverPricePerOunce = 612.4;
