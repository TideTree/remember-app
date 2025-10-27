import 'package:flutter/material.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: const [
        ListTile(title: Text('音效'), subtitle: Text('暂未实现')),
        ListTile(title: Text('色盲友好模式'), subtitle: Text('暂未实现')),
        ListTile(title: Text('每日提醒'), subtitle: Text('暂未实现')),
      ],
    );
  }
}
