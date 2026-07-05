import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_text_styles.dart';
import '../utils/app_events.dart';
import '../widgets/shared_widgets.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final TextEditingController fullNameController;
  late final TextEditingController emailController;
  late final TextEditingController phoneController;
  late final TextEditingController panController;
  bool showPan = false;

  @override
  void initState() {
    super.initState();
    fullNameController = TextEditingController(text: 'Rahul Sharma');
    emailController = TextEditingController(text: 'rahul.sharma@email.com');
    phoneController = TextEditingController(text: '+91 98765 43210');
    panController = TextEditingController(text: 'ABCDE1234F');
  }

  @override
  void dispose() {
    fullNameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    panController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Edit Profile', style: AppTextStyles.h3)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Stack(
              children: [
                const CircleAvatar(
                  radius: 46,
                  backgroundColor: AppColors.primaryTeal,
                  child: Icon(Icons.person, color: Colors.white, size: 44),
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: InkWell(
                    onTap: () => AppEvents.trackEventAndOpen('profile_photo_tapped'),
                    child: const CircleAvatar(
                      radius: 14,
                      backgroundColor: Colors.white,
                      child: Icon(Icons.camera_alt, size: 16, color: AppColors.primaryTeal),
                    ),
                  ),
                ),
              ],
            ),
            const Gap(18),
            _field('Full Name', fullNameController),
            const Gap(12),
            _field('Email', emailController),
            const Gap(12),
            _field('Phone', phoneController),
            const Gap(12),
            TextField(
              controller: panController,
              obscureText: !showPan,
              decoration: InputDecoration(
                labelText: 'PAN Number',
                filled: true,
                fillColor: Colors.white,
                border: const OutlineInputBorder(borderSide: BorderSide.none),
                suffixIcon: IconButton(
                  icon: Icon(showPan ? Icons.visibility_off : Icons.visibility),
                  onPressed: () => setState(() => showPan = !showPan),
                ),
              ),
            ),
            const Gap(24),
            TealPillButton(
              label: 'Save Changes',
              onTap: () {
                // TODO: Replace with profile update API integration.
                AppEvents.trackEvent('profile_save_tapped');
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Profile updated successfully')),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(String label, TextEditingController controller) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: Colors.white,
        border: const OutlineInputBorder(borderSide: BorderSide.none),
      ),
    );
  }
}
