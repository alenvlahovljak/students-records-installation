# Student Records — Dependency Staging Solution

This branch completes the Maven exercise from `step-2`. The project version is `1.0.0`. The `installer` profile copies compile and runtime dependencies to `target/installer-input` during `package`; JUnit remains test-scoped.

Run `./mvnw -Pinstaller clean package` on macOS or `.\mvnw.cmd -Pinstaller clean package` on Windows. The main JAR is `target/student-records-1.0.0.jar`. Use `jar tf` to confirm it contains FXML, CSS, and the PDF templates. The JavaFX runtime JARs in the input folder must match your operating system.

`Launcher` is the plain Java entry point; `StudentRecordsApplication` extends JavaFX `Application`. The next exercise is `step-4`. The completed platform scripts are in `step-5`.

## Check the packaged resources

After the Maven command above, list the FXML, CSS, and HTML templates inside the main JAR:

~~~sh
jar tf target/student-records-1.0.0.jar | grep -E '(\.fxml$|\.css$|templates/.*\.html$)'
~~~

~~~powershell
jar tf target\student-records-1.0.0.jar | Select-String '\.fxml$|\.css$|templates/.*\.html$'
~~~

Expect `login.fxml`, `main.fxml`, `global.css`, `student-list.html`, and `confirmation.html`. Also inspect `target/installer-input/` for runtime dependencies. The Maven build does not create the native installer; the platform script on `step-5` does that and reruns Maven.
