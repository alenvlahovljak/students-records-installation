# Guided student task — install and test the sample app

Use the completed `main` branch and the supplied icons. Work on **the operating system you have**. You can finish the required part without changing Java code.

## Required steps

1. Check the tools: run `java -version` and `jpackage --version`. Both must report JDK 25. On macOS, also run `./mvnw -v` and `xcode-select -p`. On Windows, run `.\mvnw.cmd -v` and `wix --version` (or ask the instructor to check a WiX 3 setup).
2. Build one installer:
   - macOS: `./build-installer.sh --type pkg` for the shorter build, or `./build-installer.sh --type dmg`.
   - Windows: `.\build-installer.ps1` for `.msi`, or `.\build-installer.ps1 -Type exe`.
3. Find the file in `dist/`. Install it, **close IntelliJ IDEA**, and open **Student Records** from Applications (macOS) or its Start menu/desktop shortcut (Windows).
4. Sign in with **instructor / demo123**. Search for a student, add a student, and export one PDF to Documents. Open the PDF and check that it contains the expected data. Then quit and remove the installed app: from Applications on macOS or **Settings → Apps → Installed apps** on Windows.
5. Fill in the short report below. If a tool or build step fails, record the exact error and the step where it occurred.

~~~text
Operating system:
java -version:
jpackage --version:
Installer file in dist/:
Launched outside IntelliJ IDEA? Yes / No
Sign-in, search, add, and PDF export worked? Yes / No
Removed the installed app? Yes / No
Error, if any:
~~~

## Optional extension

Change **one** piece of installer metadata, such as the vendor, and rebuild. The scripts accept `--vendor "Your Name"` on macOS or `-Vendor "Your Name"` on Windows. If you have more time, try a new version or your own icon (`.icns` on macOS, `.ico` on Windows), then repeat the install test.

For the large project, apply the same process to your own app after this sample works. Check its extra libraries, resources, database connection, and user-writable data folders on a computer outside the IDE.

