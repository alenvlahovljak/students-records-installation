package ba.unze.demo;

import javafx.application.Application;

public class Launcher {
    // jpackage uses this plain Java main class; the JavaFX lifecycle starts in StudentRecordsApplication.
    public static void main(String[] args) {
        Application.launch(StudentRecordsApplication.class, args);
    }
}
