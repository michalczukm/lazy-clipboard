# Lazy Clipboard

Lazy Clipboard is a SwiftUI experiment for iPhones running iOS 17 or later. Copy three lines in Notes, then return to the app to see which ones it could read. The long-term goal is a complete history of text and links copied during the current session, similar to Raycast’s clipboard history on macOS.

**iOS can suspend the app in the background.** When the app resumes, iOS gives it no way to recover overwritten clipboard contents. The [iOS research notes](docs/ios.md) explain this limit and cover Shortcuts and custom keyboards.

## Install on your iPhone

You’ll need a Mac with [a version of Xcode that supports your iPhone’s iOS version](https://developer.apple.com/support/xcode/) and a regular Apple Account. The project includes all its assets and has no external dependencies.

1. Extract the entire ZIP on your Mac. Open `LazyClipboard.xcodeproj` in Xcode. Keep the source files alongside the project.
2. Add your Apple Account under **Xcode → Settings → Apple Accounts**. Older versions of Xcode call this tab **Accounts**.
3. Connect your unlocked iPhone to your Mac with a cable and trust the computer when prompted. Once pairing starts, go to **Settings → Privacy & Security → Developer Mode** on the phone. Turn it on, restart the phone, and confirm. [Apple explains what Developer Mode changes](https://developer.apple.com/documentation/xcode/enabling-developer-mode-on-a-device).
4. Select the blue project icon in Xcode’s sidebar, then **Targets → LazyClipboard → Signing & Capabilities**. Leave **Automatically manage signing** enabled. Under **Team**, select your account marked **Personal Team**. If the bundle ID is taken, change **Bundle Identifier** to a unique value such as `com.yourname.LazyClipboard`.
5. In the toolbar, select the **LazyClipboard** scheme and your iPhone. Press **⌘R**. If iOS asks you to trust the developer, confirm your own account under **Settings → General → VPN & Device Management**.
6. After installation, click **Stop (■)** in Xcode if it’s active. Disconnect your phone and open the app from the Home Screen. The scheme disables the debugger because [Xcode’s debugger prevents app suspension](https://developer.apple.com/documentation/xcode/testing-a-release-build).

With a free [Personal Team](https://developer.apple.com/support/compare-memberships/), the provisioning profile expires 7 days after issue. Run the project from Xcode again to renew it. You don’t need to publish the app on the App Store.

## Test three copies

In Notes, put each of these values on its own line.

```text
alpha
https://example.org
gamma
```

1. In Lazy Clipboard, tap **Start trial**. Switch to Notes.
2. Wait about 30 seconds in Notes to give iOS time to suspend Lazy Clipboard. Copy the lines one at a time, in order. Stay in Notes until you’ve copied the third line.
3. Return to Lazy Clipboard within 2 minutes of starting the trial. If iOS asks, allow pasting from Notes. The app reads the clipboard automatically.

Each recognized copy gets its own row in the order the app read it. **All three copies matched** means the app read exactly the three values above in order. One successful trial doesn’t guarantee that the app will catch every copy.

- If you see only `gamma`, the app read only the final value. The clipboard change count can’t recover earlier copies.
- If you see **No copies recognized**, check paste permission and the lines you copied.
- If you see the start screen again, iOS may have ended the app process. Start a new trial.

**To test duplicates**, tap **Repeat trial** and copy the same test value twice in Notes. If iOS exposes both changes separately, you’ll see two rows. Repeated notifications for a single change don’t add rows.

## In-memory history

Each copy expires **within 72 hours of reaching the clipboard**. Copying the same text or link again gives the new copy its own deadline. The original deadline stays the same.

[iOS doesn’t report the exact time Notes wrote to the clipboard](docs/ios.md#copy-time). The app uses the earliest possible time of the change, when it last saw the previous clipboard version. For example, if it saw the previous version at 10:00 and the new one at 10:01, the entry expires at 10:00 three days later. During a 2-minute trial, entries can expire up to 2 minutes early. Waiting for paste permission doesn’t extend the deadline. Time spent asleep counts toward the limit.

Results stay exclusively in the Lazy Clipboard process’s RAM. Starting a new trial clears them immediately. Switching apps keeps the session open. If iOS suspends the process, the app removes expired entries on resume before showing the results. If iOS ends the process, you force-quit the app, or you turn off the phone, the next session starts empty. Expiration leaves the iOS clipboard untouched.

During a trial, the app checks the clipboard when it receives a change notification and when you return to the app. It compares each reading with the three test values and keeps only the matching markers and trial state in memory. It never stores clipboard contents elsewhere or sends them outside the process, even temporarily or in encrypted form. The app never uses the network or changes the system clipboard. When the app becomes inactive, it hides the trial before [iOS takes an app switcher snapshot](https://developer.apple.com/documentation/uikit/preparing-your-ui-to-run-in-the-background).

### Check privacy and session behavior on your iPhone

1. After a trial, open the app switcher. Check that the Lazy Clipboard preview hides the test lines and results.
2. Switch to Notes and back. If the process is still running, you should see only unexpired entries.
3. Swipe up on the Lazy Clipboard card in the app switcher to quit the app. Reopen it. You should see **Test three copies** with no previous results, even if `gamma` is still on the clipboard.

## Project and tests

Select an iPhone simulator in Xcode and press **⌘U**. The tests cover recognition and ordering, the 2-minute trial window, independent expiration of copies and duplicates, and changes outside a trial. Testing iOS background behavior requires a physical iPhone.

The colors, spacing, and Atkinson Hyperlegible Next fonts come from [lazy-theme](https://github.com/michalczukm/lazy-theme/tree/b7dff08a598a5244aa603dbff16601b1a9f530c0). The app includes the [theme license](LazyClipboard/LazyTheme-LICENSE.txt) and [font license](LazyClipboard/Fonts/OFL.txt).

See the [glossary](GLOSSARY.md) for definitions of copy, clipboard, session, and history.

## Local task board

The repository includes the [Markdown cards](kanban/tasks/) and [board configuration](kanban/config.yml) for [kanban-md](https://github.com/antopolskiy/kanban-md) 0.40.0.

From the project directory, run `kanban-md tui` or use the following commands.

```sh
kanban-md list --compact
kanban-md list --blocked
kanban-md show 5 --json
```
