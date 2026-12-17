# Lib Lite Android Demo Release Notes

## Demo 1.0 (4) — 17 December 2026

- Bundles the published Lib Lite V1.9.2 AAR and reads the version directly from the SDK for the form and diagnostic log.
- Keeps the Android 14 receiver compatibility wrapper and registration reset.
- Masks tokens of four characters or fewer in full.

## Demo 1.0 (1)

- Prevents the V1.4.72 SDK activity from crashing after mobile-number submission when the host app targets Android 14.
- Adds a demo-only compatibility activity that supplies the required receiver export flag without modifying the SDK AAR.
- Protects the exported Google Play services SMS Retriever receiver with its signature permission; other dynamic receivers remain non-exported.
- Replaces the outdated Lib Lite `1.2.2` AAR with the canonical Android `V1.4.72` release.
- Updates the demo integration from `com.eftcorp.liblite` to the published `com.oltio.liblite` API package.
- Preserves optional trace-ID diagnostics when the SDK supplies that result extra.
- Keeps registration reset compatible with the minified method exposed by the published AAR.
- Provides Test and Live environment selection.
- Supports a transaction code, Lib Lite token, optional suggested mobile number, and SMS Retriever app hash.
- Confirms before launching a live checkout.
- Captures Android result codes, SDK errors, locations, transaction references, and trace IDs.
- Masks the Lib Lite token in logs and does not persist checkout inputs.
- Supports copying and clearing diagnostic logs.
- Supports clearing SDK registration data for first-time activation testing.
