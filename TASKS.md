# Guided exercise 1: prepare the Maven input folder

Start from `step-2`. In `pom.xml`, the `installer` profile is already present. Make **three small edits**:

1. Change the project version near the top from `1.0-SNAPSHOT` to `1.0.0`.
2. In the profile's `<configuration>` block, remove the XML comment markers around `<includeScope>runtime</includeScope>`.
3. Remove the comment markers around the `<outputDirectory>` line too. It should point to `target/installer-input` through Maven's build-directory property.

Run `./mvnw -Pinstaller clean package` on macOS or `.\mvnw.cmd -Pinstaller clean package` on Windows. Look for the main JAR in `target/` and dependency JARs in `target/installer-input`. JUnit should not be in that input folder. Compare your changes with `step-3` after trying them.

