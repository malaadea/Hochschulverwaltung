# Hochschulverwaltung

Das Python-Programm wurde im Rahmen des Semesterprojekts im Modul Datenbankentechnologien entwickelt. Anhand einer Matrikelnummer können zwei Arten von Daten abgefragt werden.

- Modulbuchungen
- Prüfungsnoten

Die zugrunde liegende MySQL-Datenbank enthält fiktive Testdaten. Das SQL-Skript hochschulverwaltung_fhnw.sql setzt das Entity-Relationship-Modell (ERM) des Semesterprojekts in MySQL um. Die Entitäten und ihre Beziehungen werden in der Projektdokumentation erläutert.

![ER-Modell der Hochschulverwaltung](./erm-modell.png)

## Abfragefunktionen

Für beide Abfragen dient die Matrikelnummer zur Identifikation der studierenden Person. Die Ausgabe enthält den Vor- und Nachnamen sowie die Matrikelnummer.

### Modulbuchungen anzeigen (Abfrage 1)

Die Abfrage ermittelt die Modulbuchungen zur eingegebenen Matrikelnummer. Für jede Buchung werden der Name des Moduls, das Semester und der Buchungsstatus angezeigt. Der Status gibt beispielsweise an, ob eine Buchung als «angemeldet» oder «abgeschlossen» erfasst ist.

### Prüfungsnoten anzeigen (Abfrage 2)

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

Für die Anzeige der Modulbuchungen wird die Abfrage **1** ausgewählt und die Test-Matrikelnummer **260001** eingegeben. Das Programm gibt den Namen der zugehörigen Testperson, **Lina Meier**, sowie sechs Modulbuchungen mit Semester und Buchungsstatus aus.

Resultat der Abfrage:

Name: Lina Meier
Matrikelnummer: 260001
Data Analytics | Semester 3 | abgeschlossen
Datenbanken | Semester 3 | angemeldet
Finanzmanagement | Semester 3 | angemeldet
Programmierung | Semester 3 | abgeschlossen
Projektmanagement | Semester 3 | angemeldet
Prozessmanagement | Semester 3 | angemeldet
Abfrage erfolgreich. Anzahl Ergebnisse: 6


Über die Abfrage **2** lassen sich die Prüfungsnoten mit Prüfungsnummer und Versuchszahl abrufen. Nach einer erfolgreichen Abfrage wird die Anzahl der Ergebnisse angezeigt. 

Resultat der Abfrage:

Name: Lina Meier
Matrikelnummer: 260001
Data Analytics | Prüfung Nr. 6 | Versuch 1 | Note 4.00
Datenbanken | Prüfung Nr. 1 | Versuch 1 | Note 4.50
Datenbanken | Prüfung Nr. 2 | Versuch 1 | Note 5.00
Finanzmanagement | Prüfung Nr. 5 | Versuch 1 | Note 3.50
Finanzmanagement | Prüfung Nr. 5 | Versuch 2 | Note 4.50
Prozessmanagement | Prüfung Nr. 4 | Versuch 1 | Note 6.00
Abfrage erfolgreich. Anzahl Ergebnisse: 6

Anschliessend erscheint das Hauptmenü erneut. Mit **0** wird das Programm beendet.
