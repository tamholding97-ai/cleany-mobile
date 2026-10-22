import 'dart:io';

import 'package:Cleany/config/app_font.dart';
import 'package:Cleany/core/errors/failure.dart';
import 'package:Cleany/features/contact/domain/entities/app_contact_channels.dart';
import 'package:Cleany/features/contact/domain/use_cases/fetch_contact_channels_use_case.dart';
import 'package:Cleany/main.dart';
import 'package:Cleany/ui/ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

Future<void> showContactUsDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (ctx) => const _ContactUsDialog(),
  );
}

class _ContactUsDialog extends StatelessWidget {
  const _ContactUsDialog();

  bool _runsOnIosSimulator() {
    if (kIsWeb) return false;
    try {
      return Platform.isIOS && Platform.environment['SIMULATOR_UDID'] != null;
    } catch (_) {
      return false;
    }
  }

  /// Readable subtitle for `wa.me/…` (show digits, not full URL).
  String _whatsappDisplaySubtitle(String raw) {
    final t = raw.trim();
    final uri = Uri.tryParse(t);
    if (uri != null && uri.scheme.startsWith('http')) {
      if (uri.host.toLowerCase() == 'wa.me' && uri.pathSegments.isNotEmpty) {
        final id = uri.pathSegments.first.replaceAll(RegExp(r'\D'), '');
        if (id.isNotEmpty) return id;
      }
    }
    return t;
  }

  void _showLaunchFailure(BuildContext context, String messageKey) {
    if (!context.mounted) return;
    final body = messageKey.tr;
    final suffix = _runsOnIosSimulator()
        ? '\n${'contact_launch_ios_simulator_hint'.tr}'
        : '';
    UIHelper.showSnackBar(
      '$body$suffix',
      context,
      backgroundColor: const Color(0xFF374151),
      textColor: Colors.white,
    );
  }

  Future<void> _openEmail(BuildContext context, String email) async {
    final trimmed = email.trim();
    if (trimmed.isEmpty) return;
    final uri = Uri.parse('mailto:$trimmed');

    Future<bool> tryLaunch(LaunchMode mode) async {
      try {
        return await launchUrl(uri, mode: mode);
      } catch (_) {
        return false;
      }
    }

    final ok =
        await tryLaunch(LaunchMode.platformDefault) ||
            await tryLaunch(LaunchMode.externalApplication);
    if (!ok) {
      await Clipboard.setData(ClipboardData(text: trimmed));
      if (!context.mounted) return;
      final msg =
          '${'Unable to open email app'.tr}\n${'Copied to clipboard'.tr}';
      UIHelper.showSnackBar(
        _runsOnIosSimulator()
            ? '$msg\n${'contact_launch_ios_simulator_hint'.tr}'
            : msg,
        context,
        backgroundColor: const Color(0xFF374151),
        textColor: Colors.white,
      );
    }
  }

  Future<void> _openPhoneCall(BuildContext context, String raw) async {
    final t = raw.trim().replaceAll(RegExp(r'[\s\-()]'), '');
    if (t.isEmpty) return;

    late final String telBody;
    if (t.startsWith('+')) {
      telBody = '+${t.substring(1).replaceAll(RegExp(r'\D'), '')}';
    } else {
      telBody = t.replaceAll(RegExp(r'\D'), '');
    }
    if (telBody.replaceAll('+', '').isEmpty) return;

    final uri = Uri.parse('tel:$telBody');

    Future<bool> tryLaunch(LaunchMode mode) async {
      try {
        return await launchUrl(uri, mode: mode);
      } catch (_) {
        return false;
      }
    }

    final ok =
        await tryLaunch(LaunchMode.platformDefault) ||
            await tryLaunch(LaunchMode.externalApplication);
    if (!ok) {
      await Clipboard.setData(ClipboardData(text: telBody));
      if (!context.mounted) return;
      final msg =
          '${'Unable to open phone dialer'.tr}\n${'Copied to clipboard'.tr}';
      UIHelper.showSnackBar(
        _runsOnIosSimulator()
            ? '$msg\n${'contact_launch_ios_simulator_hint'.tr}'
            : msg,
        context,
        backgroundColor: const Color(0xFF374151),
        textColor: Colors.white,
      );
    }
  }

  Future<void> _openWhatsApp(BuildContext context, String raw) async {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return;

    Uri? uri;
    if (trimmed.toLowerCase().startsWith('http://') ||
        trimmed.toLowerCase().startsWith('https://')) {
      uri = Uri.tryParse(trimmed);
    } else {
      final digits = trimmed.replaceAll(RegExp(r'\D'), '');
      if (digits.isEmpty) return;
      uri = Uri.parse('https://wa.me/$digits');
    }

    final resolved = uri;
    if (resolved == null) return;

    Future<bool> tryLaunch(LaunchMode mode) async {
      try {
        return await launchUrl(resolved, mode: mode);
      } catch (_) {
        return false;
      }
    }

    final ok =
        await tryLaunch(LaunchMode.platformDefault) ||
            await tryLaunch(LaunchMode.externalApplication);
    if (!ok && context.mounted) {
      _showLaunchFailure(context, 'Unable to open WhatsApp');
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Row(
        children: [
          Expanded(
            child: Text(
              'Contact us'.tr,
              style: AppFont.font16W600Black,
            ),
          ),
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.close),
          ),
        ],
      ),
      content: FutureBuilder(
        future: getIt<FetchContactChannelsUseCase>().call(),
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const SizedBox(
              height: 120,
              child: Center(child: CircularProgressIndicator()),
            );
          }
          final data = snapshot.data;
          if (data == null) {
            return Text('contact_channels_load_error'.tr);
          }
          return data.fold(
            (Failure f) => Text(f.message, style: AppFont.font14W500Black),
            (AppContactChannels c) {
              if (!c.hasAny) {
                return Text('contact_channels_unavailable'.tr);
              }
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (c.supportEmail != null &&
                      c.supportEmail!.trim().isNotEmpty)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(
                        backgroundColor: const Color(0xFFecf5fd),
                        child: Icon(
                          Icons.email_outlined,
                          color: AppColor.backGroundColor,
                        ),
                      ),
                      title: Text('Support email'.tr),
                      subtitle: Text(c.supportEmail!.trim()),
                      onTap: () =>
                          _openEmail(context, c.supportEmail!.trim()),
                    ),
                  if (c.supportPhone != null &&
                      c.supportPhone!.trim().isNotEmpty)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(
                        backgroundColor: const Color(0xFFecf5fd),
                        child: Icon(
                          Icons.phone_outlined,
                          color: AppColor.backGroundColor,
                        ),
                      ),
                      title: Text('contact_us_phone_title'.tr),
                      subtitle: Text(c.supportPhone!.trim()),
                      onTap: () =>
                          _openPhoneCall(context, c.supportPhone!.trim()),
                    ),
                  if (c.whatsappRaw != null &&
                      c.whatsappRaw!.trim().isNotEmpty)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(
                        backgroundColor: const Color(0xFFecf5fd),
                        child: Icon(
                          Icons.phone_android_outlined,
                          color: AppColor.backGroundColor,
                        ),
                      ),
                      title: Text('contact_us_whatsapp_title'.tr),
                      subtitle: Text(
                          _whatsappDisplaySubtitle(c.whatsappRaw!.trim())),
                      onTap: () =>
                          _openWhatsApp(context, c.whatsappRaw!.trim()),
                    ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
