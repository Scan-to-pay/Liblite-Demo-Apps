# MasterPassKit iOS Diagnostic Demo

This is a small, standalone Swift/UIKit application for reproducing and diagnosing the MasterPassKit checkout flow.

## Requirements

- Xcode 26.6 or a compatible recent Xcode release
- iOS 15.0 or later
- A transaction code and Lib Lite token created for the same selected environment
- An Apple Development team when running on a physical device

## Included SDK

- Package: `MasterpassKit_1.44_build_149.zip`
- Framework: `Frameworks/MasterPassKit.xcframework`
- Public download: [MasterPassKit 1.44 build 149](https://s3.eu-central-1.amazonaws.com/com.oltio.software/liblite/MasterpassKit_1.44_build_149.zip)
- ZIP SHA-256: `2d813306f97dc317af3020100225622df31d483cb37f47b7f2df3496110dc11c`
- Embedded framework metadata: version `1.44`, build `125`
- Demo checkout amount: `0.0`

Passing `0.0` leaves the backend-generated transaction code in control of the payment amount.

## Check certificate pinning

1. Run the demo from Xcode. Check that the diagnostic log identifies package **1.44 build 149**. Both framework slices in that ZIP report **1.44 (125)** internally.
2. Look for `AmazonRootCA1`, `GoDaddyRootCAG2`, `GoDaddyR1` and `leaf_cert` under **Readable SDK certificates**. This checks that the resources can be parsed. The SDK evaluates the server connection separately.
3. Select **Test**, use matching Test credentials and tap **Start checkout**. In the Xcode console, filter for `SSL Pinning`. The SDK prints the matched certificate and `SSL Pinning Successful.` on success. A payment can still fail after the connection succeeds.
4. If the console reports `chainValid=1 pinned=0`, iOS trusted the chain but the SDK found no matching pin. Compare the demo and your app on the same device, environment and network. If permitted, repeat on mobile data without a debugging proxy or VPN to check for TLS inspection.
5. If certificate files are missing or the apps behave differently, remove stale framework references, embed the complete downloaded XCFramework using **Embed & Sign**, clean the build folder and rebuild. Keep certificate validation and pinning enabled.

The bundled `leaf_cert.cer` expired on 8 December 2026. Its expiry alone does not identify the certificate currently served or determine whether another pin matches. Keep the vendor package intact.

If Xcode fails **before the app launches** with a signing or provisioning error, check your team's settings in **Signing & Capabilities**. Server pinning runs during the SDK connection.

## What the demo records

- Selected environment (`TEST` or `LIVE`)
- Transaction code
- At most the final four characters of the Lib Lite token
- Device and iOS version
- SDK package and embedded framework metadata
- How long the synchronous `checkout()` invocation takes to return
- All `MPMasterPassDelegate` outcomes
- Watchdog messages after 5, 15, 30, and 60 seconds if `checkout()` has not returned

The full token is never written to the diagnostic log and input values are not persisted.

## Run the demo

1. Open `MasterPassKitDemo.xcodeproj` in Xcode.
2. Select the `MasterPassKitDemo` target.
3. For a physical device, choose your Apple Development team under **Signing & Capabilities**. Change the bundle identifier if your team requires a unique one.
4. Select an iPhone simulator or connected iPhone and run the app.
5. Choose **Test** or **Live**.
6. Enter the transaction code and the matching Lib Lite token.
7. Optionally enter a South African MSISDN in international format.
8. Tap **Start checkout**.

The app asks for confirmation before submitting to the live environment.

## Capture a support report

1. Keep the Xcode console open while reproducing the problem.
2. After the flow returns, tap **Copy log** in the demo.
3. Include the selected environment, device and iOS version, network type, timestamp and relevant `Loaded pinned certificate` and `SSL Pinning` lines.
4. Redact tokens, transaction codes, personal data and payment details from logs and screenshots before sharing.

If the UI is stuck and the main thread is blocked, the on-screen log cannot refresh. The watchdog still prints its 5/15/30/60-second messages from a background queue to the Xcode console.

## First-time activation testing

The **Reset SDK registration** button calls the SDK's public `reset()` method to clear its local registration state. Use it only when intentionally testing first-time activation. Test and live checkout environments remain separate.

## SDK window compatibility

MasterPassKit still includes an older `SVProgressHUD` implementation that reads `UIApplication.shared.delegate.window` while submitting the activation mobile number. The demo intentionally mirrors its scene window through `AppDelegate.window`. Do not remove this compatibility bridge; without it, the SDK terminates with an `NSInvalidArgumentException` after the mobile number is submitted.

## Build from the command line

```sh
xcodebuild \
  -project MasterPassKitDemo.xcodeproj \
  -scheme MasterPassKitDemo \
  -configuration Debug \
  -destination 'generic/platform=iOS Simulator' \
  CODE_SIGNING_ALLOWED=NO \
  build
```

## Distribution note

This package includes the proprietary MasterPassKit binary. Share it only with an approved integration partner.

## Verification

Run the **MasterPassKitDemoTests** scheme on an iPhone simulator to check input validation, token masking, framework metadata and certificate packaging. These tests run offline. Use the Test flow above to check network pinning separately.
