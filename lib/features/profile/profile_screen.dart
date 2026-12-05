import 'package:flutter/material.dart';
import '../../data/demo_state.dart';
import '../../shared/widgets.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, required this.route, required this.state});
  final String route;
  final DemoState state;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final form = GlobalKey<FormState>();
  late String name = widget.state.name;
  late String email = widget.state.email;
  DemoState get state => widget.state;

  @override
  Widget build(BuildContext context) {
    if (widget.route == '/profile/edit') {
      return AppPage(
        title: 'Edit profile',
        action: AppActions(
          'Save changes',
          () {
            if (!(form.currentState?.validate() ?? false)) return;
            state.update(() {
              state.name = name.trim();
              state.email = email.trim();
            });
            Navigator.pop(context);
          },
          secondary: 'Cancel',
          onSecondary: () => Navigator.pop(context),
        ),
        children: [
          const Intro(
            'Make it yours',
            'Update how your name appears across Rabixia.',
            icon: Icon(Icons.person_outline),
          ),
          Form(
            key: form,
            child: Column(
              children: [
                AppField(
                  'Display name',
                  initialValue: name,
                  validator: requiredField,
                  onChanged: (text) => name = text,
                ),
                AppField(
                  'Email address',
                  initialValue: email,
                  keyboard: TextInputType.emailAddress,
                  validator: (text) => text != null && text.contains('@')
                      ? null
                      : 'Enter a valid email',
                  onChanged: (text) => email = text,
                ),
              ],
            ),
          ),
        ],
      );
    }
    if (widget.route == '/about') {
      return AppPage(
        title: 'About Rabixia',
        center: true,
        children: [
          const Brand(large: true),
          const SizedBox(height: 20),
          const Intro(
            'Learn. Play. Progress.',
            'Build your math skills with short lessons, practice questions and worked examples.',
            center: true,
          ),
          TextButton(
            onPressed: () => open(context, '/launch'),
            child: const Text('Replay Fourier intro'),
          ),
        ],
      );
    }
    if (widget.route == '/settings/reminders') {
      return AppPage(
        title: 'Reminder settings',
        action: AppButton('Save settings', () => Navigator.pop(context)),
        children: [
          const Intro(
            'Choose a practice time',
            'Set your reminder preferences for this session.',
            icon: Art('bell', height: 25),
          ),
          SwitchListTile(
            title: const Text('Daily reminders'),
            value: state.reminders,
            onChanged: (v) => state.update(() => state.reminders = v),
          ),
          AppRow(
            'Reminder time',
            detail: state.reminderTime,
            onTap: () async {
              final time = await showTimePicker(
                context: context,
                initialTime: const TimeOfDay(hour: 18, minute: 0),
              );
              if (time != null && context.mounted) {
                state.update(() => state.reminderTime = time.format(context));
              }
            },
          ),
        ],
      );
    }
    if (widget.route == '/settings') {
      return AppPage(
        title: 'Settings',
        action: AppButton('Log out', () => startAt(context, '/welcome')),
        children: [
          SwitchListTile(
            title: const Text('Daily reminders'),
            value: state.reminders,
            onChanged: (v) => state.update(() => state.reminders = v),
          ),
          AppRow(
            'Reminder time',
            detail: state.reminderTime,
            onTap: () => open(context, '/settings/reminders'),
          ),
          SwitchListTile(
            title: const Text('Sound effects'),
            value: state.sound,
            onChanged: (v) => state.update(() => state.sound = v),
          ),
          SwitchListTile(
            title: const Text('Dark theme'),
            value: state.dark,
            onChanged: (v) => state.update(() => state.dark = v),
          ),
          AppRow(
            'Reset preferences',
            onTap: () {
              state.update(() {
                state.reminders = true;
                state.sound = true;
                state.dark = false;
              });
              message(context, 'Preferences reset');
            },
          ),
          AppRow('About Rabixia', onTap: () => open(context, '/about')),
        ],
      );
    }
    return AppPage(
      title: 'Profile',
      tab: 4,
      trailing: IconButton(
        tooltip: 'Settings',
        onPressed: () => open(context, '/settings'),
        icon: const Art('settings', height: 24),
      ),
      children: [
        const Art('avatar', height: 108),
        const SizedBox(height: 12),
        Intro(state.name, 'Level 5 · Algebra Explorer', center: true),
        progress((state.xp / 1500).clamp(0.0, 1.0)),
        const SizedBox(height: 5),
        Text('${state.xp} / 1,500 XP', textAlign: TextAlign.center),
        const SizedBox(height: 17),
        Row(
          children: [
            stat('12', 'Streak', 'flame', '/progress/streak'),
            const SizedBox(width: 5),
            stat('${state.stars}', 'Stars', 'star', '/progress/stars'),
            const SizedBox(width: 5),
            stat('8', 'Badges', 'trophy', '/achievements'),
          ],
        ),
        AppRow(
          'My Progress',
          icon: const Art('chart', height: 23),
          onTap: () => open(context, '/progress/overview'),
        ),
        AppRow(
          'Saved Lessons',
          icon: const Art('bookmark', height: 23),
          onTap: () => open(
            context,
            state.savedLessons.isEmpty
                ? '/lesson/saved-empty'
                : '/lesson/saved',
          ),
        ),
        AppRow(
          'My Notes',
          icon: const Art('path', height: 23),
          onTap: () => open(
            context,
            state.library.isEmpty ? '/market/library-empty' : '/market/library',
          ),
        ),
        AppRow('Edit profile', onTap: () => open(context, '/profile/edit')),
        AppRow(
          'Settings',
          icon: const Art('settings', height: 23),
          onTap: () => open(context, '/settings'),
        ),
      ],
    );
  }

  Widget stat(String number, String label, String icon, String route) =>
      Expanded(
        child: Panel(
          tint: true,
          onTap: () => open(context, route),
          child: Column(
            children: [
              Art(icon, height: 24),
              Text(number, style: Theme.of(context).textTheme.titleMedium),
              Text(label),
            ],
          ),
        ),
      );
}
