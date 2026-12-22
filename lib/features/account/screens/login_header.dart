import 'package:flutter/material.dart';

import '../repositories/fake_auth_repository.dart';

/// Logo, name and the demo credentials — so a first-time user (or the
/// examiner) can get in without asking (F2).
class LoginHeader extends StatelessWidget {
  const LoginHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      children: [
        Icon(
          Icons.live_tv,
          size: 72,
          color: Theme.of(context).colorScheme.primary,
        ),
        const SizedBox(height: 8),
        Text('ShowLog', style: text.headlineMedium),
        Text(
          'Track the TV shows you watch',
          style: text.bodyLarge,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        const Card(
          child: Padding(
            padding: EdgeInsets.all(12),
            child: Text(
              'Demo account:\n${FakeAuthRepository.demoEmail}\n'
              '${FakeAuthRepository.demoPassword}',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ],
    );
  }
}
