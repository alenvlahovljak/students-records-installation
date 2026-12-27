# Student Records — Installer Lab Starter

This is the completed Student Records JavaFX app used as the starting point for the installer exercise. It uses JDK 25, Maven, JavaFX, FXML, CSS, and OpenHTMLtoPDF. Records are held in memory; there is no database.

`ba.unze.demo.Launcher` is the plain Java entry point. It calls `Application.launch(StudentRecordsApplication.class, args)`. FXML, CSS, and PDF templates are in `src/main/resources` and load from the classpath.

Run `./mvnw test` and `./mvnw javafx:run` on macOS, or `.\mvnw.cmd test` and `.\mvnw.cmd javafx:run` on Windows. Demo sign-in: **instructor / demo123**.

The `step-2` branch starts the guided Maven installer exercise. Try it on a personal branch before comparing with `step-3`.

