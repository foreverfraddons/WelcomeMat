# Welcome Mat

> **All rights reserved.** You may install Welcome Mat and use it for your own play. Copying, changing or reusing its code, designs, artwork or texts, or uploading it anywhere else, is not allowed without written permission. See [LICENSE](LICENSE).

An addon for **World of Warcraft: Forever**: a welcome screen when you log in and an AFK screen when you're away, drawn over the live game.

## What it does
- **Build your own:** 27 pieces (clock, next quest, durability, mail, bags, gold, guild, friends, whispers, raid countdown, cooldowns, your own to-do list and more). Drag them out of the menu to where you want them, as a small tile, a headline or in full.
- **Start from a ready-made one:** 14 layouts, or an empty screen. Login and AFK can differ or be the same, and each character can have its own.
- **The live game behind it:** let the camera go round, face your character, sit or kneel, and hide the interface.
- **Your character** as a 3D model, with the emotes, light and gear you choose.
- **Music:** three songs of its own, or yours.
- **Your watermark** on the screens, and while you play if you want.
- **Share it:** copy a code, paste a friend's. Your own texts stay out unless you add them.
- **Your screens are safe:** save them by name, and anything that takes the place of one you made asks first or keeps it for you.
- **Never in the way:** it closes by itself for a fight, an invite, a ready check, a trade or a summon.

## Works better with
**EverArrow** (leads you to your quest), **Questicus** (your route), **EyeKneed** (finds a repair vendor or a mailbox) and **AltOrders** (work orders). None of them is needed: what requires one is greyed out and says so.

## Using it
- `/wmat` or `/welcomemat` - build your screens. Hold **Space** there to hide the menu.
- `/wmat login`, `/wmat afk` - look at them
- `/wmat off` - they no longer open by themselves
- `/wmat minimap` - the minimap button on or off

**Your own pictures and songs** go into `Interface\AddOns\WelcomeMat\Media\Images` (.png, .tga, .jpg, .blp) and `Media\Music` (.mp3, .ogg). Close the game fully and start it again, then type the file's name in the setup. Keep a copy elsewhere: an update can empty these folders.

## Repository
- `WelcomeMat/` - the addon folder (install it as `Interface\AddOns\WelcomeMat`).
- `.pkgmeta` - packaging for CurseForge; `.github/workflows/` - a syntax check on every push and a release workflow run by hand.

## Copyright
Copyright (c) 2026 Fatedfr. All rights reserved. This is not open source: see [LICENSE](LICENSE). The Barlow fonts are under the SIL Open Font License.
