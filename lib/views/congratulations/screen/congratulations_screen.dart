import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../assets/assets.dart';
import '../../../base/localization/dynamic_language_shim.dart';
import '../../../base/localization/i18n_service.dart';
import '../../../base/utils/basic_import.dart';
import '../../../routes/routes.dart';
import '../controller/congratulations_controller.dart';

part 'congratulations_mobile_screen.dart';
part 'congratulations_tablet_screen.dart';

/// Shows the message in the app language: resolves translation keys, and
/// replaces an English success message with the Arabic one when the app is Arabic.
String _localizedDetails(String details, bool isSuccess) {
  if (details.startsWith('appL')) return DynamicLanguage.key(details);
  final hasArabic = RegExp(r'[\u0600-\u06FF]').hasMatch(details);
  if (isSuccess && !hasArabic && I18n.currentLocale.languageCode == 'ar') {
    return DynamicLanguage.key(Strings.bookingConfirmedMessage);
  }
  return details;
}

class CongratulationsScreen extends StatelessWidget {
  CongratulationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ResponsiveLayout(
      mobile: const CongratulationsMobileScreen(),
      tablet: const CongratulationsTabletScreen(),
    );
  }
}
