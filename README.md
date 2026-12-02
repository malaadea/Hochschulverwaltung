# Hochschulverwaltung

Das Python-Programm wurde im Rahmen des Semesterprojekts im Modul Datenbankentechnologien entwickelt. Anhand einer Matrikelnummer können zwei Arten von Daten abgefragt werden.

- Modulbuchungen
- Prüfungsnoten

Die zugrunde liegende MySQL-Datenbank enthält fiktive Testdaten.

## Abfragefunktionen

Für beide Abfragen dient die Matrikelnummer zur Identifikation der studierenden Person. Die Ausgabe enthält den Vor- und Nachnamen sowie die Matrikelnummer.

### Modulbuchungen anzeigen (Menüpunkt 1)

Die Abfrage ermittelt die Modulbuchungen zur eingegebenen Matrikelnummer. Für jede Buchung werden der Name des Moduls, das Semester und der Buchungsstatus angezeigt. Der Status gibt beispielsweise an, ob eine Buchung als «angemeldet» oder «abgeschlossen» erfasst ist.

### Prüfungsnoten anzeigen (Menüpunkt 2)

Die Abfrage ermittelt die erfassten Prüfungsversuche zur eingegebenen Matrikelnummer. Für jeden Versuch werden das zugehörige Modul, die Prüfungsnummer, die Versuchszahl und die Note ausgegeben. Mehrere Versuche derselben Prüfung erscheinen in separaten Zeilen. Eine noch ausstehende Note wird als «offen» angezeigt.

Nach einer erfolgreichen Abfrage zeigt das Programm die Anzahl der gefundenen Datensätze an und kehrt zum Hauptmenü zurück. Falls die Matrikelnummer unbekannt ist oder zur gewählten Abfrage keine Einträge vorliegen, erscheint ein entsprechender Hinweis.

## Voraussetzungen

- macOS oder Windows
- Ein lokaler MySQL-Server ab Version 8.0 mit Zugang zum Benutzer `root`
- `uv` für die Ausführung des Python-Programms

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
