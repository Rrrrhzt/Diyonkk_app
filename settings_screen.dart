import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import 'login_screen.dart';

class SettingsScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    return Scaffold(
      appBar: AppBar(title: Text('الإعدادات')),
      body: ListView(
        children: [
          ListTile(
            leading: Icon(Icons.brightness_6),
            title: Text('الوضع الليلي'),
            trailing: Switch(
              value: provider.isDarkMode,
              onChanged: (val) => provider.toggleDarkMode(),
            ),
          ),
          Divider(),
          ListTile(
            leading: Icon(Icons.person),
            title: Text('الحساب'),
            subtitle: Text(provider.currentUser?.username ?? 'غير معروف'),
          ),
          ListTile(
            leading: Icon(Icons.help_outline),
            title: Text('المساعدة'),
            onTap: () {
              showAboutDialog(
                context: context,
                applicationName: 'ديونك',
                applicationVersion: '1.0.0',
                applicationIcon: Icon(Icons.account_balance_wallet, size: 50, color: Colors.blue),
                children: [
                  Text('تطبيق ديونك هو نظام متكامل لإدارة الديون والعملاء يعمل بالكامل بدون إنترنت.'),
                ],
              );
            },
          ),
          Divider(),
          ListTile(
            leading: Icon(Icons.logout, color: Colors.red),
            title: Text('تسجيل الخروج', style: TextStyle(color: Colors.red)),
            onTap: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => LoginScreen()),
                (route) => false,
              );
            },
          ),
        ],
      ),
    );
  }
}
