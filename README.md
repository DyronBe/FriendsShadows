# FriendsShadows

<p align="center"><img src="docs/logo.png" alt="logo" width="160"></p>

Keep your Battle.net friends' real names off screen. FriendsShadows shows their BattleTag instead, without the `#1234` number, and hides the number of your own BattleTag.

It is made for streaming, recording and screenshots: no real name or full BattleTag on screen, even for a second.

<!-- Screenshot: friends list before / after -->

## What it hides

| Where | Before | After |
|-------|--------|-------|
| Friends list and Contacts window | real name | `BattleTag` |
| Friend tooltips | real name | `BattleTag` |
| Battle.net pop-ups (online, offline…) | real name | `BattleTag` |
| Your own BattleTag at the top of the list | `Name#1234` | `Name` |

FriendsShadows has no options and no command: it works as soon as it is enabled. Disable the addon to see real names again.

## How it works

- At login, FriendsShadows builds a map of each Battle.net friend's real name and BattleTag. The map is refreshed when your friend list changes.
- Each text the interface writes is checked, and real names found in it are replaced on the fly.
- Game tooltips, the friends window and the Contacts window are checked again each time they open.

FriendsShadows only uses secure hooks: it replaces no Blizzard function, so it causes no taint and does not block any action in combat.

## Compatibility

| Client | Interface |
|--------|-----------|
| World of Warcraft (Retail) | 12.1.0, 12.1.5, 12.1.7 |
| World of Warcraft Forever | 1.60 (Contacts window) |

## Installation

- With an addon manager: search for **FriendsShadows** on CurseForge, Wago or WoWInterface.
- By hand: download the zip from the [GitHub releases](https://github.com/DyronBe/FriendsShadows/releases), then extract it into `World of Warcraft/_retail_/Interface/AddOns/` (or the folder of your client).

<!-- Links: CurseForge, Wago and WoWInterface pages once published -->

## Known limitations

- Some texts are protected by the game ("secret" values). An addon cannot read or change them, so FriendsShadows leaves them as they are.
- Only Battle.net friends are covered. Character names of in-game friends are not real names and stay visible.
- Chat lines are not rewritten.
- Other addons that show friends in their own windows (broker bars, chat addons…) can still show real names.
- Do not run FriendsShadows together with another addon that rewrites the same texts. Use only one of them.

## Bugs and suggestions

Open an issue on [GitHub](https://github.com/DyronBe/FriendsShadows/issues). Say where a real name is still visible (window, tooltip, notification) and which client you use. Do not post screenshots that show real names.

## License

[MIT](LICENSE)

---

## En français

FriendsShadows masque le nom réel (Real ID) de tes amis Battle.net. Il le remplace par leur BattleTag, sans le `#1234`. Le numéro de ton propre BattleTag disparaît aussi.

Les noms sont masqués dans :

- la liste d'amis et la fenêtre Contacts ;
- les infobulles des amis ;
- les notifications Battle.net.

L'addon est pratique pour streamer ou faire des captures. Il n'a ni option ni commande : il suffit de l'activer.
