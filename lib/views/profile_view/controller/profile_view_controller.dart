import 'package:carbo/base/utils/basic_import.dart';
import '../../../base/localization/i18n_service.dart';

import '../../../base/api/endpoint/api_endpoint.dart';
import '../../../base/api/method/request_process.dart';
import '../../update_profile/model/profile_info_model.dart';

/// Read-only profile. Editing happens in UpdateProfileScreen.
class ProfileViewController extends GetxController {
  final isLoading = false.obs;
  final user = Rxn<UserInfo>();
  final imageUrl = ''.obs;

  /// English name → Arabic name, from /settings/countries (display only).
  final _countryAr = <String, String>{};

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    if (_countryAr.isEmpty) _loadCountryNames();
    await RequestProcess().request<ProfileInfoModel>(
      fromJson: ProfileInfoModel.fromJson,
      apiEndpoint: ApiEndpoint.profileInfo,
      isLoading: isLoading,
      onSuccess: (value) {
        if (value == null || isClosed) return;
        final info = value.data.userInfo;
        final paths = value.data.imagePaths;
        user.value = info;
        imageUrl.value = (info.image != null && info.image!.isNotEmpty)
            ? '${paths.baseUrl}/${paths.pathLocation}/${info.image}'
            : '${paths.baseUrl}/${paths.defaultImage}';
      },
    );
  }

  Future<void> _loadCountryNames() async {
    await RequestProcess().request<Map<String, String>>(
      fromJson: (json) => {
        for (final e
            in ((json['data']?['countries'] as List?) ?? const [])
                .whereType<Map>())
          '${e['name']}': '${e['name_ar'] ?? ''}',
      },
      apiEndpoint: ApiEndpoint.getAllCountry,
      isLoading: false.obs,
      showErrorMessage: false,
      onSuccess: (map) {
        if (map == null || isClosed) return;
        _countryAr.addAll(map);
        user.refresh(); // re-render with the Arabic name
      },
    );
  }

  // ── Derived, display-ready values ──────────────────────────────────

  String get country {
    final c = user.value?.country.trim() ?? '';
    if (I18n.currentLocale.languageCode != 'ar') return c;
    final ar = _countryAr[c] ?? '';
    return ar.isNotEmpty ? ar : c;
  }

  String get fullName {
    final u = user.value;
    if (u == null) return '';
    return [
      u.firstname,
      u.fatherName,
      u.grandfatherName,
      u.lastname,
    ].map((s) => s.trim()).where((s) => s.isNotEmpty).join(' ');
  }

  String get phone {
    final u = user.value;
    final m = u?.mobile ?? '';
    if (m.isEmpty) return '';
    final c = u?.mobileCode ?? '';
    return c.isNotEmpty ? '+$c $m' : m;
  }

  /// Hides auto-generated placeholder emails from OTP sign-up.
  String get email {
    final e = user.value?.email.trim() ?? '';
    return e.endsWith('@app.local') ? '' : e;
  }

  DateTime? get birthDate => DateTime.tryParse(user.value?.birthDate ?? '');

  DateTime? get licenseExpiry =>
      DateTime.tryParse(user.value?.licenseExpiryDate ?? '');

  /// ID shown masked except the last 4 digits: ••••••1234
  String get maskedNationalId {
    final id = user.value?.nationalIdNumber.trim() ?? '';
    if (id.length <= 4) return id;
    return '${'•' * (id.length - 4)}${id.substring(id.length - 4)}';
  }
}
