// share_helper.dart
import 'dart:io';
import 'package:share_plus/share_plus.dart';

class ShareHelper {
  static void shareApp({
    required String appName,
    required String packageName,
    required Map<String, dynamic> currencies,
    required dynamic referData,
  }) {
    final String text =
        'Hey! Now use our app to share with your family or friends. '
        'User will get wallet amount on your 1st successful transaction. '
        'Enter my referral code ${currencies['currency']}${referData?.signupcredit} & Enjoy your next trip !!!\n\n'
        '${Platform.isAndroid || Platform.isIOS ? 'https://play.google.com/store/apps/details?id=$packageName' : ""}';

    Share.share(text, subject: appName);
  }
}
