import 'package:flutter/material.dart';
import 'theme.dart';

void open(BuildContext context, String route) =>
    Navigator.pushNamed(context, route);
void replace(BuildContext context, String route) =>
    Navigator.pushReplacementNamed(context, route);
void startAt(BuildContext context, String route) {
  final keepHome = [
    '/path',
    '/agent/empty',
    '/market',
    '/profile',
  ].contains(route);
  Navigator.pushNamedAndRemoveUntil(
    context,
    route,
    (page) => keepHome && page.settings.name == '/home',
  );
}

void message(BuildContext context, String text) =>
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

class Art extends StatelessWidget {
  const Art(this.name, {super.key, this.height = 80, this.width, this.color});
  final String name;
  final double height;
  final double? width;
  final Color? color;

  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/images/$name.png',
    height: height,
    width: width,
    fit: BoxFit.contain,
    filterQuality: FilterQuality.high,
    color: color,
    colorBlendMode: color == null ? null : BlendMode.srcIn,
  );
}

class Brand extends StatelessWidget {
  const Brand({super.key, this.large = false});
  final bool large;

  @override
  Widget build(BuildContext context) {
    if (large) {
      return const Column(
        children: [
          Art('mascot', height: 138),
          SizedBox(height: 12),
          Art('wordmark', height: 50),
        ],
      );
    }
    return const Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Art('rabbit', height: 40),
        SizedBox(width: 9),
        Art('wordmark', height: 26),
      ],
    );
  }
}

class AppPage extends StatelessWidget {
  const AppPage({
    super.key,
    required this.children,
    this.title,
    this.header,
    this.action,
    this.trailing,
    this.tab,
    this.center = false,
  });
  final List<Widget> children;
  final String? title;
  final Widget? header;
  final Widget? action;
  final Widget? trailing;
  final int? tab;
  final bool center;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: title == null && header == null
        ? null
        : AppBar(
            automaticallyImplyLeading: tab == null,
            title: header ?? Text(title!),
            actions: trailing == null ? null : [trailing!],
          ),
    body: SafeArea(
      bottom: tab == null,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 550),
          child: Column(
            children: [
              Expanded(
                child: LayoutBuilder(
                  builder: (context, space) => SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: (space.maxHeight - 28).clamp(
                          0.0,
                          double.infinity,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: center
                            ? MainAxisAlignment.center
                            : MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: children,
                      ),
                    ),
                  ),
                ),
              ),
              if (action != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 12),
                  child: action,
                ),
            ],
          ),
        ),
      ),
    ),
    bottomNavigationBar: tab == null
        ? null
        : Align(
            alignment: Alignment.bottomCenter,
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 550),
              child: AppTabs(index: tab!),
            ),
          ),
  );
}

class AppTabs extends StatelessWidget {
  const AppTabs({super.key, required this.index});
  final int index;

  @override
  Widget build(BuildContext context) {
    const routes = ['/home', '/path', '/agent/empty', '/market', '/profile'];
    const icons = ['home', 'path', 'rabbit', 'market', 'profile'];
    const labels = ['Home', 'Path', 'Agent', 'Market', 'Profile'];
    final colors = Theme.of(context).colorScheme;
    return NavigationBar(
      height: 66,
      backgroundColor: colors.surface,
      indicatorColor: colors.secondaryContainer,
      selectedIndex: index,
      onDestinationSelected: (i) {
        if (index != i) startAt(context, routes[i]);
      },
      destinations: List.generate(
        labels.length,
        (i) => NavigationDestination(
          icon: Art(
            icons[i],
            height: 23,
            width: 23,
            color: colors.onSurfaceVariant,
          ),
          selectedIcon: Art(
            icons[i],
            height: 23,
            width: 23,
            color: colors.primary,
          ),
          label: labels[i],
        ),
      ),
    );
  }
}

class AppButton extends StatelessWidget {
  const AppButton(this.label, this.onTap, {super.key, this.icon});
  final String label;
  final VoidCallback? onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(30),
      gradient: onTap == null
          ? null
          : const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [brightOrange, orange],
            ),
      color: onTap == null
          ? Theme.of(context).colorScheme.outlineVariant
          : null,
    ),
    child: TextButton(
      style: TextButton.styleFrom(
        foregroundColor: white,
        minimumSize: const Size.fromHeight(56),
        shape: const StadiumBorder(),
      ),
      onPressed: onTap,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Icon(icon, size: 20),
            ),
          Flexible(child: Text(label, textAlign: TextAlign.center)),
        ],
      ),
    ),
  );
}

class AppActions extends StatelessWidget {
  const AppActions(
    this.label,
    this.onTap, {
    super.key,
    this.secondary,
    this.onSecondary,
  });
  final String label;
  final VoidCallback? onTap;
  final String? secondary;
  final VoidCallback? onSecondary;
  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      AppButton(label, onTap),
      if (secondary != null)
        TextButton(onPressed: onSecondary, child: Text(secondary!)),
    ],
  );
}

class Panel extends StatelessWidget {
  const Panel({
    super.key,
    required this.child,
    this.tint = false,
    this.onTap,
    this.selected = false,
  });
  final Widget child;
  final bool tint;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      color: tint || selected ? colors.secondaryContainer : colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(17),
        side: BorderSide(
          color: selected ? colors.primary : colors.outlineVariant,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(17),
        onTap: onTap,
        child: Padding(padding: const EdgeInsets.all(14), child: child),
      ),
    );
  }
}

class AppRow extends StatelessWidget {
  const AppRow(
    this.title, {
    super.key,
    this.detail,
    this.icon,
    this.onTap,
    this.selected = false,
  });
  final String title;
  final String? detail;
  final Widget? icon;
  final VoidCallback? onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) => Panel(
    onTap: onTap,
    selected: selected,
    child: Row(
      children: [
        if (icon != null)
          Padding(padding: const EdgeInsets.only(right: 12), child: icon),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleMedium),
              if (detail != null)
                Text(detail!, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
        if (selected)
          Icon(Icons.check_circle, color: Theme.of(context).colorScheme.primary)
        else if (onTap != null)
          const Icon(Icons.chevron_right, size: 20),
      ],
    ),
  );
}

class Intro extends StatelessWidget {
  const Intro(
    this.title,
    this.body, {
    super.key,
    this.icon,
    this.center = false,
  });
  final String title;
  final String body;
  final Widget? icon;
  final bool center;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: center
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        if (icon != null)
          Container(
            width: center ? 102 : 54,
            height: center ? 102 : 54,
            margin: const EdgeInsets.only(bottom: 24),
            decoration: BoxDecoration(
              color: theme.colorScheme.secondaryContainer,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Center(child: icon),
          ),
        Text(
          title,
          style: theme.textTheme.headlineMedium,
          textAlign: center ? TextAlign.center : TextAlign.start,
        ),
        const SizedBox(height: 12),
        Text(
          body,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
          textAlign: center ? TextAlign.center : TextAlign.start,
        ),
        const SizedBox(height: 22),
      ],
    );
  }
}

class StatusPage extends StatelessWidget {
  const StatusPage({
    super.key,
    required this.title,
    required this.heading,
    required this.description,
    required this.icon,
    required this.action,
    this.busy = false,
  });
  final String title;
  final String heading;
  final String description;
  final Widget icon;
  final Widget action;
  final bool busy;
  @override
  Widget build(BuildContext context) => AppPage(
    title: title,
    center: true,
    action: action,
    children: [
      Intro(heading, description, icon: icon, center: true),
      if (busy)
        const Center(
          child: SizedBox.square(
            dimension: 27,
            child: CircularProgressIndicator(strokeWidth: 3),
          ),
        ),
    ],
  );
}

class AppField extends StatelessWidget {
  const AppField(
    this.label, {
    super.key,
    this.hint,
    this.controller,
    this.initialValue,
    this.validator,
    this.keyboard,
    this.secret = false,
    this.onChanged,
    this.lines = 1,
  });
  final String label;
  final String? hint;
  final TextEditingController? controller;
  final String? initialValue;
  final String? Function(String?)? validator;
  final TextInputType? keyboard;
  final bool secret;
  final void Function(String)? onChanged;
  final int lines;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextFormField(
      controller: controller,
      initialValue: initialValue,
      validator: validator,
      keyboardType: keyboard,
      obscureText: secret,
      maxLines: lines,
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        alignLabelWithHint: lines > 1,
      ),
    ),
  );
}

Widget progress(double value, {int count = 0}) {
  if (count == 0) {
    return LinearProgressIndicator(
      value: value,
      minHeight: 8,
      borderRadius: BorderRadius.circular(10),
    );
  }
  return Row(
    children: List.generate(
      count,
      (i) => Expanded(
        child: Padding(
          padding: const EdgeInsets.only(right: 3),
          child: LinearProgressIndicator(
            value: i < value * count ? 1 : 0,
            minHeight: 8,
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
    ),
  );
}

class Equation extends StatelessWidget {
  const Equation(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Panel(
    tint: true,
    child: Center(
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
          fontFamily: 'Math',
          fontWeight: FontWeight.normal,
        ),
      ),
    ),
  );
}

String? requiredField(String? value) =>
    value == null || value.trim().isEmpty ? 'Please enter a value' : null;
