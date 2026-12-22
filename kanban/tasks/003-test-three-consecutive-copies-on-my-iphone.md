---
id: 3
title: Test three consecutive copies on my iPhone
status: todo
priority: medium
created: 2026-12-17T12:23:00.906661594+01:00
updated: 2026-12-17T14:21:51.74212086+01:00
tags:
    - ios
    - prototype
    - ready-for-human
class: standard
---

## Problem

When I return from Notes, I want to see which of three consecutive copies iOS made available to the app. A clipboard change alone doesn’t prove the app read the contents.

## Experiment

1. Install the prototype on my iPhone from Xcode using my Personal Team.
2. Start a trial, copy three separate values in Notes, and return without any extra steps between copies.
3. See which values the app read in the order I copied them, then repeat the trial without keeping the previous results.

## Acceptance criteria and verification

- [ ] The SwiftUI project for iPhone opens in Xcode without installing dependencies. The instructions cover signing and running without the debugger.
- [x] The UI uses local fonts and the lazy-theme palette. The app reads the clipboard only during a trial. It never keeps unrelated contents, changes the clipboard, or uses the network.
- [x] Logic tests distinguish three actual reads from a single final value. Repeated notifications, a copy with multiple items, and lack of access cannot produce a false success.
- [ ] Run the [trial](../../README.md#test-three-copies) on a device without the debugger and record the outcome without clipboard contents.
- [ ] In a separate trial, two independently observed copies of the same test value appear in separate rows.
- [ ] The app switcher preview hides the test lines and trial results.
- [ ] The [memory check](../../README.md#check-privacy-and-session-behavior-on-your-iphone) on an iPhone confirms that unexpired results remain visible on return to the same session and disappear when the process ends.

No dependencies. A single trial cannot establish whether the full history in task 2 is reliable.

## Verification status

The trial logic tests passed with Swift 6.2.3 on Linux. Checks covered Swift syntax, the project structure, assets, and the Xcode scheme. The VPS has neither Xcode nor an iPhone.

Next, [install the app from Xcode](../../README.md#install-on-your-iphone) and run the trial on the iPhone. Record only the iOS version, time spent in Notes, number of readings, and whether the order matched. Omit clipboard contents and screenshots.
