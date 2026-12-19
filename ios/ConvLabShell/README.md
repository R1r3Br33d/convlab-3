# ConvLab iOS Shell

This Xcode project wraps the ConvLab `/dialog` web interface in a native `WKWebView` shell.

## Run

1. Start the ConvLab deployment service:

   ```bash
   python convlab/deploy/run.py
   ```

2. Open `ios/ConvLabShell/ConvLabShell.xcodeproj` in Xcode.
3. Select an iOS Simulator or a connected device.
4. Build and run.

The default URL is `http://127.0.0.1:8787/dialog`. To use another server, change `CONVLAB_URL` in `ConvLabShell/Info.plist`.
