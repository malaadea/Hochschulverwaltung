import shutil  # Sucht das Programm uv im Systempfad.
import subprocess  # Startet das Skript bei Bedarf in einer anderen Python-Umgebung.
import sys  # Liefert das Betriebssystem und die Startargumente.
from getpass import getpass  # Liest das Passwort ohne sichtbare Eingabe ein.
from pathlib import Path  # Erstellt und prüft Dateipfade.

try:
    import mysql.connector
except ModuleNotFoundError as fehler:
    # Der alternative Start erfolgt nur, wenn der MySQL-Connector fehlt.
    # Andere Importfehler werden weitergegeben.
    if fehler.name not in ("mysql", "mysql.connector"):
        raise

    uv = shutil.which("uv")
    if uv is None:
        # Falls uv nicht im Systempfad steht, wird ein weiterer Pfad geprüft.
        dateiname = "uv.exe" if sys.platform == "win32" else "uv"
        standardpfad = Path.home() / ".local" / "bin" / dateiname
        if not standardpfad.is_file():
            raise SystemExit(
                "Der MySQL-Connector fehlt. Installiere ihn in der gewählten "
                "Python-Umgebung mit: python -m pip install mysql-connector-python"
            ) from None
        uv = str(standardpfad)

    try:
        # uv startet dasselbe Skript mit Python 3.13 und dem MySQL-Connector.
        # Bereits übergebene Startargumente werden an den neuen Prozess weitergereicht.
        start = subprocess.run(
            [
                uv, "run", "--no-project", "--python", "3.13",
                "--with", "mysql-connector-python", "python",
                str(Path(__file__).resolve()), *sys.argv[1:],
            ],
            check=False,
        )
    except OSError as startfehler:
        raise SystemExit(
            f"Die Python-Umgebung konnte nicht gestartet werden: {startfehler}"
        ) from None

    # Der ursprüngliche Prozess endet mit demselben Rückgabecode wie der uv-Aufruf.
    raise SystemExit(start.returncode)


# Abfrage 1 verknüpft die studierende Person über PersNr mit ihren Buchungen.
# Aus der Tabelle modul stammt die Bezeichnung des gebuchten Moduls.
MODULBUCHUNGEN = """
    SELECT m.Bezeichnung, b.Semester, b.Buchungsstatus
    FROM student AS s
    JOIN modulbuchung AS b ON b.PersNr = s.PersNr
    JOIN modul AS m ON m.ModulNr = b.ModulNr
    WHERE s.MatrNr = %s
    ORDER BY b.Semester, m.Bezeichnung
"""


# Abfrage 2 ermittelt für jeden Prüfungsversuch das Modul
# über die zugehörige Prüfung und Vorlesung.
PRUEFUNGSNOTEN = """
    SELECT m.Bezeichnung, p.PruefungsNr, v.Versuchszahl, v.Note
    FROM student AS s
    JOIN pruefungsversuch AS v ON v.PersNr = s.PersNr
    JOIN pruefung AS p ON p.PruefungsNr = v.PruefungsNr
    JOIN vorlesung AS l ON l.VorlNr = p.VorlNr
    JOIN modul AS m ON m.ModulNr = l.ModulNr
    WHERE s.MatrNr = %s
    ORDER BY m.Bezeichnung, p.PruefungsNr, v.Versuchszahl
"""


# Die Namensabfrage verwendet PersNr, um Vor- und Nachnamen
# aus der Tabelle hochschulangehoerige zu ermitteln.
STUDENTENNAME = """
    SELECT h.VName, h.NName
    FROM student AS s
    JOIN hochschulangehoerige AS h ON h.PersNr = s.PersNr
    WHERE s.MatrNr = %s
"""


def menue(verbindung):
    # Die Schleife zeigt das Menü nach jeder Abfrage erneut an.
    while True:
        print("\n1 – Modulbuchungen anzeigen")
        print("2 – Prüfungsnoten anzeigen")
        print("0 – Beenden")
        auswahl = input("Auswahl: ").strip()

        if auswahl == "0":
            print("Programm beendet.")
            return

        if auswahl not in ("1", "2"):
            print("Bitte gib 1, 2 oder 0 ein.")
            continue

        # Eine leere Eingabe führt zurück zum Hauptmenü.
        eingabe = input("Matrikelnummer eingeben (Enter für zurück): ").strip()
        if not eingabe:
            continue

        # Die Matrikelnummer muss eine positive Ganzzahl im MySQL-INT-Bereich sein.
        try:
            matrikelnummer = int(eingabe)
            if not 1 <= matrikelnummer <= 2_147_483_647:
                raise ValueError
        except ValueError:
            print("Bitte gib eine gültige Matrikelnummer ein.")
            continue

        sql = MODULBUCHUNGEN if auswahl == "1" else PRUEFUNGSNOTEN

        try:
            # Der vorbereitete Cursor erhält die Matrikelnummer separat
            # als Parameter für den Platzhalter %s.
            with verbindung.cursor(prepared=True) as cursor:
                cursor.execute(STUDENTENNAME, (matrikelnummer,))
                personen = cursor.fetchall()

                # Die Ergebnisabfrage wird nur für eine bekannte Person ausgeführt.
                if not personen:
                    print(f"Keine Person mit der Matrikelnummer {matrikelnummer} gefunden.")
                    continue

                cursor.execute(sql, (matrikelnummer,))
                ergebnisse = cursor.fetchall()
        except mysql.connector.Error as fehler:
            print(f"Abfrage fehlgeschlagen: {fehler}")
            continue

        # Der Name und die Matrikelnummer erscheinen oberhalb der Ergebnisse.
        vorname, nachname = personen[0]
        print(f"\nName: {vorname} {nachname}")
        print(f"Matrikelnummer: {matrikelnummer}")

        if not ergebnisse:
            print("Keine Einträge für diese Matrikelnummer gefunden.")
        elif auswahl == "1":
            for modul, semester, status in ergebnisse:
                print(f"{modul} | Semester {semester} | {status or 'offen'}")
        else:
            # Erfasste Noten erscheinen mit zwei Dezimalstellen.
            for modul, pruefung, versuch, note in ergebnisse:
                notentext = f"{note:.2f}" if note is not None else "offen"
                print(f"{modul} | Prüfung Nr. {pruefung} | Versuch {versuch} | Note {notentext}")

        print(f"Abfrage erfolgreich. Anzahl Ergebnisse: {len(ergebnisse)}")


def main():
    print("Hochschulverwaltung FHNW")

    try:
        # Die Verbindung wird einmal beim Start geöffnet und beim Verlassen
        # des with-Blocks automatisch geschlossen.
        with mysql.connector.connect(
            host="localhost",
            port=3306,
            user="root",
            password=getpass("MySQL-Passwort: "),
            database="hochschulverwaltung",
        ) as verbindung:
            menue(verbindung)
    except mysql.connector.Error as fehler:
        print(f"Verbindung zur Datenbank fehlgeschlagen: {fehler}")
    except (EOFError, KeyboardInterrupt):
        # Das Programm endet auch beim Schliessen der Eingabe oder bei Strg+C.
        print("\nProgramm beendet.")


# main() wird beim direkten Start der Python-Datei ausgeführt.
if __name__ == "__main__":
    main()
