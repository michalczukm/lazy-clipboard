---
id: 1
title: Check access to clipboard history on iOS
status: done
priority: medium
created: 2026-12-17T11:26:58.153832942+01:00
updated: 2026-12-17T11:26:58.191929174+01:00
started: 2026-12-17T11:26:58.192040849+01:00
completed: 2026-12-17T11:26:58.192040849+01:00
tags:
    - research
class: standard
---

Can a standard iPhone app capture all the text and links copied in other apps without any extra steps from the user?

- [x] Check public clipboard APIs and background execution rules.
- [x] Check Shortcuts automations, keyboards, and Share extensions.
- [x] Distinguish what [Apple’s documentation](../../docs/ios.md) says the APIs support from what a test on a phone can demonstrate.

iOS does not guarantee access to overwritten copies. This finding covers the iOS 27.3 documentation and the information available for 27.4 beta.
