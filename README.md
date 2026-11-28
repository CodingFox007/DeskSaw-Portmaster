# DeskSaw-Portmaster
This is a port of dee-dee-catorce's DeskSaw project (Original Link: https://github.com/dee-dee-catorce/desksaw) to linux retro handheld devices through Portmaster.
The .sh file is an edited version of the one that comes with the Cubes port, just changed the target files.

## Notes

Thanks to dee-dee-catorce for making DeskSaw, and thanks to Orsoniks for creating Casualties: Unknown.

It's true! Experiments from hit games Casualties: Unknown and GunSaw right on your handheld! Spawn them, feed them, throw sawblades at them! Or give them the life they deserve by petting them restlessly. <3

All skins from https://skin.cat-bot.de shold work. Put in \DeskSaw\conf\deedee14\desksawPRE-RELEASE\skin\

Menu controls are a little buggy, but everything works.

## Controls

| Button | Action |
|--|--| 
|A|Mouse left click|
|B|Mousse right click|
|X|f1|
|Y|ctrl|
|Left Stick|Mouse cursor|


## Compile

```shell
Follow the instructions on the original repo, export for linux on arm64, disable S3CT BPTC, enable ETC2 ASTC, and make sure Embed pck is disabled.
```
