# SpeakMate AI

SpeakMate AI is a free Android English speaking practice app built with Flutter.

## Download APK versions

Open the **[SpeakMate AI Releases page](https://github.com/clyishengtui1-oss/SpeakMate-AI/releases)** to download the latest APK or any older version.

Each published version has its own permanent release page and APK asset. Older releases remain available when a new version is published.

## Version 1.1.0

- Simplified Chinese interface with a cleaner practice screen.
- Android device speech recognition for English voice input.
- Android system text-to-speech for spoken English replies.
- Local practice coach with basic phrase and grammar feedback.
- Daily conversation, travel, restaurant, campus and interview scenarios.
- Local vocabulary collection and saved conversation history.
- Microphone permission handling, speech status and stop controls.
- No paid plans, subscriptions, in-app purchases or paid API integration.

## Free speech feature notes

Speech recognition and speech synthesis use the services available on the Android device. Recognition availability, offline support and voice quality depend on the phone's installed speech services and language packs. The app does not send an API key to a cloud AI provider and does not require a paid account.

The conversation coach in this version is a lightweight local rule-based practice helper, not a large language model. It can handle common practice patterns and selected grammar corrections, but it does not provide open-ended intelligence comparable to a top-tier cloud model.

## Publish a new APK version

1. Increase the `version` value in `app/pubspec.yaml` (for example, `1.1.0+2` to `1.2.0+3`).
2. Commit the app changes to `main`.
3. GitHub Actions builds the APK and publishes it to the Releases page as `SpeakMate-AI-v1.2.0.apk`.

The release workflow uses the version before the `+` as the release tag. Every release version must be unique.

The workflow builds the APK in GitHub Actions, so a local computer is not required.
