import 'package:ayar_app/features/kyc/data/models/kyc_response_models.dart';
import 'package:ayar_app/features/kyc/data/repository/kyc_repository.dart';
import 'package:ayar_app/features/session/controller/app_session_controller.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Fetches current KYC status from the GetKYCStatus API (real-time, no cache).
/// Returns [KycStatusData] on success, or null if not logged in or API fails.
Future<KycStatusData?> fetchKycStatus(WidgetRef ref) async {
  final session = ref.read(appSessionControllerProvider).valueOrNull;
  if (session?.loggedIn != true) {
    debugPrint('[VaultKycValidator] User not logged in');
    return null;
  }
  try {
    debugPrint('[VaultKycValidator] Fetching KYC status via GetKYCStatus API');
    final repo = ref.read(kycRepositoryProvider);
    final response = await repo.getKycStatus();
    if (response.success && response.data != null) {
      final kycData = response.data!;
      debugPrint('[VaultKycValidator] KYC Status received:');
      debugPrint(
        '[VaultKycValidator]   Tier 1 Verified: ${kycData.tier1Verified}',
      );
      debugPrint(
        '[VaultKycValidator]   Tier 2 Verified: ${kycData.tier2Verified}',
      );
      debugPrint(
        '[VaultKycValidator]   Tier 3 Requested: ${kycData.tier3Requested}',
      );
      debugPrint(
        '[VaultKycValidator]   Tier 3 Approved: ${kycData.tier3Approved}',
      );
      return kycData;
    }
    debugPrint(
      '[VaultKycValidator] KYC status API returned unsuccessful response',
    );
    return null;
  } catch (e, st) {
    debugPrint('[VaultKycValidator] GetKYCStatus API call failed: $e');
    debugPrint('[VaultKycValidator] $st');
    return null;
  }
}
