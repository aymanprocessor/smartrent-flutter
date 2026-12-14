import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../base/api/model/next_action_response.dart';
import '../../../base/api/services/profile_kyc_service.dart';
import '../../../languages/strings.dart';

/// Result of [ProfileCompletionController.submitProfile].
/// Exactly one of [data] / [error] is set. [errorIsKey] tells the UI whether
/// [error] is a `Strings.*` key (translate it) or a server message (show as-is).
class ProfileCompletionResult {
  final ProfileCompleteData? data;
  final String? error;
  final bool errorIsKey;
  final String message;

  const ProfileCompletionResult._(
      this.data, this.error, this.errorIsKey, this.message);

  factory ProfileCompletionResult.ok(ProfileCompleteData d, String msg) =>
      ProfileCompletionResult._(d, null, false, msg);
  factory ProfileCompletionResult.key(String k) =>
      ProfileCompletionResult._(null, k, true, '');
  factory ProfileCompletionResult.server(String m) =>
      ProfileCompletionResult._(null, m, false, '');
}

class ProfileCompletionController extends GetxController {
  final formKey = GlobalKey<FormState>();

  final firstnameController = TextEditingController();
  final fatherNameController = TextEditingController();
  final grandfatherNameController = TextEditingController();
  final lastnameController = TextEditingController();
  final emailController = TextEditingController();
  final nationalIdController = TextEditingController();
  final cityController = TextEditingController();
  final districtController = TextEditingController();
  final addressController = TextEditingController();

  final birthDate = Rxn<DateTime>();
  final licenseExpiryDate = Rxn<DateTime>();

  final RxBool isLoading = false.obs;

  /// True when every required field is filled and valid; drives the button.
  final RxBool canSubmit = false.obs;

  void _recheck() => canSubmit.value = validateForm() == null;

  @override
  void onInit() {
    super.onInit();
    for (final c in [
      ..._nameControllers,
      nationalIdController,
      emailController,
    ]) {
      c.addListener(_recheck);
    }
    ever(birthDate, (_) => _recheck());
    ever(licenseExpiryDate, (_) => _recheck());
  }

  static final _idRegex = RegExp(r'^[12]\d{9}$');
  static final _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  List<TextEditingController> get _nameControllers => [
        firstnameController,
        fatherNameController,
        grandfatherNameController,
        lastnameController,
      ];

  /// Returns a [Strings] key for the first problem, or null if valid.
  String? validateForm() {
    if (_nameControllers.any((c) => c.text.trim().length < 2)) {
      return Strings.fourPartNameRequired;
    }
    if (birthDate.value == null) return Strings.birthDateRequired;
    final id = nationalIdController.text.trim();
    if (id.isEmpty) return Strings.nationalIdNumberRequired;
    if (!_idRegex.hasMatch(id)) return Strings.invalidNationalId;
    if (licenseExpiryDate.value == null) return Strings.licenseExpiryRequired;
    // Must be strictly in the future (tomorrow or later).
    if (!licenseExpiryDate.value!
        .isAfter(DateUtils.dateOnly(DateTime.now()))) {
      return Strings.licenseExpiryMustBeFuture;
    }
    final email = emailController.text.trim();
    if (email.isNotEmpty && !_emailRegex.hasMatch(email)) {
      return Strings.invalidEmail;
    }
    return null;
  }

  static String _ymd(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<ProfileCompletionResult> submitProfile() async {
    final invalid = validateForm();
    if (invalid != null) return ProfileCompletionResult.key(invalid);
    if (isLoading.value) return ProfileCompletionResult.key(Strings.pleaseWait);

    isLoading.value = true;
    try {
      final response = await ProfileKycService.completeProfile(
        firstname: firstnameController.text.trim(),
        fatherName: fatherNameController.text.trim(),
        grandfatherName: grandfatherNameController.text.trim(),
        lastname: lastnameController.text.trim(),
        birthDate: _ymd(birthDate.value!),
        nationalIdNumber: nationalIdController.text.trim(),
        licenseExpiryDate: _ymd(licenseExpiryDate.value!),
        city: cityController.text.trim(),
        district: districtController.text.trim(),
        address: addressController.text.trim(),
        email: emailController.text.trim(),
      );
      if (isClosed) return ProfileCompletionResult.key(Strings.serverError);

      if (response != null && response.success && response.data != null) {
        return ProfileCompletionResult.ok(response.data!, response.message);
      }
      final msg = ProfileKycService.lastError.isNotEmpty
          ? ProfileKycService.lastError
          : (response?.message ?? '');
      return msg.isNotEmpty
          ? ProfileCompletionResult.server(msg)
          : ProfileCompletionResult.key(Strings.serverError);
    } catch (_) {
      return ProfileCompletionResult.key(Strings.serverError);
    } finally {
      if (!isClosed) isLoading.value = false;
    }
  }

  @override
  void onClose() {
    for (final c in [
      ..._nameControllers,
      emailController,
      nationalIdController,
      cityController,
      districtController,
      addressController,
    ]) {
      c.dispose();
    }
    super.onClose();
  }
}
