# Message Collections for iOS

Select messages and files from a Telegram chat, give the collection a name and share one card. Add a file later and both cards reflect the change. The recipient can open the same collection without joining the original chat.

<img src="preview.jpg" width="420" alt="New Year’s Gala collection with messages, a budget and a newly added decor proposal">

**Unofficial native iOS prototype.** [The Swift patch](collections.patch) targets [Telegram-iOS 13.5 at 4334a025](https://github.com/TelegramMessenger/Telegram-iOS/tree/4334a025cfdfcbf10ed5d98d5f07914797e7c19f). It runs in the iOS Simulator with a local demo account. No phone number or real credentials are needed.

## Run

Use an Apple Silicon Mac with Xcode 27.1 selected, an installed iOS Simulator runtime, the Xcode Metal Toolchain, Python 3 and Git. Run `xcodebuild -version` to check the selected Xcode and `xcrun --find metal` to check Metal. If Metal is missing, run `xcodebuild -downloadComponent MetalToolchain`. Install the simulator runtime in Xcode Settings → Components.

Start in a directory that does not already contain a `Telegram-iOS` checkout. Setup fetches the pinned upstream commit into a sibling directory, initializes submodules, downloads and verifies Bazel 9.2.0, and applies the patch. The build script generates a simulator config with dummy credentials. The first build downloads dependencies and compiles the full Telegram-iOS client, so allow time and disk space.

```sh
git clone https://github.com/ihafizovdesign-eng/message-collections-ios.git
cd message-collections-ios
./setup.sh
./build.sh
```

A successful build produces `../Telegram-iOS/bazel-bin/Telegram/Telegram.ipa`. Build output is saved in `logs/build.log`. Open Simulator, boot an iPhone, then install and launch the app.

```sh
open -a Simulator
xcrun simctl list devices booted
./launch.sh
```

With several devices booted, pass the desired simulator UDID to `./launch.sh` and `./replay.sh`. Use `./replay.sh` to start the scripted walkthrough with a fresh local demo account. For an existing checkout already patched at the pinned revision, skip setup and provide the matching Bazel executable in `tools/bazel-9.2.0-darwin-arm64`.

## Try the flow

1. Open **Finance · NYC Gala**. Long-press **Gala Budget.pdf**, tap **Select** and select the next five messages through the playlist question, including **Jazz Trio.pdf**.
2. Tap the stack with a plus. Name the collection **New Year’s Gala**. In **People → Choose People**, include **Michael · Event Owner** from Recent. Confirm the selection and create the collection.
3. Open the card. The top-right icon opens **Collection Info** where the owner can edit access. Use the share arrow, pick Michael and confirm.
4. After Michael asks for the decor proposal, return to Finance. Select **Decor Proposal.pdf**, tap the stack and choose **Your Collections**. Tap the collection directly or search for “Gala”.
5. Check both cards for **7 messages · 3 files**. Open the collection in Michael’s chat to see the new file from his perspective.

## Code map

Paths are relative to the patched `Telegram-iOS` checkout.

| Area | Swift file |
| --- | --- |
| Create, edit access, share, open the collection, and animate messages into the card | `submodules/TelegramUI/Sources/Chat/ChatControllerDemoCollections.swift` |
| Render the collection card and handle its open button | `submodules/TelegramUI/Components/Chat/ChatMessageTextBubbleContentNode/Sources/ChatMessageTextBubbleContentNode.swift` |
| Store collections, update linked cards, and play scripted replies | `submodules/TelegramCore/Sources/TelegramEngine/Messages/DemoMessageCollections.swift` |
| Start the local account and generate sample chats and PDFs | `submodules/TelegramCore/Sources/Account/OfflineCollectionsDemo.swift` |

## Demo limits

- The offline account requires the simulator and bundle ID `org.shumdemo.Telegram`.
- Michael is the scripted recipient. Sharing, replies and updates run locally. People and Password demonstrate the access flow. Passwords are session-only. Use dummy data. The reader shows file names, with documents in the source chat.
- Shipping would require server-side authorization, cross-account synchronization, attachment access and revocation. The accompanying film uses simulator footage with edited timing, reconstructed transitions, camera moves, tap rings and highlights. Those presentation effects are separate from the interactive build.

## License and credits

The Telegram-iOS changes in this repository are distributed under the GNU General Public License, version 2 or later. See [LICENSE](LICENSE) and [Telegram’s iOS source license](https://telegram.org/apps#source-code).

Built on [Telegram-iOS](https://github.com/TelegramMessenger/Telegram-iOS). The offline demo account and transport approach was inspired by [Telegram Video Favorites](https://github.com/KirillMigel/Telegram-Video-Favorites).
