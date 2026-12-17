# Lib Lite Android Diagnostic Demo

This is a small, standalone Android application for reproducing and diagnosing the Scan to Pay Lib Lite checkout flow.

## Requirements

- Android Studio with JDK 17
- Android SDK 34 (the app supports Android 6.0 / API 23 and later)
- A transaction code and Lib Lite token created for the same selected environment
- Internet access when Gradle resolves the SDK's public dependencies for the first time

## Included SDK

- AAR: `app/libs/liblite-masterpass-release-V1.9.2.aar`
- Canonical release: [V1.9.2](https://s3.eu-central-1.amazonaws.com/com.oltio.software/liblite/liblite-masterpass-release-V1.9.2.aar)
- SHA-256: `40a6e535528f79c2b676853498be1a076386ac6b8f5b7dbe970b480ee4382080`
- Checkout amount: `0.0`

Passing `0.0` leaves the backend-generated fixed-amount transaction code in control of the payment amount.

## What the demo records

- Selected environment (`TEST` or `LIVE`)
- Transaction code
- At most the final four characters of the Lib Lite token
- Device model and Android version
- Embedded Lib Lite version
- SDK result code and flow duration
- Error code and error location when supplied
- Transaction reference and trace ID when supplied

The full token is never written to the diagnostic log, saved in preferences, or preserved across app restarts.

## Run the demo

1. Open this folder in Android Studio.
2. Allow Gradle to sync.
3. Select an emulator or connected Android device and run the `app` configuration.
4. Choose **Test** or **Live**.
5. Enter the 10-digit transaction code and matching Lib Lite token.
6. Optionally enter a mobile number to pre-fill the SDK activation screen.
7. Keep the automatically generated SMS Retriever app hash unless your integration requires a different value.
8. Tap **Start checkout**.

The app asks for confirmation before submitting to the live environment.

## Capture a support report

1. Keep Logcat open with the tag `LibLiteDemo` while reproducing the problem.
2. After the SDK returns, tap **Copy log**.
3. Check that the embedded SDK version reads `V1.9.2`. Include the selected environment and relevant Logcat lines.
4. Redact tokens, transaction codes, personal data and payment details from logs and screenshots before sharing.

Payment success from the SDK must always be verified by the integrating backend before fulfilment.

## First-time activation testing

**Reset SDK registration** invokes the registration-reset operation exposed by the bundled V1.9.2 AAR and clears the SDK's local registration state. Use it only when intentionally testing the first-time activation path.

## Android 14 compatibility

The demo launches the unmodified V1.9.2 SDK through `LibLiteCompatActivity`. This host-app wrapper supplies the receiver export flag required when targeting Android 14, preventing the SDK activity from closing after mobile-number submission. The Google Play services SMS Retriever receiver is exported with its signature permission; unrelated runtime receivers remain private to the app.

## Command-line verification

```sh
./gradlew clean testDebugUnitTest assembleDebug lintDebug
```

## Distribution note

This package includes the proprietary Lib Lite AAR. Share it only with an approved integration partner.

## Verification

Run the Gradle verification command above, then launch the app on an Android 14 emulator. Check the SDK version, empty-input validation, Test/Live selection and the live confirmation dialog. Cancel the dialog. Use matching Test credentials to exercise checkout separately.
