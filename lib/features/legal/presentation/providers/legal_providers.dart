import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/domain/entities/user_entity.dart';

import '../../../../app/providers/app_providers.dart';
import '../../data/datasources/legal_remote_data_source.dart';
import '../../data/repositories/api_legal_repository.dart';
import '../../domain/entities/legal_document.dart';
import '../../domain/repositories/legal_repository.dart';

/// The API's Terms of use and Privacy policy. Only read in API mode: the
/// sample shows the prototype's draft text (`openLegal`).
final legalRepositoryProvider = Provider<LegalRepository>(
  (ref) =>
      ApiLegalRepository(LegalRemoteDataSource(ref.watch(dioClientProvider))),
);

/// `terms` or `privacy`, in the app's language.
final legalDocumentProvider = FutureProvider.autoDispose
    .family<LegalDocument, String>((ref, kind) async {
      final r = await ref.watch(legalRepositoryProvider).document(kind);
      return r.when(success: (d) => d, error: (e) => throw e);
    });

/// Accepts [pending] without asking (the sign-in that just showed "By
/// continuing you agree…"): each at the version `GET /legal/{kind}`
/// serves now (the pending one when that can't be read). False when any
/// `POST /legal/accept` failed.
Future<bool> acceptLegalSilently(
  LegalRepository repo,
  List<PendingLegal> pending,
) async {
  for (final p in pending) {
    final doc = await repo.document(p.kind);
    final version = doc.dataOrNull?.version ?? p.version;
    final r = await repo.accept(p.kind, version);
    if (r.isError) return false;
  }
  return true;
}
