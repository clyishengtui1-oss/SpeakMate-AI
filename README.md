# SpeakMate AI

SpeakMate AI is an Android-first English speaking practice app built with Flutter.

## Download APK versions

Open the **[SpeakMate AI Releases page](https://github.com/clyishengtui1-oss/SpeakMate-AI/releases)** to download the latest APK or any older version.

Each published version has its own permanent release page and APK asset. Older releases remain available when a new version is published.

## Current preview

- Simplified Chinese interface
- English conversation screen and message composer
- Daily chat, travel, restaurant and shopping scenarios
- Vocabulary list preview
- Material 3 interface

**Important:** This preview does not yet connect to a real AI model, speech recognition, text-to-speech, online dictionary or persistent vocabulary storage. Replies after the first greeting are preview responses.

## Publish a new APK version

1. Increase the `version` value in `app/pubspec.yaml` (for example, `1.0.0+1` to `1.1.0+2`).
2. Commit the app changes to `main`.
3. GitHub Actions builds the APK and publishes it to the Releases page as `SpeakMate-AI-v1.1.0.apk`.

The release workflow uses the version before the `+` as the release tag. Every release version must be unique.

The workflow builds the APK in GitHub Actions, so a local computer is not required.

## Planned next steps

- Connect a real AI conversation service through a secure backend.
- Add speech-to-text and spoken AI replies.
- Add dictionary lookup, translations and saved vocabulary.
- Store learning progress locally.

Never commit private API keys to this public repository or embed them in the APK.
