# Getting Brick Town Smash on the App Store

The text for every App Store Connect box (name, subtitle, description, keywords and review notes) is in [`AppStore/listing.md`](AppStore/listing.md). The screenshots are in `AppStore/screenshots/`.

## Already done in the app

- App icon (1024 × 1024, no see-through parts), name on the home screen ("Brick Smash"), version 1.0 (build 1).
- Plays sideways or upright on iPhone and iPad, full screen, with no status bar.
- Encryption question answered (`ITSAppUsesNonExemptEncryption = NO`, because the app only uses normal HTTPS), so App Store Connect won't ask on each upload.
- Apple's privacy file (`PrivacyInfo.xcprivacy`) lists the two kinds of anonymous stats and says there's no tracking.
- iCloud progress sync, using bundle ID `com.bricktownsmash.app`.
- Grown-up settings and the only two links out (2brothersgames.com and the privacy policy) sit behind a times question.
- Privacy policy, terms and support pages on 2brothersgames.com describe the stats and the iCloud copy.

## Steps in App Store Connect (only you can do these)

1. **Apple Developer Program** ($99/year) for 2 Brothers Games LLC, if it isn't active yet.
2. **Create the app** in App Store Connect → Apps → +. Platform iOS, name **Brick Town Smash**, language English (U.S.), bundle ID **com.bricktownsmash.app**, SKU anything (for example `bricktownsmash`). If the bundle ID isn't in the list, register it first at developer.apple.com → Identifiers with the **iCloud** capability turned on, and in the iCloud settings pick "Include CloudKit support" off (the game only uses key-value storage).
3. **Price.** The game has nothing to buy inside it, so it's either free or paid once. My suggestion was **$2.99**. A paid app needs the **Paid Apps agreement**, tax and banking filled in under **Business** before it can go on sale. Join the **App Store Small Business Program** so Apple takes 15% instead of 30%.
4. **App Privacy:** don't answer "Data Not Collected". Declare **Usage Data → Product Interaction** (Analytics) and **Diagnostics → Other Diagnostic Data** (App Functionality), both *not linked to the user* and *not used for tracking*. Privacy policy URL: https://2brothersgames.com/privacy.html
5. **Age rating.** Answer **No** or **None** for everything except violence:
   - **Cartoon or Fantasy Violence: Infrequent/Mild.** Cars burst into toy bricks, and zapped creatures poof into bricks and come back. Nobody is hurt and nothing dies. This should give **9+** (the 2025 rules say infrequent cartoon violence is 9+ and frequent is 13+).
   - **In-app controls:** tick **Parental Controls** (the play timer behind the grown-up question).
   - No web access, no chat, no user content, no ads, no gambling, no contests, no loot boxes.
   - **Made for Kids** (Kids category): only allowed when the rating comes out 4+ or 9+. With a 9+ rating, App Store Connect only offers the age band **9–11** (checked December 2026), not 6–8. Choosing Kids can't be undone once the app is approved. The grown-up question is past what most children that age can work out: a times question like 13 × 4, typed on a keypad, with a 30 second wait after three wrong answers. Once Apple approves the app, the band can't be changed.
   - ⚠️ Apple's Kids rules (1.3 and 5.1.4) only allow third-party analytics if nothing identifies the child or the device. The stats send no IDs, location or device model, and go through our own relay. The review notes explain this.
6. **Version 1.0 page:** paste everything from `AppStore/listing.md`, and upload the screenshots: `iPhone 6.3-inch` under iPhone (medium display), `iPhone 6.9-inch` under iPhone (large display, in Media Manager) and `iPad 13-inch` under iPad.
   - **Accessibility** (if asked): **Reduced Motion** only.
7. **Upload the build.** In Xcode: open `ios/BrickTownSmash.xcodeproj`, pick **Any iOS Device**, then **Product → Archive → Distribute App → App Store Connect**. Choose the 2 Brothers Games team when Xcode asks. Leave **Upload your app's symbols** ticked, so crash reports in Xcode's Organizer show where the game stopped. Or ask Claude to "upload Brick Town Smash to App Store Connect" and it will do the archive and upload.
8. **TestFlight:** install it from TestFlight on your iPhone and iPad and check that progress syncs between them through iCloud. This is the first time it can be tested on two real devices with an App Store build.
9. **Submit for Review.**
