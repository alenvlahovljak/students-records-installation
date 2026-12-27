# Student Records — Maven Installer Exercise

The starting app runs in IntelliJ IDEA. This branch adds a partially configured Maven `installer` profile. Open [TASKS.md](TASKS.md) and finish three small edits to prepare the project for packaging on macOS or Windows.

The next branch, `step-3`, contains the solution.

## Check the Maven output

After completing [TASKS.md](TASKS.md), build with `./mvnw -Pinstaller clean package` on macOS or `.\mvnw.cmd -Pinstaller clean package` on Windows. Maven's `package` phase compiles, tests, creates the main JAR, and runs the dependency-copy goal from the active `installer` profile.

Check that the JAR contains the resources used by the installed app:

~~~sh
jar tf target/student-records-1.0.0.jar | grep -E '(\.fxml$|\.css$|templates/.*\.html$)'
~~~

~~~powershell
jar tf target\student-records-1.0.0.jar | Select-String '\.fxml$|\.css$|templates/.*\.html$'
~~~

Expect `login.fxml`, `main.fxml`, `global.css`, `student-list.html`, and `confirmation.html`. The runtime dependency JARs should be in `target/installer-input/`. This Maven step prepares the files; the completed scripts on `step-5` create a native installer and rerun Maven.
