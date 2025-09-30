import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../utils/config.dart';

class MidTransScreen extends StatefulWidget {
  final String? email;
  final String? mobilenumber;
  final String? totalAmount;

  const MidTransScreen(
      {super.key, this.email, this.totalAmount, this.mobilenumber});

  @override
  State<MidTransScreen> createState() => _MidTransScreenState();
}

class _MidTransScreenState extends State<MidTransScreen> {
  late final WebViewController _controller;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    final url =
        "${Config.pGateway}Midtrans/index.php?name=test&email=${widget.email}&phone=${widget.mobilenumber}&amt=${widget.totalAmount}";

    final params = const PlatformWebViewControllerCreationParams();
    _controller = WebViewController.fromPlatformCreationParams(params)
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) => setState(() => isLoading = true),
          onPageFinished: (_) => setState(() => isLoading = false),
          onNavigationRequest: (request) {
            final uri = Uri.parse(request.url);
            if (uri.queryParameters["transaction_status"] != null) {
              if (uri.queryParameters["status_code"] == "200") {
                final payerID = uri.queryParameters["order_id"];
                Get.back(result: payerID);
              } else {
                Fluttertoast.showToast(msg: "${uri.queryParameters["status"]}");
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
