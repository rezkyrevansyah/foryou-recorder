# Security Policy

## Supported versions

Only the latest release receives security fixes.

| Version | Supported |
| - | - |
| Latest release | Yes |
| Older releases | No |

## Reporting a vulnerability

Please report security problems privately. **Do not open a public issue.**

Use GitHub's private reporting: open the [Security tab](https://github.com/rezkyrevansyah/foryou-recorder/security/advisories/new) of this repository and choose **Report a vulnerability**.

Helpful details: the app version, Android version and device, what you observed, steps to reproduce, and the impact you expect. You can expect a first reply within 7 days. Once a fix is released, the report is credited publicly unless you ask otherwise.

## What counts as in scope

ForYou Recorder promises that nothing leaves the phone without a user action. The following are treated as security problems:

- Any way for the app or another app to send recordings or screen content off the device without the user sharing them.
- Any way for another app to read, replace, or delete unsaved recordings, or to stop a recording it did not start.
- Any network permission or network behavior in a build.
- A release APK that does not match the signing certificate listed in the README.

## Verifying a release

The README lists the SHA-256 fingerprint of the release signing certificate. Verify an APK with `apksigner verify --print-certs` before installing, and compare the file against `SHA256SUMS.txt` from the same release.
