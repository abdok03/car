import 'package:car_test/utils/config.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:webview_flutter/webview_flutter.dart';

class MercadopagoScreen extends StatefulWidget {
  final String? totalAmount;
  const MercadopagoScreen({super.key, this.totalAmount});

  @override
  State<MercadopagoScreen> createState() => _MercadopagoScreenState();
}

class _MercadopagoScreenState extends State<MercadopagoScreen> {
  late final WebViewController _controller;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();

    final url =
        "${Config.pGateway}/merpago/index.php?amt=${widget.totalAmount}";

    final params = const PlatformWebViewControllerCreationParams();
    _controller = WebViewController.fromPlatformCreationParams(params)
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) => setState(() => isLoading = true),
          onPageFinished: (_) => setState(() => isLoading = false),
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
                  const SizedBox(height: 20),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 30),
                    child: Text(
                      'Please don’t press back until the transaction is complete'
                          .tr,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 15),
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
