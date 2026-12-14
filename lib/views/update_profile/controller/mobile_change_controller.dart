import 'dart:async';

import 'package:carbo/base/utils/basic_import.dart';
import 'package:flutter/widgets.dart';

import '../../../base/api/endpoint/api_endpoint.dart';
import '../../../base/api/method/request_process.dart';
import '../../../base/api/model/common_success_model.dart';
import '../../../base/utils/local_storage.dart';
import '../../dashboard/controller/dashboard_controller.dart';
import 'update_profile_controller.dart';

/// Two-step mobile change: send OTP to the new number → verify → saved.
///
/// The mobile is the login identity, so the server only changes it after
/// the code sent to the NEW number is verified. No UI calls here: methods
/// return `bool` and the sheet decides what to show.
class MobileChangeController extends GetxController {
  static const int resendSeconds = 60;

  final mobileController = TextEditingController();

  /// 0 = enter number, 1 = enter code.
  final step = 0.obs;
  final otp = ''.obs;
  final mobileCode = '966'.obs;

  /// Resend wait after a code was sent.
  final secondsLeft = 0.obs;

  /// Server rate-limit wait (HTTP 429 `retry_after`).
  final throttleLeft = 0.obs;
  final mobileText = ''.obs;

  final isSending = false.obs;
  final isVerifying = false.obs;

  Timer? _timer;

  static final _saudiMobile = RegExp(r'^5\d{8}$');

  /// Digits only, leading zero dropped (05xxxxxxxx → 5xxxxxxxx).
  String get normalizedMobile => mobileText.value
      .replaceAll(RegExp(r'\D'), '')
      .replaceFirst(RegExp(r'^0+'), '');

  bool get isMobileValid {
    final m = normalizedMobile;
    if (mobileCode.value == '966') return _saudiMobile.hasMatch(m);
    return m.length >= 6 && m.length <= 15;
  }

  bool get isOtpComplete => otp.value.length == 6;

  String get displayNumber => '+${mobileCode.value} $normalizedMobile';

  @override
  void onInit() {
    super.onInit();
    mobileController.addListener(
      () => mobileText.value = mobileController.text,
    );
  }

  /// Called every time the sheet opens. A server rate-limit wait
  /// survives closing/reopening the sheet.
  void reset({required String countryCode}) {
    _resendUntil = null;
    step.value = 0;
    otp.value = '';
    mobileController.clear();
    mobileCode.value = countryCode.isNotEmpty ? countryCode : '966';
    _tick();
  }

  void backToNumber() {
    _resendUntil = null;
    otp.value = '';
    step.value = 0;
    _tick();
  }

  /// Seconds until sending is allowed again (server limit or resend wait).
  int get sendWaitSeconds => step.value == 0
      ? throttleLeft.value
      : (secondsLeft.value > throttleLeft.value
            ? secondsLeft.value
            : throttleLeft.value);

  /// m:ss for the button label.
  static String formatWait(int s) =>
      '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';

  Future<bool> sendOtp() async {
    if (!isMobileValid || isSending.value || sendWaitSeconds > 0) return false;

    final res = await RequestProcess().request<CommonSuccessModel>(
      fromJson: CommonSuccessModel.fromJson,
      apiEndpoint: ApiEndpoint.mobileChangeSendOtp,
      isLoading: isSending,
      method: HttpMethod.POST,
      body: {'mobile_code': mobileCode.value, 'mobile': normalizedMobile},
      onSuccess: (_) {},
      onHttpError: (status, body) {
        if (status != 429) return;
        final data = body['data'];
        final retry = data is Map
            ? int.tryParse('${data['retry_after']}')
            : null;
        _throttledUntil = DateTime.now().add(Duration(seconds: retry ?? 60));
        _tick();
      },
    );
    if (isClosed || res == null) return false;

    otp.value = '';
    step.value = 1;
    _resendUntil = DateTime.now().add(const Duration(seconds: resendSeconds));
    _tick();
    return true;
  }

  /// Returns true when the number was changed on the server.
  Future<bool> verify() async {
    if (!isOtpComplete || isVerifying.value) return false;

    final res = await RequestProcess().request<CommonSuccessModel>(
      fromJson: CommonSuccessModel.fromJson,
      apiEndpoint: ApiEndpoint.mobileChangeVerify,
      isLoading: isVerifying,
      method: HttpMethod.POST,
      body: {
        'mobile_code': mobileCode.value,
        'mobile': normalizedMobile,
        'otp_code': otp.value,
      },
      onSuccess: (_) {},
    );
    if (isClosed || res == null) return false;

    _resendUntil = null;
    _tick();
    _applyToProfile();
    return true;
  }

  /// Reflect the new number in the profile screen + saved storage.
  void _applyToProfile() {
    LocalStorage.save(number: normalizedMobile);
    if (Get.isRegistered<UpdateProfileController>()) {
      final p = Get.find<UpdateProfileController>();
      p.mobileController.text = normalizedMobile;
      p.mobileCode.value = mobileCode.value;
      p.userMobile.value = normalizedMobile;
    }
    if (Get.isRegistered<DashboardController>()) {
      Get.find<DashboardController>().getDashboardInfo();
    }
  }

  DateTime? _resendUntil;
  DateTime? _throttledUntil;

  int _left(DateTime? until) {
    if (until == null) return 0;
    final s = until.difference(DateTime.now()).inMilliseconds;
    return s <= 0 ? 0 : (s / 1000).ceil();
  }

  /// Recompute both countdowns; keep a 1s ticker only while one is running.
  void _tick() {
    secondsLeft.value = _left(_resendUntil);
    throttleLeft.value = _left(_throttledUntil);
    final running = secondsLeft.value > 0 || throttleLeft.value > 0;
    if (running && (_timer == null || !_timer!.isActive)) {
      _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    } else if (!running) {
      _timer?.cancel();
      _timer = null;
    }
  }

  @override
  void onClose() {
    _timer?.cancel();
    mobileController.dispose();
    super.onClose();
  }
}
