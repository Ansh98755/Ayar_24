import 'package:ayar_app/features/kyc/data/models/kyc_response_models.dart';
import 'package:ayar_app/features/kyc/data/repository/kyc_repository.dart';
import 'package:ayar_app/features/session/controller/app_session_controller.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Fetches current KYC status from the API (real-time, no cache).
/// Returns [KycStatusData] on success, or null if not logged in or API fails.
Future<KycStatusData?> fetchKycStatus(WidgetRef ref) async {
  final session = ref.read(appSessionControllerProvider).valueOrNull;
  final token = session?.authToken;
  if (token == null || token.isEmpty) {
    debugPrint('[VaultKycValidator] No auth token');
    return null;
  }
  try {
    final repo = ref.read(kycRepositoryProvider);
    final response = await repo.getKycStatus(token);
    if (response.success && response.data != null) {
      return response.data;
    }
    return null;
  } catch (e, st) {
    debugPrint('[VaultKycValidator] getKycStatus failed: $e');
    debugPrint('[VaultKycValidator] $st');
    return null;
  }
}
