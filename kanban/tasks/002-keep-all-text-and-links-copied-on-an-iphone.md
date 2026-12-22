---
id: 2
title: Keep all text and links copied on an iPhone
status: backlog
priority: high
created: 2026-12-17T11:26:58.240068608+01:00
updated: 2026-12-17T14:23:44.183113882+01:00
tags:
    - ios
    - needs-info
blocked: true
block_reason: When the app resumes, iOS provides the current clipboard contents. Access to earlier copies is not guaranteed.
class: standard
---

After copying several items in another app, I want to retrieve any of them in Lazy Clipboard. Verification includes [three consecutive copies in Notes](../../README.md#test-three-copies).

- [ ] History includes all three copies in order, even after iOS suspends the app.
- [ ] The app captures copies automatically without extra gestures or switching apps between copies.
- [ ] Copying an image or file alone creates no entry.
- [ ] Clipboard contents and history stay exclusively in the Lazy Clipboard process’s RAM on this iPhone. The app never stores them elsewhere or sends them outside the process, even temporarily or in encrypted form.
- [ ] Each copy, including a duplicate, creates a separate entry that expires 72 hours after the clipboard write.
- [ ] Returning to the same session preserves unexpired entries. When the process ends, the next session starts with an empty history.

Meeting these requirements depends on access to overwritten copies and the exact time of each write. The [trial](../../docs/ios.md#copy-time) can only estimate the expiration time. The [platform findings](../../docs/ios.md) stand until new evidence emerges.
