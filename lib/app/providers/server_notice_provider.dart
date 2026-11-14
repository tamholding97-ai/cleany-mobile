import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The last `MAINTENANCE` or `APP_UPDATE_REQUIRED` any call answered
/// (`ServerNoticeInterceptor`), for the shell to show: the team's
/// maintenance message, or the update sheet.
class ServerNotice {
  const ServerNotice({required this.code, this.message, required this.seq});

  final String code;

  /// The server's text, in the app's language.
  final String? message;

  /// Grows with every report, so the same code twice is still news.
  final int seq;

  bool get maintenance => code == 'MAINTENANCE';
  bool get updateRequired => code == 'APP_UPDATE_REQUIRED';
}

class ServerNoticeController extends Notifier<ServerNotice?> {
  var _seq = 0;

  @override
  ServerNotice? build() => null;

  void report(String code, String? message) =>
      state = ServerNotice(code: code, message: message, seq: ++_seq);
}

final serverNoticeProvider =
    NotifierProvider<ServerNoticeController, ServerNotice?>(
      ServerNoticeController.new,
    );
