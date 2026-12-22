---
id: 5
title: Count 72 hours from copy time and keep duplicates
status: done
priority: medium
created: 2026-12-17T14:17:28.478871266+01:00
updated: 2026-12-17T14:23:44.138981394+01:00
tags:
    - ios
    - privacy
    - prototype
class: standard
---

In the in-memory trial, I want two separate copies of the same value to create two entries. Each entry should expire independently 72 hours after the clipboard write. This changes how task 4 calculates the deadline.

- [x] A delayed read or a retry for the same change leaves the deadline unchanged.
- [x] Separate changes with identical contents create separate entries. Repeated notifications for a single change create no duplicates.
- [x] The results show separate entries. When an older entry expires, the others keep their original order.
- [x] The documentation explains the iOS limitations when copying from Notes. The app never infers missing copies from the change count.

The prototype still handles only the three test values in app memory.

iOS doesn’t tell the prototype exactly when Notes wrote to the clipboard. The [estimated deadline](../../docs/ios.md#copy-time) uses the last time the app confirmed the previous clipboard version. An entry can expire up to 2 minutes early. Exact timing for copies from other apps remains open in task 2.

All 16 logic tests passed with synthetic data. Task 3 still covers verification on an iPhone.
