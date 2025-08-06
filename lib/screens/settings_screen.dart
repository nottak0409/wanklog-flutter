import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _notificationsEnabled = true;
  bool _mealReminders = true;
  bool _exerciseReminders = true;
  bool _medicineReminders = true;
  bool _darkMode = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  void _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _notificationsEnabled = prefs.getBool('notifications_enabled') ?? true;
      _mealReminders = prefs.getBool('meal_reminders') ?? true;
      _exerciseReminders = prefs.getBool('exercise_reminders') ?? true;
      _medicineReminders = prefs.getBool('medicine_reminders') ?? true;
      _darkMode = prefs.getBool('dark_mode') ?? false;
    });
  }

  void _saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notifications_enabled', _notificationsEnabled);
    await prefs.setBool('meal_reminders', _mealReminders);
    await prefs.setBool('exercise_reminders', _exerciseReminders);
    await prefs.setBool('medicine_reminders', _medicineReminders);
    await prefs.setBool('dark_mode', _darkMode);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('設定'),
        centerTitle: true,
      ),
      body: ListView(
        children: [
          _buildSection(
            context,
            '通知設定',
            [
              SwitchListTile(
                title: const Text('通知を有効にする'),
                subtitle: const Text('すべての通知のオン/オフ'),
                value: _notificationsEnabled,
                onChanged: (value) {
                  setState(() {
                    _notificationsEnabled = value;
                  });
                  _saveSettings();
                },
              ),
              SwitchListTile(
                title: const Text('食事のリマインダー'),
                subtitle: const Text('食事時間の通知'),
                value: _mealReminders && _notificationsEnabled,
                onChanged: _notificationsEnabled
                    ? (value) {
                        setState(() {
                          _mealReminders = value;
                        });
                        _saveSettings();
                      }
                    : null,
              ),
              SwitchListTile(
                title: const Text('散歩のリマインダー'),
                subtitle: const Text('散歩時間の通知'),
                value: _exerciseReminders && _notificationsEnabled,
                onChanged: _notificationsEnabled
                    ? (value) {
                        setState(() {
                          _exerciseReminders = value;
                        });
                        _saveSettings();
                      }
                    : null,
              ),
              SwitchListTile(
                title: const Text('薬のリマインダー'),
                subtitle: const Text('薬の投与時間の通知'),
                value: _medicineReminders && _notificationsEnabled,
                onChanged: _notificationsEnabled
                    ? (value) {
                        setState(() {
                          _medicineReminders = value;
                        });
                        _saveSettings();
                      }
                    : null,
              ),
            ],
          ),
          const Divider(),
          _buildSection(
            context,
            'アプリ設定',
            [
              SwitchListTile(
                title: const Text('ダークモード'),
                subtitle: const Text('暗いテーマを使用する'),
                value: _darkMode,
                onChanged: (value) {
                  setState(() {
                    _darkMode = value;
                  });
                  _saveSettings();
                  // Theme switching would be implemented with a theme provider
                },
              ),
              ListTile(
                leading: const Icon(Icons.language),
                title: const Text('言語設定'),
                subtitle: const Text('日本語'),
                onTap: () {
                  // Show language selection dialog
                },
              ),
              ListTile(
                leading: const Icon(Icons.backup),
                title: const Text('データのバックアップ'),
                subtitle: const Text('クラウドにデータを保存'),
                onTap: () {
                  _showBackupDialog();
                },
              ),
            ],
          ),
          const Divider(),
          _buildSection(
            context,
            'プレミアム',
            [
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.amber.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.star,
                    color: Colors.amber,
                  ),
                ),
                title: const Text('プレミアムプランにアップグレード'),
                subtitle: const Text('広告なし、無制限ペット、データエクスポート'),
                trailing: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Theme.of(context).primaryColor,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Text(
                    '月額¥480',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
                onTap: () {
                  _showPremiumDialog();
                },
              ),
              ListTile(
                leading: const Icon(Icons.restore),
                title: const Text('購入を復元'),
                subtitle: const Text('以前の購入を復元する'),
                onTap: () {
                  _restorePurchases();
                },
              ),
            ],
          ),
          const Divider(),
          _buildSection(
            context,
            'サポート',
            [
              ListTile(
                leading: const Icon(Icons.help_outline),
                title: const Text('ヘルプ・使い方'),
                onTap: () {
                  // Navigate to help screen
                },
              ),
              ListTile(
                leading: const Icon(Icons.feedback),
                title: const Text('フィードバックを送信'),
                onTap: () {
                  _sendFeedback();
                },
              ),
              ListTile(
                leading: const Icon(Icons.info_outline),
                title: const Text('アプリについて'),
                onTap: () {
                  _showAboutDialog();
                },
              ),
              ListTile(
                leading: const Icon(Icons.privacy_tip_outlined),
                title: const Text('プライバシーポリシー'),
                onTap: () {
                  // Open privacy policy
                },
              ),
            ],
          ),
          const Divider(),
          _buildSection(
            context,
            'データ管理',
            [
              ListTile(
                leading: const Icon(Icons.file_download),
                title: const Text('データをエクスポート'),
                subtitle: const Text('記録をCSVファイルで保存'),
                onTap: () {
                  _exportData();
                },
              ),
              ListTile(
                leading: Icon(Icons.delete_forever, color: Colors.red[400]),
                title: Text(
                  'すべてのデータを削除',
                  style: TextStyle(color: Colors.red[400]),
                ),
                subtitle: const Text('この操作は取り消せません'),
                onTap: () {
                  _showDeleteAllDataDialog();
                },
              ),
            ],
          ),
          const SizedBox(height: 80), // Bottom padding
        ],
      ),
    );
  }

  Widget _buildSection(
    BuildContext context,
    String title,
    List<Widget> children,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Theme.of(context).primaryColor,
                  fontWeight: FontWeight.bold,
                ),
          ),
        ),
        ...children,
      ],
    );
  }

  void _showBackupDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('データのバックアップ'),
        content: const Text('データをクラウドにバックアップしますか？\nプレミアムプランが必要です。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('キャンセル'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _showPremiumDialog();
            },
            child: const Text('プレミアムにアップグレード'),
          ),
        ],
      ),
    );
  }

  void _showPremiumDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.star, color: Colors.amber),
            const SizedBox(width: 8),
            const Text('プレミアムプラン'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('プレミアムプランの特典:'),
            const SizedBox(height: 8),
            _buildFeatureItem('広告なし'),
            _buildFeatureItem('無制限ペット登録'),
            _buildFeatureItem('データのエクスポート'),
            _buildFeatureItem('クラウドバックアップ'),
            _buildFeatureItem('カスタムテーマ'),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: [
                  Text(
                    '月額¥480',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).primaryColor,
                        ),
                  ),
                  const Text('初月無料'),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('キャンセル'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // Implement in-app purchase
            },
            child: const Text('購入する'),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureItem(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Icon(
            Icons.check,
            color: Colors.green,
            size: 16,
          ),
          const SizedBox(width: 8),
          Text(text),
        ],
      ),
    );
  }

  void _restorePurchases() {
    // Implement purchase restoration
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('購入の復元を試行中...')),
    );
  }

  void _sendFeedback() {
    // Implement feedback functionality
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('フィードバック'),
        content: const Text('フィードバックの送信機能は準備中です。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showAboutDialog() {
    showAboutDialog(
      context: context,
      applicationName: 'わんこログ',
      applicationVersion: '1.0.0',
      applicationIcon: const Icon(Icons.pets, size: 48),
      children: [
        const Text('わんこログは愛犬の健康と活動を記録するアプリです。'),
        const SizedBox(height: 16),
        const Text('開発者: Flutter Team'),
      ],
    );
  }

  void _exportData() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('データをエクスポート'),
        content: const Text('データのエクスポートにはプレミアムプランが必要です。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('キャンセル'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _showPremiumDialog();
            },
            child: const Text('プレミアムにアップグレード'),
          ),
        ],
      ),
    );
  }

  void _showDeleteAllDataDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'データを削除',
          style: TextStyle(color: Colors.red[400]),
        ),
        content: const Text(
          'すべてのペット情報と記録が削除されます。\nこの操作は取り消せません。\n\n本当に削除しますか？',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('キャンセル'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _deleteAllData();
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('削除'),
          ),
        ],
      ),
    );
  }

  void _deleteAllData() async {
    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const AlertDialog(
        content: Row(
          children: [
            CircularProgressIndicator(),
            SizedBox(width: 16),
            Text('データを削除中...'),
          ],
        ),
      ),
    );

    try {
      // Implement database deletion
      await Future.delayed(const Duration(seconds: 2)); // Simulate deletion
      
      if (mounted) {
        Navigator.pop(context); // Close loading dialog
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('すべてのデータが削除されました'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (error) {
      if (mounted) {
        Navigator.pop(context); // Close loading dialog
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('削除に失敗しました: $error'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}