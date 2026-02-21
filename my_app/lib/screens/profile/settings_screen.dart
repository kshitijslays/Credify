import 'package:flutter/material.dart';
import '../../theme/colors.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // Notification toggles
  bool _pushNotifications = true;
  bool _commentNotifications = true;
  bool _voteNotifications = true;

  // Privacy toggles
  bool _privateAccount = false;

  // AI toggles
  bool _showAiExplanation = true;
  double _sensitivityLevel = 0.5;

  // Content toggles
  bool _autoplayReels = true;

  // Appearance
  bool _darkTheme = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Settings"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          // ─── Account ───
          _sectionHeader("Account"),
          _navTile(
            icon: Icons.person_outline,
            title: "Edit Profile",
            onTap: () => Navigator.pushNamed(context, '/edit-profile'),
          ),
          _navTile(
            icon: Icons.lock_outline,
            title: "Change Password",
            onTap: () {
              _showSnackBar("Password reset email sent");
            },
          ),
          _navTile(
            icon: Icons.logout,
            title: "Logout",
            titleColor: AppColors.primaryRed,
            onTap: () {
              _showLogoutDialog();
            },
          ),
          _divider(),

          // ─── Notifications ───
          _sectionHeader("Notifications"),
          _toggleTile(
            icon: Icons.notifications_outlined,
            title: "Push Notifications",
            value: _pushNotifications,
            onChanged: (v) => setState(() => _pushNotifications = v),
          ),
          _toggleTile(
            icon: Icons.comment_outlined,
            title: "Comments",
            subtitle: "Get notified when someone comments",
            value: _commentNotifications,
            onChanged: (v) => setState(() => _commentNotifications = v),
          ),
          _toggleTile(
            icon: Icons.how_to_vote_outlined,
            title: "Votes",
            subtitle: "Get notified when someone votes on your post",
            value: _voteNotifications,
            onChanged: (v) => setState(() => _voteNotifications = v),
          ),
          _divider(),

          // ─── Privacy & Security ───
          _sectionHeader("Privacy & Security"),
          _toggleTile(
            icon: Icons.lock_outline,
            title: "Private Account",
            subtitle: "Only approved followers can see your posts",
            value: _privateAccount,
            onChanged: (v) => setState(() => _privateAccount = v),
          ),
          _navTile(
            icon: Icons.block,
            title: "Blocked Users",
            trailing: "0",
            onTap: () {
              _showSnackBar("No blocked users");
            },
          ),
          _divider(),

          // ─── AI Preferences ───
          _sectionHeader("AI Preferences"),
          _toggleTile(
            icon: Icons.auto_awesome,
            title: "Show AI Explanation",
            subtitle: "Display detailed AI analysis on posts",
            value: _showAiExplanation,
            onChanged: (v) => setState(() => _showAiExplanation = v),
          ),
          _sliderTile(
            icon: Icons.tune,
            title: "Sensitivity Level",
            subtitle: _sensitivityLevel < 0.33
                ? "Low — fewer flags"
                : _sensitivityLevel < 0.66
                    ? "Medium — balanced"
                    : "High — strict checking",
            value: _sensitivityLevel,
            onChanged: (v) => setState(() => _sensitivityLevel = v),
          ),
          _divider(),

          // ─── Content ───
          _sectionHeader("Content"),
          _navTile(
            icon: Icons.category_outlined,
            title: "Categories",
            subtitle: "Choose topics you're interested in",
            onTap: () {
              _showCategoriesDialog();
            },
          ),
          _toggleTile(
            icon: Icons.play_circle_outline,
            title: "Autoplay Reels",
            value: _autoplayReels,
            onChanged: (v) => setState(() => _autoplayReels = v),
          ),
          _divider(),

          // ─── Appearance ───
          _sectionHeader("Appearance"),
          _toggleTile(
            icon: Icons.dark_mode_outlined,
            title: "Dark Theme",
            value: _darkTheme,
            onChanged: (v) => setState(() => _darkTheme = v),
          ),
          _navTile(
            icon: Icons.language,
            title: "Language",
            trailing: "English",
            onTap: () {
              _showSnackBar("Only English is supported currently");
            },
          ),
          _divider(),

          // ─── Reputation ───
          _sectionHeader("Reputation"),
          _infoTile(
            icon: Icons.emoji_events_outlined,
            title: "Score",
            trailing: "450",
            trailingColor: AppColors.credibleGreen,
          ),
          _infoTile(
            icon: Icons.analytics_outlined,
            title: "Accuracy",
            trailing: "78%",
            trailingColor: AppColors.credibleGreen,
          ),
          _divider(),

          // ─── About ───
          _sectionHeader("About"),
          _navTile(
            icon: Icons.help_outline,
            title: "Help & Support",
            onTap: () {
              _showSnackBar("Help center coming soon");
            },
          ),
          _navTile(
            icon: Icons.description_outlined,
            title: "Terms of Service",
            onTap: () {
              _showSnackBar("Terms of service coming soon");
            },
          ),
          _infoTile(
            icon: Icons.info_outline,
            title: "Version",
            trailing: "1.0.0",
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  // ─── Helpers ───

  Widget _sectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          color: AppColors.primaryRed.withOpacity(0.8),
          fontSize: 12,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _divider() {
    return Divider(
      color: AppColors.borderGray.withOpacity(0.4),
      height: 1,
      indent: 16,
      endIndent: 16,
    );
  }

  Widget _navTile({
    required IconData icon,
    required String title,
    String? subtitle,
    String? trailing,
    Color? titleColor,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: AppColors.textGray, size: 22),
      title: Text(
        title,
        style: TextStyle(
          color: titleColor ?? Colors.white,
          fontSize: 15,
        ),
      ),
      subtitle: subtitle != null
          ? Text(subtitle,
              style: TextStyle(
                  color: Colors.white.withOpacity(0.4), fontSize: 12))
          : null,
      trailing: trailing != null
          ? Text(trailing,
              style: TextStyle(
                  color: Colors.white.withOpacity(0.5), fontSize: 14))
          : const Icon(Icons.chevron_right,
              color: AppColors.textGray, size: 20),
      onTap: onTap,
    );
  }

  Widget _toggleTile({
    required IconData icon,
    required String title,
    String? subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return ListTile(
      leading: Icon(icon, color: AppColors.textGray, size: 22),
      title: Text(
        title,
        style: const TextStyle(color: Colors.white, fontSize: 15),
      ),
      subtitle: subtitle != null
          ? Text(subtitle,
              style: TextStyle(
                  color: Colors.white.withOpacity(0.4), fontSize: 12))
          : null,
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeColor: AppColors.primaryRed,
        inactiveThumbColor: AppColors.textGray,
        inactiveTrackColor: AppColors.surfaceBlack,
      ),
    );
  }

  Widget _sliderTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required double value,
    required ValueChanged<double> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: AppColors.textGray, size: 22),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style:
                        const TextStyle(color: Colors.white, fontSize: 15)),
                const SizedBox(height: 2),
                Text(subtitle,
                    style: TextStyle(
                        color: Colors.white.withOpacity(0.4), fontSize: 12)),
                SliderTheme(
                  data: SliderThemeData(
                    activeTrackColor: AppColors.primaryRed,
                    inactiveTrackColor: AppColors.surfaceBlack,
                    thumbColor: AppColors.primaryRed,
                    overlayColor: AppColors.primaryRed.withOpacity(0.2),
                    trackHeight: 3,
                  ),
                  child: Slider(
                    value: value,
                    onChanged: onChanged,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoTile({
    required IconData icon,
    required String title,
    required String trailing,
    Color? trailingColor,
  }) {
    return ListTile(
      leading: Icon(icon, color: AppColors.textGray, size: 22),
      title: Text(
        title,
        style: const TextStyle(color: Colors.white, fontSize: 15),
      ),
      trailing: Text(
        trailing,
        style: TextStyle(
          color: trailingColor ?? Colors.white.withOpacity(0.5),
          fontSize: 15,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.cardBlack,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.cardBlack,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text("Logout", style: TextStyle(color: Colors.white)),
        content: const Text(
          "Are you sure you want to logout?",
          style: TextStyle(color: AppColors.textGray),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Cancel",
                style: TextStyle(color: AppColors.textGray)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              // TODO: Call AuthProvider.signOut()
            },
            child: const Text("Logout",
                style: TextStyle(color: AppColors.primaryRed)),
          ),
        ],
      ),
    );
  }

  void _showCategoriesDialog() {
    final categories = [
      'General', 'Politics', 'Science', 'Health',
      'Technology', 'Finance', 'Entertainment', 'Sports',
    ];
    final selected = <String>{'General', 'Science', 'Technology'};

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: AppColors.cardBlack,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text("Select Categories",
              style: TextStyle(color: Colors.white)),
          content: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: categories.map((cat) {
              final isSelected = selected.contains(cat);
              return FilterChip(
                label: Text(cat),
                selected: isSelected,
                onSelected: (val) {
                  setDialogState(() {
                    if (val) {
                      selected.add(cat);
                    } else {
                      selected.remove(cat);
                    }
                  });
                },
                selectedColor: AppColors.primaryRed.withOpacity(0.3),
                checkmarkColor: AppColors.primaryRed,
                labelStyle: TextStyle(
                  color: isSelected ? AppColors.primaryRed : Colors.white,
                ),
                backgroundColor: AppColors.surfaceBlack,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                  side: BorderSide(
                    color: isSelected
                        ? AppColors.primaryRed
                        : AppColors.borderGray,
                  ),
                ),
              );
            }).toList(),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text("Done",
                  style: TextStyle(color: AppColors.primaryRed)),
            ),
          ],
        ),
      ),
    );
  }
}
