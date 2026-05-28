import 'package:flutter/material.dart';
import '../app/config/constants.dart';

class AppFooter extends StatelessWidget {
  const AppFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Divider(color: Theme.of(context).colorScheme.surfaceContainerHighest),
        const SizedBox(height: 12),
        Row(children: [const Icon(Icons.location_on_outlined), const SizedBox(width: 8), Expanded(child: Text('${AppConfig.addressLine1}, ${AppConfig.addressLine2}'))]),
        const SizedBox(height: 8),
        Row(children: [const Icon(Icons.phone_outlined), const SizedBox(width: 8), Expanded(child: Text(AppConfig.phoneDisplay))]),
        const SizedBox(height: 8),
        Row(children: [const Icon(Icons.email_outlined), const SizedBox(width: 8), Expanded(child: Text(AppConfig.email))]),
      ],
    );
  }
}
