# AI IELTS

AI IELTS is a Flutter app for practicing English with AI-assisted speaking,
listening, reading, and pronunciation activities.

## Practice modes

- **Shadowing** — listen to generated practice lines, repeat them aloud, and
  receive transcription and batch feedback.
- **Listening & Reading** — practice comprehension with listening exercises
  and reading passages.
- **New Phrase** — learn level-specific vocabulary, phrasal verbs, and idioms
  with examples and text-to-speech.
- **Learn Speaking** — work through structured speaking practice.
- **Speaking Test** — practice conversational speaking with AI feedback.

## Requirements

- Flutter SDK with Dart 3.14 or newer
- A Gemini API key
- A Cartesia API key and voice ID (optional, for New Phrase audio)
- Internet access for Gemini-powered features

## Getting started

```shell
git clone https://github.com/chanthai168/AI-IELTS.git
cd AI-IELTS
flutter pub get
flutter run
```

On first launch, enter a Gemini API key in the onboarding screen. You can
create a key in [Google AI Studio](https://aistudio.google.com/apikey). The
app saves the key in local shared preferences and uses it for Gemini requests.
Shared preferences are not encrypted storage, so protect access to your device
and never commit API keys to the repository.

Gemini features require a valid key and may be subject to Google API quotas and
rate limits.

For **New Phrase**, open Settings to save a Cartesia API key and add one or more
named voice profiles using Cartesia voice IDs. Phrase progress is stored in a
local Drift/SQLite database. The API keys and voice profiles are saved in
SharedPreferences on this device and are not encrypted; protect access to the
device and do not commit keys to the repository.

## Flutter web development

Drift's web SQLite runtime uses `web/sqlite3.wasm` and `web/drift_worker.js`.
These assets are pinned to the Drift version in `pubspec.lock`; when upgrading
Drift, replace them with the matching files from that Drift release. Run the
web app from a stable origin so browser IndexedDB persistence remains available
between runs:

```shell
flutter run -d chrome --web-port 8080
```

## Project layout

- `lib/app/` — app routing and theme
- `lib/common/` — shared storage and app utilities
- `lib/feature/` — practice modes and their services, view models, and screens
