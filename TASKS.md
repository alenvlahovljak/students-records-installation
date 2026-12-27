# Guided exercise 2: complete your installer script

Start from `step-4`. Choose **one script for your operating system**. The starter script can make a basic package, but its custom metadata is incomplete. The TODO comment marks where to add options.

### If you use macOS

Edit `build-installer.sh`. Add `--vendor "$vendor"` and `--icon "$icon"` so the package uses the supplied metadata and `.icns` icon. Add `--mac-package-identifier "$identifier"` and `--mac-package-name "$app_name"`. Keep each continuation backslash except on the final option. Run `bash -n build-installer.sh` to check syntax, then `./build-installer.sh --type pkg`.

### If you use Windows

Edit the `$options` array in `build-installer.ps1`. Add `'--vendor', $Vendor` and `'--icon', (Resolve-Path -LiteralPath $Icon).Path`. Add the three switches `'--win-dir-chooser'`, `'--win-menu'`, and `'--win-shortcut'`. Keep commas between array elements. Run `.\build-installer.ps1` and check the Start menu and desktop shortcuts.

If a package build takes time, compare your code with `step-5` first and finish the installation test using the completed branch. After switching to `step-5`, its `README.md` has the full commands and platform checks.

