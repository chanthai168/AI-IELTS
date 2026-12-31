# AI IELTS

AI IELTS is a Flutter app for practicing English with AI-assisted speaking,
listening, reading, and pronunciation activities.

## Practice modes

- **Shadowing** — listen to generated practice lines, repeat them aloud, and
  receive transcription and batch feedback.
- **Listening & Reading** — practice comprehension with listening exercises
  and reading passages.
- **Learn Speaking** — work through structured speaking practice.
- **Speaking Test** — practice conversational speaking with AI feedback.

## Requirements

- Flutter SDK with Dart 3.14 or newer
- A Gemini API key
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

## Project layout

- `lib/app/` — app routing and theme
- `lib/common/` — shared storage and app utilities
- `lib/feature/` — practice modes and their services, view models, and screens
