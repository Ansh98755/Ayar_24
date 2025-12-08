import 'package:ayar_app/features/kyc/data/models/kyc_response_models.dart';
import 'package:ayar_app/features/kyc/data/repository/kyc_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class KycRequirementResult {
  const KycRequirementResult({
    required this.kycRequired,
    this.status,
  });

  final bool kycRequired;
  final KycStatusData? status;
}

/// Determines whether the user still needs to complete KYC.
///
/// Falls back to requiring KYC if the status call fails to avoid letting an
/// unverified user through by mistake.
Future<KycRequirementResult> checkKycRequirement({
  required WidgetRef ref,
  required String token,
}) async {
  final repo = ref.read(kycRepositoryProvider);
  try {
    final response = await repo.getKycStatus(token);
    final status = response.data;
    final completed = response.success && _isKycCompleted(status);
    return KycRequirementResult(kycRequired: !completed, status: status);
  } catch (_) {
    return const KycRequirementResult(kycRequired: true);
  }
}

bool _isKycCompleted(KycStatusData? status) {
  if (status == null) return false;
  return status.tier2Verified || status.tier3Requested || status.tier3Approved;
}
