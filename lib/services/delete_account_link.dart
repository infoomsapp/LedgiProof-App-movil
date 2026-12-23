import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// Google Play requires a way to delete the account from inside the app. The
/// page explains it and works without the app; the deletion itself is on the
/// web, where the banks are disconnected and the plan is canceled.
Future<void> openDeleteAccount(BuildContext context) async {
  final messenger = ScaffoldMessenger.of(context);
  var opened = false;
  try {
    opened = await launchUrl(Uri.parse('https://ledgiproof.com/delete-account'),
        mode: LaunchMode.externalApplication);
  } catch (_) {/* told below */}
  if (!opened) {
    messenger.showSnackBar(const SnackBar(
        content: Text('Could not open ledgiproof.com/delete-account')));
  }
}
