# Vesper

<img width="1280" height="640" alt="Vesper-GitHub-Social-Template" src="https://github.com/user-attachments/assets/41f5dfcb-d5d1-4b61-8d48-5fb46d56ac63" />


## Overview

Vesper is a cross-platform video streaming mobile application built with Flutter. It connects to the Vesper API to provide account authentication, a personalized video feed, short-form video playback, long-form video playback, categories, and continuous feed pagination.

### Key features

- User sign-up, account verification, login, and session restoration
- Browse and refresh the video feed
- Filter content by category or watch short-form videos
- Stream long-form videos and shorts
- View the next videos in a playback queue
- Persistent authentication tokens and HTTP cookies
- Light and dark themes based on system settings

### Tech stack

- Flutter
- Dart
- BLoC for state management
- Dio for API requests
- Flutter Secure Storage for authentication data
- Better Player Plus for video playback
- Flutter Dotenv for environment configuration

---

## User instructions

### Install the app

Install Vesper on an Android or iOS device from an official release distributed by the project maintainers.

### Use the app

1. Open Vesper.
2. Create an account or log in with your email and password.
3. Complete account verification when prompted.
4. Browse videos on the Home tab.
5. Use the category controls or open the Shorts tab to find content.
6. Tap a video to open the player.
7. Use the player controls to play, pause, seek, or switch to picture-in-picture where supported.
8. Pull down on the feed to refresh the available videos.

Search, notifications, uploads, and profile actions are represented in the interface but are still dependent on additional implementation or API support.

---

## Developer instructions

### Prerequisites

- Flutter SDK
- Dart SDK, included with Flutter
- Android Studio or an Android/iOS-compatible IDE such as Visual Studio Code
- An Android emulator, iOS simulator, or physical device
- Access to a running Vesper API

Install Flutter using the official [Flutter installation guide](https://docs.flutter.dev/get-started/install). Confirm the setup:

```bash
flutter doctor
```

### Installation

1. Clone the repository:

   ```bash
   git clone https://github.com/morikeli/Vesper.git
   cd Vesper
   ```

2. Create a `.env` file in the project root if it does not already exist:

   ```env
   API_BASE_URL=https://your-vesper-api.example.com
   ```

   `API_BASE_URL` is required. Do not commit real credentials or environment-specific secrets.

3. Install dependencies:

   ```bash
   flutter pub get
   ```

4. Run the app:

   ```bash
   flutter run
   ```

### Project structure

The project uses a feature-oriented architecture:

```text
.
├── android/       # Android platform project
├── assets/
│   ├── fonts/     # Application font families
│   └── icons/     # SVG and icon assets
│
├── build/         # Generated build output
├── ios/           # iOS platform project
├── lib/
│   ├── core/
│   │   ├── constants/     # Shared icons and application constants
│   │   ├── network/       # API client and network error handling
│   │   ├── routes/        # Named application routes
│   │   ├── storage/       # Secure authentication token storage
│   │   └── utils/         # Shared application utilities
│   │
│   ├── features/
│   │   ├── auth/
│   │   │   ├── data/                  # Authentication API data sources, models, and repositories
│   │   │   │   ├── datasources/       # Remote authentication API access
│   │   │   │   ├── models/            # Authentication API response models
│   │   │   │   └── repositories/      # Authentication repository implementations
│   │   │   │
│   │   │   ├── domain/                # Authentication repository contracts
│   │   │   │   └── repositories/      # Authentication repository interfaces
│   │   │   │
│   │   │   └── presentation/          # Authentication UI and state management
│   │   │       ├── bloc/              # Authentication events, states, and BLoC
│   │   │       ├── views/             # Login, sign-up, OTP, and auth gate screens
│   │   │       └── widgets/           # Reusable authentication components
│   │   │           └── otp/           # OTP input and resend components
│   │   ├── home/
│   │   │   ├── data/                  # Video feed API data sources, models, and repositories
│   │   │   │   ├── datasources/       # Remote video feed API access
│   │   │   │   ├── models/            # Video and feed pagination models
│   │   │   │   └── repositories/      # Home repository implementations
│   │   │   │
│   │   │   ├── domain/                # Home repository contracts
│   │   │   │   └── repositories/      # Home repository interfaces
│   │   │   │
│   │   │   └── presentation/          # Video feed UI and state management
│   │   │       ├── bloc/              # Feed events, states, and BLoC
│   │   │       ├── views/             # Home screen
│   │   │       └── widgets/           # Feed cards, navigation, headers, and skeletons
│   │   │   
│   │   └── playback/
│   │       ├── data/                  # Playback API data sources, models, and repositories
│   │       │   ├── datasources/       # Remote playback API access
│   │       │   ├── models/            # Playback and video view models
│   │       │   └── repositories/      # Playback repository implementations
│   │       │
│   │       ├── domain/                # Playback repository contracts
│   │       │   └── repositories/      # Playback repository interfaces
│   │       │
│   │       └── presentation/          # Video playback UI and state management
│   │           ├── bloc/              # Playback events, states, and BLoC
│   │           ├── controllers/       # Playback coordination and player control
│   │           ├── physics/           # Custom shorts scrolling behavior
│   │           ├── views/             # Short and long-form player screens
│   │           └── widgets/           # Player, playback scope, and up-next components
│   │
│   └── shared/
│       ├── theme/                     # Application colors, typography, spacing, and theme
│       └── widgets/                   # Reusable buttons, fields, cards, and loading widgets
│           └── loading/               # Loading indicators and skeleton widgets
├── test/
│   └── widget_test.dart
│
├── .env
├── .gitignore
├── .metadata
├── README.md
├── analysis_options.yaml
├── pubspec.lock
├── pubspec.yaml
└── vesper.iml
```

Before submitting changes, run formatting and static analysis:

```bash
dart format .
flutter analyze
flutter test
```

---

## Contributions

Contributions are welcome. For a bug fix or feature request:

1. Create a feature branch:

   ```bash
   git switch -c feature/<branch-name>
   ```

   Use an appropriate prefix for the type of change:

   - `feature/<branch-name>` for new features
   - `bug-fix/<branch-name>` for bug fixes
   - `refactor/<branch-name>` for code refactoring
   - `minor-change/<branch-name>` for small changes
   - `docs/<branch-name>` for documentation updates

2. Make and test your changes.
3. Commit your work with a clear commit message.
4. Push the branch and open a pull request.

Please keep pull requests focused, preserve the existing project architecture, and include tests or verification steps for behavior changes.

---

## Reporting bugs/issues

Report bugs and feature requests through the GitHub [Issues](https://github.com/morikeli/Vesper/issues) tab.When reporting a bug, include:

- A clear description of the issue
- Steps to reproduce it
- Expected and actual behavior
- Device, OS, and Flutter versions
- Relevant logs or screenshots

Do not include passwords, authentication tokens, API secrets, or private user information.

---

## Star the repo

If Vesper is useful to you, please give the repository a star 🌟. Your support helps the project grow.
