import 'package:flutter_riverpod/flutter_riverpod.dart';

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
