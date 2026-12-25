import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/festive_decor.dart';
import '../widgets/thiruvila_logo.dart';

class ProfileScreen extends StatelessWidget {
  final AppState appState;
  final VoidCallback onOpenFamily;

  const ProfileScreen({
    super.key,
    required this.appState,
    required this.onOpenFamily,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: appState,
      builder: (context, _) {
        final user = appState.user;
        return Scaffold(
          appBar: AppBar(title: const Text('Household Profile')),
          body: SingleChildScrollView(
            child: Column(
              children: [
                const ThoranamBorder(height: 14),
                ResponsiveBody(
                  maxWidth: 680,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Profile Hero
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Row(
                            children: [
                              const ThiruvilaLogo(size: 62),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      user?.familyName ?? 'Household',
                                      style: const TextStyle(
                                        fontSize: 19,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      user?.name ?? '',
                                      style: const TextStyle(fontWeight: FontWeight.w600),
                                    ),
                                    Text(
                                      user?.email ?? '',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton.filledTonal(
                                tooltip: 'Edit Profile',
                                onPressed: () => _showEditProfileDialog(context, appState),
                                icon: const Icon(Icons.edit_rounded),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Summary tiles
                      Card(
                        child: Column(
                          children: [
                            SwitchListTile(
                              secondary: Icon(
                                appState.darkMode ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                                color: ThiruvilaColors.goldDark,
                              ),
                              title: const Text(
                                'Festive Dark Theme',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                              subtitle: const Text('Deep temple maroon night mode'),
                              value: appState.darkMode,
                              onChanged: (v) => appState.toggleDarkMode(v),
                            ),
                            const Divider(height: 1),
                            ListTile(
                              leading: const Icon(
                                Icons.family_restroom_rounded,
                                color: ThiruvilaColors.teal,
                              ),
                              title: const Text(
                                'Manage Family Members',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                              subtitle: Text('${appState.familyMembers.length} members registered'),
                              trailing: const Icon(Icons.chevron_right_rounded),
                              onTap: onOpenFamily,
                            ),
                            const Divider(height: 1),
                            ListTile(
                              leading: const Icon(
                                Icons.storage_rounded,
                                color: ThiruvilaColors.orange,
                              ),
                              title: const Text(
                                'Saved Household Data',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                              subtitle: Text(
                                '${appState.events.length} events • ${appState.tasks.length} tasks • '
                                '${appState.shoppingItems.length} shopping items • ${appState.guests.length} guests',
                              ),
                            ),
                            const Divider(height: 1),
                            ListTile(
                              leading: const Icon(
                                Icons.auto_awesome_rounded,
                                color: ThiruvilaColors.maroon,
                              ),
                              title: const Text(
                                'Load Sample Festival Plan',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                              subtitle: const Text(
                                'Replace current data with Pongal, Grihapravesam & Puthandu',
                              ),
                              trailing: const Icon(Icons.refresh_rounded),
                              onTap: () async {
                                final ok = await showDialog<bool>(
                                  context: context,
                                  builder: (ctx) => AlertDialog(
                                    title: const Text('Load Sample Data?',
                                        style: TextStyle(fontWeight: FontWeight.w800)),
                                    content: const Text(
                                      'This replaces your current events, tasks, shopping lists, expenses, and guests with the sample Indian household plan.',
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.pop(ctx, false),
                                        child: const Text('Cancel'),
                                      ),
                                      FilledButton(
                                        onPressed: () => Navigator.pop(ctx, true),
                                        child: const Text('Load Sample'),
                                      ),
                                    ],
                                  ),
                                );
                                if (ok == true) {
                                  await appState.loadSampleHouseholdData();
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Loaded sample festival plan.'),
                                      ),
                                    );
                                  }
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: ThiruvilaColors.crimson,
                          side: const BorderSide(color: ThiruvilaColors.crimson),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        onPressed: () async {
                          await appState.logout();
                          if (context.mounted) {
                            Navigator.of(context).popUntil((r) => r.isFirst);
                          }
                        },
                        icon: const Icon(Icons.logout_rounded),
                        label: const Text('Log Out', style: TextStyle(fontWeight: FontWeight.w800)),
                      ),
                      const SizedBox(height: 24),
                      const Center(
                        child: Text(
                          'THIRUVILA v1.0.0  •  Offline-first local persistence',
                          style: TextStyle(fontSize: 11.5, color: ThiruvilaColors.inkFaint),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _showEditProfileDialog(BuildContext context, AppState appState) async {
    final nameCtrl = TextEditingController(text: appState.user?.name ?? '');
    final familyCtrl = TextEditingController(text: appState.user?.familyName ?? '');

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Household Profile', style: TextStyle(fontWeight: FontWeight.w800)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Your Name'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: familyCtrl,
              decoration: const InputDecoration(labelText: 'Family Name'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () async {
              if (nameCtrl.text.trim().isNotEmpty) {
                await appState.updateProfile(
                  name: nameCtrl.text,
                  familyName: familyCtrl.text,
                );
              }
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
