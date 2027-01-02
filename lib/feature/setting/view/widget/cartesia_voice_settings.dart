import 'package:material_ui/material_ui.dart';
import 'package:myfirstapp/feature/setting/viewmodel/settting_viewmodel.dart';
import 'package:provider/provider.dart';

class CartesiaVoiceSettings extends StatefulWidget {
  const CartesiaVoiceSettings({super.key});

  @override
  State<CartesiaVoiceSettings> createState() => _CartesiaVoiceSettingsState();
}

class _CartesiaVoiceSettingsState extends State<CartesiaVoiceSettings> {
  late final TextEditingController _apiKeyController;
  bool _showApiKey = false;

  @override
  void initState() {
    super.initState();
    _apiKeyController = TextEditingController(
      text: context.read<AppSettings>().cartesiaApiKey,
    );
  }

  @override
  void dispose() {
    _apiKeyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettings>();
    final profiles = settings.cartesiaVoiceProfiles;
    final activeId =
        settings.activeCartesiaVoiceProfileId ??
        (profiles.isEmpty ? null : profiles.first.id);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _SectionHeader('Cartesia voice'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: TextField(
            controller: _apiKeyController,
            obscureText: !_showApiKey,
            autocorrect: false,
            enableSuggestions: false,
            decoration: InputDecoration(
              labelText: 'Cartesia API key',
              suffixIcon: IconButton(
                tooltip: _showApiKey ? 'Hide API key' : 'Show API key',
                onPressed: () => setState(() => _showApiKey = !_showApiKey),
                icon: Icon(
                  _showApiKey ? Icons.visibility_off : Icons.visibility,
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: FilledButton.tonal(
            onPressed: _saveApiKey,
            child: const Text('Save Cartesia API key'),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: DropdownButtonFormField<String>(
            initialValue: activeId,
            decoration: const InputDecoration(labelText: 'Active voice'),
            hint: const Text('Add a voice profile first'),
            items: profiles
                .map(
                  (profile) => DropdownMenuItem(
                    value: profile.id,
                    child: Text(profile.name),
                  ),
                )
                .toList(),
            onChanged: profiles.isEmpty
                ? null
                : (id) {
                    if (id != null) _setActiveProfile(id);
                  },
          ),
        ),
        for (final profile in profiles)
          ListTile(
            leading: const Icon(Icons.record_voice_over_outlined),
            title: Text(profile.name),
            subtitle: Text(profile.voiceId),
            trailing: IconButton(
              tooltip: 'Remove ${profile.name}',
              onPressed: () => _removeProfile(profile.id, profile.name),
              icon: const Icon(Icons.delete_outline),
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: OutlinedButton.icon(
            onPressed: _addProfile,
            icon: const Icon(Icons.add),
            label: const Text('Add voice profile'),
          ),
        ),
      ],
    );
  }

  Future<void> _saveApiKey() async {
    try {
      await context.read<AppSettings>().setCartesiaApiKey(
        _apiKeyController.text,
      );
      _showMessage('Cartesia API key saved.');
    } on Object catch (error) {
      _showMessage('Could not save Cartesia API key: $error');
    }
  }

  Future<void> _addProfile() async {
    try {
      final values = await showDialog<(String, String)>(
        context: context,
        builder: (_) => const _AddCartesiaVoiceDialog(),
      );
      if (values == null || !mounted) return;

      await context.read<AppSettings>().addCartesiaVoiceProfile(
        name: values.$1,
        voiceId: values.$2,
      );
      _showMessage('Voice profile added.');
    } on Object catch (error) {
      _showMessage('Could not add voice profile: $error');
    }
  }

  Future<void> _setActiveProfile(String profileId) async {
    try {
      await context.read<AppSettings>().setActiveCartesiaVoiceProfile(
        profileId,
      );
    } on Object catch (error) {
      _showMessage('Could not change active voice: $error');
    }
  }

  Future<void> _removeProfile(String id, String name) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Remove voice profile?'),
        content: Text('Remove "$name" from this device?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    try {
      await context.read<AppSettings>().removeCartesiaVoiceProfile(id);
      _showMessage('Voice profile removed.');
    } on Object catch (error) {
      _showMessage('Could not remove voice profile: $error');
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
}

class _AddCartesiaVoiceDialog extends StatefulWidget {
  const _AddCartesiaVoiceDialog();

  @override
  State<_AddCartesiaVoiceDialog> createState() =>
      _AddCartesiaVoiceDialogState();
}

class _AddCartesiaVoiceDialogState extends State<_AddCartesiaVoiceDialog> {
  final _nameController = TextEditingController();
  final _voiceIdController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _voiceIdController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Add Cartesia voice'),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TextField(
          controller: _nameController,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(labelText: 'Character name'),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _voiceIdController,
          decoration: const InputDecoration(labelText: 'Cartesia voice ID'),
        ),
      ],
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: () => Navigator.pop(context, (
          _nameController.text,
          _voiceIdController.text,
        )),
        child: const Text('Add'),
      ),
    ],
  );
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
