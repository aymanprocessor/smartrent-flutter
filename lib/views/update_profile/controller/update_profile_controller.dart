import 'package:flutter/material.dart' show DateUtils;
import 'dart:io';
import 'package:carbo/base/utils/basic_import.dart';
import 'package:flutter/cupertino.dart';
import 'package:image_picker/image_picker.dart';
import '../../../base/api/endpoint/api_endpoint.dart';
import '../../../base/api/method/request_process.dart';
import '../../../base/api/model/common_success_model.dart';
import '../../../base/utils/local_storage.dart';
import '../../auth/register/controller/register_controller.dart';
import '../../dashboard/controller/dashboard_controller.dart';
import '../model/profile_info_model.dart';

class UpdateProfileController extends GetxController {
  final regController = Get.put(RegisterController());
  final firstNameController = TextEditingController();
  final fatherNameController = TextEditingController();
  final grandfatherNameController = TextEditingController();
  final lastNameController = TextEditingController();

  List<TextEditingController> get _nameControllers => [
    firstNameController,
    fatherNameController,
    grandfatherNameController,
    lastNameController,
  ];

  /// Four-part name joined in order, skipping empty parts.
  String get fullName => _nameControllers
      .map((c) => c.text.trim())
      .where((s) => s.isNotEmpty)
      .join(' ');
  final mobileController = TextEditingController();
  final emailController = TextEditingController();
  final nationalIdController = TextEditingController();
  final districtController = TextEditingController();
  final cityController = TextEditingController();

  /// Required. Picker limits it to 18+ (minimum driving age in KSA).
  final birthDate = Rxn<DateTime>();

  /// Optional.
  final licenseExpiryDate = Rxn<DateTime>();

  static final _idRegex = RegExp(r'^[12]\d{9}$');
  static final _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  /// Returns a [Strings] key describing the first problem, or null if valid.
  String? validateForm() {
    if (_nameControllers.any((c) => c.text.trim().isEmpty)) {
      return Strings.fourPartNameRequired;
    }
    if (birthDate.value == null) return Strings.birthDateRequired;
    final id = nationalIdController.text.trim();
    if (id.isEmpty) return Strings.nationalIdNumberRequired;
    if (!_idRegex.hasMatch(id)) return Strings.invalidNationalId;
    if (licenseExpiryDate.value == null) return Strings.licenseExpiryRequired;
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
  final stateController = TextEditingController();
  final zipCodeController = TextEditingController();
  final addressController = TextEditingController();

  final formKey = GlobalKey<FormState>();
  RxBool isFormValid = false.obs;
  RxString displayName = ''.obs;
  List<Country> countryList = [];

  RxString countrySelectMethod = ''.obs;
  RxString userEmail = ''.obs;

  /// Saved mobile (shown in the header; not the live text field).
  final userMobile = ''.obs;
  RxString userCountry = Strings.locationNotAbleAble.obs;
  RxString userCity = ''.obs;
  RxString mobileCode = ''.obs;
  RxBool isAvailableUserImage = false.obs;
  RxString userImage = ''.obs;

  // Image paths for upload
  RxString imagePath = ''.obs;
  RxBool isImagePathSet = false.obs;

  @override
  void onInit() {
    super.onInit();
    for (final c in _validatedControllers) {
      c.addListener(_updateFormValidity);
    }
    getProfileInfo();
  }

  /// Every text field that affects [validateForm].
  List<TextEditingController> get _validatedControllers => [
    ..._nameControllers,
    mobileController,
    nationalIdController,
    emailController,
  ];

  /// First validation problem (Strings key), null when the form is valid.
  /// Drives the disabled state + hint under the update button.
  final formError = RxnString();

  /// Called by the UI after a date is picked.
  void onDateChanged() => _updateFormValidity();

  void _updateFormValidity() {
    formError.value = validateForm();
    isFormValid.value = formError.value == null;
    displayName.value = fullName;
  }

  // Get Profile Info
  final _isLoading = false.obs;

  bool get isLoading => _isLoading.value;

  late ProfileInfoModel _profileInfoModel;

  ProfileInfoModel get profileInfoModel => _profileInfoModel;

  Future<ProfileInfoModel?> getProfileInfo() async {
    final res = await _getProfileInfo();
    // The profile API no longer includes countries → load them separately.
    if (countryList.isEmpty && !isClosed) await _loadCountries();
    return res;
  }

  /// English name / title → display title (Arabic when app is Arabic).
  String _countryTitle(String v) {
    for (final c in countryList) {
      if (c.name == v || c.nameAr == v) return c.title;
    }
    return v;
  }

  /// Display title → English name to store on the server.
  String _countryName(String v) {
    for (final c in countryList) {
      if (c.title == v || c.name == v || c.nameAr == v) return c.name;
    }
    return v;
  }

  Future<void> _loadCountries() async {
    await RequestProcess().request<List<Country>>(
      fromJson: (json) => ((json['data']?['countries'] as List?) ?? const [])
          .whereType<Map>()
          .map(
            (e) => Country(
              id: int.tryParse('${e['id']}') ?? 0,
              name: '${e['name'] ?? ''}',
              mobileCode: '${e['mobile_code'] ?? ''}',
              // /settings/countries returns only id, name, mobile_code.
              currencyName: '${e['currency_name'] ?? ''}',
              currencyCode: '${e['currency_code'] ?? ''}',
              currencySymbol: '${e['currency_symbol'] ?? ''}',
              nameAr: '${e['name_ar'] ?? ''}',
            ),
          )
          .toList(),
      apiEndpoint: ApiEndpoint.getAllCountry,
      isLoading: _isLoading,
      showErrorMessage: false,
      onSuccess: (list) {
        if (list == null || isClosed) return;
        countryList
          ..clear()
          ..addAll(list);
        // Stored value is the English name; the dropdown shows/sets titles.
        countrySelectMethod.value = _countryTitle(countrySelectMethod.value);
        update();
      },
    );
  }

  Future<ProfileInfoModel?> _getProfileInfo() async {
    try {
      return await RequestProcess().request<ProfileInfoModel>(
        fromJson: ProfileInfoModel.fromJson,
        apiEndpoint: ApiEndpoint.profileInfo,
        isLoading: _isLoading,
        onSuccess: (value) {
          if (value == null) {
            return;
          }
          _profileInfoModel = value;
          _setProfileData();
        },
        onError: (error) {
          // Error handled by RequestProcess
        },
      );
    } catch (e) {
      return null;
    }
  }

  void _setProfileData() {
    var userInfo = _profileInfoModel.data.userInfo;
    var imagePaths = _profileInfoModel.data.imagePaths;

    firstNameController.text = userInfo.firstname;
    fatherNameController.text = userInfo.fatherName;
    grandfatherNameController.text = userInfo.grandfatherName;
    lastNameController.text = userInfo.lastname;
    emailController.text = userInfo.email;
    nationalIdController.text = userInfo.nationalIdNumber;
    districtController.text = userInfo.district;
    birthDate.value = DateTime.tryParse(userInfo.birthDate);
    licenseExpiryDate.value = DateTime.tryParse(userInfo.licenseExpiryDate);
    zipCodeController.text = userInfo.postalCode;
    addressController.text = userInfo.address;
    cityController.text = userInfo.city;
    mobileController.text = userInfo.mobile ?? '';
    stateController.text = userInfo.state;
    countrySelectMethod.value = _countryTitle(userInfo.country);
    userCity.value = userInfo.city;
    mobileCode.value = userInfo.mobileCode ?? '';
    userEmail.value = userInfo.email;
    userMobile.value = userInfo.mobile ?? '';
    _updateFormValidity();

    LocalStorage.save(email: userInfo.email);
    if (userInfo.image != null && userInfo.image != '') {
      userImage.value =
          "${imagePaths.baseUrl}/${imagePaths.pathLocation}/${userInfo.image}";

      isAvailableUserImage.value = true;
    } else {
      userImage.value = "${imagePaths.baseUrl}/${imagePaths.defaultImage}";
    }

    countryList.clear();
    _profileInfoModel.data.countries?.forEach((element) {
      countryList.add(
        Country(
          id: element.id,
          name: element.name,
          mobileCode: element.mobileCode,
          currencyName: element.currencyName,
          currencyCode: element.currencyCode,
          currencySymbol: element.currencySymbol,
        ),
      );
    });
  }

  // Profile Update

  final _isUpdateLoading = false.obs;

  bool get isUpdateLoading => _isUpdateLoading.value;

  late CommonSuccessModel _commonSuccessModel;

  CommonSuccessModel get commonSuccessModel => _commonSuccessModel;

  Future<CommonSuccessModel?> updateProfile() async {
    Map<String, dynamic> inputBody = {
      'firstname': firstNameController.text.trim(),
      'father_name': fatherNameController.text.trim(),
      'grandfather_name': grandfatherNameController.text.trim(),
      'lastname': lastNameController.text.trim(),
      'birth_date': birthDate.value != null ? _ymd(birthDate.value!) : '',
      'national_id_number': nationalIdController.text.trim(),
      'license_expiry_date': licenseExpiryDate.value != null
          ? _ymd(licenseExpiryDate.value!)
          : '',
      'email': emailController.text.trim(),
      'district': districtController.text.trim(),
      'city': cityController.text,
      'state': stateController.text,
      'zip_code': zipCodeController.text,
      'address': addressController.text,
      'country': _countryName(countrySelectMethod.value),
    };

    // Prepare file fields and paths
    List<String> fieldList = [];
    List<String> pathList = [];

    if (isImagePathSet.value) {
      fieldList.add('image');
      pathList.add(imagePath.value);
    }

    return RequestProcess().request<CommonSuccessModel>(
      fromJson: CommonSuccessModel.fromJson,
      apiEndpoint: ApiEndpoint.updateProfile,
      isLoading: _isUpdateLoading,
      method: HttpMethod.POST,
      fieldList: fieldList.isNotEmpty ? fieldList : null,
      pathList: pathList.isNotEmpty ? pathList : null,
      body: inputBody,
      showSuccessMessage: true,
      onSuccess: (value) {
        if (value == null) return;
        _commonSuccessModel = value;
        LocalStorage.save(number: mobileController.text);
        if (Get.isRegistered<DashboardController>()) {
          Get.find<DashboardController>().getDashboardInfo();
        }
        getProfileInfo();
      },
    );
  }

  // Profile Image Picker
  final ImagePicker _picker = ImagePicker();

  Future<void> pickProfileImage(ImageSource source) async {
    final XFile? image = await _picker.pickImage(
      source: source,
      imageQuality: 60,
      maxWidth: 1024,
      maxHeight: 1024,
    );

    if (image != null) {
      final file = File(image.path);
      final fileSize = await file.length();

      if (fileSize > 5 * 1024 * 1024) {
        CustomSnackBar.error('File size must be less than 5MB');
        return;
      }

      imagePath.value = image.path;
      isImagePathSet.value = true;
    }
  }

  void removeProfileImage() {
    imagePath.value = '';
    isImagePathSet.value = false;
  }

  @override
  void onClose() {
    // Remove listeners and dispose controllers to avoid callbacks after dispose
    for (final c in _validatedControllers) {
      try {
        c.removeListener(_updateFormValidity);
      } catch (_) {}
    }

    for (final c in _nameControllers) {
      c.dispose();
    }
    mobileController.dispose();
    emailController.dispose();
    nationalIdController.dispose();
    districtController.dispose();
    cityController.dispose();
    stateController.dispose();
    zipCodeController.dispose();
    addressController.dispose();

    super.onClose();
  }

  // Set Image - Legacy support
  File? pickedFile;
  ImagePicker imagePicker = ImagePicker();

  void setImagePath(String path) {
    imagePath.value = path;
    isImagePathSet.value = true;
  }

  // Legacy image picker function - use pickProfileImage instead
  Future pickImage(imageSource) async {
    await pickProfileImage(imageSource);
  }
}
