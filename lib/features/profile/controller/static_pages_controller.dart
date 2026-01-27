import 'package:ayar_app/features/profile/data/static_pages_models.dart';
import 'package:ayar_app/features/profile/repository/static_pages_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void _logStaticPages(String event, {Map<String, dynamic>? data, Object? error}) {
  if (!kDebugMode) return;
  final buf = StringBuffer();
  buf.write('[WebView][StaticPages] $event');
  if (data != null && data.isNotEmpty) {
    buf.write(' | ');
    buf.write(data.entries.map((e) => '${e.key}=${e.value}').join(', '));
  }
  if (error != null) buf.write(' | error=$error');
  debugPrint(buf.toString());
}

class StaticPagesState {
  const StaticPagesState({
    this.data,
    this.loading = false,
    this.error,
    this.hasLoaded = false,
  });

  final StaticPagesResponse? data;
  final bool loading;
  final String? error;
  final bool hasLoaded;

  StaticPagesState copyWith({
    StaticPagesResponse? data,
    bool? loading,
    Object? error = _sentinel,
    bool? hasLoaded,
  }) {
    return StaticPagesState(
      data: data ?? this.data,
      loading: loading ?? this.loading,
      error: identical(error, _sentinel) ? this.error : error as String?,
      hasLoaded: hasLoaded ?? this.hasLoaded,
    );
  }

  static const _sentinel = Object();
}

class StaticPagesController extends StateNotifier<StaticPagesState> {
  StaticPagesController(this._ref) : super(const StaticPagesState());

  final Ref _ref;

  StaticPagesRepository get _repo => _ref.read(staticPagesRepositoryProvider);

  Future<void> load({bool force = false}) async {
    if (state.loading || (state.hasLoaded && !force)) {
      _logStaticPages('load skipped', data: {
        'loading': state.loading,
        'hasLoaded': state.hasLoaded,
        'force': force,
      });
      return;
    }
    _logStaticPages('load started', data: {'force': force});
    state = state.copyWith(loading: true, error: null);
    try {
      final pages = await _repo.getStaticPages();
      _logStaticPages('load success', data: {
        'aboutUs': pages.aboutUs,
        'privacyInfo': pages.privacyInfo,
        'termsAndConditions': pages.termsAndConditions,
      });
      state = state.copyWith(data: pages, loading: false, hasLoaded: true);
    } catch (e, st) {
      _logStaticPages('load failed', error: e);
      if (kDebugMode) debugPrintStack(stackTrace: st, label: 'StaticPages load');
      state = state.copyWith(loading: false, error: e.toString());
    }
  }
}

final staticPagesControllerProvider =
    StateNotifierProvider<StaticPagesController, StaticPagesState>((ref) {
  return StaticPagesController(ref);
});
