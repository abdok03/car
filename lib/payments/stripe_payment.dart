import 'dart:convert';
import 'package:car_test/payments/paymentcard.dart';
import 'package:car_test/utils/config.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:webview_flutter/webview_flutter.dart';

class StripePaymentWeb extends StatefulWidget {
  final PaymentCardCreated paymentCard;

  const StripePaymentWeb({super.key, required this.paymentCard});

  @override
  State<StripePaymentWeb> createState() => _StripePaymentWebState();
}

class _StripePaymentWebState extends State<StripePaymentWeb> {
  late final WebViewController _controller;
  bool isLoading = true;
  late final PaymentCardCreated payCard;

  @override
  void initState() {
    super.initState();
    payCard = widget.paymentCard;

    // Android platform

    // إنشاء WebViewController
    final params = const PlatformWebViewControllerCreationParams();
    _controller = WebViewController.fromPlatformCreationParams(params)
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (_) => readJS(),
        ),
      )
      ..loadRequest(Uri.parse(initialUrl));
  }

  /// URL مشفر بشكل آمن لجميع القيم
  String get initialUrl {
    final params = {
      'name': payCard.name,
      'email': payCard.email,
      'cardno': payCard.number,
      'cvc': payCard.cvv,
      'amt': payCard.amount,
      'mm': payCard.month,
      'yyyy': payCard.year,
    };

    final queryString = params.entries
        .map((e) => '${e.key}=${Uri.encodeComponent(e.value.toString())}')
        .join('&');

    return '${Config.pGateway}stripe/index.php?$queryString';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          WebViewWidget(controller: _controller),
          if (isLoading)
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(),
                  SizedBox(height: Get.height * 0.02),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 30),
                    child: Text(
                      'Please don’t press back until the transaction is complete'
                          .tr,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.black,
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  /// قراءة محتوى صفحة Stripe والتحقق من حالة المعاملة
  Future<void> readJS() async {
    try {
      final value = await _controller
          .runJavaScriptReturningResult("document.documentElement.innerText");

      String cleaned =
          value.toString().replaceAll(r"\'", "").replaceAll('"', '');

      if (cleaned.contains("Transaction_id")) {
        final Map<String, dynamic> data = parseStripeResponse(cleaned);
        final success =
            data['ResponseCode'] == "200" && data['Result'] == "true";

        Fluttertoast.showToast(
            msg: data["ResponseMsg"] ?? "Transaction completed",
            timeInSecForIosWeb: 4);

        Get.back(result: success ? data["Transaction_id"] : null);
      }
    } catch (e) {
      print("Error reading JS: $e");
      Fluttertoast.showToast(
          msg: "Error reading transaction data", timeInSecForIosWeb: 4);
      Get.back();
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  /// تحليل الاستجابة من Stripe
  Map<String, dynamic> parseStripeResponse(String data) {
    try {
      return jsonDecode(data);
    } catch (_) {
      // fallback parsing إذا لم يكن JSON صالح
      List<String> str =
          data.replaceAll("{", "").replaceAll("}", "").split(",");
      Map<String, dynamic> result = {};
      for (var s in str) {
        var pair = s.split(":");
        if (pair.length == 2) {
          result[pair[0].trim()] = pair[1].trim();
        }
      }
      return result;
    }
  }
}
