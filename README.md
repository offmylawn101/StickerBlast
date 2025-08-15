# StickerBlast

A native macOS app that provides instant access to your Telegram sticker collection from anywhere on your system.

## Features

- **Global hotkey** (`⌃⌥⌘S`) opens a compact sticker picker overlay
- **One-click insertion** via clipboard and automatic Cmd+V
- **Drag-and-drop fallback** when paste is blocked
- **Smart per-app profiles** with optimized settings for Discord, Slack, Messages, etc.
- **Offline operation** - all stickers cached locally
- **Privacy focused** - no cloud backend, no telemetry, no screen recording

## Requirements

- macOS 13.0 or later
- Apple Silicon or Intel Mac
- Telegram account
- Xcode 15+ (for building from source)

## Installation

### Option 1: Build from Source

1. **Clone the repository**
   ```bash
   git clone https://github.com/yourusername/StickerBlast.git
   cd StickerBlast
   ```

2. **Build dependencies**
   ```bash
   make build-deps
   ```
   This will download and build TDLib and libwebp. Takes ~10-15 minutes on first run.

3. **Build the app**
   ```bash
   make build
   ```

4. **Run the app**
   ```bash
   make run
   ```

### Option 2: Xcode Project

1. Build dependencies first: `make build-deps`
2. Generate Xcode project: `make xcode`
3. Open `StickerBlast.xcodeproj` in Xcode
4. Build and run (⌘R)

## Setup

### 1. Enable Accessibility Permission

On first launch, StickerBlast will request accessibility permission:

1. Go to **System Preferences** → **Security & Privacy** → **Privacy** → **Accessibility**
2. Click the lock to make changes
3. Add StickerBlast to the list and enable it

*Why needed?* StickerBlast uses accessibility APIs to send Cmd+V keystrokes for pasting stickers.

### 2. Login to Telegram

1. Open StickerBlast preferences (from menu bar or Settings scene)
2. Go to **Telegram** tab
3. Click **Login** and scan the QR code with your Telegram app
4. Your sticker packs will sync automatically (may take 1-2 minutes)

### 3. Customize Settings

- **General**: Adjust paste size limits and delays
- **Hotkeys**: Change the global shortcut (default: ⌃⌥⌘S)
- **Apps**: Fine-tune behavior for specific applications

## Usage

1. **Press the global hotkey** (`⌃⌥⌘S`) to open the sticker picker
2. **Search** by typing emoji names or sticker text
3. **Navigate** with arrow keys or scroll through packs
4. **Click** a sticker to paste it into the active app
5. **Drag** the sticker if paste doesn't work (shows drag proxy)

### Keyboard Shortcuts

- `⌃⌥⌘S` - Open sticker picker
- `Escape` - Close picker
- `Arrow Keys` - Navigate stickers
- `Enter` - Insert selected sticker
- `Space` - Add/remove from favorites
- `⌘⌫` - Remove from favorites (in favorites tab)

## Privacy & Security

StickerBlast is designed with privacy in mind:

- **No cloud backend** - all data stays on your Mac
- **No telemetry** - no usage data collected
- **No screen recording** - only accesses Telegram stickers
- **No kernel extensions** - uses standard macOS APIs
- **Local storage** - stickers cached in `~/Library/Caches/StickerBlast`

## Troubleshooting

### Stickers won't paste in specific apps

1. Check app profiles in Settings → Apps
2. Try increasing paste delay for that app
3. Some apps block programmatic paste - use drag-and-drop fallback

### Telegram login fails

1. Ensure you have an active Telegram account
2. Try logging out and back in to Telegram app
3. Check internet connection
4. Generate new QR code if expired

### Performance issues

1. Clear sticker cache: `rm -rf ~/Library/Caches/StickerBlast`
2. Restart the app
3. Reduce max paste size in settings

### Permission denied errors

1. Re-grant accessibility permission in System Preferences
2. Restart StickerBlast after permission changes
3. Check Console.app for detailed error messages

## Development

### Project Structure

```
Sources/
├── AppCore/           # App lifecycle, permissions, settings
├── TelegramKit/       # TDLib wrapper and Telegram API
├── StickerStore/      # Local cache and data models
├── PickerUI/          # Overlay window and sticker grid
├── Inserter/          # Clipboard and drag-and-drop logic
├── SettingsUI/        # Preferences interface
└── Utilities/         # Image processing helpers

scripts/               # Build scripts for dependencies
Vendor/               # Built dependencies (TDLib, libwebp)
```

### Key Dependencies

- **TDLib 1.8.29** - Telegram Database Library for API access
- **libwebp 1.3.2** - WebP image decoding
- **GRDB.swift** - SQLite database interface
- **swift-log** - Structured logging

### Building Dependencies

Dependencies are built as universal binaries (arm64 + x86_64):

```bash
# Build TDLib (takes ~10 min)
scripts/build_tdlib_macos.sh

# Build libwebp (takes ~2 min)  
scripts/build_libwebp_macos.sh
```

### Testing

```bash
make test           # Run Swift tests
make lint           # Code linting (requires swiftlint)
make format         # Code formatting (requires swift-format)
```

## Contributing

1. Fork the repository
2. Create a feature branch
3. Build and test your changes
4. Submit a pull request

Please ensure:
- Code follows Swift conventions
- All tests pass
- No accessibility regressions
- Privacy principles maintained

## Roadmap (V2)

- [ ] Animated stickers (TGS → APNG/GIF)
- [ ] Video stickers (WebM → GIF)
- [ ] iCloud sync for favorites and settings
- [ ] Custom sticker import
- [ ] Quick actions (recent stickers)
- [ ] Sticker pack sharing

## License

MIT License - see [LICENSE](LICENSE) file for details.

## Support

- Report issues on [GitHub Issues](https://github.com/yourusername/StickerBlast/issues)
- Check [Discussions](https://github.com/yourusername/StickerBlast/discussions) for Q&A
- Join the community on [Discord](https://discord.gg/your-server) (optional)

---

Made with ❤️ for the macOS community. No ads, no tracking, no subscriptions.