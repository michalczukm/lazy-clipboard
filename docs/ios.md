# Can an iPhone app automatically capture all the text and links you copy?

**Public iOS APIs give apps no reliable way to capture every copy made in other apps.** [iOS can suspend an app in the background](https://developer.apple.com/documentation/uikit/preparing-your-ui-to-run-in-the-background). This limit also applies to apps you install privately on your own iPhone. [iOS requires apps to use system APIs for background work](https://support.apple.com/guide/security/security-of-runtime-process-sec15bfe098e/web).

The clipboard can hold several items at once. [`UIPasteboard.items`](https://developer.apple.com/documentation/uikit/uipasteboard/items) returns the current list. The next write can replace the entire list. When an app resumes, [`changeCount`](https://developer.apple.com/documentation/uikit/uipasteboard/changecount) can tell it that the clipboard changed, but iOS may combine notifications. [`changedNotification`](https://developer.apple.com/documentation/uikit/uipasteboard/changednotification) can report data types. It carries no overwritten text or links.

## Why the app can miss copies

- **Background execution.** [`UIBackgroundModes`](https://developer.apple.com/documentation/bundleresources/information-property-list/uibackgroundmodes) has no mode that wakes an app on clipboard changes. [iOS decides when to refresh an app](https://developer.apple.com/documentation/backgroundtasks/choosing-background-strategies-for-your-app). [`BGContinuedProcessingTask`](https://developer.apple.com/documentation/backgroundtasks/performing-long-running-tasks-on-ios-and-ipados) lets an app finish work the user started, and [iOS can interrupt it](https://developer.apple.com/documentation/backgroundtasks/bgcontinuedprocessingtask).
- **Audio and location.** For apps distributed through the App Store, [Apple’s review guideline 2.5.4](https://developer.apple.com/app-store/review/guidelines/#software-requirements) prohibits using these services solely to keep the app running in the background.
- **Shortcuts.** Copying is absent from the [list of automations that can run without confirmation in iOS 27](https://support.apple.com/guide/shortcuts/add-automations-apdfbdbd7123/ios). The [Clipboard variable](https://support.apple.com/guide/shortcuts/variable-types-apdd2b316022/10.0/ios/27) reads the current contents when the shortcut runs. An [`AppIntent`](https://developer.apple.com/documentation/appintents/appintent) makes an app action available in Shortcuts. Adding an action doesn’t create a trigger.
- **Keyboards and sharing.** A [custom keyboard](https://developer.apple.com/documentation/uikit/creating-a-custom-keyboard) runs during text entry. [Apps can disable custom keyboards entirely](https://developer.apple.com/documentation/uikit/configuring-a-custom-keyboard-interface). Users must explicitly select a [Share extension](https://developer.apple.com/library/archive/documentation/General/Conceptual/ExtensibilityPG/Share.html).
- **Paste permission.** Since iOS 16, [reading another app’s clipboard data programmatically may require permission](https://developer.apple.com/videos/play/wwdc2022/10096/). Permission grants access to the contents. It doesn’t enable a [background execution mode](https://developer.apple.com/documentation/xcode/configuring-background-execution-modes).

## Copy time

The public [`UIPasteboard` API](https://developer.apple.com/documentation/uikit/uipasteboard) doesn’t report when another app wrote to the clipboard. [`ChangedMessage`](https://developer.apple.com/documentation/uikit/uipasteboard/changedmessage) describes the types added and removed. An app can set [`expirationDate`](https://developer.apple.com/documentation/uikit/uipasteboard/optionskey/expirationdate) when writing its own data.

The prototype compares successive [`changeCount`](https://developer.apple.com/documentation/uikit/uipasteboard/changecount) values. For each new clipboard version, it counts 72 hours from the last time it observed the previous version. This gives a conservative estimate of when the retention period began. Retrying a read after an access failure preserves the original deadline. If the count changes during a read, the app discards the ambiguous result. A jump in the count alone can’t establish how many times the user copied the same text.

## Keeping data on the iPhone

[Universal Clipboard](https://support.apple.com/en-gb/guide/iphone/iph220ea8dca/ios) can transfer copies between devices. An app can set [`localOnly`](https://developer.apple.com/documentation/uikit/uipasteboard/optionskey/localonly) for [its own writes](https://developer.apple.com/documentation/uikit/uipasteboard). That setting gives it no control over copies made in Safari.

The prototype keeps trial results exclusively in the Lazy Clipboard process’s RAM. The same rule applies to the planned history. [Excluding a file from backups](https://developer.apple.com/documentation/foundation/optimizing-your-app-s-data-for-icloud-backup) still leaves it on disk, which violates this rule.

[App suspension](https://developer.apple.com/documentation/uikit/preparing-your-ui-to-run-in-the-background) pauses code execution. Keeping earlier readings in RAM can’t recover contents overwritten during suspension.

## Sources and scope

The December 17, 2026 review covered [Apple’s release list](https://support.apple.com/en-us/100100), public API documentation, and the SDK release notes for [iOS 27.3](https://developer.apple.com/documentation/ios-ipados-release-notes/ios-ipados-27_3-release-notes) and [27.4 beta](https://developer.apple.com/documentation/ios-ipados-release-notes/ios-ipados-27_4-release-notes). The findings are based on documentation alone. The review included no tests on a device or in Xcode.
