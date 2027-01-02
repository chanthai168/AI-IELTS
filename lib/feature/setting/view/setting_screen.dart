import 'package:material_ui/material_ui.dart';
import 'package:myfirstapp/feature/onboarding/onboarding_setting_service.dart';
import 'package:myfirstapp/feature/setting/view/widget/cartesia_voice_settings.dart';
import 'package:myfirstapp/feature/setting/viewmodel/settting_viewmodel.dart';
import 'package:provider/provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static const _languages = <String, String>{
    'en': 'English',
    'ar': 'العربية',
    'fr': 'Français',
    'es': 'Español',
  };

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettings>();

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          const _SectionHeader('Profile'),
          ListTile(
            leading: const Icon(Icons.person_outline),
            title: const Text('Name'),
            subtitle: Text(
              settings.name.isEmpty ? 'Not set' : settings.name,
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _editName(context),
          ),

          const Divider(),
          const _SectionHeader('Appearance'),
          SwitchListTile(
            secondary: const Icon(Icons.dark_mode_outlined),
            title: const Text('Dark mode'),
            value: settings.isDark,
            onChanged: (v) =>
                context.read<AppSettings>().toggleDarkMode(v),
          ),
          ListTile(
            leading: const Icon(Icons.language),
            title: const Text('Language'),
            subtitle: Text(
              _languages[settings.language] ?? settings.language,
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _selectLanguage(context),
          ),

          const Divider(),
          const CartesiaVoiceSettings(),

          const Divider(),
          const _SectionHeader('Onboarding'),
          ListTile(
            leading: const Icon(Icons.restart_alt),
            title: const Text('Restart onboarding'),
            subtitle: const Text(
              'Show the welcome flow again on the next launch',
            ),
            onTap: () => _restartOnboarding(context),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            child: FilledButton.tonalIcon(
              onPressed: () => _restartOnboarding(context),
              icon: const Icon(Icons.refresh),
              label: const Text('Re-run onboarding', style: TextStyle(
                fontSize: 16,
              ),),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(60),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------- Actions ----------

  Future<void> _editName(BuildContext context) async {
    final settings = context.read<AppSettings>();
    final controller = TextEditingController(text: settings.name);

    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Your name'),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            hintText: 'Enter your name',
            border: OutlineInputBorder(),
          ),
          onSubmitted: (v) => Navigator.pop(ctx, v.trim()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (result != null && result != settings.name) {
      await settings.setName(result);
    }
  }

  Future<void> _selectLanguage(BuildContext context) async {
    final settings = context.read<AppSettings>();

    final selected = await showDialog<String>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('Language'),
        children: _languages.entries
            .map(
              (e) => ListTile(
                title: Text(e.value),
                trailing: e.key == settings.language
                    ? const Icon(Icons.check)
                    : null,
                onTap: () => Navigator.pop(ctx, e.key),
              ),
            )
            .toList(),
      ),
    );

    if (selected != null && selected != settings.language) {
      await settings.setLanguage(selected);
    }
  }

  Future<void> _restartOnboarding(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Restart onboarding?'),
        content: const Text(
          'The welcome flow will be shown again.\n'
          'Any step you already completed may need to be repeated.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Restart'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    // Flipping `onboarded` back to false will re-trigger your root
    // Consumer<OnboardingSettings> to show the onboarding flow.
    await context.read<OnboardingSettings>().unComplete();

    // If your onboarding lives behind a route instead of a conditional
    // at the root, uncomment and adjust:
    // if (context.mounted) {
    //   Navigator.of(context)
    //       .pushNamedAndRemoveUntil('/onboarding', (_) => false);
    // }
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);
  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
      child: Text(
        title.toUpperCase(),
        style: theme.textTheme.labelSmall?.copyWith(
          color: theme.colorScheme.primary,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}