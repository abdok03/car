import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../utils/config.dart';

class FlutterwaveScreen extends StatefulWidget {
  final String? name;
  final String? amount;
  final String? email;
  final String? totalAmount;

  const FlutterwaveScreen({
    super.key,
    this.name,
    this.email,
    this.totalAmount,
    this.amount,
  });

  @override
  State<FlutterwaveScreen> createState() => _FlutterwaveScreenState();
}

class _FlutterwaveScreenState extends State<FlutterwaveScreen> {
  late final WebViewController _controller;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();

    final url =
        "${Config.pGateway}flutterwave/index.php?amt=${widget.totalAmount}&email=${widget.email}";

    final params = const PlatformWebViewControllerCreationParams();
    _controller = WebViewController.fromPlatformCreationParams(params)
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) => setState(() => isLoading = true),
          onPageFinished: (url) => setState(() => isLoading = false),
          onNavigationRequest: (request) {
            final uri = Uri.parse(request.url);
            if (uri.queryParameters["status"] != null) {
              if (uri.queryParameters["status"] == "successful") {
                final payerID = uri.queryParameters["transaction_id"];
                Get.back(result: payerID);
              } else {
                Fluttertoast.showToast(
                    msg: "${uri.queryParameters["status"]}",
                    timeInSecForIosWeb: 4);
                Get.back();
              }
              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(Uri.parse(url));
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
}
