#!/bin/bash

clear

echo -e "Competitive Smash Decker - script by The Outcaster\n"

title="Competitive Smash Decker"

# Removes unhelpful GTK warnings
zen_nospam() {
  zenity 2> >(grep -v 'Gtk' >&2) "$@"
}

# zenity functions
error() {
	e=$1
	zen_nospam --error --title="$title" --width=500 --height=100 --text "$1"
}

info() {
	i=$1
	zen_nospam --info --title "$title" --width 400 --height 75 --text "$1"
}

progress_bar() {
	t=$1
	zen_nospam --title "$title" --text "$1" --progress --auto-close --auto-kill --width=300 --height=100

	if [ "$?" != 0 ]; then
		echo -e "\nUser canceled.\n"
	fi
}

question() {
	q=$1
	zen_nospam --question --title="$title" --width=300 height=200 --text="$1"
}

text_info() {
	title=$1
	filename=$2
	zen_nospam --text-info --width=500 --height=500 --title="$1" --filename="$2"
}

# ini helpers (used for Project+ Dolphin settings); keep every setting not being changed
# merge_ini <target.ini> <template.ini>: copy every key from the template into the target
merge_ini() {
	python3 -I - "$1" "$2" <<'PY'
import configparser, sys
def load(path):
	c = configparser.ConfigParser(interpolation=None, strict=False, delimiters=("=",))
	c.optionxform = str
	c.read(path, encoding="utf-8")
	return c
target, template = load(sys.argv[1]), load(sys.argv[2])
for section in template.sections():
	if not target.has_section(section):
		target.add_section(section)
	for key, value in template.items(section):
		target.set(section, key, value)
with open(sys.argv[1], "w", encoding="utf-8") as f:
	target.write(f)
PY
}

# steam_has_shortcut <name>: true if any Steam user already has a non-Steam shortcut with that name
steam_has_shortcut() {
	python3 -I - "$1" "$HOME"/.local/share/Steam/userdata/*/config/shortcuts.vdf <<'PY2'
import struct, sys
name, files = sys.argv[1], sys.argv[2:]
def names(data):
	# binary VDF: walk it and yield every "AppName"/"appname" string value
	i = 0
	while i < len(data):
		t = data[i]; i += 1
		if t == 8:
			continue
		j = data.index(b"\0", i); key = data[i:j].decode("utf-8", "replace"); i = j + 1
		if t == 1:
			j = data.index(b"\0", i); val = data[i:j].decode("utf-8", "replace"); i = j + 1
			if key.lower() == "appname":
				yield val
		elif t == 2:
			i += 4
		elif t != 0:
			return
for f in files:
	try:
		if name in names(open(f, "rb").read()):
			sys.exit(0)
	except OSError:
		pass
sys.exit(1)
PY2
}

# set_ini <file.ini> <section> <key> <value>
set_ini() {
	local tmpl
	tmpl=$(mktemp) || return 1
	printf '[%s]\n%s = %s\n' "$2" "$3" "$4" > "$tmpl"
	merge_ini "$1" "$tmpl"
	local status=$?
	rm -f "$tmpl"
	return $status
}

# menus
main_menu() {
	zen_nospam --width 700 --height 350 --list --radiolist --multiple --title "$title"\
	--column ""\
	--column "Option"\
	--column="Description"\
	FALSE Remix "Smash 64 Remix with additional characters"\
	FALSE Slippi "Super Smash Bros. Melee with online multiplayer"\
	FALSE Project+ "A continuation of Project M that turns SSBB into a more competitive game"\
	FALSE HDR "Smash Ultimate with competitive mechanics"\
	FALSE Overclock "Overclock your GCC adapter (root password required)"\
	TRUE Exit "Exit this script"
}

smash64_remix_menu() {
	zen_nospam --width 700 --height 350 --list --radiolist --multiple --title "$title"\
	--column ""\
	--column "Option"\
	--column="Description"\
	FALSE Download "Download Smash 64 Remix patch and patch the ROM"\
	TRUE Exit "Exit this submenu"
}

slippi_menu() {
	zen_nospam --width 700 --height 350 --list --radiolist --multiple --title "$title"\
	--column ""\
	--column "Option"\
	--column="Description"\
	FALSE Download "Download or update the Slippi Launcher"\
	FALSE Shortcut "Create desktop and Applications shortcut"\
	FALSE SteamDeck "Download a pre-configured Steam Deck graphics and configuration template"\
	TRUE Exit "Exit this submenu"
}

projectplus_menu() {
	zen_nospam --width 700 --height 420 --list --radiolist --multiple --title "$title"\
	--text "<span foreground='#e5534b'><b>NOTE: last version tested with this script: Project+ $project_plus_tested_version</b></span>\n<span foreground='#c9d1d9'>Download always gets the latest release; newer versions may work but haven't been tested.</span>"\
	--column ""\
	--column "Option"\
	--column="Description"\
	FALSE Download "Download or update Project+ (official Flatpak and SD card)"\
	FALSE Configure "Configure or play Project+"\
	FALSE Changelog "View changelog (will open your web browser)"\
	FALSE Shortcut "Create a desktop shortcut"\
	FALSE Steam "Add Project+ to Steam (Offline, Netplay or both; starts the game directly)"\
	FALSE SteamDeck "Apply Steam Deck graphics, configuration and controller settings"\
	TRUE Exit "Exit this submenu"
}

projectplus_setup_menu() {
	zen_nospam --width 700 --height 250 --list --radiolist --title "$title"\
	--text "How will you play Project+?"\
	--column ""\
	--column "Setup"\
	--column="What happens"\
	TRUE Handheld "Steam Deck only: pressing B closes the game in Desktop Mode (not in Game Mode)"\
	FALSE Keyboard "Keyboard connected: B doesn't close the game (close it with the keyboard)"
}

projectplus_steam_menu() {
	zen_nospam --width 600 --height 250 --list --radiolist --title "$title"\
	--text "Which Project+ shortcuts do you want in Steam?"\
	--column ""\
	--column "Shortcut"\
	--column="What it starts"\
	TRUE Both "Project+ (Offline) and Project+ Netplay"\
	FALSE Offline "Project+: the Offline Launcher"\
	FALSE Netplay "Project+ Netplay: the Netplay Launcher"
}

hdr_menu() {
	zen_nospam --width 700 --height 350 --list --radiolist --multiple --title "$title"\
	--column ""\
	--column "Option"\
	--column="Description"\
	FALSE Download "Download or update the HDR Launcher"\
	FALSE Shortcut "Add a HDR Launcher shortcut to your desktop and Applications menu"\
	FALSE Resources "Get save data, legacy discovery, latency slider, and configure online multiplayer"\
	FALSE "Toggle HDR" "Switch between HDR and vanilla Smash"\
    FALSE "Set Yuzu Folder" "Select your Yuzu folder if it differs from default (~/.local/share/yuzu)"\
	TRUE Exit "Exit this submenu"
}

hdr_toggle_menu() {
	zen_nospam --width 700 --height 350 --list --radiolist --multiple --title "$title"\
	--column ""\
	--column "Option"\
	--column="Description"\
	FALSE HDR "Switch to HDR version of Smash Ultimate"\
	FALSE Vanilla "Switch to vanilla version of Smash Ultimate"\
	TRUE Exit "Exit this submenu"
}

# roms
smash64_ROM=$HOME/Emulation/roms/n64/smash64.z64
melee_ROM=$HOME/Emulation/roms/gamecube/ssbm.iso
brawl_ROM=$HOME/Emulation/roms/wii/ssbb.iso
ultimate_ROM=$HOME/Emulation/roms/switch/ssbu.nsp

# executables
slippi_launcher=$HOME/Applications/Slippi-Launcher/Slippi-Launcher.AppImage
slippi=$HOME/.config/Slippi\ Launcher/netplay/Slippi_Online-x86_64.AppImage
hdr_launcher=$HOME/Applications/HDR/HDRLauncher.AppImage

# Project+ (official Flatpak)
project_plus_app=org.projectplusgame.project-plus-dolphin
project_plus_tested_version=v3.2.1b
project_plus_releases=https://api.github.com/repos/Project-Plus-Development-Team/Project-Plus-Dolphin/releases/latest
project_plus_user=$HOME/.var/app/$project_plus_app/data/project-plus-dolphin/user
project_plus_sd=$project_plus_user/Wii/sd.raw
# shortcut files handed to Steam (kept, because Steam reads them after we return; overwritten on each run)
project_plus_steam_dir=$HOME/.local/share/competitive-smash-decker/steam

# paths
# where this script downloads its own templates from (v2 repo)
repo_raw=https://github.com/RickUltraDev/competitive-smash-decker-v2/raw/main
yuzu_path=$HOME/.local/share/yuzu

# Check if GitHub is reachable
if ! curl -Is https://github.com | head -1 | grep 200 > /dev/null
then
    echo "GitHub appears to be unreachable, you may not be connected to the Internet."
    exit 1
fi

cd $HOME
mkdir -p Emulation
mkdir -p Emulation/roms
mkdir -p Emulation/roms/n64
mkdir -p Emulation/roms/gamecube
mkdir -p Emulation/roms/wii
mkdir -p Emulation/roms/switch

mkdir -p Applications
cd Applications

# Main menu
while true; do
Choice=$(main_menu)
	if [ $? -eq 1 ] || [ "$Choice" == "Exit" ]; then
		
		echo Goodbye!
		exit

	elif [ "$Choice" == "Remix" ]; then
		
		while true; do
		Choice=$(smash64_remix_menu)
			if [ $? -eq 1 ] || [ "$Choice" == "Exit" ]; then
				break
			
			elif [ "$Choice" == "Download" ]; then
				#check to see if ROM exists
				if ! [ -f $smash64_ROM ]; then
					error "ROM not found. Please put it in $HOME/Emulation/roms/n64/ and name it to smash64.z64"
				else
					curl -L $(curl -s https://api.github.com/repos/JSsixtyfour/smashremix/releases/latest | grep "browser_download_url" | cut -d '"' -f 4) -o smashremix.zip
					unzip -o smashremix.zip
					chmod +x smashremix*/.ezpatch/bin/linux/ucon64 smashremix*/.ezpatch/bin/linux/xdelta3 smashremix*/.ezpatch/scripts/unix.sh
					bash smashremix*/.ezpatch/scripts/unix.sh $smash64_ROM
					mv smashremix*/output/smashremix*.z64 $HOME/Emulation/roms/n64/
					info "Smash 64 Remix ROM has been moved over to $HOME/Emulation/roms/n64/."
					rm smashremix.zip
				fi
			fi
		done
	
	elif [ "$Choice" == "Slippi" ]; then
		
		while true; do
		Choice=$(slippi_menu)
		
			if [ $? -eq 1 ] || [ "$Choice" == "Exit" ]; then
				break
			
			elif [ "$Choice" == "Download" ]; then
				mkdir -p Slippi-Launcher
				
				DOWNLOAD_URL=$(curl -s https://api.github.com/repos/project-slippi/slippi-launcher/releases/latest \
        				| grep "browser_download_url" \
			        	| grep AppImage \
			        	| cut -d '"' -f 4)
				curl -L "$DOWNLOAD_URL" -o $slippi_launcher
				
				chmod +x $slippi_launcher
				info "Slippi Launcher downloaded/updated!"
			
			elif [ "$Choice" == "Shortcut" ]; then
				echo -e "\nFetching icon..."
				sleep 1
				wget https://cdn2.steamgriddb.com/icon/91c54670545feae3e41be1456f28aa17.png
				mv 91c54670545feae3e41be1456f28aa17.png icon.png
				mv icon.png $HOME/Applications/Slippi-Launcher/

				echo -e "\nFetching desktop shortcut..."
				sleep 1
				wget https://github.com/the-outcaster/competitive-smash-decker/raw/main/slippi/slippi.desktop
				cp slippi.desktop $HOME/Desktop/
				cp slippi.desktop $HOME/.local/share/applications/
				rm slippi.desktop

				info "Slippi Launcher shortcut added!"

			elif [ "$Choice" == "SteamDeck" ]; then
				if ( question "This will overwrite any existing settings that you have for Slippi. Proceed?" ); then
				yes |
					echo -e "\nDownloading configuration template..."
					sleep 1
					wget https://github.com/the-outcaster/competitive-smash-decker/raw/main/slippi/Dolphin.ini

					echo -e "\nDownloading graphics template..."
					sleep 1
					wget https://github.com/the-outcaster/competitive-smash-decker/raw/main/slippi/GFX.ini

					echo -e "\nDownloading Steam Deck controller profile..."
					sleep 1
					wget https://github.com/the-outcaster/competitive-smash-decker/raw/main/slippi/deck.ini

					echo -e "\nMoving configuration file..."
					sleep 1
					mkdir -p $HOME/.config/SlippiOnline/ # make this dir in case the user hasn't run Slippi yet
					mkdir -p $HOME/.config/SlippiOnline/Config/
					mv Dolphin.ini $HOME/.config/SlippiOnline/Config/

					echo -e "\nMoving graphics config file..."
					sleep 1
					mv GFX.ini $HOME/.config/SlippiOnline/Config/

					echo -e "\nMoving controller profile..."
					sleep 1
					mkdir -p $HOME/.config/SlippiOnline/Config/Profiles/ # make this dir in case the user hasn't run Slippi yet
					mkdir -p $HOME/.config/SlippiOnline/Config/Profiles/GCPad/
					mv deck.ini $HOME/.config/SlippiOnline/Config/Profiles/GCPad/

					info "Steam Deck template downloaded!"
				else
					echo -e "\nUser canceled."
				fi
			fi
		done

	elif [ "$Choice" == "Project+" ]; then
		
		while true; do
		Choice=$(projectplus_menu)
		
			if [ $? -eq 1 ] || [ "$Choice" == "Exit" ]; then
				break
					
			elif [ "$Choice" == "Download" ]; then
				# Download the official Project+ Netplay Flatpak package into a temporary
				# folder, install the Flatpak, then put its SD card where Dolphin expects it.
				mkdir -p "$HOME/Applications"
				staging=$(mktemp -d "$HOME/Applications/.projectplus-download-XXXXXX") || { error "Could not create a temporary download folder."; continue; }
				
				(
				set -o pipefail
				echo "5"
				echo "# Finding the latest Project+ release..."
				# (-o: works whether GitHub sends the release info on one line or many)
				zip_url=$(curl -fsSL "$project_plus_releases" | grep -o '"browser_download_url": *"[^"]*"' | cut -d '"' -f 4 | grep '\.Netplay\.Linux\.Flatpak\.zip$' | head -1) || exit 1
				[ -n "$zip_url" ] || exit 1
				
				echo "10"
				echo "# Downloading Project+ (about 1.8 GB, this takes a while)..."
				wget -q -O "$staging/projectplus.zip" "$zip_url" || exit 1
				
				echo "80"
				echo "# Extracting..."
				unzip -q -o -j "$staging/projectplus.zip" '*.flatpak' 'sd.raw' -d "$staging" || exit 1
				rm -f "$staging/projectplus.zip"
				ls "$staging"/*.flatpak > /dev/null 2>&1 && [ -f "$staging/sd.raw" ] || exit 1
				) | progress_bar ""
				
				if [ "${PIPESTATUS[0]}" -ne 0 ]; then
					rm -rf "$staging"
					error "Project+ download failed. Nothing was changed.\n\nCheck your internet connection and free space, then try again."
					continue
				fi
				
				# install for this user only, so no password is needed
				echo -e "\nInstalling the Project+ Flatpak..."
				if ! flatpak install --user --assumeyes --reinstall --bundle "$staging"/*.flatpak; then
					rm -rf "$staging"
					error "Installing the Project+ Flatpak failed. Your Project+ install and SD card were not changed."
					continue
				fi
				
				# put the new SD card in Dolphin's Wii folder (replaces the old one)
				mkdir -p "$project_plus_user/Wii"
				mv -f "$staging/sd.raw" "$project_plus_sd"
				rm -rf "$staging"
				
				# point Dolphin at the SD card (and the Brawl ISO, if it's there)
				mkdir -p "$project_plus_user/Config"
				if set_ini "$project_plus_user/Config/Dolphin.ini" General WiiSDCardPath "$project_plus_sd" \
				&& { ! [ -f "$brawl_ROM" ] || set_ini "$project_plus_user/Config/Dolphin.ini" Core DefaultISO "$brawl_ROM"; }; then
					info "Project+ downloaded/updated!"
				else
					error "Project+ was installed, but its SD card setting could not be updated.\n\nSet it in Dolphin under Config > Wii > SD Card Path:\n$project_plus_sd"
				fi
			
			elif [ "$Choice" == "Configure" ]; then
				if ! flatpak info "$project_plus_app" > /dev/null 2>&1; then
					error "Project+ is not installed. Use \"Download\" first."
				else
					exec flatpak run "$project_plus_app"
				fi
			
			elif [ "$Choice" == "Changelog" ]; then
				xdg-open https://projectplusgame.com/changes

			elif [ "$Choice" == "Shortcut" ]; then
				# the Flatpak already adds Project+ to the Applications menu; this adds a desktop shortcut
				tmp=$(mktemp -d) || { error "Could not create a temporary folder."; continue; }
				echo -e "\nFetching desktop shortcut..."
				if wget -q -O "$tmp/projectplus.desktop" "$repo_raw/projectplus/projectplus.desktop"; then
					mkdir -p "$HOME/Desktop"
					chmod +x "$tmp/projectplus.desktop"
					cp "$tmp/projectplus.desktop" "$HOME/Desktop/"
					info "Project+ shortcut added to your desktop!"
				else
					error "Could not download the Project+ shortcut. Check your internet connection and try again."
				fi
				rm -rf "$tmp"

			elif [ "$Choice" == "Steam" ]; then
				# add one Steam shortcut per launcher; Steam starts the launcher directly (-e) and
				# closes Dolphin when the game stops (-b)
				if ! flatpak info "$project_plus_app" > /dev/null 2>&1; then
					error "Project+ is not installed. Use \"Download\" first."
					continue
				fi
				if ! [ -f "$project_plus_user/Launcher/Project+ Offline Launcher.dol" ] || ! [ -f "$project_plus_user/Launcher/Project+ Netplay Launcher.dol" ]; then
					error "The Project+ launchers were not found.\n\nOpen Project+ once with \"Configure\", close it, then try again."
					continue
				fi
				if ! command -v steamos-add-to-steam > /dev/null 2>&1; then
					error "Adding to Steam needs SteamOS (steamos-add-to-steam was not found).\n\nAdd Project+ to Steam manually with \"Add a Non-Steam Game\"."
					continue
				fi
				if ! pgrep -x steam > /dev/null 2>&1; then
					error "Steam is not running. Start Steam, then try again."
					continue
				fi
				
				which=$(projectplus_steam_menu) && [ -n "$which" ] || { echo -e "\nUser canceled."; continue; }
				if [ "$which" == "Both" ]; then
					launchers="Offline Netplay"
				else
					launchers="$which"
				fi
				
				mkdir -p "$project_plus_steam_dir"
				added=""; skipped=""; failed=""
				for launcher in $launchers; do
					if [ "$launcher" == "Offline" ]; then
						name="Project+"; file="projectplus-offline.desktop"
					else
						name="Project+ Netplay"; file="projectplus-netplay.desktop"
					fi
					if steam_has_shortcut "$name"; then
						skipped="$skipped\n- $name"
						continue
					fi
					cat > "$project_plus_steam_dir/$file" <<EOF
[Desktop Entry]
Type=Application
Name=$name
Exec=/usr/bin/flatpak run $project_plus_app -b -e "$project_plus_user/Launcher/Project+ $launcher Launcher.dol"
Icon=$project_plus_user/Launcher/Project+ $launcher Launcher.png
Terminal=false
Categories=Game;
EOF
					if steamos-add-to-steam "$project_plus_steam_dir/$file"; then
						added="$added\n- $name"
					else
						failed="$failed\n- $name"
					fi
				done
				
				msg=""
				[ -n "$added" ] && msg="Added to Steam:$added\n\n"
				[ -n "$skipped" ] && msg="${msg}Already in Steam (not added again):$skipped\n\n"
				if [ -n "$failed" ]; then
					error "${msg}Could not add to Steam:$failed"
				else
					info "${msg}Find them in your Steam library under Non-Steam."
				fi

			elif [ "$Choice" == "SteamDeck" ]; then
				if ( question "This will apply the Steam Deck settings, controller layout and hotkeys to Project+. Proceed?" ) \
				&& setup=$(projectplus_setup_menu) && [ -n "$setup" ]; then
					tmp=$(mktemp -d) || { error "Could not create a temporary folder."; continue; }
					echo -e "\nDownloading configuration, graphics, controller and hotkey templates..."
					# Hotkeys.ini: Dolphin's default hotkeys minus the ones Steam's Desktop Layout
					# triggers by accident (left stick = arrows -> volume, B = Escape -> stop)
					if wget -q -O "$tmp/Dolphin.ini" "$repo_raw/projectplus/Dolphin.ini" \
					&& wget -q -O "$tmp/GFX.ini" "$repo_raw/projectplus/GFX.ini" \
					&& wget -q -O "$tmp/GCPadNew.ini" "$repo_raw/projectplus/GCPadNew.ini" \
					&& wget -q -O "$tmp/Hotkeys.ini" "$repo_raw/projectplus/Hotkeys.ini"; then
						config="$project_plus_user/Config"
						# Handheld: keep Dolphin's Stop hotkey (Escape = Steam's B) so the game can be closed without a keyboard
						if [ "$setup" == "Handheld" ]; then
							sed -i 's|^General/Stop = *$|General/Stop = Escape|' "$tmp/Hotkeys.ini"
						fi
						
						# the template assumes the user is "deck"; use the real home folder
						sed -i "s|/home/deck|$HOME|g" "$tmp/Dolphin.ini"
						
						echo -e "\nApplying templates..."
						mkdir -p "$config"
						# only the settings in the templates change; everything else is kept
						if merge_ini "$config/Dolphin.ini" "$tmp/Dolphin.ini" \
						&& merge_ini "$config/GFX.ini" "$tmp/GFX.ini" \
						&& merge_ini "$config/GCPadNew.ini" "$tmp/GCPadNew.ini" \
						&& merge_ini "$config/Hotkeys.ini" "$tmp/Hotkeys.ini"; then
							info "Steam Deck template applied!"
						else
							error "Applying the Steam Deck template failed."
						fi
					else
						error "Could not download the Steam Deck template. Your settings were not changed."
					fi
					rm -rf "$tmp"
				else
					echo -e "\nUser canceled."
				fi
			fi
		done
	
	elif [ "$Choice" == "HDR" ]; then
		while true; do
		Choice=$(hdr_menu)
			if [ $? -eq 1 ] || [ "$Choice" == "Exit" ]; then
				break
			
			elif [ "$Choice" == "Download" ]; then
				mkdir -p HDR

				DOWNLOAD_URL=$(curl -s https://api.github.com/repos/techyCoder81/hdr-launcher-react/releases/latest \
					| grep "browser_download_url" \
					| grep AppImage \
					| cut -d '"' -f 4)
				curl -L "$DOWNLOAD_URL" -o $hdr_launcher

				chmod +x $hdr_launcher
					
				info "HDR Launcher downloaded!"

			elif [ "$Choice" == "Shortcut" ]; then
				echo -e "\nDownloading icon..."
				sleep 1
				wget https://raw.githubusercontent.com/the-outcaster/competitive-smash-decker/main/hdr.jpg
				mv hdr.jpg $HOME/Applications/HDR/

				echo -e "\nFetching .desktop file..."
				sleep 1
				wget https://github.com/the-outcaster/competitive-smash-decker/raw/main/hdr.desktop
				cp hdr.desktop $HOME/Desktop/
				cp hdr.desktop $HOME/.local/share/applications/
				rm hdr.desktop

				info "HDR Launcher added to desktop and Games menu!"

			elif [ "$Choice" == "Resources" ]; then
				if ! [ -d $yuzu_path/sdmc/ultimate/arcropolis ]; then
					error "Arcropolis folder not found, please run Smash Ultimate at least once after HDR is installed to generate the config files/folders."
					break
				fi

				(
				echo "20"
				echo "# Adding legacy discovery file..."
				sleep 1
				touch legacy_discovery
				mv legacy_discovery $yuzu_path/sdmc/ultimate/arcropolis/config/*/*/

				echo "50"
				echo "# Downloading save data..."
				sleep 1
				wget https://github.com/the-outcaster/competitive-smash-decker/raw/main/100_save_data-1.zip
				PROFILE_FOLDER="$yuzu_path/nand/user/save/0000000000000000"
				for d in "$PROFILE_FOLDER"/*; do
					unzip -o -q 100_save_data-1.zip -d "$d/01006A800016E000" # unzip the save data to every profile
				done
				rm 100_save_data-1.zip

				echo "70"
				echo "# Downloading latency slider plugin..."
				sleep 1
				DOWNLOAD_URL=$(curl -s https://api.github.com/repos/saad-script/local-latency-slider/releases/latest \
					| grep "browser_download_url" \
					| grep .nro \
					| cut -d '"' -f 4)
				curl -L "$DOWNLOAD_URL" -o $yuzu_path/sdmc/atmosphere/contents/01006A800016E000/romfs/skyline/plugins/liblocal_latency_slider.nro

				echo "90"
				echo "# Configurating multiplayer lobby settings..."
				sleep 1
				sed -i 's/web_api_url\\default=true/web_api_url\\default=false/' $HOME/.config/yuzu/qt-config.ini
				sed -i 's|web_api_url=https:/api.yuzu-emu.org|web_api_url=api.ynet-fun.xyz|' $HOME/.config/yuzu/qt-config.ini
				sleep 1

				if ( question "Would you like to download a pre-configured Steam Deck template for controls and graphics settings?" ); then
				yes |
					wget https://raw.githubusercontent.com/the-outcaster/competitive-smash-decker/main/qt-config.ini
					mv qt-config.ini $HOME/.config/yuzu/
				else
					echo "\nSteam Deck pre-configured template skipped."
				fi
				) | progress_bar ""

				info "HDR resources successfully downloaded and installed!"

			elif [ "$Choice" == "Toggle HDR" ]; then
				# Every other folder can stay the same, but some vanilla and HDR shaders are incompatible and will cause issues
				sdmc_path="$yuzu_path/sdmc"
				hdr_sdmc_path="$yuzu_path/sdmc.hdr"
				ult_sdmc_path="$yuzu_path/sdmc.ult"
				shader_path="$yuzu_path/shader"
				hdr_shader_path="$yuzu_path/shader.hdr"
				ult_shader_path="$yuzu_path/shader.ult"

				if ! [[ -h $sdmc_path ]]; then # sdmc is not a symlink, so we need to do initial set up
					info "Performing initial setup to allow SD card directory switching.\n\nYour HDR mods will now reside in '$hdr_sdmc_path'\n\nYour vanilla Ultimate mods will now reside in '$ult_sdmc_path'"

					mv "$sdmc_path" "$hdr_sdmc_path"
					mv "$shader_path" "$hdr_shader_path"
					cp -r "$hdr_sdmc_path" "$ult_sdmc_path"
					cp -r "$hdr_shader_path" "$ult_shader_path"

					if [[ -d $ult_sdmc_path/atmosphere/ultimate/mods/hdr ]]; then
						ln -s "$hdr_sdmc_path" "$sdmc_path"
						ln -s "$hdr_shader_path" "$shader_path"
						info "Your HDR installation has been copied to your new non-HDR SD card directory!\n\nMake sure to clean out HDR and any other unwanted mods from your vanilla Ultimate directory!"
					else
						ln -s "$ult_sdmc_path" "$sdmc_path"
						ln -s "$ult_shader_path" "$shader_path"
					fi
				fi

				while true; do
					Choice=$(hdr_toggle_menu)
					if [ $? -eq 1 ] || [ "$Choice" == "Exit" ]; then
						break
					elif [ "$Choice" == "HDR" ]; then
						rm "$sdmc_path" "$shader_path"
						ln -s "$hdr_sdmc_path" "$sdmc_path"
						ln -s "$hdr_shader_path" "$shader_path"
						info "Switched to HDR!"
					elif [ "$Choice" == "Vanilla" ]; then
						rm "$sdmc_path" "$shader_path"
						ln -s "$ult_sdmc_path" "$sdmc_path"
						ln -s "$ult_shader_path" "$shader_path"
						info "Switched to Ultimate!"
					fi
				done
            elif [ "$Choice" == "Set Yuzu Folder" ]; then
                yuzu_path=$(zen_nospam  --file-selection --title="Select Yuzu Folder" --directory)
            fi
		done

	elif [ "$Choice" == "Overclock" ]; then
		curl -L https://raw.githubusercontent.com/the-outcaster/gcadapter-oc-kmod-deck/main/install_gcadapter-oc-kmod.sh | sh
	fi
done