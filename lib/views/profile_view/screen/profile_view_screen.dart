import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../../base/localization/dynamic_language_shim.dart';
import '../../../base/localization/i18n_service.dart';
import '../../../base/utils/basic_import.dart';
import '../../../base/widgets/app_cached_image.dart';
import '../../../routes/routes.dart';
import '../../auth/login/controller/login_controller.dart';
import '../../update_profile/widget/profile_loading_skeleton.dart';
import '../controller/profile_view_controller.dart';

part 'profile_view_mobile_screen.dart';
part 'profile_view_tablet_screen.dart';

// ── Design tokens ────────────────────────────────────────────────────
class _C {
  static const ink = Color(0xFF0F172A);
  static const body = Color(0xFF334155);
  static const muted = Color(0xFF64748B);
  static const faint = Color(0xFF94A3B8);
  static const line = Color(0xFFF1F5F9);
  static const border = Color(0xFFE2E8F0);
  static const bg = Color(0xFFF8FAFC);
  static const green = Color(0xFF16A34A);
  static const amber = Color(0xFFD97706);
  static const red = Color(0xFFDC2626);
}

class _S {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 20.0;
  static const xxl = 24.0;
}

class _R {
  static const field = 12.0;
  static const card = 18.0;
  static const hero = 24.0;
}

class ProfileViewScreen extends GetView<ProfileViewController> {
  const ProfileViewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ResponsiveLayout(
      mobile: ProfileViewMobileScreen(),
      tablet: ProfileViewTabletScreen(),
    );
  }
}
