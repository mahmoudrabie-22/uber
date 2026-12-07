import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens the phone app or the messages app for a number. Both are used by
/// the driver cards, so a call button is never a dead control.
class Launcher {
  const Launcher._();

  static Future<void> call(BuildContext context, String? phone) async {
    final number = (phone ?? '').trim();

    if (number.isEmpty) {
      _say(context, 'This passenger has no phone number on the ride');

      return;
    }

    await _open(context, Uri(scheme: 'tel', path: number), number);
  }

  static Future<void> message(BuildContext context, String? phone) async {
    final number = (phone ?? '').trim();

    if (number.isEmpty) {
      _say(context, 'This passenger has no phone number on the ride');

      return;
    }

    await _open(context, Uri(scheme: 'sms', path: number), number);
  }

  static Future<void> _open(
    BuildContext context,
    Uri uri,
    String number,
  ) async {
    try {
      final launched = await launchUrl(uri);

      if (launched) return;

      if (context.mounted) {
        _say(context, 'Could not open the phone app. The number is $number');
      }
    } catch (e) {
      if (context.mounted) {
        _say(context, 'Could not open the phone app. The number is $number');
      }
    }
  }

  static void _say(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}
