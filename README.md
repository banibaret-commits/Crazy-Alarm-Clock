# Crazy Alarm Clock

Flutter Android prototype for the math challenge portion of our alarm clock.

## Run

Open the repository root (the folder containing pubspec.yaml) as a Flutter
project in Android Studio. The Android Gradle project is included.

Use Flutter 3.47.7 or a compatible newer version, an Android SDK and JDK 17+
(see Android Studio's Gradle JDK settings). In the terminal:

```powershell
flutter pub get
flutter run
```

If Windows requests symbolic-link support, enable Developer Mode in Windows
Settings. Select a running Android emulator or connected Android phone.

## App flow

- Home: tap **Simulate alarm**. No sound plays before this.
- Alarm: the supplied audio starts looping. Tap **Turn off alarm** to begin.
- Challenge: solve three distinct random multiplication questions (2–12).
  Wrong answers do not advance the question. Back cannot dismiss the challenge.
- Finish: the audio stops only after all three correct answers. Tap
  **Back to home** to start again.

This is a prototype: real scheduling, background ringing and lock-screen
handling are not implemented. Device volume and system controls remain usable.

## Files

- lib/main.dart — application entry point
- lib/screens/home_screen.dart — simple home page
- lib/screens/alarm_screen.dart — simulated alarm and audio lifecycle
- lib/screens/math_challenge_screen.dart — challenge and progress
- lib/models/math_question.dart — multiplication and validation
- lib/services/alarm_sound.dart — looping playback
- assets/sounds/alarm.m4a — supplied sound
- android/ — Android application and Gradle wrapper
- test/challenge_test.dart — unit and widget tests

## Partner integration

When the actual alarm is ringing, call the reusable helper from the
turn-off handler, and only stop the real alarm after a successful challenge:

```dart
final solved = await showMathChallenge(context);
if (solved) {
  // await realAlarmService.stop();
}
```

Do not stop the alarm before opening the challenge. Real scheduling and
background playback remain the responsibility of the alarm service. Retain
Android system controls and provide appropriate emergency dismissal.

## Tests

```powershell
flutter test
```

Widget tests inject a fake sound player to verify the home page is silent,
ringing continues during the challenge, and only the third correct answer
stops playback.

## Work Distribution
- <b>Elisha (banibaret-commits)</b> : Alarm creation and peristance (home_screen + alarm_setup_screen + alarm model)
- <b>Simon (Sares03)</b> : Alarm trigger and logic (alarm_screen + math_challenge_screen + math_question model)
- <b>Felix (pfelix7)</b> : Gamification and statistics (session_reward_dialogue + progress_screen + progress_models)