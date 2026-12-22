---
id: 4
title: Limit trial readings to 72 hours
status: done
priority: medium
created: 2026-12-17T14:09:30.716495632+01:00
updated: 2026-12-17T14:21:51.783103018+01:00
tags:
    - ios
    - privacy
    - prototype
class: standard
---

Task 5 changes when the retention period starts. The original requirements follow.

Trial results may stay in RAM for up to three days. Keep only recognized trial markers and discard all other contents.

- [x] Each reading expires 72 hours after recognition, including time the device spends asleep. Later readings never extend this deadline.
- [x] The app removes expired readings at the next expiration deadline or when the process resumes. It never displays expired readings.
- [x] Starting a new trial or ending the process clears results sooner. The 2-minute trial limit stays in effect.
- [x] Tests with synthetic data cover the 72-hour boundary and resuming after suspension.

Verification included 13 logic tests with Swift 6.2.3 on Linux, including 6 new retention tests, and a Swift syntax check. The tests used a simulated timeline for expiration and resumption. Building in Xcode and testing on an iPhone remain open in task 3.
