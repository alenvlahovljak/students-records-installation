#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
type="dmg"
app_name="Student Records"
app_version="1.0.0"
vendor="MRS - Polytechnic Faculty, University of Zenica"
icon="$root/installer/student-records.icns"
identifier="ba.unze.studentrecords"

while (($#)); do
    case "$1" in
        --type|--name|--version|--vendor|--icon|--identifier)
            if (($# < 2)); then
                echo "Missing value for $1" >&2
                exit 2
            fi
            case "$1" in
                --type) type="$2" ;;
                --name) app_name="$2" ;;
                --version) app_version="$2" ;;
                --vendor) vendor="$2" ;;
                --icon) icon="$2" ;;
                --identifier) identifier="$2" ;;
            esac
            shift 2
            ;;
        *)
            echo "Unknown option: $1" >&2
            exit 2
            ;;
    esac
done

if [[ "$(uname -s)" != "Darwin" ]]; then
    echo "Build macOS .dmg/.pkg packages on macOS." >&2
    exit 1
fi
if [[ "$type" != "dmg" && "$type" != "pkg" ]]; then
    echo "Choose --type dmg or --type pkg." >&2
    exit 2
fi
if ((${#app_name} > 15)); then
    echo "The macOS menu bar name must be fewer than 16 characters." >&2
    exit 2
fi
if [[ ! -f "$icon" || "$icon" != *.icns ]]; then
    echo "A valid macOS .icns file is required: $icon" >&2
    exit 1
fi
for tool in java jpackage xcode-select; do
    if ! command -v "$tool" >/dev/null 2>&1; then
        echo "Required tool is missing: $tool" >&2
        exit 1
    fi
done
java_version="$(java -version 2>&1)"
if [[ "$java_version" != *'version "25.'* && "$java_version" != *'version "25"'* ]]; then
    echo "This exercise requires JDK 25 on PATH." >&2
    exit 1
fi
jpackage_version="$(jpackage --version)"
if [[ ! "$jpackage_version" =~ ^25([.]|$) ]]; then
    echo "This exercise requires jpackage from JDK 25; found: $jpackage_version" >&2
    exit 1
fi
if ! xcode-select -p >/dev/null 2>&1; then
    echo "Xcode Command Line Tools are required for a custom DMG icon." >&2
    exit 1
fi

cd "$root"
./mvnw -Pinstaller clean package

jar_name="student-records-1.0.0.jar"
input="$root/target/installer-input"
if [[ ! -f "$root/target/$jar_name" ]]; then
    echo "Main JAR is missing: target/$jar_name" >&2
    exit 1
fi
mac_javafx=( "$input"/javafx-fxml-25.0.3-mac*.jar )
if [[ ! -f "${mac_javafx[0]}" ]]; then
    echo "macOS JavaFX runtime dependencies were not copied. Run Maven on macOS." >&2
    exit 1
fi
cp "$root/target/$jar_name" "$input/"

output="$root/target/installer-output"
mkdir -p "$output"
jpackage \
    --type "$type" \
    --input "$input" \
    --dest "$output" \
    --name "$app_name" \
    --app-version "$app_version" \
    --vendor "$vendor" \
    --icon "$icon" \
    --main-jar "$jar_name" \
    --main-class ba.unze.demo.Launcher \
    --java-options "--enable-native-access=ALL-UNNAMED" \
    --mac-package-identifier "$identifier" \
    --mac-package-name "$app_name"

installers=( "$output"/*."$type" )
if ((${#installers[@]} != 1)) || [[ ! -f "${installers[0]}" ]]; then
    echo "Expected one .$type package in $output." >&2
    exit 1
fi
mkdir -p "$root/dist"
cp "${installers[0]}" "$root/dist/"
echo "Package: $root/dist/$(basename "${installers[0]}")"

