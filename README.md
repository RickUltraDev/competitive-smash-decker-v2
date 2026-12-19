# Competitive Smash Decker v2

> [!IMPORTANT]
> **This is an updated version of [Competitive Smash Decker](https://github.com/the-outcaster/competitive-smash-decker) by [the-outcaster](https://github.com/the-outcaster), being updated with [Claude Code](https://claude.com/claude-code).**
>
> **Scope (as of December 18, 2026): only the Project+ configuration is being updated for now.** Everything else (Smash 64 Remix, Slippi, HDR, GCC adapter overclock) is unchanged from the original project.
>
> The first commit of this repository is the original project as-is, used as the base. All credit for the original work goes to its author.
>
> **Project+ is tested with [Project+ v3.2.1b](https://github.com/Project-Plus-Development-Team/Project-Plus-Dolphin/releases/tag/v3.2.1b)** (official Project+ Dolphin Flatpak). The script always downloads the latest release; newer releases may work but haven't been tested.
>
> The download links and commands below point to this v2 repository.

The goal of this project is to be the ultimate Swiss army knife for all things *Smash* on Steam Deck/Linux. Easily download, update, and install Smash 64 Remix, Slippi, Project+, and HewDraw Remix. You can also overclock your GameCube controller adapter, provided that you have a sudo password.

That being said, there will still need to be a little bit of legwork needed on your part -- at least during the initial couple of steps -- which is detailed below.

![Steam Deck](https://i.imgur.com/xELGiPb.jpg)

## What Currently Works
- [Smash 64 Remix](https://github.com/JSsixtyfour/smashremix)
  - download the latest patch and apply it to the ROM
- [Slippi](https://github.com/project-slippi/slippi-launcher)
  - download/update/play Slippi Launcher
  - configure Dolphin settings without launcher
- [Project+](https://projectplusgame.com/) (official [Project+ Dolphin](https://github.com/Project-Plus-Development-Team/Project-Plus-Dolphin) Flatpak, tested with v3.2.1b)
  - download/update the latest official Netplay Flatpak and its SD card; installed for your user only, so no password is needed
  - configure or play Project+
  - apply Steam Deck settings: SD card and Brawl ISO paths, Vulkan, fullscreen, 2x resolution, Steam Deck controller layout and hotkeys
  - create a desktop shortcut
  - add Project+ to Steam (Offline launcher, Netplay launcher or both); the Steam shortcut starts the game directly and returns to Steam when the game stops
  - **full setup**: does all of the above in one go, after checking the prerequisites below
- [Smash Ultimate HDR](https://github.com/HDR-Development/HDR-Releases)
  - download or update the HDR Launcher
  - automatic creation of `legacy_discovery`, 100% save data, [Yuzu latency slider](https://github.com/saad-script/local-latency-slider), and configuration of the `qtconfig.ini` file for online multiplayer once the game has been run at least once
- overclock the GCC adapter
  - if the overclock module already exists you have the option to uninstall
  
![Script main menu](https://i.imgur.com/pQ8YHov.png)

## Distro Support
**SteamOS** (Steam Deck) is officially supported. The script is *mostly* distro-agnostic, depending on the functions you use, but you may encounter issues with other distros.

If you want to OC the GCC adapter on other distros you'll want to have the base development tools installed (`build-essential` on Ubuntu-based distros and `base-devel` on Arch-based distros) as well as the Linux kernel headers.

## How to Use
This repository does NOT contain any copyrighted assets. You must provide your own legally-dumped copies of your ROMs/ISOs.

### 1. Install Emulators
Please run [EmuDeck](https://www.emudeck.com/) first to get the necessary emulators installed. Emulators you'll want to install, if they're not installed already, include:
- Mupen64 for Smash Remix
- Yuzu 1734 for HDR

Good luck finding an AppImage for Yuzu 1734.

Slippi and PMEX Remix already come with their own AppImage. Project+ is installed by the script as a Flatpak.

### 2. Copy ROMs
Place your legally-dumped ROMs/ISOs in:
- Smash 64: `~/Emulation/roms/n64/smash64.z64`
- Slippi: `~/Emulation/roms/gamecube/ssbm.iso`
- Project+/PMEX Remix: `~/Emulation/roms/wii/ssbb.iso`
- HDR: `~/Emulation/roms/switch/ssbu.nsp`

If any of these ROMs aren't detected, some of the script's functions won't work.

### 3. Run the Script
Now you're ready to run the script. If you're on Steam Deck, download the [desktop file](https://raw.githubusercontent.com/RickUltraDev/competitive-smash-decker-v2/main/competitive-smash-decker.desktop) (right-click, save link as) and save it to your desktop. Double-click or tap the file to download and run the script.

Other distros can run the script with:

`curl -L https://raw.githubusercontent.com/RickUltraDev/competitive-smash-decker-v2/main/competitive-smash-decker.sh | bash`

## Notes

### Adding to Steam
**Mods are downloaded to `~/Applications/`** (except Project+, which is a Flatpak). Smash 64 Remix and HDR can be added as non-Steam shortcuts with Steam ROM Manager -- included with EmuDeck. Slippi and PMEX Remix will need to be manually added to Steam at the moment. Project+ can be added to Steam with the script's **Steam** option (SteamOS only, with Steam running): it adds **Project+** (Offline launcher) and/or **Project+ Netplay**, each starting the game directly. Project+ also appears in the Applications menu as **Project Plus Dolphin**.

### Smash 64 Remix
After adding Mupen GUI and Smash 64 as non-Steam shortcuts, you may want to configure some of the controls and video options with Mupen GUI. Launch Mupen GUI through Steam and configure from there.

### Slippi
**The use of HD textures is discouraged.** The reason being is, Slippi does *not* support the pre-fetching of custom textures on Linux (the emulator will just crash as soon as the game is launched). Loading custom textures without pre-fetching them can make the game stutter-y.

### Project+/PMEX Remix
**Project+ v3.2.1b is the last version tested with this script.** Project+ uses the official Project+ Dolphin Flatpak (`org.projectplusgame.project-plus-dolphin`):

- **Download** installs the Flatpak for your user and puts the SD card at `~/.var/app/org.projectplusgame.project-plus-dolphin/data/project-plus-dolphin/user/Wii/sd.raw`. **It replaces the existing SD card without a backup**, so copy it first if you've added anything to it.
- **Settings** are in `~/.var/app/org.projectplusgame.project-plus-dolphin/data/project-plus-dolphin/user/Config/`. The Steam Deck option only changes the settings it needs; everything else is kept.
- **Full setup** (last option in the Project+ menu) first checks the prerequisites and stops if one is missing:
  - your own Super Smash Bros. Brawl dump at `~/Emulation/roms/wii/ssbb.iso`
  - at least 4 GB free in your home folder (needed temporarily for the download)
  - Steam running (to add the Steam shortcuts) and Project+ closed

  It then asks both questions up front (Handheld or Keyboard, and which Steam shortcuts), so you can leave it running during the download, and shows one summary at the end.
- **Steam Deck option** asks how you'll play:
  - **Handheld** (default): pressing **B** closes the game in Desktop Mode (not in Game Mode).
  - **Keyboard**: B doesn't close the game; close it with the keyboard.

  In both, moving the left stick no longer changes the volume. In Desktop Mode, Steam turns the stick into arrow keys and B into Escape, and Dolphin's default hotkeys use those keys for volume and stop.

If you switch between playing Project+ and PMEX Remix, you'll need to keep changing the SD card path to switch between mods.

You *may* need to **set the graphics backend to Vulkan** if all you get is a white screen when launching either mod (the Steam Deck option sets it for Project+).

As with Slippi, **don't use HD textures**; it will cause the emulator to crash if pre-fetching is enabled.

If you're planning on playing PMEX Remix, you'll need to [download it manually](https://drive.google.com/drive/folders/1SpYOUHSKDrml6Ol1jwA4-JAX4TI9Ea0H) for now until I can figure out a way to download the latest release through the script.

### HDR Guide
If you're planning on playing HDR, you'll need to have:

- a `prod.keys` file, placed in `~/.local/share/yuzu/keys/`
- a dump of update 13.0.2 and any DLC you might have in addition to the base dump itself

Install these files with Yuzu.

Download HDR Launcher with the script, then open it to install HDR. Run *Smash Ultimate* once to generate the `arcropolis` folder, close Yuzu, then run "Resources" to get HDR properly working.
