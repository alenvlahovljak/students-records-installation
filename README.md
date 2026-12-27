# Student Records — Desktop Installer Lab

Package the supplied JavaFX application as a self-contained desktop installer. Build **`.dmg` or `.pkg` on macOS** and **`.msi` or `.exe` on Windows**. Each installer contains the app, its dependencies, and a Java runtime, so the installed app runs without IntelliJ IDEA or a separate JDK. `jpackage` builds for the operating system on which it runs; make the Windows package on Windows and the macOS package on macOS.

## Teaching branches

Each `step-N` branch is a cumulative snapshot. `step-2` and `step-4` contain guided exercises in `TASKS.md`. The following branches contain the solutions. `main` points to the completed `step-5` project.

| Branch | What changes |
| --- | --- |
| `step-1` | Start with the completed Student Records app; inspect its launcher, dependencies, and resources. |
| `step-2` | Guided exercise: finish the Maven installer profile. |
| `step-3` | Solution: use a release version and stage runtime dependencies. |
| `step-4` | Guided exercise: complete installer metadata and shortcuts for your operating system. |
| `step-5` | Solution: complete both platform scripts and the class materials. |

To keep the reference branches intact, run `git switch -c exercise/dependencies step-2` or `git switch -c exercise/installer step-4`. Compare with `git diff step-2..step-3` or `git diff step-4..step-5`. Run `git switch main` for the finished project.

## What this project uses

| Item | Actual value |
| --- | --- |
| Java and build | JDK 25, Maven Wrapper |
| UI | JavaFX controls and FXML 25.0.3 |
| PDF | OpenHTMLtoPDF PDFBox 1.2.4 |
| Entry point | `ba.unze.demo.Launcher` |
| JavaFX application | `ba.unze.demo.StudentRecordsApplication` |
| Resources | Two FXML views, one CSS file, and two XHTML templates under `src/main/resources` |
| Font | System TrueType font; `PDF_FONT_PATH` can select another font for `č ć ž š đ` |
| Data | Sample records in memory; no database or JDBC driver |
| Installer metadata | Student Records, 1.0.0, MRS - Polytechnic Faculty, University of Zenica |
| Icons | `installer/student-records.ico` for Windows, `.icns` for macOS, plus the source PNG |

Use **instructor / demo123** for the classroom sign-in. Added records reset when the main screen is reopened. PDF exports stay at the location selected by the user.

## Packaging changes

| File | Purpose |
| --- | --- |
| `pom.xml` | Adds the `installer` profile and copies runtime dependencies into `target/installer-input`. |
| `Launcher.java` | Remains the plain Java entry point used by the installed launcher. |
| `build-installer.ps1` | Builds `.msi` or `.exe` on Windows. |
| `build-installer.sh` | Builds `.dmg` or `.pkg` on macOS. |
| `installer/` | Contains ready-to-use `.ico`, `.icns`, and source `.png` files. |
| `.gitignore` | Keeps generated `dist/` and `target/` files out of Git. |

### Why separate JARs?

Development still uses `module-info.java` and `javafx:run`. For packaging, the Maven `installer` profile copies runtime JARs and the script adds the project JAR to the same input directory. `jpackage --main-jar` then builds a classpath application. Keeping the OpenHTMLtoPDF stack in separate JARs avoids `META-INF/*.SF` signature conflicts from a poorly assembled fat JAR. The JavaFX native JARs come from Maven **on the build host**, so a Windows build includes Windows natives and a macOS build includes macOS natives.

`Launcher.main` calls `Application.launch(StudentRecordsApplication.class, args)`. The installer uses `Launcher` for `--main-class` because it does **not** extend `Application`. Launching an `Application` subclass directly from a classpath package can produce “JavaFX runtime components are missing.” `StudentRecordsApplication.start(Stage)` remains the JavaFX lifecycle entry point.

FXML and CSS use `getResource(...)`; PDF templates use `getResourceAsStream(...)`. These resources work from inside the project JAR. Do not read them through `src/main/resources/...` file paths after installation. Check the JAR on either platform with `jar tf target/student-records-1.0.0.jar`; it must contain both FXML files, `global.css`, and both templates.

## 1. Check the tools

### macOS

Open Terminal in the project root:

~~~sh
java -version
jpackage --version
./mvnw -v
xcode-select -p
~~~

The JDK used by Maven and `jpackage` must be **25**. Xcode Command Line Tools are needed when `jpackage` uses a custom icon for a DMG. The provided `.icns` icon is already built. If `xcode-select -p` fails, install the Command Line Tools and reopen Terminal.

### Windows

Open PowerShell in the project root:

~~~powershell
java -version
jpackage --version
.\mvnw.cmd -v
Get-Command java, jpackage
~~~

The JDK used by Maven and `jpackage` must be **25**. The Maven Wrapper is included; a separate `mvn` installation is optional. Set `JAVA_HOME` and the IntelliJ **Project SDK** and **Maven Runner JRE** to JDK 25 if needed.

A Windows installer also needs **WiX Toolset 3, 4, or 5** with JDK 25. This lab recommends WiX **5.0.2**. WiX 4/5 provides `wix.exe`; WiX 3 provides `candle.exe` and `light.exe`. To install WiX 5, install the .NET SDK first, then:

~~~powershell
dotnet --version
dotnet tool install --global wix --version 5.0.2
wix --version
Get-Command wix
where.exe wix
~~~

If WiX is already installed at another version, check `dotnet tool list --global` and use `dotnet tool update --global wix --version 5.0.2`. The global tool directory `%USERPROFILE%\.dotnet\tools` must be on `PATH`. Reopen PowerShell after changing `PATH`. For WiX 3, check `Get-Command candle, light` and add its `bin` directory to `PATH`.

## 2. Build on your own operating system

### Prepare and inspect the Maven output

You can first run Maven yourself to inspect what will go into the installer. `package` includes compilation and tests. The `installer` profile copies runtime dependencies to `target/installer-input/`; it does not yet create a native installer.

On macOS:

~~~sh
./mvnw -Pinstaller clean package
jar tf target/student-records-1.0.0.jar | grep -E '(\.fxml$|\.css$|templates/.*\.html$)'
ls target/installer-input
~~~

On Windows in PowerShell:

~~~powershell
.\mvnw.cmd -Pinstaller clean package
jar tf target\student-records-1.0.0.jar | Select-String '\.fxml$|\.css$|templates/.*\.html$'
Get-ChildItem target\installer-input
~~~

The JAR listing should include `login.fxml`, `main.fxml`, `global.css`, `student-list.html`, and `confirmation.html`. The input folder should contain runtime JARs, including JavaFX and OpenHTMLtoPDF, but no JUnit JAR. Next, run the script for your operating system below. Each script reruns Maven and creates the native package in `dist/`.

### macOS: DMG or PKG

~~~sh
./build-installer.sh
./build-installer.sh --type pkg
~~~

The default output is `dist/Student Records-1.0.0.dmg`. A `.pkg` is also a native macOS installer. The script runs Maven, checks the macOS JavaFX JARs, and then runs `jpackage`. This is the equivalent `jpackage` command after Maven has prepared `target/installer-input`:

~~~sh
jpackage --type dmg --input target/installer-input --dest target/installer-output --name "Student Records" --app-version 1.0.0 --vendor "MRS - Polytechnic Faculty, University of Zenica" --icon installer/student-records.icns --main-jar student-records-1.0.0.jar --main-class ba.unze.demo.Launcher --java-options "--enable-native-access=ALL-UNNAMED" --mac-package-identifier ba.unze.studentrecords --mac-package-name "Student Records"
~~~

For a `.pkg`, change `--type dmg` to `--type pkg`. The provided macOS menu bar name is 15 characters; the script checks the macOS limit when you customize it.

### Windows: MSI or EXE

~~~powershell
.\build-installer.ps1
.\build-installer.ps1 -Type exe
~~~

The default output is `dist\Student Records-1.0.0.msi`. If local PowerShell policy blocks the script, run it for that process with `powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\build-installer.ps1`. The equivalent `jpackage` command after Maven has prepared the input directory is:

~~~powershell
jpackage --type msi --input target\installer-input --dest target\installer-output --name "Student Records" --app-version 1.0.0 --vendor "MRS - Polytechnic Faculty, University of Zenica" --icon installer\student-records.ico --main-jar student-records-1.0.0.jar --main-class ba.unze.demo.Launcher --java-options "--enable-native-access=ALL-UNNAMED" --win-dir-chooser --win-menu --win-shortcut
~~~

For an `.exe`, change `--type msi` to `--type exe`. The three `--win-...` flags add an installation directory chooser, a Start menu entry, and a desktop shortcut.

### Customize later

The included icons work as-is. You can pass a new name, version, vendor, and icon after completing the basic installation test:

~~~sh
./build-installer.sh --name "My Records" --version "1.0.1" --vendor "Your Name" --icon "/path/to/my-icon.icns"
~~~

~~~powershell
.\build-installer.ps1 -AppName "My Records" -AppVersion "1.0.1" -Vendor "Your Name" -Icon "C:\path\my-icon.ico"
~~~

A renamed PNG is not a valid Windows icon. One conversion method is `magick icon.png -define icon:auto-resize=256,128,64,48,32,16 icon.ico`. On macOS, supply a real `.icns`. For a different Java project, also update the Maven dependencies, main class, and JAR name in the script. When changing the release version of this project, align `pom.xml`, the script's JAR name, and the installer version.

## 3. Install, run, and remove

### macOS

1. Open the `.dmg` and copy **Student Records.app** to **Applications**, or run the `.pkg` installer.
2. Close IntelliJ IDEA. Launch the app from **Applications** or Launchpad. Sign in, search and sort, add a student, and export both PDFs to Documents. Check `č ć ž š đ`.
3. Quit the app. For a DMG installation, move **Student Records.app** from Applications to Trash and eject the disk image. For a PKG installation, remove the installed app from Applications. These classroom packages are unsigned; another Mac may require signing and notarization for unrestricted distribution.

### Windows

1. Run the `.msi` or `.exe` from `dist\` and choose or accept the installation directory.
2. Close IntelliJ IDEA. Launch from the Start menu or desktop shortcut. Repeat the sign-in, table, and PDF checks.
3. Uninstall through **Settings → Apps → Installed apps → Student Records → Uninstall**.

The installation directory is not a place for ordinary users to write data: this applies to **Program Files** on Windows and **Applications** on macOS. This sample saves PDFs to a user-selected path and has no local logs or configuration. For your own app, keep per-user settings/logs in `%LOCALAPPDATA%\YourApp` on Windows or `~/Library/Application Support/YourApp` on macOS; let users select a document export folder. If your project uses a database, test its connection on a second computer. This sample has no database.

## Common failures

| Symptom | What to check |
| --- | --- |
| Maven or `jpackage` uses the wrong JDK | Compare `java -version`, `jpackage --version`, and the Maven Wrapper `-v` output. |
| WiX is missing or incompatible (Windows) | Check `Get-Command wix, candle, light` and `PATH`. Use WiX 3/4/5 with JDK 25. |
| DMG creation fails (macOS) | Check `xcode-select -p` and that macOS disk-image tools can create images. `--type pkg` is available for the class exercise. |
| “JavaFX runtime components are missing” | Use `ba.unze.demo.Launcher` and check that platform-specific JavaFX JARs are in `target/installer-input`. |
| `META-INF/*.SF` signature error | Do not merge signed dependency JARs without handling their signature files. This sample keeps them separate. |
| FXML, CSS, or template is missing | Check `jar tf` and classpath resource loading in the code. |
| Invalid icon | Use `.ico` on Windows or `.icns` on macOS. |
| Cannot write in the installation folder | Save exports in Documents and settings in a per-user folder. |
| PDF lacks accented characters | Check the system font or set `PDF_FONT_PATH` to a suitable readable TTF. |
| A database fails outside the IDE | For your own app, check the server address, network, access rights, and external configuration. |

## Class materials

- [Guided student task](STUDENT_TASK.md)

## References

- [Oracle JDK 25: Packaging Overview](https://docs.oracle.com/en/java/javase/25/jpackage/packaging-overview.html)
- [Oracle JDK 25: jpackage options](https://docs.oracle.com/en/java/javase/25/docs/specs/man/jpackage.html)
- [Oracle: WiX 4/5 support added in JDK 24](https://www.oracle.com/java/technologies/javase/24-relnote-issues.html)
- [WiX command-line installation](https://docs.firegiant.com/wix/using-wix/)
