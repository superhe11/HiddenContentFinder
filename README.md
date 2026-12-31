# Hidden Content Finder

A [Cyber Engine Tweaks](https://www.nexusmods.com/cyberpunk2077/mods/107) overlay for Cyberpunk 2077 with 500 tracking cards for hidden locations, missable quest steps and rewards. English is the default language. Russian and Simplified Chinese are included.

[Download on Nexus Mods](https://www.nexusmods.com/cyberpunk2077/mods/41339)

## Version 1.1.3

[Download the installable ZIP](https://github.com/superhe11/HiddenContentFinder/releases/download/v1.1.3/HiddenContentFinder-1.1.3.zip)

Version 1.1.3 fixes map and HUD labels for tracked locations, improves detection of Lizzie and upgraded iconic weapons, and fixes tracking for **Relax with the cat**. If you met the cat before installing the mod, you may need to sit down again.

Simplified Chinese translation by [RelyonBigBlueFatWhale](https://github.com/RelyonBigBlueFatWhale).

## Language

Use the language button in the overlay to cycle through English, 简体中文 and Русский. The choice is saved in `settings.json`. To display Chinese characters, use a CET font that supports Simplified Chinese.

## Catalog

Version 1.1.0 added 193 hidden locations with journal entries, 58 item and stash cards, 17 iconic weapon cards, 6 quest cards and 2 vehicle cards. It also updates 15 map positions. All 224 previous card IDs are preserved. Disclosed Hidden Gems is not required.

## Installation

1. Install Cyber Engine Tweaks. The full catalog is intended for players with Phantom Liberty.
2. Close the game and copy the `bin` folder into your Cyberpunk 2077 installation directory. If you downloaded a GitHub source ZIP, open its top-level folder first.
3. Start the game, load a save and open the CET overlay. In **Hidden Places**, choose **Available now** and select a card. Use **Set route** when the card has a map point.

To uninstall, close the game and remove only `bin/x64/plugins/cyber_engine_tweaks/mods/HiddenContentFinder`.

## Source

The Lua files under [HiddenContentFinder](bin/x64/plugins/cyber_engine_tweaks/mods/HiddenContentFinder) run directly in CET. No compilation is required. Version 1.0.1 spreads inventory checks across frames and reuses game system lookups to reduce background CPU usage.

## Credits

Coordinates, conditions and reward information adapted with permission from [Disclosed Hidden Gems](https://www.nexusmods.com/cyberpunk2077/mods/29021) by nolvalir. Special thanks to Darkcopse and Hundsfott for the underlying data.

Additional coordinates from [Itemaps](https://itemaps.com/) and landmarks from [Link Guide](https://link-guide.app/en/cyberpunk/cyberpunk-2077/).

Three route modules adapt location data from [Clothing Sets Checklist by Spuddeh](https://github.com/spuddeh/clothing-sets-checklist). Each retains its MIT license notice.
