# SpeakMate AI

SpeakMate AI is an Android-first English speaking practice app built with Flutter.

## Current preview

- English conversation screen and message composer
- Daily chat, travel, restaurant and shopping scenarios
- Vocabulary list preview
- Material 3 interface

**Important:** This preview does not yet connect to a real AI model, speech recognition, text-to-speech, online dictionary or persistent vocabulary storage. Replies after the first greeting are preview responses.

## Build an Android APK

1. Open the repository's **Actions** tab.
2. Select **Build SpeakMate Android APK**.
3. Choose **Run workflow** on the `main` branch.
4. When the run completes, open it and download the **SpeakMate-AI-APK** artifact.
5. Extract the ZIP file on your Android device and install the APK.

The workflow builds the APK in GitHub Actions, so a local computer is not required.

## Planned next steps

- Connect a real AI conversation service through a secure backend.
- Add speech-to-text and spoken AI replies.
- Add dictionary lookup, translations and saved vocabulary.
- Store learning progress locally.

Never commit private API keys to this public repository or embed them in the APK.
