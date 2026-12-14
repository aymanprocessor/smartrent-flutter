import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pin_code_fields/pin_code_fields.dart';

import '../../../base/localization/dynamic_language_shim.dart';
import '../../../base/utils/basic_import.dart';
import '../controller/mobile_change_controller.dart';

/// Opens the two-step mobile change sheet.
/// Returns true when the number was changed and verified.
Future<bool> showMobileChangeSheet(
  BuildContext context, {
  required String currentCountryCode,
}) async {
  final ctrl = Get.find<MobileChangeController>()
    ..reset(countryCode: currentCountryCode);
  final changed = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _MobileChangeSheet(controller: ctrl),
  );
  return changed ?? false;
}

class _MobileChangeSheet extends StatelessWidget {
  const _MobileChangeSheet({required this.controller});

  final MobileChangeController controller;

  static const _ink = Color(0xFF0F172A);
  static const _muted = Color(0xFF64748B);
  static const _line = Color(0xFFE2E8F0);
  static const _field = Color(0xFFF8FAFC);

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: EdgeInsets.fromLTRB(
          20,
          10,
          20,
          16 + MediaQuery.of(context).padding.bottom,
        ),
        child: Obx(
          () => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: _line,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              _header(),
              const SizedBox(height: 20),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: controller.step.value == 0
                    ? _numberStep(context)
                    : _codeStep(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header() {
    final primary = CustomColor.primary;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: primary.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            controller.step.value == 0
                ? Icons.phone_iphone_rounded
                : Icons.sms_outlined,
            color: primary,
            size: 22,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                DynamicLanguage.key(Strings.changeMobileTitle),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: _ink,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                DynamicLanguage.key(Strings.changeMobileDesc),
                style: const TextStyle(
                  fontSize: 12.5,
                  height: 1.4,
                  color: _muted,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ── Step 1: new number ─────────────────────────────────────────────
  Widget _numberStep(BuildContext context) {
    final sendWait = controller.sendWaitSeconds;
    final sendLabel = DynamicLanguage.key(Strings.sendOtp);
    return Column(
      key: const ValueKey('number'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          DynamicLanguage.key(Strings.newMobileNumber),
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Color(0xFF334155),
          ),
        ),
        const SizedBox(height: 6),
        // Number is always LTR: [+966][5X XXX XXXX]
        Directionality(
          textDirection: TextDirection.ltr,
          child: Row(
            children: [
              Container(
                height: 50,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _line),
                ),
                child: Text(
                  '+${controller.mobileCode.value}',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: _ink,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: controller.mobileController,
                  autofocus: true,
                  keyboardType: TextInputType.phone,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(10),
                  ],
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.6,
                    color: _ink,
                  ),
                  decoration: InputDecoration(
                    hintText: '5XXXXXXXX',
                    hintStyle: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                      color: Color(0xFFA0AEC0),
                    ),
                    filled: true,
                    fillColor: _field,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 14,
                    ),
                    border: _border(_line),
                    enabledBorder: _border(_line),
                    focusedBorder: _border(CustomColor.primary, 1.5),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (controller.mobileCode.value == '966') ...[
          const SizedBox(height: 6),
          Text(
            DynamicLanguage.key(Strings.saudiMobileHint),
            style: const TextStyle(fontSize: 11.5, color: _muted),
          ),
        ],
        const SizedBox(height: 20),
        // Reactive values are read in _numberStep (inside Obx's build).
        // A Builder here would build later, outside Obx tracking.
        _primaryButton(
          label: sendWait > 0
              ? '$sendLabel (${MobileChangeController.formatWait(sendWait)})'
              : sendLabel,
          icon: sendWait > 0 ? Icons.schedule_rounded : null,
          enabled: controller.isMobileValid && sendWait == 0,
          loading: controller.isSending.value,
          onPressed: controller.sendOtp,
        ),
      ],
    );
  }

  // ── Step 2: code ───────────────────────────────────────────────────
  Widget _codeStep(BuildContext context) {
    final primary = CustomColor.primary;
    final secs = controller.sendWaitSeconds;
    return Column(
      key: const ValueKey('code'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          DynamicLanguage.key(Strings.enterCodeSentTo),
          style: const TextStyle(fontSize: 13, color: _muted),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Text(
              controller.displayNumber,
              textDirection: TextDirection.ltr,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: _ink,
              ),
            ),
            const Spacer(),
            TextButton(
              onPressed: controller.isVerifying.value
                  ? null
                  : controller.backToNumber,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                minimumSize: const Size(0, 32),
              ),
              child: Text(
                DynamicLanguage.key(Strings.editNumber),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: primary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Directionality(
          textDirection: TextDirection.ltr,
          child: PinCodeTextField(
            appContext: context,
            length: 6,
            autoFocus: true,
            keyboardType: TextInputType.number,
            animationType: AnimationType.fade,
            enableActiveFill: true,
            cursorColor: primary,
            textStyle: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: _ink,
            ),
            pinTheme: PinTheme(
              shape: PinCodeFieldShape.box,
              borderRadius: BorderRadius.circular(12),
              fieldHeight: 52,
              fieldWidth: 46,
              borderWidth: 1,
              activeBorderWidth: 1.5,
              selectedBorderWidth: 1.5,
              inactiveColor: _line,
              inactiveFillColor: _field,
              selectedColor: primary,
              selectedFillColor: Colors.white,
              activeColor: primary.withValues(alpha: 0.5),
              activeFillColor: Colors.white,
            ),
            onChanged: (v) => controller.otp.value = v,
            onCompleted: (_) => _verify(context),
          ),
        ),
        const SizedBox(height: 4),
        Center(
          child: secs > 0
              ? Text(
                  '${DynamicLanguage.key(Strings.resendCodeIn)} ${MobileChangeController.formatWait(secs)}',
                  style: const TextStyle(fontSize: 12.5, color: _muted),
                )
              : TextButton(
                  onPressed: controller.isSending.value
                      ? null
                      : controller.sendOtp,
                  child: Text(
                    DynamicLanguage.key(Strings.resendOtp),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: primary,
                    ),
                  ),
                ),
        ),
        const SizedBox(height: 14),
        _primaryButton(
          label: DynamicLanguage.key(Strings.confirm),
          enabled: controller.isOtpComplete,
          loading: controller.isVerifying.value,
          onPressed: () => _verify(context),
        ),
      ],
    );
  }

  Future<void> _verify(BuildContext context) async {
    final ok = await controller.verify();
    if (ok && context.mounted) Navigator.pop(context, true);
  }

  OutlineInputBorder _border(Color c, [double w = 1]) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide(color: c, width: w),
  );

  Widget _primaryButton({
    required String label,
    IconData? icon,
    required bool enabled,
    required bool loading,
    required Future<Object?> Function() onPressed,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: CustomColor.primary,
          foregroundColor: Colors.white,
          disabledBackgroundColor: const Color(0xFFE2E8F0),
          disabledForegroundColor: const Color(0xFF94A3B8),
          side: BorderSide.none, // global theme adds a primary border
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        onPressed: enabled && !loading ? onPressed : null,
        child: loading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2.2,
                ),
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 18),
                    const SizedBox(width: 6),
                  ],
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
