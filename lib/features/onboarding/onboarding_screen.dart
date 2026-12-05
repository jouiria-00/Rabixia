import 'dart:async';
import 'package:flutter/material.dart';
import '../../data/demo_state.dart';
import '../../shared/widgets.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    required this.route,
    required this.state,
    required this.preview,
  });
  final String route;
  final DemoState state;
  final bool preview;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final form = GlobalKey<FormState>();
  Timer? timer;
  bool hidePassword = true;
  String email = '';
  String name = '';
  int choice = 0;

  @override
  void initState() {
    super.initState();
    if (widget.route.endsWith('/practice')) choice = 1;
    if (widget.route.endsWith('/challenge')) choice = 2;
    if (widget.route == '/launch' && !widget.preview) {
      timer = Timer(const Duration(milliseconds: 4200), () {
        if (mounted) replace(context, '/launch/ready');
      });
    }
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final route = widget.route;
    if (route.startsWith('/launch') || route == '/welcome') return welcome();
    if (route.startsWith('/onboarding/goal')) return goals();
    if (route == '/onboarding/pace') return pace();
    if (route == '/onboarding/reminders') return reminders();
    if (route == '/account/reset-sent') {
      return StatusPage(
        title: 'Check email',
        heading: 'Check your inbox',
        description:
            'If this were a connected app, a registered address would receive a reset link.',
        icon: const Art('bell', height: 32),
        action: AppActions(
          'Back to log in',
          () => replace(context, '/account/login'),
          secondary: 'Resend link',
          onSecondary: () => message(context, 'Reset requested in this demo.'),
        ),
      );
    }
    return account();
  }

  Widget welcome() {
    final route = widget.route;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final launch = route == '/launch';
    final ready = route == '/launch/ready';
    final image = launch && !reduceMotion ? 'fourier.gif' : 'fourier_hold.png';
    return AppPage(
      center: true,
      action: AppActions(
        launch ? 'Skip' : 'Get Started',
        () {
          timer?.cancel();
          if (launch) {
            replace(context, '/launch/ready');
          } else {
            open(context, '/onboarding/goal');
          }
        },
        secondary: launch ? null : 'I already have an account · Log In',
        onSecondary: () => open(context, '/account/login'),
      ),
      children: [
        if (launch || ready)
          Image.asset('assets/images/$image', height: 245, fit: BoxFit.contain)
        else
          const Brand(large: true),
        const SizedBox(height: 14),
        const Intro('Learn Math.\nPlay. Progress.', '', center: true),
        const Art('castle', height: 140),
      ],
    );
  }

  Widget goals() {
    const labels = [
      'Build a strong math foundation',
      'Practice and improve my skills',
      'Challenge myself and compete',
    ];
    const icons = ['cap', 'rocket', 'trophy'];
    return AppPage(
      title: 'Learning goal',
      action: AppButton('Continue', () {
        widget.state.update(() => widget.state.goal = labels[choice]);
        open(context, '/onboarding/pace');
      }, icon: Icons.arrow_forward),
      children: [
        progress(1 / 3, count: 3),
        const SizedBox(height: 44),
        const Intro(
          'What’s your goal?',
          'Choose what fits you best.',
          center: true,
        ),
        ...List.generate(
          labels.length,
          (i) => AppRow(
            labels[i],
            icon: Art(icons[i], height: 31, width: 31),
            selected: choice == i,
            onTap: () => setState(() => choice = i),
          ),
        ),
        const SizedBox(height: 16),
        const Art('mascot', height: 110),
      ],
    );
  }

  Widget pace() => AppPage(
    title: 'Daily goal',
    action: AppButton('Continue', () => open(context, '/onboarding/reminders')),
    children: [
      progress(2 / 3, count: 3),
      const SizedBox(height: 25),
      const Intro(
        'How much time can you study?',
        'Choose a pace that fits your day.',
        icon: Icon(Icons.flag_outlined),
      ),
      ...[5, 10, 15].map(
        (minutes) => AppRow(
          '$minutes minutes',
          detail: minutes == 5
              ? 'A quick daily habit'
              : minutes == 10
              ? 'A little more practice'
              : 'Time for a full lesson',
          selected: widget.state.pace == minutes,
          onTap: () => widget.state.update(() => widget.state.pace = minutes),
        ),
      ),
    ],
  );

  Widget reminders() => AppPage(
    title: 'Reminders',
    action: AppActions(
      'Enable reminders',
      () {
        widget.state.update(() => widget.state.reminders = true);
        startAt(context, '/home');
      },
      secondary: 'Maybe later',
      onSecondary: () {
        widget.state.update(() => widget.state.reminders = false);
        startAt(context, '/home');
      },
    ),
    children: [
      progress(1, count: 3),
      const SizedBox(height: 25),
      const Intro(
        'Make time for math',
        'Pick a reminder time. You can also set this up later.',
        icon: Art('bell', height: 25),
      ),
      AppRow(
        'Reminder time',
        detail: widget.state.reminderTime,
        onTap: () async {
          final time = await showTimePicker(
            context: context,
            initialTime: const TimeOfDay(hour: 18, minute: 0),
          );
          if (time != null && mounted) {
            widget.state.update(
              () => widget.state.reminderTime = time.format(context),
            );
          }
        },
      ),
      const AppRow('Frequency', detail: 'Every day'),
    ],
  );

  Widget account() {
    final signup = widget.route == '/account/sign-up';
    final reset = widget.route == '/account/reset';
    final label = signup
        ? 'Create account'
        : reset
        ? 'Reset password'
        : 'Log in';
    return AppPage(
      title: label,
      action: AppActions(
        reset ? 'Send reset link' : label,
        () {
          if (!(form.currentState?.validate() ?? false)) return;
          if (reset) {
            replace(context, '/account/reset-sent');
          } else {
            widget.state.update(() {
              widget.state.email = email.trim();
              if (signup) widget.state.name = name.trim();
            });
            startAt(context, '/home');
          }
        },
        secondary: signup || reset ? 'Back to log in' : 'Create an account',
        onSecondary: () => signup || reset
            ? replace(context, '/account/login')
            : open(context, '/account/sign-up'),
      ),
      children: [
        Intro(
          signup
              ? 'Learn at your own pace'
              : reset
              ? 'Forgot your password?'
              : 'Welcome back',
          signup
              ? 'Keep your lessons and rewards together.'
              : reset
              ? 'Enter the email you use for Rabixia.'
              : 'Log in to continue your learning journey.',
          icon: Icon(reset ? Icons.lock_outline : Icons.person_outline),
        ),
        Form(
          key: form,
          child: Column(
            children: [
              if (signup)
                AppField(
                  'Name',
                  hint: 'Your name',
                  validator: requiredField,
                  onChanged: (text) => name = text,
                ),
              AppField(
                'Email address',
                hint: 'you@example.com',
                keyboard: TextInputType.emailAddress,
                validator: (text) =>
                    text != null &&
                        RegExp(
                          r'^[^\s@]+@[^\s@]+\.[^\s@]+$',
                        ).hasMatch(text.trim())
                    ? null
                    : 'Enter a valid email',
                onChanged: (text) => email = text,
              ),
              if (!reset)
                AppField(
                  'Password',
                  hint: 'At least 8 characters',
                  secret: hidePassword,
                  validator: (text) => (text?.length ?? 0) < 8
                      ? 'Use at least 8 characters'
                      : null,
                ),
            ],
          ),
        ),
        if (!reset)
          TextButton(
            onPressed: () => setState(() => hidePassword = !hidePassword),
            child: Text(hidePassword ? 'Show password' : 'Hide password'),
          ),
        if (!signup && !reset)
          TextButton(
            onPressed: () => open(context, '/account/reset'),
            child: const Text('Forgot password?'),
          ),
      ],
    );
  }
}
