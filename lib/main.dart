import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jamz/app/app.dart';
import 'package:jamz/core/network/dio_client.dart';
import 'package:jamz/features/auth/presentation/providers/auth_session_provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ProviderScope(
      overrides: [
        // A 401 on any private request signs the user out.
        unauthorizedHandlerProvider.overrideWith(
          (ref) =>
              () => ref.read(authSessionProvider.notifier).onUnauthorized(),
        ),
      ],
      child: const JamzApp(),
    ),
  );
}
