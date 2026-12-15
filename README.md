# Message Collections for iOS

Select messages and files from a Telegram chat, give the collection a name and share one card. Add a file later and both cards reflect the change. The recipient can open the same collection without joining the original chat.

<img src="preview.jpg" width="420" alt="New Year’s Gala collection with messages, a budget and a newly added decor proposal">

**Unofficial native iOS prototype.** [The Swift patch](collections.patch) targets [Telegram-iOS 13.5 at 4334a025](https://github.com/TelegramMessenger/Telegram-iOS/tree/4334a025cfdfcbf10ed5d98d5f07914797e7c19f). It runs in the iOS Simulator with a local demo account. No phone number or real credentials are needed.

## Run

Use an Apple Silicon Mac with Xcode 27.1 selected, an iPhone simulator, Python 3 and Git. Clone this repo into a fresh parent directory. Setup downloads Telegram-iOS into a sibling directory, initializes submodules, verifies Bazel 9.2.0 against its pinned SHA-256 and applies the patch once. Allow time and disk space for a full Telegram build.

```sh
./setup.sh
./build.sh
open -a Simulator
# With one iPhone simulator booted
./launch.sh
```

Pass a simulator UDID to `./launch.sh` if several devices are booted. Run `./replay.sh` to start a fresh demo account. For an existing checkout already patched at the pinned revision, skip setup and provide the matching Bazel executable in `tools/bazel-9.2.0-darwin-arm64`.

## Try the flow

1. Open **Finance · NYC Gala**. Long-press **Gala Budget.pdf**, tap **Select** and select the next five messages through the playlist question, including **Jazz Trio.pdf**.
2. Tap the stack with a plus. Name the collection **New Year’s Gala**. In **People → Choose People**, include **Michael · Event Owner** from Recent. Confirm the selection and create the collection.
3. Open the card. The top-right icon opens **Collection Info** where the owner can edit access. Use the share arrow, pick Michael and confirm.
4. After Michael asks for the decor proposal, return to Finance. Select **Decor Proposal.pdf**, tap the stack and choose **Your Collections**. Tap the collection directly or search for “Gala”.
5. Check both cards for **7 messages · 3 files**. Open the collection in Michael’s chat to see the new file from his perspective.

## Implementation and limits

- `ChatControllerDemoCollections.swift` handles creation, access, sharing and the reader view. `DemoMessageCollections.swift` keeps the collection and its linked cards in local storage. `OfflineCollectionsDemo.swift` seeds the chats. The offline account requires the simulator and bundle ID `org.shumdemo.Telegram`.
- Michael is the scripted recipient. Sharing, replies and updates run locally. People and Password demonstrate the access flow. Passwords are session-only. Use dummy data. The reader shows file names, with documents in the source chat.
- Shipping would require server-side authorization, cross-account synchronization, attachment access and revocation. The accompanying film uses simulator footage with edited timing, reconstructed transitions, camera moves, tap rings and highlights. Those presentation effects are separate from the interactive build.

## Credits

Built on [Telegram-iOS](https://github.com/TelegramMessenger/Telegram-iOS). The offline demo account and transport approach was inspired by [Telegram Video Favorites](https://github.com/KirillMigel/Telegram-Video-Favorites).
