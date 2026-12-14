part of 'profile_view_screen.dart';

class ProfileViewMobileScreen extends GetView<ProfileViewController> {
  const ProfileViewMobileScreen({super.key, this.maxContentWidth});

  final double? maxContentWidth;

  Future<void> _openEdit() async {
    await Get.toNamed(Routes.update_profileScreen);
    // Pick up whatever was saved on the edit screen.
    controller.load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _C.bg,
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Obx(() {
          if (controller.isLoading.value && controller.user.value == null) {
            return const ProfileLoadingSkeleton();
          }
          if (controller.user.value == null) return const SizedBox.shrink();
          return RefreshIndicator(
            onRefresh: controller.load,
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: maxContentWidth ?? double.infinity,
                ),
                child: ListView(
                  padding: const EdgeInsets.only(bottom: _S.xxl * 2),
                  children: [
                    // Continues the app bar's gradient (one header block).
                    _hero(context),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        _S.lg,
                        _S.xl,
                        _S.lg,
                        0,
                      ),
                      child: Column(
                        children: [
                          _personalCard(),
                          const SizedBox(height: _S.lg),
                          _idLicenseCard(),
                          const SizedBox(height: _S.lg),
                          _addressCard(),
                          const SizedBox(height: _S.xxl),
                          _deleteAccountTile(context),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  // ── App bar ────────────────────────────────────────────────────────
  static const _headerGradient = [Color(0xFF0B4F8A), Color(0xFF063A66)];

  /// Translucent white button that sits on the gradient header.
  Widget _glassButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.white.withValues(alpha: 0.14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_R.field),
          side: BorderSide(color: Colors.white.withValues(alpha: 0.18)),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(_R.field),
          onTap: onTap,
          child: SizedBox(
            width: 40,
            height: 40,
            child: Icon(icon, size: 18, color: Colors.white),
          ),
        ),
      ),
    );
  }

  // ── Hero ───────────────────────────────────────────────────────────
  Widget _hero(BuildContext context) {
    final name = controller.fullName;
    final phone = controller.phone;
    final email = controller.email;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        _S.lg,
        MediaQuery.paddingOf(context).top + _S.sm,
        _S.lg,
        _S.xxl + 4,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: AlignmentDirectional.centerStart,
          end: AlignmentDirectional.centerEnd,
          colors: [CustomColor.primary, _headerGradient.last],
        ),
        borderRadius: const BorderRadius.vertical(
          bottom: Radius.circular(_R.hero + 4),
        ),
        boxShadow: [
          BoxShadow(
            color: CustomColor.primary.withValues(alpha: 0.22),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          // Back / edit live in the header itself (no app bar).
          Row(
            children: [
              _glassButton(
                icon: Icons.arrow_back_ios_new_rounded,
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                onTap: () {
                  if (Navigator.of(context).canPop()) {
                    Navigator.of(context).pop();
                  } else {
                    Get.offAllNamed(Routes.dashboardScreen);
                  }
                },
              ),
              const Spacer(),
              _glassButton(
                icon: Icons.edit_outlined,
                tooltip: DynamicLanguage.key(Strings.editProfile),
                onTap: _openEdit,
              ),
            ],
          ),
          const SizedBox(height: _S.xs),
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.6),
                width: 2,
              ),
            ),
            child: AppCachedImage(
              imageUrl: controller.imageUrl.value,
              width: 90,
              height: 90,
              fit: BoxFit.cover,
              shape: BoxShape.circle,
              useShimmer: true,
            ),
          ),
          const SizedBox(height: _S.md),
          Text(
            name.isEmpty ? '—' : name,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w700,
              color: Colors.white,
              height: 1.3,
            ),
          ),
          if (phone.isNotEmpty || email.isNotEmpty) ...[
            const SizedBox(height: _S.md),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: _S.sm,
              runSpacing: _S.sm,
              children: [
                if (phone.isNotEmpty) _pill(Icons.phone_iphone_rounded, phone),
                if (email.isNotEmpty) _pill(Icons.mail_outline_rounded, email),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _pill(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: _S.md, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.white),
          const SizedBox(width: 6),
          Text(
            text,
            textDirection: TextDirection.ltr,
            style: const TextStyle(fontSize: 12.5, color: Colors.white),
          ),
        ],
      ),
    );
  }

  // ── Cards ──────────────────────────────────────────────────────────
  Widget _personalCard() {
    return _card(
      icon: Icons.person_outline_rounded,
      title: Strings.personalInformation,
      rows: [
        _row(Icons.badge_outlined, Strings.fullName, controller.fullName),
        _row(
          Icons.cake_outlined,
          Strings.birthDate,
          _formatDate(controller.birthDate),
        ),
        _row(Icons.public_rounded, Strings.Country, controller.country),
        _row(
          Icons.phone_iphone_rounded,
          Strings.Phone,
          controller.phone,
          ltr: true,
        ),
        _row(
          Icons.mail_outline_rounded,
          Strings.emailAddress,
          controller.email,
          ltr: true,
        ),
      ],
    );
  }

  Widget _idLicenseCard() {
    final expiry = controller.licenseExpiry;
    return _card(
      icon: Icons.credit_card_rounded,
      title: Strings.idAndLicense,
      rows: [
        _row(
          Icons.fingerprint_rounded,
          Strings.nationalIdNumber,
          controller.maskedNationalId,
          ltr: true,
        ),
        _row(
          Icons.event_available_outlined,
          Strings.licenseExpiryDate,
          _formatDate(expiry),
          trailing: expiry == null ? null : _licenseChip(expiry),
        ),
      ],
    );
  }

  Widget _addressCard() {
    final u = controller.user.value!;
    return _card(
      icon: Icons.location_on_outlined,
      title: Strings.addressInformation,
      rows: [
        _row(Icons.location_city_rounded, Strings.City, u.city),
        _row(Icons.holiday_village_outlined, Strings.district, u.district),
      ],
    );
  }

  Widget _card({
    required IconData icon,
    required String title,
    required List<Widget> rows,
  }) {
    final children = <Widget>[];
    for (var i = 0; i < rows.length; i++) {
      if (i > 0) {
        children.add(const Divider(height: 1, thickness: 1, color: _C.line));
      }
      children.add(rows[i]);
    }
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(_R.card),
        border: Border.all(color: _C.border),
      ),
      padding: const EdgeInsets.fromLTRB(_S.lg, _S.lg, _S.lg, _S.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(_S.sm),
                decoration: BoxDecoration(
                  color: CustomColor.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 18, color: CustomColor.primary),
              ),
              const SizedBox(width: _S.md),
              Text(
                DynamicLanguage.key(title),
                style: const TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w700,
                  color: _C.ink,
                ),
              ),
            ],
          ),
          const SizedBox(height: _S.sm),
          ...children,
        ],
      ),
    );
  }

  Widget _row(
    IconData icon,
    String labelKey,
    String value, {
    bool ltr = false,
    Widget? trailing,
  }) {
    final empty = value.trim().isEmpty;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: _S.md),
      child: Row(
        children: [
          Icon(icon, size: 18, color: _C.faint),
          const SizedBox(width: _S.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  DynamicLanguage.key(labelKey),
                  style: const TextStyle(fontSize: 12, color: _C.muted),
                ),
                const SizedBox(height: 3),
                Text(
                  empty ? DynamicLanguage.key(Strings.notProvided) : value,
                  textDirection: (ltr && !empty) ? TextDirection.ltr : null,
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: empty ? FontWeight.w400 : FontWeight.w600,
                    color: empty ? _C.faint : _C.body,
                  ),
                ),
              ],
            ),
          ),
          if (trailing != null) trailing,
        ],
      ),
    );
  }

  Widget _licenseChip(DateTime expiry) {
    final today = DateUtils.dateOnly(DateTime.now());
    final days = expiry.difference(today).inDays;
    final (color, key) = days < 0
        ? (_C.red, Strings.licenseExpired)
        : days <= 30
        ? (_C.amber, Strings.licenseExpiringSoon)
        : (_C.green, Strings.licenseValid);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        DynamicLanguage.key(key),
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }

  // ── Delete account ─────────────────────────────────────────────────
  Widget _deleteAccountTile(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(_R.card),
      child: InkWell(
        borderRadius: BorderRadius.circular(_R.card),
        onTap: () => _confirmDelete(context),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: _S.lg,
            vertical: _S.md + 2,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(_R.card),
            border: Border.all(color: const Color(0xFFFECACA)),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(_S.sm),
                decoration: const BoxDecoration(
                  color: Color(0xFFFEF2F2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.delete_outline_rounded,
                  size: 18,
                  color: _C.red,
                ),
              ),
              const SizedBox(width: _S.md),
              Expanded(
                child: Text(
                  DynamicLanguage.key(Strings.deleteAccount),
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: _C.red,
                  ),
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: Color(0xFFFCA5A5)),
            ],
          ),
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context) {
    final login = Get.isRegistered<LoginController>()
        ? Get.find<LoginController>()
        : Get.put(LoginController());
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(_S.xxl, _S.md, _S.xxl, _S.xxl),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: _C.border,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: _S.xl),
              Container(
                padding: const EdgeInsets.all(_S.lg),
                decoration: const BoxDecoration(
                  color: Color(0xFFFEF2F2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.warning_amber_rounded,
                  size: 32,
                  color: _C.red,
                ),
              ),
              const SizedBox(height: _S.lg),
              Text(
                DynamicLanguage.key(Strings.deleteAccount),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: _C.ink,
                ),
              ),
              const SizedBox(height: _S.sm),
              Text(
                DynamicLanguage.key(Strings.areYouSureDelete),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  color: _C.muted,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: _S.xxl),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(ctx),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: _C.ink,
                          side: const BorderSide(color: _C.border),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(_R.field),
                          ),
                        ),
                        child: Text(DynamicLanguage.key(Strings.cancel)),
                      ),
                    ),
                  ),
                  const SizedBox(width: _S.md),
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: Obx(
                        () => ElevatedButton(
                          onPressed: login.isLoading
                              ? null
                              : login.deleteAccountProcess,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _C.red,
                            foregroundColor: Colors.white,
                            disabledBackgroundColor: _C.red.withValues(
                              alpha: 0.6,
                            ),
                            side: BorderSide.none,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(_R.field),
                            ),
                          ),
                          child: login.isLoading
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : Text(
                                  DynamicLanguage.key(Strings.delete),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime? d) {
    if (d == null) return '';
    final locale = I18n.currentLocale.languageCode;
    return DateFormat('d MMMM y', locale).format(d);
  }
}
