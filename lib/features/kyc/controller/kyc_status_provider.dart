import 'package:ayar_app/features/kyc/data/models/kyc_response_models.dart';
import 'package:ayar_app/features/kyc/data/repository/kyc_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Provider for real-time KYC status checks
/// This fetches KYC status directly from the API without caching
final kycStatusProvider = FutureProvider.autoDispose<KycStatusData?>((
  ref,
) async {
  final repo = ref.read(kycRepositoryProvider);
  try {
    final response = await repo.getKycStatus();
    if (response.success && response.data != null) {
      return response.data;
    }
    return null;
  } catch (e) {
    return null;
  }
});
