import 'package:flutter/foundation.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import '../config/app_config.dart';

class PaymentService {
  Razorpay? _razorpay;
  void Function(String paymentId)? _onSuccess;
  void Function(String errorMessage)? _onFailure;

  void init({
    required void Function(String paymentId) onSuccess,
    required void Function(String errorMessage) onFailure,
  }) {
    _onSuccess = onSuccess;
    _onFailure = onFailure;

    if (!kIsWeb && !AppConfig.demoMode) {
      _razorpay = Razorpay();
      _razorpay!.on(Razorpay.EVENT_PAYMENT_SUCCESS, (PaymentSuccessResponse r) {
        _onSuccess?.call(r.paymentId ?? 'rzp_paid');
      });
      _razorpay!.on(Razorpay.EVENT_PAYMENT_ERROR, (PaymentFailureResponse r) {
        _onFailure?.call(r.message ?? 'Payment cancelled or failed');
      });
    }
  }

  void startRecharge({
    required double amountInr,
    required String userName,
    required String userEmail,
  }) {
    if (AppConfig.demoMode || kIsWeb) {
      _onSuccess?.call('demo_pay_${DateTime.now().millisecondsSinceEpoch}');
      return;
    }
    final options = {
      'key': AppConfig.razorpayKeyId,
      'amount': (amountInr * 100).round(),
      'name': AppConfig.appName,
      'description': 'Wallet Recharge ₹${amountInr.toStringAsFixed(0)}',
      'prefill': {'name': userName, 'email': userEmail},
      'theme': {'color': '#F4B400'},
    };
    try {
      _razorpay?.open(options);
    } catch (e) {
      _onFailure?.call(e.toString());
    }
  }

  void dispose() {
    _razorpay?.clear();
  }
}
