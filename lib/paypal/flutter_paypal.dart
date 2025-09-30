import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'src/PaypalServices.dart';
import 'src/errors/network_error.dart';

class UsePaypal extends StatefulWidget {
  final Function onSuccess, onCancel, onError;
  final String returnURL, cancelURL, note, clientId, secretKey;
  final List transactions;
  final bool sandboxMode;

  const UsePaypal({
    super.key,
    required this.onSuccess,
    required this.onError,
    required this.onCancel,
    required this.returnURL,
    required this.cancelURL,
    required this.transactions,
    required this.clientId,
    required this.secretKey,
    this.sandboxMode = false,
    this.note = '',
  });

  @override
  State<UsePaypal> createState() => _UsePaypalState();
}

class _UsePaypalState extends State<UsePaypal> {
  late final PaypalServices _services;
  late final WebViewController _controller;

  String checkoutUrl = '';
  String executeUrl = '';
  String accessToken = '';
  String navUrl = '';
  bool isLoading = true;
  bool loadingError = false;
  bool pageLoading = true;

  @override
  void initState() {
    super.initState();
    _services = PaypalServices(
      sandboxMode: widget.sandboxMode,
      clientId: widget.clientId,
      secretKey: widget.secretKey,
    );
    navUrl = widget.sandboxMode
        ? 'https://api.sandbox.paypal.com'
        : 'https://www.api.paypal.com';
    _initPayment();
  }

  Map<String, dynamic> _getOrderParams() {
    return {
      "intent": "sale",
      "payer": {"payment_method": "paypal"},
      "transactions": widget.transactions,
      "note_to_payer": widget.note,
      "redirect_urls": {
        "return_url": widget.returnURL,
        "cancel_url": widget.cancelURL,
      },
    };
  }

  Future<void> _initPayment() async {
    setState(() => isLoading = true);
    try {
      final tokenData = await _services.getAccessToken();
      if (tokenData['token'] == null) {
        widget.onError(tokenData['message']);
        setState(() {
          isLoading = false;
          loadingError = true;
        });
        return;
      }

      accessToken = tokenData['token'];
      final res =
          await _services.createPaypalPayment(_getOrderParams(), accessToken);

      if (res['approvalUrl'] != null) {
        checkoutUrl = res['approvalUrl'].toString();
        executeUrl = res['executeUrl'].toString();

        _controller = WebViewController()
          ..setJavaScriptMode(JavaScriptMode.unrestricted)
          ..setNavigationDelegate(
            NavigationDelegate(
              onNavigationRequest: (request) {
                if (request.url.contains(widget.returnURL)) {
                  widget.onSuccess({'paymentUrl': request.url});
                  Navigator.pop(context);
                  return NavigationDecision.prevent;
                } else if (request.url.contains(widget.cancelURL)) {
                  widget.onCancel();
                  Navigator.pop(context);
                  return NavigationDecision.prevent;
                }
                return NavigationDecision.navigate;
              },
              onPageStarted: (_) => setState(() => pageLoading = true),
              onPageFinished: (_) => setState(() => pageLoading = false),
            ),
          )
          ..loadRequest(Uri.parse(checkoutUrl));

        setState(() {
          isLoading = false;
          loadingError = false;
        });
      } else {
        widget.onError(res);
        setState(() {
          isLoading = false;
          loadingError = true;
        });
      }
    } catch (e) {
      widget.onError(e);
      setState(() {
        isLoading = false;
        loadingError = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: isLoading
          ? const Center(child: SpinKitFadingCube(color: Color(0xFFEB920D)))
          : loadingError
              ? Center(
                  child: NetworkError(
                    loadData: _initPayment,
                    message: "Something went wrong.",
                  ),
                )
              : WebViewWidget(controller: _controller),
    );
  }
}
