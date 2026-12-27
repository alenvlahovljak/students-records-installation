# Student Records — Installer Script Exercise

The Maven `installer` profile now stages runtime JARs. This branch adds the Windows and macOS icons and starter scripts. Each starter builds a basic native package, but custom metadata and platform UI options are still missing.

Read [TASKS.md](TASKS.md) and complete **only the script for your operating system**. Compare with `step-5` for the solution.


## Check the Maven output

Before running the script, prepare the JARs with `./mvnw -Pinstaller clean package` on macOS or `.\mvnw.cmd -Pinstaller clean package` on Windows. `package` includes compilation and tests. Then check that the main JAR contains the required resources:

~~~sh
jar tf target/student-records-1.0.0.jar | grep -E '(\.fxml$|\.css$|templates/.*\.html$)'
~~~

~~~powershell
jar tf target\student-records-1.0.0.jar | Select-String '\.fxml$|\.css$|templates/.*\.html$'
~~~

Expect `login.fxml`, `main.fxml`, `global.css`, `student-list.html`, and `confirmation.html`. Check `target/installer-input/` for runtime JARs. After completing [TASKS.md](TASKS.md), run `./build-installer.sh` on macOS or `.\build-installer.ps1` in Windows PowerShell. The script reruns Maven and puts the installer in `dist/`.
