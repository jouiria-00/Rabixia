# Rabixia | Group 23

Rabixia is Group 23's Flutter UI demo for learning mathematics. It includes a learning path, lesson player, practice and quizzes, rewards, a sample math assistant, scan review, equation graphs, and a notes marketplace.

[Original Figma design](https://www.figma.com/design/VB9QJkdZpmV3Dgv5nDwHZY/Rabixia-UI?node-id=131-542) · [Flutter handoff and owners](https://www.figma.com/design/VB9QJkdZpmV3Dgv5nDwHZY/Rabixia-UI?node-id=387-4)

| Home | Practice | Scan review |
| --- | --- | --- |
| ![Home](docs/home.png) | ![Practice](docs/practice.png) | ![Scan review](docs/scan.png) |

## Run it

Use Flutter 3.38.4 or a compatible Flutter version with Dart 3.10.3 or later. If you downloaded the ZIP, open the extracted `rabixia` folder. For GitHub, run `git clone https://github.com/jouiria-00/Rabixia.git` and open `Rabixia`.

```sh
flutter pub get
flutter devices
flutter run
```

Choose your phone or emulator from the device list. If you want a quick desktop preview, run `flutter run -d chrome`. To build an Android APK, run `flutter build apk --debug`. The file is `build/app/outputs/flutter-apk/app-debug.apk`.

## Download an APK from GitHub Actions

The **Build Android APK** workflow checks and builds Rabixia on pushes to `main` and on pull requests. To build it on demand, open **Actions**, select **Build Android APK**, and click **Run workflow**. Open a successful run and download **Rabixia-debug-apk** from **Artifacts**. Extract `app-debug.apk` from the ZIP to install it on an Android device.

## Where the Dart files are

| Folder or file | What to look for |
| --- | --- |
| `lib/main.dart` | The starting point. It calls `runApp`. |
| `lib/app.dart` | The app theme and the widget opened for each named route. |
| `lib/navigation/` | The numbered screen catalog, which also matches the PDF report. |
| `lib/shared/` | Theme, page layout, navigation bar, buttons, cards, fields, rows, status pages, and a widget preview. |
| `lib/data/` | Mock lesson, note and quiz models. It also holds session state and the local math examples. |
| `lib/features/onboarding/` | Launch, goals, reminders, sign-up, login, and recovery. |
| `lib/features/home/`, `profile/`, `progress/` | Dashboard, notifications, account settings, and rewards. |
| `lib/features/learning/`, `practice/` | Learning path, lesson player, quiz, challenge, and leaderboard. |
| `lib/features/agent/`, `graphs/`, `scan/` | Math assistant, graph previews, and the sample scan flow. |
| `lib/features/market/`, `seller/` | Browse notes, mock checkout, reader, upload, and listing management. |

Related designs use the same Dart widget with a different route or value. For example, quiz answer choices and wrong-answer feedback reuse one question layout. This keeps the features easier to read and change.

## How the app works

- **Open a screen.** Calls such as `open(context, '/lesson/notes')` use Flutter's named navigator. `screen_catalog.dart` lists the route and `app.dart` chooses its widget.
- **Change a value.** A form or tap updates a field with `setState` when only that screen needs it. `DemoState.update` updates values shared by multiple screens, such as experience points and saved notes.
- **Reuse a widget.** Add an `AppButton`, `AppRow`, `AppField` or `Panel` from `shared/widgets.dart`. Read the current colors and text styles from the theme so the change works in both light and dark mode.
- **Show a list.** Sample lessons, notes and questions live in `MockRepository`. A screen can display a list using `ListView.builder` or a category grid using `GridView.builder`.
- **Change the animation.** The original 4.2-second Fourier GIF plays from local assets. The brand marks, illustrations and icons come from isolated Figma vector artwork rendered as high-resolution PNGs with transparent margins. Skip opens the finished state. The finished image also serves as the reduced-motion fallback. The graph drawing and lesson steps use simple Flutter animation and timers.

## Try these paths before the discussion

1. **Ahmed:** Launch, choose a goal and study pace, then complete onboarding. Try the login form with an invalid email.
2. **Mostafa:** In Agent, enter `2x + 6 = 14`, save the result, then open a 2D or 3D graph.
3. **Halla:** Open home notifications, mark them read, and switch dark mode in Settings.
4. **Jouiria:** Open Path and Chapter, try a locked lesson, then play Lesson 3 and save its notes. Complete a practice round and check that Continue Learning opens Lesson 4 with its own example.
5. **Farah:** Start Practice, submit a wrong answer for a hint, then check the correct one. Open the weekly and all-time leaderboard.
6. **Mariam:** View rewards and progress, then search or filter Marketplace listings.
7. **Shaza:** Open Agent → Scan & Solve. Capture the sample, review the recognized expression, and read its solution.
8. **Rana:** Try checkout and reopen a note in My Notes. Use the sample PDF to publish, edit, or remove a listing.

The camera, email, payment, reminder and upload screens use local demo flows. The app uses no APIs, backend or database. Close the app to reset session data. Graphs support `y = x²`, `y = sin(x)` and `z = x² + y²`. The solver handles simple one-variable linear equations and the sample integral.

## Check your changes

```sh
dart format lib test
flutter analyze
flutter test
```

For the report capture, run `flutter test --dart-define=CAPTURE_SCREENS=true`. It writes one app capture per catalog entry to `build/phase2-captures/`. Tests check the main onboarding, practice, account, purchase and scan journeys, and render the catalog at phone sizes.

The [Group 23 Phase 2 report](docs/Group23_Phase2.pdf) contains the ownership table and the Figma versus Flutter comparisons. For the GitHub workflow bonus, each member can create a feature branch, commit a change they can explain, push the branch, and open a pull request from their own account.
