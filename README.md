# Moses' Courtesy Ride

After dropping off a car at Moses in Port Gellhorn, walk back towards the tire rack. If the Sanchez is missing and its parking spot is clear, the script requests a replacement. No hotkeys, setup, HUD or extra map markers.

## Install

[Download the script](https://raw.githubusercontent.com/braindancelive/Moses-Courtesy-Ride/main/scripts/moses_sanchez.luau) and save it directly in `bin/scripts/`. If you use GitHub’s source ZIP, copy only the file from its scripts folder.

Requires VISE with Luau enabled. Tested setup used VISE 0.9.10 on Windows. Close the game and extract Moses-Courtesy-Ride-1.0.0.zip into the LARP bin folder. The final path should be `bin/scripts/moses_sanchez.luau`. Replace any earlier copy. To uninstall, delete that file.

## How it works

The script infers deliveries from the driver's movements and vehicle state. Drive past the tires on your way in, then walk back within 3–12 metres of the rack after delivery. Give it at least six seconds after getting out. It checks for a Sanchez within 15 metres and other vehicles within 2.5 metres before spawning. It disarms after a successful request.

Similar parking movements may trigger it without a sale. Other approaches may be missed. The replacement may lack the original paint, icon or special dialogue. No game assets included.

## Testing and credits

The 0.3.4 delivery logic was tested in game. Version 1.0.0 removes the manual test shortcut and diagnostic polling logs. Run `texlua tests/check.lua` from the repository root for mocked regression tests.

By braindancelive. Thanks to the [VISE team](https://github.com/letilav0/VISE) for the scripting framework.
