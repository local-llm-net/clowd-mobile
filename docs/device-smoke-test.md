# Device smoke test checklist

Use this checklist to test a Clowd Companion beta build on one phone. It covers ordinary
Clowd or mullama chat first, then the separate Windows companion preview. Work with
synthetic data only and never paste real tokens, pairing links, QR codes, private addresses
or personal content into a report or screenshot.

## Verification note

This checklist was written from the README and the app source on Linux. It has **not** been
walked through on a physical Android or iOS phone or against a Windows preview host here, so
every device step below is **unverified** until someone runs it. Mark each step pass, fail or
skipped in the report.

## 1. Prerequisites

- A beta build installed on an Android or iOS phone (from `flutter run` or a release build).
- A computer on the same Wi-Fi with Clowd (Remote access enabled) or mullama running, and a
  small model loaded. For Tailscale steps, the phone and computer are signed in to the same
  tailnet.
- A phone with working camera, speaker and text-to-speech voice for read aloud.
- For the Windows preview: a compatible Clowd Windows build with remote access enabled and at
  least one installed model, plus a second model to request a switch to, and a synthetic image
  (JPEG, PNG or WebP up to 4 MiB).
- A way to see Clowd's approval prompt on the Windows computer for section 4.

## 2. Pairing (ordinary Clowd or mullama)

| Step | Action | Expected result |
| --- | --- | --- |
| 2.1 | On the computer, show the pairing QR code and link: `mullama remote pair`, or Clowd **Settings → Remote access**. | A QR code and a `localllm://pair?...` link appear. Do not include either in the report. |
| 2.2 | On the phone, open the app, tap **Scan QR code**, allow camera access if asked, and point at the QR code. | The scanner closes, the server is paired and appears under **Servers**; after probing it shows **Online**, its kind and version, and whether a model is loaded. |
| 2.3 | Repeat pairing using **Paste pairing link**, pasting the link from step 2.1, then tap **Continue**. | The server from step 2.2 is updated in place: no second entry is added, its name stays the same and it reaches **Online**. No error about an unsupported version appears. |
| 2.4 | On **Servers**, open the server options menu and choose **Remove**, so the next pairing makes a fresh entry (pairing a URL that is already saved keeps the old name). Then use **Enter manually**: type the base URL, the token, and a synthetic name such as `desk-test`, and tap **Continue**. | A new server is added with the name `desk-test` and reaches **Online**. A discovered server in the list may also be paired this way with its token. |
| 2.5 | Use **Enter manually** with the same base URL and a deliberately wrong token. | A **Pairing failed** message says that the server rejected the token. Nothing is saved: no entry is added and `desk-test` still reaches **Online**. |
| 2.6 | Use **Enter manually** with a URL that no server answers on. | **Server not reachable right now** appears and offers **Save anyway**. Cancelling saves nothing. **Save anyway** adds the server as **Offline**, and you can retry or remove it. |

## 3. Route changes: LAN to Tailscale and back

| Step | Action | Expected result |
| --- | --- | --- |
| 3.1 | Pair a server whose link contains both a local network address and a Tailscale address. Stay on the same Wi-Fi. | **Servers** shows **Local network** as the active route. |
| 3.2 | Turn off Wi-Fi on the phone (keep Tailscale connected) and tap **Check all** on **Servers**, or reopen the app. | The route changes to **Tailscale** (or **Tailscale (encrypted)** for an `https://….ts.net` address) and the server stays **Online**. |
| 3.3 | Open a chat and send a synthetic message over that route. | The reply arrives; no re-pairing was needed. |
| 3.4 | Turn Wi-Fi back on, tap **Check all** or reopen the app, and send another message. | The route returns to **Local network** and chat still works. |
| 3.5 | Stop the computer server, tap **Check all**, then start the server again and check again. | The card shows **Offline** with an error, then recovers to **Online** after the server returns. |

## 4. Ordinary chat: streaming, Stop, model picker and read aloud

Skip this section's approval steps if you only have Clowd or mullama without the Windows
preview; streaming, Stop, model picker and read aloud are ordinary chat features.

| Step | Action | Expected result |
| --- | --- | --- |
| 4.1 | Open a chat on the paired server and ask a short synthetic question. | The reply streams into the conversation; the send button becomes **Stop** while it is streaming. |
| 4.2 | Ask a longer question, such as "Count from 1 to 100, one number per line.", then tap **Stop** while it streams. | Streaming stops, the message is marked **Stopped**, and the app does not silently retry the request. |
| 4.3 | Tap **Retry** on a stopped or failed reply, or **Regenerate** on the last reply. | A new reply is requested and appears normally. |
| 4.4 | Tap the model chip, refresh the model list and choose a model. | The list matches `/v1/models`; the chosen model is shown on the chat and remembered for that server. |
| 4.5 | On a finished reply, tap **Read aloud**. | The phone speaks the reply with a local voice; the icon changes to **Stop reading**. Tap it again and speech stops. If no voice is installed, a message asks you to install a local speech voice for your language. |
| 4.6 | Start read aloud, then leave the chat or app screen. | Speech stops when leaving the chat. |

## 5. Windows companion preview (separate from ordinary chat)

This section only applies to Clowd on Windows with the companion preview enabled. A server
without companion support does not show the **Windows companion** button. Every action needs
approval on the PC and is never retried automatically. Use synthetic prompts and the
synthetic image only.

| Step | Action | Expected result |
| --- | --- | --- |
| 5.1 | Confirm the server card shows model loaded and open a chat. | The monitor button has the **Windows companion** tooltip; without a companion host it is absent. |
| 5.2 (approved switch) | Choose another installed model in the model picker to request a switch for everyone on the PC. | The snackbar says the app is waiting for approval on the PC. Approve the switch in Clowd on Windows. The switch completes, the chosen model is saved for the chat and remembered for the server, and a message uses the new model. |
| 5.3 (declined switch) | Choose a different model in the picker, then decline the request in Clowd on Windows. | The app reports the PC's refusal or that the request could not complete; the chat keeps the previous model and the declined choice is not saved. Nothing retries automatically. |
| 5.4 (synthetic image question) | Tap **Windows companion → Ask about an image**, choose a synthetic JPEG, PNG or WebP under 4 MiB, enter a synthetic question such as "What shape and colour is in this image?", then tap **Send image to PC**. Approve on the PC and pick the matching projector if asked. | The app shows the waiting notice and **Stop waiting**. After approval, the answer appears on the phone. A file over 4 MiB or a non-image is refused before sending. |
| 5.5 (Stop waiting) | For another image question, tap **Stop waiting** before the PC answers. | The phone stops waiting and reports no result; the note warns that work on the PC may continue. |
| 5.6 (approval note) | Open **Windows companion** and try an action without approving it on the PC. | The app waits for approval on the PC and does not claim success. Declining on the PC returns control to the phone without retrying. |

## 6. Report template

Create a device report with the
[mobile test report form](https://github.com/local-llm-net/clowd-mobile/issues/new?template=test_report.yml)
or copy this template into a new issue. Use only synthetic data.

```text
App version or commit:
Device type and OS version:
Phone platform tested (Android / iOS / both):
Host app (Clowd / mullama), version or commit, OS and model:
Route types tested (Local network / Tailscale IP / Tailscale HTTPS):
Companion preview tested? (yes / no / not available):

Checklist results (pass / fail / skipped):
Pairing: QR / paste link / manual / bad token / unreachable
Routes: LAN / Tailscale / back to LAN / offline recovery
Chat: streaming / Stop / Retry or Regenerate / model picker
Read aloud: start / stop / no voice
Windows preview: approved switch / declined switch / image question / Stop waiting

What worked:

What failed or needed a workaround (step numbers please):

Skipped cases and why:

I confirm this report has no real tokens, pairing links, QR codes, private addresses or
personal content.
```

## 7. Reporting secrets

Before posting, remove QR codes, pairing links, tokens, host addresses, device identifiers
and personal chat content from logs, screenshots and attachments. Report security problems
privately as described in [SECURITY.md](../SECURITY.md), not in a public issue.
