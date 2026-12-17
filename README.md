# Hochschulverwaltung

Das Python-Programm wurde im Rahmen des Semesterprojekts im Modul Datenbankentechnologien erstellt. Anhand einer Matrikelnummer können zwei Arten von Daten abgefragt werden.

- Modulbuchungen
- Prüfungsnoten

Die zugrunde liegende MySQL-Datenbank enthält fiktive Testdaten. Das SQL-Skript `Hochschulverwaltung_DDL.sql` setzt das Entity-Relationship-Modell (ERM) in MySQL um. Die Entitäten und ihre Beziehungen werden in der Projektdokumentation erläutert.

![ER-Modell der Hochschulverwaltung](./ERM%20Hochschulverwaltung.png)

## Abfragefunktionen

Für beide Abfragen dient die Matrikelnummer zur Identifikation der studierenden Person. Die Ausgabe enthält den Vor- und Nachnamen, die Matrikelnummer sowie die Resultate der Abfrage.

### Modulbuchungen anzeigen (Abfrage 1)

Die Abfrage ermittelt die Modulbuchungen zur eingegebenen Matrikelnummer. Für jede Buchung werden der Name des Moduls, das Semester und der Buchungsstatus angezeigt. Der Status gibt beispielsweise an, ob eine Buchung als «angemeldet» oder «abgeschlossen» erfasst ist.

### Prüfungsnoten anzeigen (Abfrage 2)

Die Abfrage ermittelt die erfassten Prüfungsversuche zur eingegebenen Matrikelnummer. Für jeden Versuch werden das zugehörige Modul, die Prüfungsnummer, die Versuchszahl und die Note ausgegeben. Mehrere Versuche derselben Prüfung erscheinen in separaten Zeilen. Eine noch ausstehende Note wird als «offen» angezeigt.

Nach einer erfolgreichen Abfrage zeigt das Programm die Anzahl der gefundenen Datensätze an und kehrt zum Hauptmenü zurück. Falls die Matrikelnummer unbekannt ist oder zur gewählten Abfrage keine Einträge vorliegen, erscheint ein entsprechender Hinweis.

## Voraussetzungen

- macOS oder Windows
- Ein lokaler MySQL-Server mit Zugang zum Benutzer `root`
- `uv` für die Ausführung des Python-Programms

## Einrichtung und Ausführung

### Voraussetzungen

- Git, Visual Studio Code und `uv` sind installiert.
- Ein lokaler MySQL-Server ist erreichbar. Der Zugang als Benutzer `root` ist vorhanden.
- Die Einladung zum privaten GitHub-Repository wurde angenommen.

### 1. Projekt in Visual Studio Code öffnen

1. Auf GitHub im Repository **Hochschulverwaltung** unter **Code → HTTPS** die Repository-URL kopieren.
2. In der installierten Visual-Studio-Code-App die Befehlspalette öffnen (`⌘⇧P` auf macOS, `Ctrl+Shift+P` auf Windows).
3. **Git: Clone** auswählen und die kopierte URL einfügen. Falls eine Anmeldung verlangt wird, das GitHub-Konto verwenden, mit dem die Einladung angenommen wurde.
4. Einen bestehenden Speicherort wie **Dokumente** auswählen. Git erstellt den Projektordner automatisch. Sobald **Open** erscheint, den geklonten Ordner öffnen.

### 2. Datenbank einrichten

Den lokalen MySQL-Server starten. In MySQL Workbench die Datei `Hochschulverwaltung_DDL.sql` aus dem geklonten Projektordner öffnen und das gesamte Skript einmalig ausführen. Dadurch wird die Datenbank `hochschulverwaltung` mit den fiktiven Testdaten erstellt.

### 3. Programm starten

Im Explorer von Visual Studio Code mit der rechten Maustaste auf den Ordner klicken, der die Datei `hochschulverwaltung.py` enthält. **Open in Integrated Terminal** auswählen und im neu geöffneten Terminal folgenden Befehl ausführen.

```sh
uv run --no-project --python 3.13 --with mysql-connector-python python ./hochschulverwaltung.py
```

Bei der Abfrage **MySQL-Passwort** das Passwort des eigenen lokalen MySQL-Benutzers `root` eingeben. Während der Eingabe werden keine Zeichen angezeigt.

## Beispielabfragen

### Abfrage 1 – Modulbuchungen

Für die Anzeige der Modulbuchungen wird die **Abfrage 1** ausgewählt und die Test-Matrikelnummer **260001** eingegeben. 

| Modul | Semester | Buchungsstatus |
| --- | ---: | --- |
| Data Analytics | 3 | abgeschlossen |
| Datenbanken | 3 | abgeschlossen |
| Finanzmanagement | 3 | abgeschlossen |
| Programmierung | 3 | angemeldet |
| Projektmanagement | 3 | angemeldet |
| Prozessmanagement | 3 | abgeschlossen |

**Ergebnis:** Das Programm gibt den Namen der zugehörigen Testperson, **Lina Meier**, sowie sechs Modulbuchungen mit Semester und Buchungsstatus aus.

### Abfrage 2 – Prüfungsnoten

Für die Anzeige der Prüfungsnoten wird die **Abfrage 2** ausgewählt und die Test-Matrikelnummer **260001** eingegeben. 

| Modul | Prüfungsnummer | Versuch | Note |
| --- | ---: | ---: | ---: |
| Data Analytics | 6 | 1 | 4.00 |
| Datenbanken | 1 | 1 | 4.50 |
| Datenbanken | 2 | 1 | 5.00 |
| Finanzmanagement | 5 | 1 | 3.50 |
| Finanzmanagement | 5 | 2 | 4.50 |
| Prozessmanagement | 4 | 1 | 6.00 |

**Ergebnis:** Die Abfrage war erfolgreich und lieferte sechs Prüfungsversuche mit Angaben zu den Versuchen und Noten.

Nach jeder Abfrage erscheint das Hauptmenü erneut. Die Eingabe **0** beendet das Programm.
