# ZapFastX

[ZapFast](https://github.com/crmne/zapfast) for Windows, macOS and Linux with a few patches on top. This isn't a separate app: every new ZapFast release is picked up, patched and published here automatically, so you get all of upstream's updates. Differences from upstream:

<p align="center">
  <img src="docs/ticks.png" width="49%" alt="Read ticks turn blue even with read receipts off">
  <img src="docs/deleted.png" width="49%" alt="A message deleted for everyone stays, marked deleted">
</p>
<p align="center">
  <img src="docs/edits.png" width="49%" alt="Hovering edited shows what the message said before">
  <img src="docs/privacy.png" width="49%" alt="Screen privacy covers the chat list until you hover a row">
</p>
<p align="center">
  <img src="docs/ghost.png" width="49%" alt="With ghost mode on, others see your last seen instead of online">
  <img src="docs/scheduled.png" width="49%" alt="Right-click Send to schedule a message for later">
</p>
<p align="center">
  <img src="docs/reminders.png" width="49%" alt="Right-click a message, Remind me, to get a notification about it later">
  <img src="docs/updates.png" width="49%" alt="Each upstream release is patched and offered as an update">
</p>

## Features

<details>
<summary><b>Read ticks always show</b></summary>

They show even with your account's read receipts off.

</details>
<details>
<summary><b>Deleted messages stay</b></summary>

Messages others delete for everyone are kept and marked *deleted*, or folded to a line saying who deleted them, which opens with a click (Settings → Chats). With **Download files automatically** on, photos and voice notes download as they arrive, so deleted ones are kept too.

</details>
<details>
<summary><b>Edits keep their history</b></summary>

Hover *edited* on someone's message to see what it said before.

</details>
<details>
<summary><b>Screen privacy</b></summary>

Covers chats, messages, media, names and avatars until hovered (Ctrl+Shift+H, off by default). By [paulo1403](https://github.com/paulo1403) ([crmne/zapfast#451](https://github.com/crmne/zapfast/pull/451)), via [ZapFaster](https://github.com/eternalwaitt/zap-faster).

</details>
<details>
<summary><b>Ghost mode</b></summary>

Never shows you as online or typing (Settings → Privacy, off by default).

</details>
<details>
<summary><b>Read receipts when you reply</b></summary>

With read receipts off, replying lets people see you read what came before your reply (Settings → Privacy, off by default).

</details>
<details>
<summary><b>Modern look</b></summary>

Neutral greys in place of WhatsApp's tints, glass bars, rounder bubbles and the chat in a floating card (Settings → Appearance, off by default).

</details>
<details>
<summary><b>Scheduled messages</b></summary>

Right-click Send to send text, photos or files later, up to a week ahead. Waiting messages sit above the composer until they go.

</details>
<details>
<summary><b>Messages scheduled in WhatsApp</b></summary>

One that someone schedules in WhatsApp opens in the chat at its time, instead of showing as unsupported. Based on work by [8bury](https://github.com/8bury) ([crmne/zapfast#1621](https://github.com/crmne/zapfast/pull/1621)).

</details>
<details>
<summary><b>Group activity</b></summary>

Lines between a group's messages say who joined, left, was added or removed, and what changed about the group (Settings → Chats).

</details>
<details>
<summary><b>Mentions in muted groups</b></summary>

Pick whether mentions and replies still notify you from a muted group, and whether @all does too (Settings → Notifications).

</details>
<details>
<summary><b>Reminders</b></summary>

Right-click a message → **Remind me** to get a notification about it later. Clicking the notification opens the message.

</details>
<details>
<summary><b>Old media clean-up</b></summary>

Deletes media downloaded more than 3 months ago (Settings → Files, off by default). Media from deleted messages is always kept, by Clear too.

</details>
<details>
<summary><b>Readable file names</b></summary>

A downloaded document keeps its own name, in any script, and a photo or voice note says when it was sent.

</details>
<details>
<summary><b>Updates from this repository</b></summary>

Updates come from here rather than from upstream, so they keep these changes.

</details>

Everything else is upstream ZapFast. The changes are in [`patches/`](patches).

## Download

**[Get the latest release](https://github.com/Goodly58/zapfastX/releases/latest)** and pick the file for your system:

| System | File |
| --- | --- |
| Windows (x64 or ARM64) | `.msi` |
| macOS | `.dmg` |
| Linux (x64 or ARM64) | `.deb`, `.rpm`, AppImage or `.tar.gz` |

> [!NOTE]
> The Mac app is unsigned, so open it the first time from System Settings → Privacy & Security → **Open Anyway**.

## About

Unofficial build, not affiliated with ZapFast, WhatsApp or Meta. ZapFast © Carmine Paolino and contributors, [MIT](LICENSE).
