# Changelog

All notable commit-by-commit progressions for this project are documented in this file (most recent first).

---

## [7694587] - 2026-12-29 19:14:52 IST

- **Progression**: `7f4c694` --> `d8cb406` --> `7694587`
- **Old Commit Hash**: `7f4c694` (changelog commit: `d8cb406`)
- **New Commit Hash**: `7694587`
- **Timestamp (IST)**: `2026-12-29 19:14:52 IST`
- **Commit Message**: `feat: add clean Flutter architecture`

### Progression Summary
Added core, models, providers, services, screens, widgets, routes, theme and utils folders to awareva_app/lib. Added the same clean architecture folder set to Source-Code/lib. Preserved all existing source files and added only empty tracked placeholders for the new directories.

---

## [7f4c694] - 2026-12-29 15:32:47 IST

- **Progression**: `fd3694a` --> `adf9e98` --> `7f4c694`
- **Old Commit Hash**: `fd3694a`
- **New Commit Hash**: `7f4c694`
- **Timestamp (IST)**: `2026-12-29 15:32:47 IST`
- **Commit Message**: `feat: add quick reference screen`

### Progression Summary
Reworked awareva_app/lib/screens/quick_reference_screen.dart into a compact revision view with only key points and law references.
Removed the summary block and tightened spacing, icons and gold law tiles, keeping the Back to topic button.
flutter analyze reported no issues and the widget test passes.

### Keylogger Report
The newest log, 2026-12-29__15-03-09.log, recorded the prompt asking for a compact Quick Reference screen with only key points and law references.
It shows the analyze step and quick reference commit message.
The next bookmark-toggle prompt is also being typed; setup and the keylogger source were not modified.

---

## [fd3694a] - 2026-12-29 15:30:39 IST

- **Progression**: `c3787fd` --> `9c201a1` --> `fd3694a`
- **Old Commit Hash**: `c3787fd`
- **New Commit Hash**: `fd3694a`
- **Timestamp (IST)**: `2026-12-29 15:30:39 IST`
- **Commit Message**: `feat: wire quiz from topic detail`

### Progression Summary
Updated TopicDetailScreen to check for sample questions and wire Test your knowledge to the QuizScreen route.
When a topic has no quiz, the button is disabled and labelled Quiz coming soon.
_app.dart now passes the filtered question list to QuizScreen and guards against empty quizzes; flutter analyze reported no issues.

### Keylogger Report
The newest log, 2026-12-29__15-03-09.log, recorded the prompt to wire Test your knowledge and disable it when no quiz exists.
It shows the analyze step and quiz-wiring commit message.
The next quick-reference prompt is also being typed; setup and the keylogger source were not modified.

---

## [c3787fd] - 2026-12-29 15:30:00 IST

- **Progression**: `caac7f9` --> `19d36f4` --> `c3787fd`
- **Old Commit Hash**: `caac7f9`
- **New Commit Hash**: `c3787fd`
- **Timestamp (IST)**: `2026-12-29 15:30:00 IST`
- **Commit Message**: `feat: add quiz scoring and results`

### Progression Summary
Extracted the final quiz summary into awareva_app/lib/screens/quiz_result_screen.dart with score, percentage, tiered message, retry and back actions.
Updated QuizScreen to await setBestScore in AppState, show a New best score badge and reset state on retry.
flutter analyze reported no issues and the widget test passes.

### Keylogger Report
The newest log, 2026-12-29__15-03-09.log, recorded the prompt for quiz scoring, a final results screen and saving the best score in AppState.
It shows the analyze step and quiz scoring commit message.
The next prompt on wiring Test your knowledge is also being typed; setup and the keylogger source were not modified.

---

## [caac7f9] - 2026-12-29 15:27:30 IST

- **Progression**: `0ab6959` --> `987a10d` --> `caac7f9`
- **Old Commit Hash**: `0ab6959`
- **New Commit Hash**: `caac7f9`
- **Timestamp (IST)**: `2026-12-29 15:27:30 IST`
- **Commit Message**: `feat: add quiz screen UI`

### Progression Summary
Replaced the placeholder QuizScreen with a one-question-at-a-time flow showing four options, a progress bar and a Question X of Y label.
Added green/red answer feedback with the correct answer and explanation, plus a Next button that unlocks after answering.
Added a score summary with percentage, retake/back actions and best-score persistence; flutter analyze is clean and the widget test passes.

### Keylogger Report
The newest log, 2026-12-29__15-03-09.log, recorded the prompt requesting the quiz screen UI with one question at a time, progress label, feedback and Next button.
It shows the analyze step and quiz UI commit message.
The next scoring/result prompt is also being typed; setup and the keylogger source were not modified.

---

## [0ab6959] - 2026-12-29 15:25:50 IST

- **Progression**: `5abffa5` --> `c7f48fa` --> `0ab6959`
- **Old Commit Hash**: `5abffa5`
- **New Commit Hash**: `0ab6959`
- **Timestamp (IST)**: `2026-12-29 15:25:50 IST`
- **Commit Message**: `feat: wire screen navigation`

### Progression Summary
Added awareva_app/lib/app.dart with AwarevaApp owning and loading AppState and pushing screens via MaterialPageRoute.
Wired Welcome -> TopicList -> TopicDetail -> Quiz and QuickReference routes with working back navigation.
Added placeholder QuizScreen and QuickReferenceScreen, simplified main.dart and updated the widget test; flutter analyze is clean and the test passes.

### Keylogger Report
The newest log, 2026-12-29__15-03-09.log, recorded the prompt to wire MaterialPageRoute navigation from welcome through topics and detail to quiz or reference.
It shows the analyze step and navigation-wiring commit message.
The next quiz-screen prompt is also being typed; setup and the keylogger source were not modified.

---

## [5abffa5] - 2026-12-29 15:23:41 IST

- **Progression**: `43c41cb` --> `c95e2e1` --> `5abffa5`
- **Old Commit Hash**: `43c41cb`
- **New Commit Hash**: `5abffa5`
- **Timestamp (IST)**: `2026-12-29 15:23:41 IST`
- **Commit Message**: `feat: add topic detail screen`

### Progression Summary
Added awareva_app/lib/screens/topic_detail_screen.dart showing title, category, summary, explanation, examples, key points and law references.
Added Test your knowledge and Quick Reference buttons, with the latter opening a built-in revision bottom sheet by default.
Added a live bookmark star toggle in the app bar backed by AppState; flutter analyze reported no issues.

### Keylogger Report
The newest log, 2026-12-29__15-03-09.log, recorded the prompt requesting the Topic Detail Screen with all topic sections, both action buttons and bookmark toggle.
It shows the analyze step and topic detail commit message.
The next navigation-wiring prompt is also being typed; setup and the keylogger source were not modified.

---

## [43c41cb] - 2026-12-29 15:22:35 IST

- **Progression**: `5881a1c` --> `bee950e` --> `43c41cb`
- **Old Commit Hash**: `5881a1c`
- **New Commit Hash**: `43c41cb`
- **Timestamp (IST)**: `2026-12-29 15:22:35 IST`
- **Commit Message**: `feat: add topic list screen`

### Progression Summary
Added awareva_app/lib/screens/topic_list_screen.dart with a search bar, category filter chips and a scrollable topic card list.
Each card shows the category, title, two-line summary, read time, a tappable bookmark star and a progress badge.
Uses AppState for live bookmarks and best scores plus ProgressHelpers for status, with an empty state for no matches; flutter analyze reported no issues.

### Keylogger Report
The newest log, 2026-12-29__15-03-09.log, recorded the prompt asking for the Topic List Screen with search, category chips, topic cards, bookmark star and progress badge.
It shows the analyze step and topic list commit message.
The next topic-details prompt is also being typed; setup and the keylogger source were not modified.

---

## [5881a1c] - 2026-12-29 15:21:12 IST

- **Progression**: `6d887bf` --> `75dc516` --> `5881a1c`
- **Old Commit Hash**: `6d887bf`
- **New Commit Hash**: `5881a1c`
- **Timestamp (IST)**: `2026-12-29 15:21:12 IST`
- **Commit Message**: `feat: add welcome screen`

### Progression Summary
Added awareva_app/lib/screens/welcome_screen.dart with a navy gradient layout, shield icon and the Awareva name.
Shows the tagline "Know your rights. Learn Safety." and an Explore Topics button with an onExplore callback.
flutter analyze reported no issues.

### Keylogger Report
The newest log, 2026-12-29__15-03-09.log, recorded the prompt asking for the Welcome Screen with app name, tagline, shield icon and Explore Topics button.
It shows the analyze step and welcome screen commit message.
The next topic-list prompt is also being typed; setup and the keylogger source were not modified.

---

## [6d887bf] - 2026-12-29 15:19:54 IST

- **Progression**: `563230f` --> `a232394` --> `6d887bf`
- **Old Commit Hash**: `563230f`
- **New Commit Hash**: `6d887bf`
- **Timestamp (IST)**: `2026-12-29 15:19:54 IST`
- **Commit Message**: `feat: add shared UI components`

### Progression Summary
Added three shared widgets under awareva_app/lib/widgets: AppTextInput, AppButton and StatusBadge.
AppButton enforces a 44px minimum tap target with primary, secondary, outline and danger variants plus loading state.
StatusBadge provides Completed, In progress and Not started styles via the shared theme colors; flutter analyze reported no issues.

### Keylogger Report
The newest log, 2026-12-29__15-03-09.log, recorded the prompt requesting AppTextInput, AppButton with a 44px tap target and StatusBadge.
It shows the analyze step and shared UI components commit message.
The next welcome-screen prompt is also being typed; setup and the keylogger source were not modified.

---

## [563230f] - 2026-12-29 15:18:49 IST

- **Progression**: `d7fa21f` --> `c9139b3` --> `563230f`
- **Old Commit Hash**: `d7fa21f`
- **New Commit Hash**: `563230f`
- **Timestamp (IST)**: `2026-12-29 15:18:49 IST`
- **Commit Message**: `feat: add validation helpers.`

### Progression Summary
Added awareva_app/lib/utils/validation_helpers.dart with form validators for required, minimum length, safe text and email fields.
Added quiz answer validation plus safe integer/double parsing, clamping and input sanitizing.
flutter analyze reported no issues.

### Keylogger Report
The newest log, 2026-12-29__15-03-09.log, recorded the prompt asking for validation helpers for quiz and form fields.
It shows the safe input checks, analyze step and validation commit message.
The next prompt about shared UI widgets is also being typed; setup and the keylogger source were not modified.

---

## [d7fa21f] - 2026-12-29 15:17:58 IST

- **Progression**: `9f4eeda` --> `fdf161c` --> `d7fa21f`
- **Old Commit Hash**: `9f4eeda`
- **New Commit Hash**: `d7fa21f`
- **Timestamp (IST)**: `2026-12-29 15:17:58 IST`
- **Commit Message**: `feat: add progress utilities`

### Progression Summary
Added awareva_app/lib/utils/progress_helpers.dart with the TopicStatus enum (Not started, In progress, Completed).
Implemented getQuizPercentage, formatScore and getTopicStatus with clamping and safe handling of zero-question quizzes.
flutter analyze reported no issues.

### Keylogger Report
The newest log, 2026-12-29__15-03-09.log, recorded the prompt requesting getQuizPercentage, formatScore and getTopicStatus helpers.
It shows the three requested statuses, the analyze step and the progress utilities commit message.
The next validation-helpers prompt is also being typed; setup and the keylogger source were not modified.

---

## [9f4eeda] - 2026-12-29 15:15:25 IST

- **Progression**: `02e6b30` --> `22c8313` --> `9f4eeda`
- **Old Commit Hash**: `02e6b30`
- **New Commit Hash**: `9f4eeda`
- **Timestamp (IST)**: `2026-12-29 15:15:25 IST`
- **Commit Message**: `feat: persist bookmarks and scores locally`

### Progression Summary
Added awareva_app/lib/services/local_storage.dart to save and load bookmarks and best scores as one JSON document in SharedPreferences.
Handled corrupt JSON, wrong types and storage exceptions by falling back to empty state, and exposed lastSaveError on AppState.
Refactored AppState to use LocalStorage for load, toggleBookmark and setBestScore; flutter analyze reported no issues.

### Keylogger Report
The newest log, 2026-12-29__15-03-09.log, recorded the prompt asking for SharedPreferences JSON storage with error handling.
It shows the requested save/load behavior, analyze run and persist commit message.
The next prompt about progress helpers is also being typed; setup and the keylogger source were not modified.

---

## [02e6b30] - 2026-12-29 15:14:07 IST

- **Progression**: `488c8ab` --> `0f391ef` --> `02e6b30`
- **Old Commit Hash**: `488c8ab`
- **New Commit Hash**: `02e6b30`
- **Timestamp (IST)**: `2026-12-29 15:14:07 IST`
- **Commit Message**: `feat: add awareva app state`

### Progression Summary
Added awareva_app/lib/state/app_state.dart with a ChangeNotifier AppState for bookmarks and best quiz scores.
Implemented load, isBookmarked, toggleBookmark, getBestScore and setBestScore, persisted through SharedPreferences.
flutter analyze reported no issues.

### Keylogger Report
The newest log, 2026-12-29__15-03-09.log, recorded the prompt requesting ChangeNotifier AppState with bookmarks and best scores.
It shows the toggleBookmark, setBestScore and getBestScore methods plus analyze and commit.
The next prompt about JSON storage is also being typed; setup and the keylogger source were not modified.

---

## [488c8ab] - 2026-12-29 15:13:13 IST

- **Progression**: `535a47e` --> `293fbe3` --> `488c8ab`
- **Old Commit Hash**: `535a47e`
- **New Commit Hash**: `488c8ab`
- **Timestamp (IST)**: `2026-12-29 15:13:13 IST`
- **Commit Message**: `feat: add sample question`

### Progression Summary
Added awareva_app/lib/data/sample_questions.dart with 24 quiz questions covering all six sample legal topics.
Each question has four options, a correctIndex, a plain-language explanation and a difficulty level.
Made the question list non-const so constructor assertions on options and correctIndex run at runtime; flutter analyze reported no issues.

### Keylogger Report
The newest log, 2026-12-29__15-03-09.log, recorded the prompt asking for sample quiz questions with four options and explanations.
It also shows the next prompt being typed after the commit request.
The recorded activity matches this quiz-question commit; setup and the keylogger source were not modified.

---

## [535a47e] - 2026-12-29 15:10:27 IST

- **Progression**: `693f2d1` --> `9569858` --> `535a47e`
- **Old Commit Hash**: `693f2d1`
- **New Commit Hash**: `535a47e`
- **Timestamp (IST)**: `2026-12-29 15:10:27 IST`
- **Commit Message**: `feat: add sample legal topics`

### Progression Summary
Added awareva_app/lib/data/sample_topics.dart with six legal awareness topics: workplace safety, online rights, consumer protection, traffic rules, harassment and reporting, and right to information.
Extended the Topic model with explanation, examples, key points and law references, with JSON support.
Each sample topic carries a summary, explanation, real-life examples, takeaways and the relevant Indian laws; flutter analyze reported no issues.

### Keylogger Report
The newest log, 2026-12-29__15-03-09.log, recorded the prompt listing all six legal awareness topics.
It shows the requested summaries, explanations, examples, key points and law references plus analyze and commit.
That matches this commit; setup and the keylogger source were not modified.

---

## [693f2d1] - 2026-12-29 15:08:39 IST

- **Progression**: `65624b0` --> `928fc99` --> `693f2d1`
- **Old Commit Hash**: `65624b0`
- **New Commit Hash**: `693f2d1`
- **Timestamp (IST)**: `2026-12-29 15:08:39 IST`
- **Commit Message**: `feat: add topic and quiz models`

### Progression Summary
Added the immutable Topic model with id, title, category, summary, read time and lesson count.
Added the QuizQuestion model with options, correct answer, explanation and easy/medium/hard difficulty.
Both models support JSON serialization, and flutter analyze reported no issues.

### Keylogger Report
The newest log, 2026-12-29__15-03-09.log, recorded the prompt to create Topic and QuizQuestion models.
It shows the request for both models followed by flutter analyze and a feat commit message.
That matches this commit; setup and the keylogger source were not modified.

---

## [65624b0] - 2026-12-29 15:07:41 IST

- **Progression**: `278cb7b` --> `e7157ab` --> `65624b0`
- **Old Commit Hash**: `278cb7b`
- **New Commit Hash**: `65624b0`
- **Timestamp (IST)**: `2026-12-29 15:07:41 IST`
- **Commit Message**: `feat: add awareva theme`

### Progression Summary
Added awareva_app/lib/theme/app_theme.dart with a legal navy palette and light and dark Material 3 themes.
Defined teal and gold accents plus success, warning, danger and info status colors.
Wired AppTheme.light and AppTheme.dark into MaterialApp in main.dart and confirmed flutter analyze is clean.

### Keylogger Report
The newest log, 2026-12-29__15-03-09.log, recorded the prompt asking for the legal navy theme.
It shows the request for teal, gold and status colors in app_theme.dart followed by analyze and commit.
That matches this theme commit; setup and the keylogger source were not modified.

---

## [278cb7b] - 2026-12-29 15:06:19 IST

- **Progression**: `bb30d78` --> `0d58425` --> `278cb7b`
- **Old Commit Hash**: `bb30d78`
- **New Commit Hash**: `278cb7b`
- **Timestamp (IST)**: `2026-12-29 15:06:19 IST`
- **Commit Message**: `feat: scaffold awareva flutter project`

### Progression Summary
Created the awareva_app Flutter project scaffold with Android, web, desktop and iOS targets.
Added the shared_preferences dependency and its platform plugins to the app pubspec.
Verified the new project with flutter analyze, which reported no issues.

### Keylogger Report
The newest log, 2026-12-29__15-03-09.log, recorded the prompt asking for the awareva_app scaffold.
It shows the typed request to create the Flutter project, add shared_preferences, analyze and commit.
That matches this scaffold commit; the setup folder and keylogger source were not modified.

---

## [e30188f] - 2026-12-29 12:09:10 IST

- **Progression**: `66c7859` --> `d0e0a08` --> `e30188f`
- **Old Commit Hash**: `d0e0a08`
- **New Commit Hash**: `e30188f`
- **Timestamp (IST)**: `2026-12-29 12:09:10 IST`
- **Commit Message**: `feat(ui): add app shell and navigation`

### Progression Summary
Created the Flutter Android and web scaffold for the RainWater Calculator.
Added a Material 3 app shell with bottom navigation and light/dark theme foundations.
Captured the first working dashboard state and added a navigation widget test.

### Keylogger Report
No keylogger log file is currently available in setup/keylogger/Windows/logs/.
No keylogger activity could be compared with this M1 app-shell checkpoint.
The keylogger remains source-only and is not being reported as running or logging.

---

## [66c7859] - 2026-12-29 12:09:10 IST

- **Progression**: `050b375` --> `66c7859`
- **Old Commit Hash**: `050b375`
- **New Commit Hash**: `66c7859`
- **Timestamp (IST)**: `2026-12-29 12:09:10 IST`
- **Commit Message**: `docs: add RainWater Calculator implementation plan`

### Progression Summary
Defined the RainWater Calculator goal, screens, navigation, and offline persistence model.
Added milestones for the app shell, calculator, history, dashboard, guide, settings, and verification.
Recorded the target six screenshots and identified Flutter SDK and Android toolchain as setup risks.

### Keylogger Report
No keylogger log file is currently available in setup/keylogger/Windows/logs/.
No keylogger activity could be compared with this documentation-only checkpoint.
The keylogger remains source-only and is not being reported as running or logging.

---

## [a2b4a70] - 2026-12-10 23:51:22 IST

- **Progression**: `a46535e` --> `57bde24` --> `a2b4a70`
- **Old Commit Hash**: `a46535e`
- **New Commit Hash**: `a2b4a70`
- **Timestamp (IST)**: `2026-12-10 23:51:22 IST`
- **Commit Message**: `chore(template): single-copy agent layout and 5-step build prompt`

### Progression Summary
Removed the duplicate root .agents/, keylogger/ and .opencode/commands copies so setup/ is the single home for the agent.
Added a root opencode.json that registers the nested skill, loads setup/AGENTS.md and defines /commit from setup/COMMIT_COMMAND.md.
Renamed the app folder SRC/ to Source-Code/ and rewrote PROMPT.md as a five-step build plan with commit checkpoints, screenshots, APK and AAB output.
Deleted the 53.63 MB apk/app-release.apk artifact and repointed setup docs, SKILL.md and update_changelog.py to setup/ paths.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-10__22-20-26.log (6.8 KB) covers this session in VS Code on application-02.
It records the OpenCode chat asking which files matter, the request to stop duplicating the agent, and the SRC to Source-Code rename.
It also shows edits to PROMPT.md, README.md and COMMIT_COMMAND.md, plus typing /commit.
A newer log, 2026-12-10__23-00-00.log, is empty, and no root keylogger/ logs exist because that folder was removed.

---

## [a46535e] - 2026-12-10 22:34:40 IST

- **Progression**: `None (Initial Commit)` --> `a46535e`
- **Old Commit Hash**: `None (Initial Commit)`
- **New Commit Hash**: `a46535e`
- **Timestamp (IST)**: `2026-12-10 22:34:40 IST`
- **Commit Message**: `first commit on the opencode`

### Progression Summary
Added the commit-progression-changelog-builder skill and the /commit slash command.
Documented the mandatory two-commit changelog workflow in AGENTS.md and PROMPT.md.
Promoted the keylogger to keylogger/ with logs/.gitkeep tracked and binaries/logs ignored.
Captured the initial project template (docs, assets, APK) in the repository's first commit.

### Keylogger Report
keylogger/Windows/logs/ contains only .gitkeep; no promoted-keylogger .log exists for this session.
The active keylogger is klog_main.exe (pid 11636) running from setup/keylogger/Windows/, writing to setup logs.
Its newest log, 2026-12-10__22-20-26.log, records the VS Code edits and git add/commit typing behind this commit.
No root-path keylog matched this commit; start the promoted keylogger/Windows copy to populate that folder.

---
