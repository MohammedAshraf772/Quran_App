import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/language/language_cubit.dart';
import '../../../../core/theme/theme_cubit.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String _appVersion = '1.0.0';

  @override
  void initState() {
    super.initState();
    _loadVersion();
  }

  Future<void> _loadVersion() async {
    final info = await PackageInfo.fromPlatform();
    if (!mounted) return;
    setState(() {
      _appVersion = info.version;
    });
  }

  Future<void> _openUrl(String url) async {
    if (url.trim().isEmpty) return;
    final uri = Uri.tryParse(url.trim());
    if (uri == null) return;
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  void _showLanguageDialog() {
    showDialog<void>(
      context: context,
      builder:
          (dialogContext) => AlertDialog(
            title: Text('select_language'.tr()),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _languageOption(dialogContext, 'العربية', 'ar'),
                _languageOption(dialogContext, 'English', 'en'),
                _languageOption(dialogContext, 'Français', 'fr'),
                _languageOption(dialogContext, 'Deutsch', 'de'),
              ],
            ),
          ),
    );
  }

  Widget _languageOption(
    BuildContext dialogContext,
    String label,
    String code,
  ) {
    return ListTile(
      title: Text(label),
      onTap: () {
        context.read<LanguageCubit>().changeLanguage(code);
        Navigator.pop(dialogContext);
      },
    );
  }

  void _showAboutDialog() {
    showDialog<void>(
      context: context,
      builder:
          (dialogContext) => AlertDialog(
            title: Text('about_app'.tr()),
            content: Text('${'version'.tr()} $_appVersion'),
          ),
    );
  }

  void _showPrivacyDialog() {
    showDialog<void>(
      context: context,
      builder:
          (dialogContext) => AlertDialog(
            title: Text('privacy_policy'.tr()),
            content: Text('privacy_policy_body'.tr()),
          ),
    );
  }

  void _showContactSheet() {
    showModalBottomSheet<void>(
      context: context,
      builder:
          (sheetContext) => SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.email),
                  title: const Text('Email'),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _openUrl('');
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.telegram),
                  title: const Text('Telegram'),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _openUrl('');
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.facebook),
                  title: const Text('Facebook'),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _openUrl('');
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.camera_alt),
                  title: const Text('Instagram'),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _openUrl('');
                  },
                ),
              ],
            ),
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textColor = Theme.of(context).textTheme.bodyLarge?.color;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        centerTitle: true,
        title: Text('profile'.tr(), style: TextStyle(color: textColor)),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20.w),
        child: Column(
          children: [
            SizedBox(height: 20.h),
            BlocBuilder<ThemeCubit, bool>(
              builder:
                  (context, isDark) => _buildTile(
                    context: context,
                    icon: isDark ? Icons.dark_mode : Icons.light_mode,
                    title: 'dark_mode'.tr(),
                    trailing: Switch(
                      value: isDark,
                      onChanged:
                          (_) => context.read<ThemeCubit>().toggleTheme(),
                    ),
                  ),
            ),
            _buildTile(
              context: context,
              icon: Icons.language,
              title: 'language'.tr(),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: _showLanguageDialog,
            ),
            _buildTile(
              context: context,
              icon: Icons.star_rate,
              title: 'rate_app'.tr(),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () => _openUrl(''),
            ),
            _buildTile(
              context: context,
              icon: Icons.share,
              title: 'share_app'.tr(),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () => Share.share('app_name'.tr()),
            ),
            _buildTile(
              context: context,
              icon: Icons.contact_mail,
              title: 'contact_us'.tr(),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: _showContactSheet,
            ),
            _buildTile(
              context: context,
              icon: Icons.privacy_tip,
              title: 'privacy_policy'.tr(),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: _showPrivacyDialog,
            ),
            _buildTile(
              context: context,
              icon: Icons.info_outline,
              title: 'about_app'.tr(),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: _showAboutDialog,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTile({
    required BuildContext context,
    required IconData icon,
    required String title,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return Container(
      margin: EdgeInsets.only(bottom: 15.h),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(18.r),
      ),
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon, color: Theme.of(context).iconTheme.color),
        title: Text(
          title,
          style: TextStyle(
            color: Theme.of(context).textTheme.bodyLarge?.color,
            fontWeight: FontWeight.w500,
          ),
        ),
        trailing: trailing,
      ),
    );
  }
}
