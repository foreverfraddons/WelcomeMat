# Welcome Mat

> **All rights reserved.** You may install Welcome Mat and use it for your own play. Copying, changing or reusing its code, designs, artwork or texts, or uploading it anywhere else, is not allowed without written permission. See [LICENSE](LICENSE).

An addon for **World of Warcraft: Forever**: a welcome screen when you log in, an AFK screen when you're away, and scenes for a flight, a new level, logging out, a break and a group photo, drawn over the live game.

## What it does
- **Build your own:** 67 pieces (clock, next quest, durability, mail, bags, gold, level, professions, goals, a timer, your own pictures, guild, friends, your group, whispers, raid countdown, six minigames, notes to your other characters, your own to-do list and more). Drag them out of the menu to where you want them, as a small tile, a headline or in full.
- **On a flight:** where you are going, a line that shows how far you are, when you land and what waits there.
- **Six minigames for the wait:** Sandworm (eat, grow, cut the others off), Sinkhole (swallow a whole town), a Word of the Day from Azeroth, word search, sudoku and memory. A Games button opens them while you play, for example while you wait for a raid. Every flight route has a high score list of its own, and games on the ground have separate ones, shared with guild, group and Battle.net friends who have Welcome Mat. You can turn the sharing off. A game on the ground pauses when you close it. Move the window by its top bar and resize it by its corner.
- **A new level:** a big number with rings, rays and embers, what you gained, what is new for you, and what you can do now. It waits until you are out of the fight. Turn it off, or choose when: every level, every few levels, from a level you choose, only at 60, or your own list.
- **Good night:** what you did, while the game logs you out.
- **A break:** a big countdown for a stream or a pause (`/welcome break 10`), with names, gold and mail hidden.
- **Group photo:** your group side by side as live models.
- **The scene button** opens a break, a ready-made screen or one you saved while you play. Move it, give its scenes keys, or turn it off.
- **Start from a ready-made one:** 27 layouts, or an empty screen. Login and AFK can differ or be the same, and each character can have its own.
- **The live game behind it:** let the camera go round or play your own row of shots, face your character, sit or kneel, and hide the interface.
- **Your character** as a 3D model, with the emotes, light and gear you choose.
- **Music:** three songs of its own, or yours.
- **Your watermark** on the screens, and while you play if you want.
- **Styles and pages:** glass, only text, your class or the zone's colours; up to five pages on one screen; guide lines, groups and several pieces at once.
- **The right one by itself:** a saved screen can take over in a city, in a dungeon, in a group, late at night or at the first login of the day.
- **Share it:** copy a code, paste a friend's. Your own texts stay out unless you add them.
- **Your screens are safe:** save them by name, and anything that takes the place of one you made asks first or keeps it for you.
- **Never in the way:** it closes by itself for a fight, an invite, a ready check, a trade or a summon.

## Works better with
**EverArrow** (leads you to your quest), **Questicus** (your route), **EyeKneed** (finds a repair vendor, a mailbox or a trainer), **AltOrders** (work orders) and **ForeverDB** (dungeons, quest chains, upgrades, spells to learn, and how long a flight takes). None of them is needed: what requires one is greyed out and says so.

## Using it
- `/welcome setup` - build your screens. `/wmat` does the same (`/welcome` alone is still the game's emote). Hold **Space** there to hide the menu.
- `/welcome login`, `/welcome afk` - look at them
- `/welcome break 10` - a break of 10 minutes; `/welcome break off` ends it
- `/welcome games` - the minigames, with or without a screen; `/welcome games button` - the Games button on or off
- `/welcome photo` - the group photo
- `/welcome flight`, `/welcome level`, `/welcome night` - look at those scenes
- `/welcome level off`, `on`, `every`, `every 10`, `every 10 from 20`, `60` or `20 40 60` - when the level up screen opens
- `/welcome button` - the scene button on or off
- `/welcome off` - they no longer open by themselves
- `/welcome minimap` - the minimap button on or off
- `/welcome reset` - back to the screens it came with; `/welcome help` - all of these in the game

In a data bar that takes LibDataBroker plugins, such as EllesmereUI's Data Bars (Broker Plugin block), you can add Welcome Mat, Welcome Mat Scenes and Welcome Mat Games.

**Your own pictures and songs** go into `Interface\AddOns\WelcomeMat\Media\Images` (.png, .tga, .jpg, .blp) and `Media\Music` (.mp3, .ogg). Close the game fully and start it again, then type the file's name in the setup. Keep a copy elsewhere: an update can empty these folders.

## Repository
- `WelcomeMat/` - the addon folder (install it as `Interface\AddOns\WelcomeMat`).
- `.pkgmeta` - packaging for CurseForge; `.github/workflows/` - a syntax check on every push and a release workflow run by hand.

## Copyright
Copyright (c) 2026 Fatedfr. All rights reserved. This is not open source: see [LICENSE](LICENSE). The Barlow fonts are under the SIL Open Font License.
