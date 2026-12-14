import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../../base/localization/dynamic_language_shim.dart';
import '../../../base/localization/i18n_service.dart';
import '../../../base/utils/basic_import.dart';
import '../../../base/utils/next_action_guard.dart';
import '../../update_profile/widget/app_date_wheel_sheet.dart';
import '../controller/profile_completion_controller.dart';

// ────────────────────────────────────────────────────────────────
// Design tokens (screen-local)
// ────────────────────────────────────────────────────────────────
class _C {
  static const Color surface = Color(0xFFF5F7FA);
  static const Color card = Colors.white;
  static const Color field = Color(0xFFF7F8FA);
  static const Color border = Color(0xFFE5E7EB);
  static const Color textPrimary = Color(0xFF111827);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textTertiary = Color(0xFF9CA3AF);
  static const Color headerEnd = Color(0xFF063A66);
}

class _S {
  static const double sm = 8;
  static const double md = 12;
  static const double base = 16;
  static const double lg = 20;
  static const double xl = 24;
}

class _R {
  static const double field = 14;
  static const double card = 20;
  static const double hero = 28;
}

class ProfileCompletionScreen extends StatelessWidget {
  const ProfileCompletionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ResponsiveLayout(
      mobile: ProfileCompletionMobileScreen(),
      tablet: ProfileCompletionMobileScreen(maxContentWidth: 640),
    );
  }
}

class ProfileCompletionMobileScreen
    extends GetView<ProfileCompletionController> {
  final double? maxContentWidth;
  const ProfileCompletionMobileScreen({super.key, this.maxContentWidth});

  @override
  Widget build(BuildContext context) {
    Widget body = Form(
      key: controller.formKey,
      child: ListView(
        physics: const ClampingScrollPhysics(),
        padding: const EdgeInsets.only(bottom: _S.xl),
        children: [
          _hero(context),
          const SizedBox(height: _S.lg),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: _S.base),
            child: Column(
              children: [
                _personalCard(context),
                const SizedBox(height: _S.base),
                _contactCard(),
                const SizedBox(height: _S.base),
                _idLicenseCard(context),
                const SizedBox(height: _S.base),
                _addressCard(),
              ],
            ),
          ),
        ],
      ),
    );
    if (maxContentWidth != null) {
      body = Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxContentWidth!),
          child: body,
        ),
      );
    }

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      // Mandatory onboarding: back can't skip it.
      child: PopScope(
        canPop: false,
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: Scaffold(
            backgroundColor: _C.surface,
            body: body,
            bottomNavigationBar: _submitBar(context),
          ),
        ),
      ),
    );
  }

  // ─────────────────────────── Header ───────────────────────────
  Widget _hero(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        _S.lg,
        MediaQuery.paddingOf(context).top + _S.xl,
        _S.lg,
        _S.xl + _S.sm,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [CustomColor.primary, _C.headerEnd],
        ),
        borderRadius: const BorderRadius.vertical(
          bottom: Radius.circular(_R.hero),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.16),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withOpacity(0.25)),
            ),
            child: const Icon(
              Icons.person_add_alt_1_rounded,
              color: Colors.white,
              size: 26,
            ),
          ),
          const SizedBox(height: _S.base),
          Text(
            DynamicLanguage.key(Strings.completeYourProfile),
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              height: 1.2,
            ),
          ),
          const SizedBox(height: _S.sm),
          Text(
            DynamicLanguage.key(Strings.pleaseCompleteYourProfile),
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withOpacity(0.82),
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────── Sections ─────────────────────────
  Widget _personalCard(BuildContext context) {
    final now = DateTime.now();
    return _card(
      icon: Icons.badge_outlined,
      title: Strings.personalInformation,
      subtitle: Strings.nameAsInId,
      children: [
        Row(
          children: [
            Expanded(
              child: _textField(
                controller: controller.firstnameController,
                label: Strings.firstName,
              ),
            ),
            const SizedBox(width: _S.md),
            Expanded(
              child: _textField(
                controller: controller.fatherNameController,
                label: Strings.fatherName,
              ),
            ),
          ],
        ),
        const SizedBox(height: _S.md),
        Row(
          children: [
            Expanded(
              child: _textField(
                controller: controller.grandfatherNameController,
                label: Strings.grandfatherName,
              ),
            ),
            const SizedBox(width: _S.md),
            Expanded(
              child: _textField(
                controller: controller.lastnameController,
                label: Strings.lastName,
              ),
            ),
          ],
        ),
        const SizedBox(height: _S.md),
        _dateField(
          context: context,
          label: Strings.birthDate,
          value: controller.birthDate,
          icon: Icons.cake_outlined,
          firstDate: DateTime(1920),
          lastDate: DateTime(now.year - 16, now.month, now.day),
          initialDate: DateTime(now.year - 25),
        ),
      ],
    );
  }

  Widget _idLicenseCard(BuildContext context) {
    final now = DateTime.now();
    return _card(
      icon: Icons.credit_card_rounded,
      title: Strings.idAndLicense,
      children: [
        _textField(
          controller: controller.nationalIdController,
          label: Strings.nationalIdNumber,
          hint: Strings.nationalIdNumberHint,
          icon: Icons.fingerprint_rounded,
          keyboardType: TextInputType.number,
          ltr: true,
          formatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(10),
          ],
        ),
        const SizedBox(height: _S.md),
        _dateField(
          context: context,
          label: Strings.licenseExpiryDate,
          value: controller.licenseExpiryDate,
          icon: Icons.event_available_outlined,
          // Future only: tomorrow onward.
          firstDate: DateUtils.dateOnly(now).add(const Duration(days: 1)),
          lastDate: DateTime(now.year + 15),
          initialDate: DateTime(now.year + 1, now.month, now.day),
        ),
      ],
    );
  }

  Widget _addressCard() {
    return _card(
      icon: Icons.location_on_outlined,
      title: Strings.addressInformation,
      children: [
        Row(
          children: [
            Expanded(
              child: _textField(
                controller: controller.cityController,
                label: Strings.City,
                icon: Icons.location_city_outlined,
                required: false,
              ),
            ),
            const SizedBox(width: _S.md),
            Expanded(
              child: _textField(
                controller: controller.districtController,
                label: Strings.district,
                required: false,
              ),
            ),
          ],
        ),
        const SizedBox(height: _S.md),
        _textField(
          controller: controller.addressController,
          label: Strings.Address,
          hint: Strings.addressHint,
          icon: Icons.home_outlined,
          required: false,
        ),
      ],
    );
  }

  Widget _contactCard() {
    return _card(
      icon: Icons.alternate_email_rounded,
      title: Strings.contactInformation,
      children: [
        _textField(
          controller: controller.emailController,
          label: Strings.email,
          icon: Icons.mail_outline_rounded,
          keyboardType: TextInputType.emailAddress,
          ltr: true,
          required: false,
        ),
      ],
    );
  }

  // ─────────────────────────── Building blocks ──────────────────
  Widget _card({
    required IconData icon,
    required String title,
    String? subtitle,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(_S.base),
      decoration: BoxDecoration(
        color: _C.card,
        borderRadius: BorderRadius.circular(_R.card),
        border: Border.all(color: _C.border.withOpacity(0.7)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: CustomColor.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: CustomColor.primary, size: 20),
              ),
              const SizedBox(width: _S.md),
              Expanded(
                child: Text(
                  DynamicLanguage.key(title),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: _C.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          if (subtitle != null) ...[
            const SizedBox(height: _S.sm),
            Text(
              DynamicLanguage.key(subtitle),
              style: const TextStyle(
                fontSize: 12.5,
                color: _C.textSecondary,
                height: 1.4,
              ),
            ),
          ],
          const SizedBox(height: _S.base),
          ...children,
        ],
      ),
    );
  }

  Widget _label(String key, {bool required = true}) => Padding(
    padding: const EdgeInsetsDirectional.only(start: 2, bottom: 6),
    child: Text.rich(
      TextSpan(
        text: DynamicLanguage.key(key),
        children: [
          if (required)
            const TextSpan(
              text: ' *',
              style: TextStyle(color: Color(0xFFDC2626)),
            )
          else
            TextSpan(
              text: '  (${DynamicLanguage.key(Strings.optional)})',
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w400,
                color: _C.textTertiary,
              ),
            ),
        ],
      ),
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: _C.textPrimary,
      ),
    ),
  );

  InputBorder _border(Color color, [double width = 1]) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(_R.field),
    borderSide: BorderSide(color: color, width: width),
  );

  Widget _textField({
    required TextEditingController controller,
    required String label,
    String? hint,
    IconData? icon,
    TextInputType? keyboardType,
    bool ltr = false,
    bool required = true,
    List<TextInputFormatter>? formatters,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label(label, required: required),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          inputFormatters: formatters,
          textDirection: ltr ? TextDirection.ltr : null,
          textInputAction: TextInputAction.next,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: _C.textPrimary,
          ),
          decoration: InputDecoration(
            hintText: hint != null
                ? DynamicLanguage.key(hint)
                : DynamicLanguage.key(label),
            hintStyle: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w400,
              color: _C.textTertiary,
            ),
            prefixIcon: icon == null
                ? null
                : Icon(icon, size: 20, color: _C.textSecondary),
            filled: true,
            fillColor: _C.field,
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: _S.md + 2,
              vertical: _S.base - 2,
            ),
            border: _border(_C.border),
            enabledBorder: _border(_C.border),
            focusedBorder: _border(CustomColor.primary, 1.6),
          ),
        ),
      ],
    );
  }

  Widget _dateField({
    required BuildContext context,
    required String label,
    required Rxn<DateTime> value,
    required IconData icon,
    required DateTime firstDate,
    required DateTime lastDate,
    required DateTime initialDate,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label(label),
        Obx(() {
          final v = value.value;
          final text = v == null
              ? DynamicLanguage.key(Strings.selectDate)
              : DateFormat.yMMMd(I18n.currentLocale.languageCode).format(v);
          return InkWell(
            borderRadius: BorderRadius.circular(_R.field),
            onTap: () async {
              FocusScope.of(context).unfocus();
              final picked = await showAppDateWheelSheet(
                context: context,
                title: DynamicLanguage.key(label),
                firstDate: firstDate,
                lastDate: lastDate,
                initialDate: v ?? initialDate,
                icon: icon,
              );
              if (picked != null) value.value = picked;
            },
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: _S.md + 2,
                vertical: _S.base - 2,
              ),
              decoration: BoxDecoration(
                color: _C.field,
                borderRadius: BorderRadius.circular(_R.field),
                border: Border.all(color: _C.border),
              ),
              child: Row(
                children: [
                  Icon(icon, size: 20, color: _C.textSecondary),
                  const SizedBox(width: _S.md),
                  Expanded(
                    child: Text(
                      text,
                      style: TextStyle(
                        fontSize: v == null ? 14 : 15,
                        fontWeight: v == null
                            ? FontWeight.w400
                            : FontWeight.w600,
                        color: v == null ? _C.textTertiary : _C.textPrimary,
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: _C.textSecondary,
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  // ─────────────────────────── Submit ───────────────────────────
  Widget _submitBar(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        _S.base,
        _S.md,
        _S.base,
        MediaQuery.paddingOf(context).bottom + _S.md,
      ),
      decoration: BoxDecoration(
        color: _C.card,
        border: Border(top: BorderSide(color: _C.border.withOpacity(0.7))),
      ),
      child: Obx(() {
        final loading = controller.isLoading.value;
        final ready = controller.canSubmit.value;
        return SizedBox(
          height: 54,
          child: ElevatedButton(
            onPressed: (loading || !ready) ? null : () => _submit(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: CustomColor.primary,
              disabledBackgroundColor: loading
                  ? CustomColor.primary.withOpacity(0.6)
                  : _C.border,
              disabledForegroundColor: _C.textTertiary,
              foregroundColor: Colors.white,
              elevation: 0,
              side: BorderSide.none,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: loading
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.4,
                      color: Colors.white,
                    ),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        DynamicLanguage.key(Strings.continuee),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: _S.sm),
                      const Icon(Icons.arrow_forward_rounded, size: 20),
                    ],
                  ),
          ),
        );
      }),
    );
  }

  Future<void> _submit(BuildContext context) async {
    FocusScope.of(context).unfocus();
    final result = await controller.submitProfile();
    if (result.data != null) {
      if (result.message.isNotEmpty) {
        CustomSnackBar.success(
          title: DynamicLanguage.key(Strings.completeYourProfile),
          message: result.message,
        );
      }
      await NextActionGuard.handleAfterProfileComplete(result.data!);
      return;
    }
    final err = result.error!;
    CustomSnackBar.error(result.errorIsKey ? DynamicLanguage.key(err) : err);
  }
}
