import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/account_notifier.dart';
import 'home_shell.dart';
import 'login_screen.dart';

/// The first screen depends on the stored token (R28, F3).
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    // select: rebuild only when signed-in flips, not on every loading tick.
    final signedIn = context.select<AccountNotifier, bool>((a) => a.isSignedIn);
    return signedIn ? const HomeShell() : const LoginScreen();
  }
}
