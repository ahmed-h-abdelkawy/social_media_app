import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_media_app/core/theme/theme_cubit.dart';

Future<void> showThemeModeSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (_) => const _ThemeModeSheet(),
  );
}

class _ThemeModeSheet extends StatelessWidget {
  const _ThemeModeSheet();

  static const List<({ThemeMode mode, IconData icon, String label})> _options = [
    (mode: ThemeMode.system, icon: Icons.brightness_auto_outlined, label: 'System'),
    (mode: ThemeMode.light, icon: Icons.light_mode_outlined, label: 'Light'),
    (mode: ThemeMode.dark, icon: Icons.dark_mode_outlined, label: 'Dark'),
  ];

  @override
  Widget build(BuildContext context) {
    final current = context.watch<ThemeCubit>().state;
    final primary = Theme.of(context).colorScheme.primary;

    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final option in _options)
            ListTile(
              leading: Icon(option.icon),
              title: Text(option.label),
              trailing: current == option.mode
                  ? Icon(Icons.check, color: primary)
                  : null,
              onTap: () {
                context.read<ThemeCubit>().setThemeMode(option.mode);
                Navigator.of(context).pop();
              },
            ),
        ],
      ),
    );
  }
}
