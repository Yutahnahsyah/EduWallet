import 'package:flutter/material.dart';
import 'package:flutter_application_1/features/nav_profile/sub_pages/my_information_page.dart';
import 'package:flutter_application_1/features/nav_profile/sub_pages/payment_methods_page.dart';
import 'package:flutter_application_1/features/nav_profile/sub_pages/security_page.dart';
import 'package:flutter_application_1/features/nav_profile/sub_pages/help_and_support_page.dart';
import 'package:flutter_application_1/features/nav_profile/sub_pages/settings_page.dart';
import '../../database/db_helper.dart';

class ProfilePage extends StatelessWidget {
  final String userEmail;

  const ProfilePage({super.key, required this.userEmail});

  @override
  Widget build(BuildContext context) {
    const primaryBlue = Color(0xFF1E60D5);
    const backgroundGrey = Color(0xFFF8F9FA);

    return Scaffold(
      backgroundColor: backgroundGrey,

      appBar: AppBar(
        title: const Text(
          'Profile',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SafeArea(
        child: FutureBuilder<Map<String, dynamic>?>(
          future: DatabaseHelper.instance.getUserData(userEmail),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(color: primaryBlue),
              );
            }

            String fullName = 'Guest User';
            String displayEmail = userEmail;

            if (snapshot.hasData && snapshot.data != null) {
              final userData = snapshot.data!;
              final first = userData['first_name'] ?? '';
              final middle = userData['middle_name'] ?? '';
              final last = userData['last_name'] ?? '';

              fullName = middle.trim().isNotEmpty
                  ? '$first $middle $last'
                  : '$first $last';
              displayEmail = userData['email'] ?? userEmail;
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: 24.0,
                vertical: 16.0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 8),

                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: primaryBlue.withValues(alpha: 0.15),
                      image: const DecorationImage(
                        image: AssetImage('assets/avatar.png'),
                        fit: BoxFit.cover,
                        onError: _handleImageError,
                      ),
                    ),
                    child: const Icon(
                      Icons.person,
                      size: 56,
                      color: primaryBlue,
                    ),
                  ),
                  const SizedBox(height: 16),

                  Text(
                    fullName,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),

                  Text(
                    'Email: $displayEmail',
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.black54,
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),

                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: primaryBlue.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: primaryBlue.withValues(alpha: 0.2),
                      ),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.verified, size: 16, color: primaryBlue),
                        SizedBox(width: 6),
                        Text(
                          'Verified Student',
                          style: TextStyle(
                            color: primaryBlue,
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),

                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      children: [
                        _buildMenuTile(
                          icon: Icons.person_outline_rounded,
                          title: 'My Information',
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    MyInformationPage(userEmail: userEmail),
                              ),
                            );
                          },
                        ),
                        _buildDivider(),
                        _buildMenuTile(
                          icon: Icons.credit_card_rounded,
                          title: 'Payment Methods',
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    PaymentMethodsPage(userEmail: userEmail),
                              ),
                            );
                          },
                        ),
                        _buildDivider(),
                        _buildMenuTile(
                          icon: Icons.shield_outlined,
                          title: 'Security',
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    SecurityPage(userEmail: userEmail),
                              ),
                            );
                          },
                        ),
                        _buildDivider(),
                        _buildMenuTile(
                          icon: Icons.help_outline_rounded,
                          title: 'Help & Support',
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    HelpAndSupportPage(userEmail: userEmail),
                              ),
                            );
                          },
                        ),
                        _buildDivider(),
                        _buildMenuTile(
                          icon: Icons.settings_outlined,
                          title: 'Settings',
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    SettingsPage(userEmail: userEmail),
                              ),
                            );
                          },
                        ),
                        _buildDivider(),
                        _buildMenuTile(
                          icon: Icons.logout_rounded,
                          title: 'Logout',
                          textColor: Colors.redAccent,
                          iconColor: Colors.redAccent,
                          showChevron: false,
                          onTap: () {
                            Navigator.pushReplacementNamed(context, '/login');
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildMenuTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color iconColor = Colors.black54,
    Color textColor = Colors.black87,
    bool showChevron = true,
  }) {
    return ListTile(
      leading: Icon(icon, color: iconColor, size: 22),
      title: Text(
        title,
        style: TextStyle(
          color: textColor,
          fontSize: 15,
          fontWeight: FontWeight.w500,
        ),
      ),
      trailing: showChevron
          ? const Icon(
              Icons.arrow_forward_ios_rounded,
              color: Colors.black26,
              size: 16,
            )
          : null,
      onTap: onTap,
      dense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    );
  }

  Widget _buildDivider() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Divider(color: Colors.black.withValues(alpha: 0.04), height: 1),
    );
  }

  static void _handleImageError(Object exception, StackTrace? stackTrace) {
    debugPrint('Avatar fallback placeholder active.');
  }
}
