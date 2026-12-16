# Brick Town Smash

A bright, silly brick-toy driving game for kids aged 5 to 10, made by 2 Brothers Games LLC. Kids drive around a little island town, smash cars into toy bricks, find hidden cars, unlock new lands and, if they like, play learn and play challenges along the way.

- **iPhone and iPad app:** coming soon to the App Store. About page: https://2brothersgames.com/
- **Web version:** https://bricktownsmash.com/ is offline for now. The domain no longer points at this project; ask Eric about it.

Best on an iPad held sideways. Every action works with touch, a game controller or the keyboard.

## What's in this folder

- `index.html`: the whole game, in one file. The website and the app use this same file.
- `ios/`: the iPhone and iPad app. It shows `index.html` full screen from inside the app, so it plays fully offline (three.js and the font are bundled in `ios/BrickTownSmash/Web/`). It also adds phone vibrations, restarts the game if iOS stops it, and opens 2brothersgames.com and the privacy policy in Safari.
- `sw.js`, `manifest.webmanifest`, `icon-*.png`: let the web version work offline and be added to a home screen.
- `CLAUDE.md`: the rules Claude follows when changing the game.
- `CNAME`: the web address for GitHub Pages. Don't change it.

## Changing the game (no coding needed)

You change the game by asking Claude in plain words. Claude makes the change, tests it, and uploads it.

One-time setup:

1. Make a free GitHub account at https://github.com and send your username to Eric.
2. Eric adds you to this project. Accept the invitation GitHub emails you.
3. Install the Claude app on your Mac from https://claude.ai/download and sign in.
4. Open the Code tab, start a new session in your Documents folder, and paste this as your first message:

   > Set me up to work on the game at https://github.com/ericjkunz/brick-town-smash. Read its CLAUDE.md and follow the "Getting access" steps.

Claude does the rest and tells you if it needs you to click anything. After that first time, open the `Documents/2BrothersGames/BrickTownSmash` folder in the Code tab whenever you want to work on the game.

Then just say what you want. For example:

- "Add a fire truck that's really long and slow."
- "Make the mystery boxes come back faster."
- "Put the new version on my iPad."
- "I don't like the last change. Undo it."

The instructions Claude follows are in `CLAUDE.md`. You never need to read or edit them, but you can ask Claude to add a new rule there.

## Grown-up settings

The ⚙️ button opens the grown-up settings, after a times question a young child can't answer. They include a play timer, a music switch, a quiet sound mode and Reduce motion. Reduce motion stops the screen shaking, zooming and flashing, and stops cars flipping. It follows the device's own Reduce Motion setting unless a grown-up changes it here. The settings also hold the only links out of the game: 2brothersgames.com and its privacy policy.

There are no purchases. Everything is earned with coins collected in the game, or found while playing.

## Privacy and stats

The game sends a few anonymous gameplay stats (Play, Drive, Area, Garage, Mystery box, Barn, Learn and play, Grown-up settings, Session, Error). There are no names, IDs, device type or location. They go through our Cloudflare relay, which removes the player's IP address, to Plausible under the site name `bricktownsmash.2brothersgames.com`. The relay also accepts the old name, `bricktownsmash.com`, from older copies of the game and changes it to the new one. Every stat must stay within https://2brothersgames.com/privacy.html. If a new stat would go beyond it, update the policy first.

App crashes come from Apple's own crash reports, in Xcode under **Window › Organizer › Crashes**. Glitches inside the game, such as freezing, running very slowly, losing its picture or being restarted by iOS, are counted as `Error` in the stats.

## Building the app

Open `ios/BrickTownSmash.xcodeproj` in Xcode, pick your Team under **Signing & Capabilities**, choose a simulator or device, and press Run. The app's name on the home screen is "Brick Smash". After changing `index.html`, rebuild the app so it includes the new version.
