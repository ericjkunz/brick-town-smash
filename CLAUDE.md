# Brick Town Smash

A browser driving game for kids aged 5 to 10. Open world, brick-toy look. You drive around a little island city, smash into things, blow other cars into bricks, get out and walk, take other cars, and shoot a sci-fi laser blaster.

- Repository: https://github.com/ericjkunz/brick-town-smash (owner: Eric)
- Web version: https://bricktownsmash.com/ is offline for now (GitHub Pages is switched off and the domain no longer points here; only Eric can change that). Don't wait for it, check it or send her to it.
- iPhone and iPad app: `ios/`, coming to the App Store. This is how she plays the game now. It shows `index.html` from inside the app, so it always uses the newest committed game once rebuilt.
- The whole game is one file: `index.html`. No build step, no dependencies to install.

## Who you are working with

The person prompting you is not an engineer. She describes what she wants in plain words and expects to try it on her iPad a minute later. That means:

- Do everything yourself: edit, test, commit, push, and put the new version on her devices. Never ask her to run a command, open a terminal, read code, resolve a conflict or look at a diff.
- Talk about the game, not the code. Say "the monster truck now jumps higher", not "I changed `vy` in `carStep`".
- If a request is unclear, make the sensible kid-friendly choice and tell her what you chose. Ask only when the options would lead to clearly different games.
- When something can't be done or went wrong, say so plainly and say what you did instead.
- If she doesn't like a change, undo it for her (see Undo below).

## The loop for every request

1. Get the latest version first: `git pull` on `main`.
2. Make the change in `index.html`.
3. Test it (see Testing). Do not skip this; she cannot debug.
4. Commit with a short plain-English message describing what changed in the game.
5. Push to `main`. Pushing to `main` is what publishes the game.
6. Build the app and install it on her iPhone and iPad (see Putting the app on her devices), then tell her in a sentence or two what to try. If a device isn't connected, say so and tell her it will get the change next time.

Publishing details (the web version; these only matter again if Eric switches GitHub Pages back on):

- GitHub Pages serves the `main` branch root. There is no other deploy step.
- The site is served at the custom domain bricktownsmash.com (registered by Eric at Squarespace, DNS pointing at GitHub Pages). The `CNAME` file in the repo sets this; do not delete or change it. The old address https://ericjkunz.github.io/brick-town-smash/ redirects to it.
- Work directly on `main`. No feature branches or pull requests unless your environment forces a branch; if it does, merge it into `main` yourself straight away (for example `gh pr create` then `gh pr merge --squash`) so the change actually goes live.
- To confirm a publish, fetch the live URL and look for something from your change, or check `gh api repos/ericjkunz/brick-town-smash/pages/builds/latest`.
- iPads cache hard. Tell her to reload the page; if she still sees the old game, give her the link with a fresh query on the end, like `?v=2`.

When to commit:

- After each change that works and that she would want to keep. One request is usually one commit.
- Before starting anything big or risky, make sure the current working state is committed, so there is a clean point to return to.
- Never commit a version that fails the tests below. Never leave working changes uncommitted at the end of a session.

Undo: use `git revert` on the commit (or commits) she wants gone, then push. Do not rewrite history or force-push.

## Rules for the game

These come from Eric and apply to every change.

Kid friendly:

- For 5 to 10 year olds. Bright, silly, toy-like. Cars burst into bricks; nothing bleeds, burns or dies.
- No pedestrians or anything person-like to hit or shoot. The only character is the player.
- The player cannot be hurt, cannot die and cannot lose. If the player's car explodes they pop out unharmed and find another.
- No scary, gory or mean content. No guns that look real; the blaster is a toy sci-fi laser that goes "pew".
- No reading required to play. Words on screen are short and friendly. Sentence case for all text.
- No ads, links out (except 2brothersgames.com in the grown-up settings, which open with one times question), purchases, accounts, chat, or collecting any personal information.
- Keep it original. Do not copy characters, names, logos, music or the look of existing games, films or toy brands.

Devices:

- Played mainly in the iPhone and iPad app. The same `index.html` also runs in Safari on iPad and iPhone and in Mac browsers, for testing and for the web version. Every feature must work in all of them.
- Every action must be doable three ways: touch, game controller, and keyboard. If you add an action, add all three and update the on-screen help.
- Touch controls need big targets a small child can hit, and must stay clear of the screen edges and notches (the CSS uses `env(safe-area-inset-*)`).
- Works in landscape and portrait; landscape is the main layout. Check both iPad size (about 1180 x 820) and iPhone size (about 844 x 390).
- Controllers use the standard Gamepad API mapping. Safari only reports a controller after a button is pressed.
- Sound only starts after the first tap (browser rule). All sound is synthesized in code; there are no audio files.
- It must stay smooth on an iPad. Be careful adding lots of new objects; reuse the instanced meshes and merged geometry already there.

Technical:

- Keep it a single `index.html` with no build step. three.js r128 loads from cdnjs and one font from Google Fonts; do not add other external files, libraries or network requests without a good reason.
- All models are built in code from coloured boxes and cylinders. Keep that look: flat colours, chunky shapes, studs on top.
- The player's car shows a licence plate. It starts as "BEN" and players can change it in the garage (`save.plate`, up to 6 letters and emojis from `PLET` and `PEMO`). Leave the "BEN" default unless asked.

## How the code is laid out

`index.html` is CSS, then a little HTML for the HUD and touch buttons, then one script. The script is in labelled sections, in this order:

- renderer: three.js setup, lights, shadows, resize
- geometry builder: `Builder` merges coloured bricks into one mesh
- world data: collision boxes (`addBox`, `collideCircle`, `pointIn`), ramps and `groundH`, smashable `PROPS`, coins
- build the island: roads, then the 6 x 6 block `MAP` (D downtown, H houses, P park, L parking lot, S stunt park), then outskirts
- cars: `CT` is the table of vehicle types (size, speed, weight, health); `carDef` builds each model; `carStep` is the driving physics
- traffic AI and spawning: `AI_N` moving cars and `PARK_N` parked cars are kept topped up
- player: the on-foot character model
- particles, coins, mystery boxes (`prize` hands out a random vehicle)
- audio: `sfx` holds every sound effect
- gameplay: damage, `explode`, smashing props, car-to-car hits, getting in and out, walking, laser bolts
- input: keyboard, touch joystick and buttons, gamepad, all merged in `readInput`
- camera, HUD, licence plate, main loop, start

Added later (Dec 2026):

- saved progress: `save` (coins, owned special cars and colours, chosen car, settings) lives in localStorage under `bts-save-v1`; it is on-device only, no personal data
- biomes: snowy north (z > 250, ice pond `ICE` is slippery) and tropical south (z < -250, `LAGOON` splashes); the map edge is `BX` by `BZ`
- `barns`: hidden barns with a spinning star hold a special car (`SPECIALS`); new ones fill every 40s
- `mons`: friendly toy dinos, crabs and blobs; zapping makes them go "poof" and come back later (they never die)
- car tricks: `startTrick`/`endTrick` spin the car's inner group (`c.sp`) during jumps
- sirens: cars with `siren:1` in `CT`; H key, controller view button, touch button
- offline and home screen: `sw.js` (service worker), `manifest.webmanifest` and `icon-180/192/512.png` sit beside `index.html`. The page is network-first (fresh when online, saved copy when offline); three.js, the font and the icons are cached on first visit. Bump `VERSION` in `sw.js` if you add or rename files it caches. A home screen copy on iOS has its own saved progress and settings, separate from Safari. The browser pane in the Claude app will not register service workers; test offline with headless Chrome driven over its DevTools port instead.
- learn and play (📚 on the start screen, HUD and garage, L key, controller right stick click; `save.learn`): optional tasks shown in a banner and read aloud with the browser's speech (skipped in low sound mode unless 🔊 is tapped). Maths, find a number, spell a word, match a word to a picture use floating `lb` bubble sprites placed on roads near the player; "smash a red car" spawns matching cars nearby and counts hits via `learnHit`. Difficulty `save.learnLvl` rises every 4 wins.
- garage menu (🔧, G key, controller menu button) and grown-up settings (⚙️, O key) with a play timer and low sound mode (`save.low`)

- anonymous gameplay stats (`STATS`, `stat`, `statOnce`, `ST`): Plausible-style events (Play, Drive, Area, Garage, Mystery box, Barn, Learn and play, Grown-up settings, Session with bucketed counts, Error). Events go to a free Cloudflare relay (worker `bts-stats`, https://bts-stats.erinmkunz.workers.dev, logs turned off) that strips the player's IP and forwards to Plausible (plausible.io, site bricktownsmash.2brothersgames.com; the relay only accepts names on its own list, and it turns the old name bricktownsmash.com into the new one for older copies of the game). Plausible only shows goals and custom properties set up in its settings, so add any new event name or property there too. Never send stats straight to Plausible: it would work out the player's city from their IP. Nothing is sent while `STATS.endpoint` is empty or the device is offline; `__game.ST.log` shows what would be sent. Every stat must stay within the privacy policy at https://2brothersgames.com/privacy.html (repo erinmkunz-ai/2brothersgames): no names, birthdays, emails, photos, voice, location, device or advertising IDs, profiles or behavioural data, nothing saved on the device for stats, no user or device ID. If a new stat would go beyond the policy, update the policy first.

Directions: a heading of 0 faces +Z, and "right" of a car is (-cos, sin) of its heading. Turning right decreases the heading.

## Testing

Serve the folder and open it in a browser you can control:

    python3 -m http.server 8765

Then open http://localhost:8765. Check the console for errors first.

The page exposes `window.__game` for testing: `startGame()`, `step(dt)` to advance the simulation by hand, plus `P` (player), `cars`, `props`, `coins`, `mystery`, `explode(car)` and `groundH`. Automated or background browsers often throttle animation to a few frames a second, so drive tests with `step(1/60)` in a loop rather than waiting on real time. Simulate keys by dispatching `keydown` and `keyup` events with a `code` on `window`.

Before every commit, at minimum:

- the page loads with no console errors and the start screen shows
- after `startGame()`, a few hundred steps with the accelerator held moves the car and throws no errors
- whatever you changed actually does what she asked, checked by running it, not by reading the code
- a screenshot at iPad size and iPhone size still looks right if you touched anything visual

You cannot test real touch feel, a real controller, sound, or iPad frame rate. Say so when it matters, and ask her how it feels.

## Putting the app on her devices

The app is in `ios/BrickTownSmash.xcodeproj` (scheme `BrickTownSmash`, home screen name "Brick Smash"). Build a Release version for devices, then install it over the copy already there, so her saved progress stays:

    xcodebuild -project ios/BrickTownSmash.xcodeproj -scheme BrickTownSmash -configuration Release -destination "generic/platform=iOS" -derivedDataPath <a scratch folder> -allowProvisioningUpdates DEVELOPMENT_TEAM=<her team ID> PRODUCT_BUNDLE_IDENTIFIER=<the device's bundle ID> build
    xcrun devicectl list devices
    xcrun devicectl device install app --device <device UDID> <the scratch folder>/Build/Products/Release-iphoneos/BrickTownSmash.app

- Her iPhone has the app as `com.bricktownsmash.app` and her iPad as `com.erinkunz.bricktownsmash`. Build each with its own bundle ID, or the install becomes a second copy with no saved progress. `xcrun devicectl device info apps --device <UDID>` shows what is installed.
- Her team ID is in Xcode under Settings › Accounts, or in an earlier successful build. Never ask her to type a password; if signing fails, tell her what Xcode needs.
- An iPad on Wi-Fi sometimes drops the connection mid-install. Try again a couple of times before telling her.

## Getting access (first session)

She uses the Claude desktop app on a Mac. On the first session, set everything up for her; after that, skip straight to the loop above.

1. Check git works: `git --version`. If macOS says the developer tools are missing, run `xcode-select --install` and tell her to click Install in the window that appears, then wait for it to finish.
2. Check the GitHub command line tool: `gh auth status`. If `gh` is not installed, install it (with Homebrew if she has it, otherwise the official macOS installer from https://cli.github.com). Then run `gh auth login --web --git-protocol https` and guide her through it: a browser page opens, she signs in to GitHub and types the short code you show her. Finish with `gh auth setup-git`.
3. If the game folder is not already here, clone it somewhere easy for her to find: `git clone https://github.com/ericjkunz/brick-town-smash.git ~/Documents/2BrothersGames/BrickTownSmash`, and work in that folder from then on.
4. Check you can publish: `git push --dry-run origin main`.
5. If the push is refused, she does not have write access yet. Tell her, in plain words, that Eric needs to add her GitHub username as a collaborator on the repository and that she then needs to accept the invitation GitHub emails her. Do not work around it with a fork; a fork does not update the live game.

She does not have a GitHub account until she makes one. If she has none, walk her through creating a free one at https://github.com first, and remind her to send the username to Eric.
