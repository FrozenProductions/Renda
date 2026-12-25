<p align="center">
  <img src="Resources/AppIcon.png" alt="" width="144" height="144">
</p>

<h1 align="center">Renda 連打</h1>

Renda is an autoclicker for macOS 26 or later. Choose a mouse button and a speed, then use a global shortcut to start and stop clicking. Clicks follow the pointer as you move it.

<a href="#build-and-run">Build and run</a> · <a href="#start-clicking">Start clicking</a> · <a href="#troubleshooting">Troubleshooting</a> · <a href="LICENSE">MIT license</a>

## Build and run

With Xcode 26 and Swift 6.2 or newer installed, run these commands from the project folder.

```sh
make build
make run
```

The build creates **Renda.app** in the project folder. Run `make build` again after changing the source. If the app already exists, `make run` opens that copy.

## Start clicking

1. Choose **Enable Accessibility**. In **System Settings → Privacy & Security → Accessibility**, turn on **Renda**. If it’s missing, click **+** and select **Renda.app**.
2. Choose **Left**, **Middle**, or **Right**. Drag the scale to a tick or click the number to enter an exact speed.
3. Choose **Set Shortcut** and press a key or combination you rarely use.
4. Move the pointer to your target. Press and release your shortcut to start clicking. Use it again to stop, or choose **Stop Clicking** from the menu bar.

For a countdown, choose **Start in 3 seconds**. You have three seconds to position the pointer before the first click.

## Set the speed

**CPS** shows clicks per second. **ms** shows milliseconds between clicks. For example, **10 CPS** and **100 ms** give you the same speed. Switching units keeps the interval unchanged.

You can set anything from one click per minute to 100 clicks per second. Actual timing depends on system load. Renda saves your settings locally and imports existing Kuri clicker preferences on first launch.

## Troubleshooting

**A key stopped working in other apps.** Renda reserves your shortcut across apps, even when its window is closed. Choose **Pause Shortcut** in the menu bar to type normally, then **Resume Shortcut** when you’re ready.

**The shortcut is unavailable.** macOS or another app may already use it. Click the current shortcut in Renda and record a different one.

**The window is gone.** Choose **Open Renda** from the menu bar to bring it back. Choose **Quit Renda** to exit and release the shortcut.

**Clicks stopped working after a rebuild.** The default build uses ad hoc signing, so macOS may require fresh Accessibility approval. Check that the current copy of **Renda.app** is enabled. To reuse an installed signing identity, pass its full name to `make build` with `SIGN_IDENTITY="Apple Development: …"`.
