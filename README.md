# Biblos Melete

A desktop app for structured daily Bible reading with Obsidian-compatible journaling.

## Install

### macOS / Linux

```bash
curl -sL https://raw.githubusercontent.com/ernestchuang/biblos-melete/main/install.sh | bash
```

### Manual Download

Download the latest release for your platform from the [Releases](https://github.com/ernestchuang/biblos-melete/releases) page.

| Platform | File |
|----------|------|
| macOS (Apple Silicon) | `.dmg` (aarch64) |
| macOS (Intel) | `.dmg` (x64) |
| Windows | `.exe` installer |
| Ubuntu/Debian | `.deb` |
| Fedora/RHEL | `.rpm` |
| Any Linux | `.AppImage` |

### macOS Note

After installing, run this in Terminal to bypass Gatekeeper (the app is not yet code-signed):

```bash
xattr -cr /Applications/Bible\ Reading\ Plan.app
```
