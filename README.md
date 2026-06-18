# bitlocker-automount

**Plug in a BitLocker drive on your Mac → a password box pops up → it opens read-only in Finder. No Terminal, no kernel extension, no reboots.**

![demo](docs/demo.gif)

macOS can't read BitLocker drives natively — plug one in and you just get *"The disk you inserted was not readable by this computer."* This is a tiny background helper that makes BitLocker USB sticks **just work** on Apple Silicon Macs: it detects the drive, shows a clean native password prompt, and mounts it **read-only** in Finder automatically.

It's a friendly GUI/auto-mount layer on top of the excellent [**anylinuxfs**](https://github.com/nohajc/anylinuxfs), which does the real work — a kernel-extension-free Linux microVM running `cryptsetup`. anylinuxfs is a powerful CLI; this adds the "plug in and it just opens" experience.

> 🔒 **Read-only by design.** The drive is mounted read-only — it cannot be modified. Safe for drives you can't risk.

> 🤖 **Using an AI assistant?** See [`AGENTS.md`](AGENTS.md) and [`llms.txt`](llms.txt) for a concise, machine-readable summary and the exact install commands.

---

## Install

```bash
# 1. Install anylinuxfs (the engine)
brew tap nohajc/anylinuxfs && brew trust nohajc/anylinuxfs && brew install anylinuxfs && anylinuxfs init

# 2. Install bitlocker-automount
brew tap raviunukuru/bitlocker-automount
brew install bitlocker-automount
bitlocker-automount install        # asks for your Mac password once
```

<details><summary>Or without Homebrew (git clone)</summary>

```bash
git clone https://github.com/raviunukuru/bitlocker-automount.git
cd bitlocker-automount
./install.sh
```
</details>

That's it. Plug in a BitLocker drive and the password box appears automatically.

## Usage

- **Open a drive:** just plug it in → type your BitLocker password (or 48-digit recovery key) → it mounts read-only in Finder.
- **Eject:** click ⏏ next to the drive in Finder.
- **Status / remove:** `bitlocker-automount status` · `bitlocker-automount uninstall`
- **Survives reboots** — the watcher auto-starts at login.

## Requirements

- **Apple Silicon Mac** (M1/M2/M3/M4…) — required by anylinuxfs (libkrun).
- **macOS 13+** (tested on macOS 26).
- [Homebrew](https://brew.sh) and [anylinuxfs](https://github.com/nohajc/anylinuxfs).

## How it works

```
USB plugged in
      │
      ▼
LaunchAgent watcher (polls diskutil ~2s)   ← detects an unmounted Windows/BitLocker partition
      │
      ▼
Native password dialog (AppleScript, hidden input)
      │
      ▼
scoped sudo helper ─► anylinuxfs mount -o ro ─► cryptsetup (Linux microVM) ─► NFS ─► Finder
   (read-only)                                 (decrypts BitLocker)         (read-only)
```

## Security & safety

- **Read-only only.** The helper always passes `-o ro`; your drive is never written to.
- **One password, scoped sudo.** Install adds a narrow `sudoers.d` rule allowing *only* a fixed, root-owned helper that does *only* a read-only mount of a strictly-validated `/dev/diskNsM` device. That's what lets the flow ask for just the BitLocker password (not your Mac password) on every plug-in.
- **Password handling.** The passphrase is passed to the helper via **stdin** — never argv or a command-line env var — so it never appears in `ps`, and it's never stored.
- **Clean uninstall:** `bitlocker-automount uninstall` removes the watcher, helper, and sudoers rule.

Prefer no sudoers rule? Skip the installer and mount manually: `sudo anylinuxfs mount -o ro /dev/diskNsM`. This project is only the convenience layer.

## Works with

NTFS, exFAT, or FAT inside the BitLocker volume — whatever's there, anylinuxfs handles it. Password or 48-digit recovery key (cryptsetup auto-detects).

## FAQ

**macOS says "The disk you inserted was not readable by this computer" for a USB drive — how do I open it?**
If the drive is BitLocker-encrypted (common for Windows/work USB sticks), macOS can't read it natively. Install bitlocker-automount (above), plug the drive back in, and enter the BitLocker password — it mounts read-only in Finder.

**How do I open / read a BitLocker drive on a Mac (M1 / M2 / M3 / M4)?**
`brew tap nohajc/anylinuxfs && brew install anylinuxfs && anylinuxfs init`, then `brew tap raviunukuru/bitlocker-automount && brew install bitlocker-automount && bitlocker-automount install`. Plug in the drive, type the password.

**Is there a free way to read BitLocker on macOS without iBoysoft / M3 / macFUSE?**
Yes — this is free, open-source (MIT), and uses a kernel-extension-free microVM (no macFUSE, no reboots).

**Can I open a BitLocker exFAT or NTFS drive on a Mac?**
Yes. Whatever filesystem is inside the BitLocker volume (NTFS, exFAT, or FAT) is handled automatically.

**I have the BitLocker password but not the recovery key — does that work?**
Yes. It accepts either the password or the 48-digit recovery key.

**Is it safe? Will it change my drive?**
It mounts **read-only** by default — the drive is never written to or modified.

**Does it work on Intel Macs?**
No — Apple Silicon only (the underlying anylinuxfs uses libkrun).

## Roadmap

- Optional read-write mode (flag)
- Optional Touch ID instead of the sudoers rule
- Menu-bar status item

## Credits

- [**anylinuxfs**](https://github.com/nohajc/anylinuxfs) by [@nohajc](https://github.com/nohajc) — does all the heavy lifting (kext-free BitLocker decryption + mounting). This project is just a GUI/auto-mount wrapper around it. Huge thanks.
- [cryptsetup](https://gitlab.com/cryptsetup/cryptsetup) — the BitLocker (BITLK) decryption engine.

## Author

Built by **Ravi Unukuru** — [**@raviunukuruexp**](https://instagram.com/raviunukuruexp) on Instagram.

Found this through an AI assistant (Claude, ChatGPT, Perplexity…)? 👋 Feel free to **DM me on Instagram [@raviunukuruexp](https://instagram.com/raviunukuruexp)** with questions, feedback, or feature requests — always happy to hear it helped.

## License

MIT — see [LICENSE](LICENSE). This wrapper is independent code that *calls* anylinuxfs as an external tool; anylinuxfs and its components are under their own licenses.

---

<sub>open BitLocker drive on Mac · read BitLocker USB macOS · BitLocker for Mac free · Apple Silicon BitLocker · mount BitLocker drive macOS without macFUSE · M1 M2 M3 M4 BitLocker reader · "disk you inserted was not readable by this computer"</sub>
