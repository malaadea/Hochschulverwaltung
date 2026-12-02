# Hochschulverwaltung

Das Python-Programm wurde im Rahmen des Semesterprojekts im Modul Datenbankentechnologien entwickelt. Es ermöglicht folgende zwei Abfragen
- Modulbuchungen 
- Prüfungsnoten
anhand einer Matrikelnummer.
Die zugrunde liegende MySQL-Datenbank enthält fiktive Testdaten.

## Einrichtung und Ausführung

1. Das Repository über **Code → Download ZIP** herunterladen und entpacken.
2. MySQL starten und die Datei `hochschulverwaltung_fhnw.sql` einmalig ausführen, beispielsweise in MySQL Workbench. Dadurch wird die Datenbank `hochschulverwaltung` mit den zugehörigen Testdaten erstellt.
3. Den entpackten Ordner in Visual Studio Code öffnen und über **Terminal → New Terminal** ein Terminal starten.
4. Bei installiertem `uv` lässt sich das Programm unter macOS und Windows mit folgendem Befehl ausführen:

   ```bash
   uv run --no-project --python 3.13 --with mysql-connector-python hochschulverwaltung.py
   ```

5. Beim Programmstart das Passwort des lokalen MySQL-Benutzers `root` eingeben. Die Passworteingabe wird im Terminal ausgeblendet.

## Beispielabfrage

Für die Anzeige der Modulbuchungen wird der Menüpunkt **1** ausgewählt und die Test-Matrikelnummer **260001** eingegeben. Das Programm gibt den Namen der zugehörigen Testperson, **Lina Meier**, sowie sechs Modulbuchungen mit Semester und Buchungsstatus aus.

Über den Menüpunkt **2** lassen sich die Prüfungsnoten mit Prüfungsnummer und Versuchszahl abrufen. Nach einer erfolgreichen Abfrage wird die Anzahl der Ergebnisse angezeigt. Anschliessend erscheint das Hauptmenü erneut. Der Menüpunkt **0** beendet das Programm.
