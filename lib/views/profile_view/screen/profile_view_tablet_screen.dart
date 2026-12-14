part of 'profile_view_screen.dart';

class ProfileViewTabletScreen extends GetView<ProfileViewController> {
  const ProfileViewTabletScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Same layout, centered with a comfortable max width.
    return const ProfileViewMobileScreen(maxContentWidth: 640);
  }
}
