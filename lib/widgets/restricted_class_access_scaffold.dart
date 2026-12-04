import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/localization/app_translations.dart';
import '../providers/app_state_provider.dart';

/// Checks whether the active user (when logged in) may access content for [standard].
bool isClassContentAllowed(
  BuildContext context,
  int standard, {
  bool listen = true,
}) {
  try {
    final provider = listen
        ? context.watch<AppStateProvider>()
        : context.read<AppStateProvider>();
    return provider.canAccessClassContent(standard);
  } catch (_) {
    return true;
  }
}

/// Shared lock screen displayed when a student attempts to open content from another class.
class RestrictedClassAccessScaffold extends StatelessWidget {
  final String title;
  final Color? appBarColor;

  const RestrictedClassAccessScaffold({
    super.key,
    required this.title,
    this.appBarColor,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        backgroundColor: appBarColor ?? const Color(0xFF1E88E5),
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.lock_outline, size: 52, color: Colors.redAccent),
              const SizedBox(height: 12),
              Text(
                context.tr('student_other_class_restricted'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
