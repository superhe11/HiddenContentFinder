# Hidden Content Finder

A [Cyber Engine Tweaks](https://www.nexusmods.com/cyberpunk2077/mods/107) overlay for Cyberpunk 2077 with 224 tracking cards for hidden locations, missable quest steps and rewards. English is the default language. Russian is included.

[Download on Nexus Mods](https://www.nexusmods.com/cyberpunk2077/mods/41339)

## Installation

1. Install Cyber Engine Tweaks. The full catalog is intended for players with Phantom Liberty.
2. Close the game and copy the `bin` folder into your Cyberpunk 2077 installation directory. If you downloaded a GitHub source ZIP, open its top-level folder first.
3. Start the game, load a save and open the CET overlay. In **Hidden Places**, choose **Available now** and select a card. Use **Set route** when the card has a map point.

To uninstall, close the game and remove only `bin/x64/plugins/cyber_engine_tweaks/mods/HiddenContentFinder`.

## Source

The Lua files under [HiddenContentFinder](bin/x64/plugins/cyber_engine_tweaks/mods/HiddenContentFinder) run directly in CET. No compilation is required. Version 1.0.1 spreads inventory checks across frames and reuses game system lookups to reduce background CPU usage.

## Credits

Three route modules adapt location data from [Clothing Sets Checklist by Spuddeh](https://github.com/spuddeh/clothing-sets-checklist). Each retains its MIT license notice.
