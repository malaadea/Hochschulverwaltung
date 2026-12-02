import shutil
import subprocess
import sys
from getpass import getpass
from pathlib import Path

try:
    import mysql.connector
except ModuleNotFoundError as fehler:
    if fehler.name not in ("mysql", "mysql.connector"):
        raise
    uv = shutil.which("uv")
    if uv is None:
        dateiname = "uv.exe" if sys.platform == "win32" else "uv"
        standardpfad = Path.home() / ".local" / "bin" / dateiname
        if not standardpfad.is_file():
            raise SystemExit(
                "Der MySQL-Connector fehlt. Installiere ihn in der gewählten "
                "Python-Umgebung mit: python -m pip install mysql-connector-python"
            ) from None
        uv = str(standardpfad)
    try:
        start = subprocess.run(
            [
                uv, "run", "--no-project", "--python", "3.13",
                "--with", "mysql-connector-python", "python",
                str(Path(__file__).resolve()), *sys.argv[1:],
            ],
            check=False,
        )
    except OSError as startfehler:
        raise SystemExit(f"Die Python-Umgebung konnte nicht gestartet werden: {startfehler}") from None
    raise SystemExit(start.returncode)

MODULBUCHUNGEN = """
        SELECT m.Bezeichnung, b.Semester, b.Buchungsstatus
        FROM student AS s
        JOIN modulbuchung AS b ON b.PersNr = s.PersNr
        JOIN modul AS m ON m.ModulNr = b.ModulNr
        WHERE s.MatrNr = %s
        ORDER BY b.Semester, m.Bezeichnung
    """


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


STUDENTENNAME = """
    SELECT h.VName, h.NName
    FROM student AS s
    JOIN hochschulangehoerige AS h ON h.PersNr = s.PersNr
    WHERE s.MatrNr = %s
"""


def menue(verbindung):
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

        eingabe = input("Matrikelnummer eingeben (Enter für zurück): ").strip()
        if not eingabe:
            continue

        try:
            matrikelnummer = int(eingabe)
            if not 1 <= matrikelnummer <= 2_147_483_647:
                raise ValueError
        except ValueError:
            print("Bitte gib eine gültige Matrikelnummer ein.")
            continue

        sql = MODULBUCHUNGEN if auswahl == "1" else PRUEFUNGSNOTEN
        try:
            with verbindung.cursor(prepared=True) as cursor:
                cursor.execute(STUDENTENNAME, (matrikelnummer,))
                personen = cursor.fetchall()
                if not personen:
                    print(f"Keine Person mit der Matrikelnummer {matrikelnummer} gefunden.")
                    continue
                cursor.execute(sql, (matrikelnummer,))
                ergebnisse = cursor.fetchall()
        except mysql.connector.Error as fehler:
            print(f"Abfrage fehlgeschlagen: {fehler}")
            continue

        vorname, nachname = personen[0]
        print(f"\nName: {vorname} {nachname}")
        print(f"Matrikelnummer: {matrikelnummer}")
        if not ergebnisse:
            print("Keine Einträge für diese Matrikelnummer gefunden.")
        elif auswahl == "1":
            for modul, semester, status in ergebnisse:
                print(f"{modul} | Semester {semester} | {status or 'offen'}")
        else:
            for modul, pruefung, versuch, note in ergebnisse:
                notentext = f"{note:.2f}" if note is not None else "offen"
                print(f"{modul} | Prüfung Nr. {pruefung} | Versuch {versuch} | Note {notentext}")

        print(f"Abfrage erfolgreich. Anzahl Ergebnisse: {len(ergebnisse)}")


def main():
    print("Hochschulverwaltung FHNW")
    try:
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
        print("\nProgramm beendet.")


if __name__ == "__main__":
    main()
