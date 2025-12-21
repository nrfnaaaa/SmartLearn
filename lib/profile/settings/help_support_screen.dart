import 'package:flutter/material.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Help & Support')),
      body: ListView(
        children: const [
          ListTile(title: Text('FAQs')),
          ListTile(title: Text('Contact Support')),
          ListTile(title: Text('Report a Problem')),
        ],
      ),
    );
  }
}
