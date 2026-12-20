#!/usr/bin/env bash
# Erteilt der App in der CI den Zugriff auf Apple Erinnerungen, damit die UI-Tests die echte Integration prüfen
# (UC-12, Q-INT-01-63). Gibt «ja» aus, wenn der Zugriff erteilt werden konnte, sonst «nein».
# Aufruf: tools/ci-erinnerungen-zugriff.sh ios <Simulator-UDID>  |  tools/ci-erinnerungen-zugriff.sh mac
set -u
APP=ch.zielgerade.app
case "${1:-}" in
  ios)
    if xcrun simctl privacy "$2" grant reminders "$APP" >&2; then echo ja; else echo nein; fi
    ;;
  mac)
    # Auf dem Mac gibt es kein offizielles Werkzeug dafür. Versuch über die Datenschutz-Datenbank (TCC) des Runners.
    JETZT=$(date +%s)
    OK=nein
    for DB in "$HOME/Library/Application Support/com.apple.TCC/TCC.db" "/Library/Application Support/com.apple.TCC/TCC.db"; do
      [ -f "$DB" ] || continue
      SUDO=""; [[ "$DB" == /Library/* ]] && SUDO="sudo"
      $SUDO sqlite3 "$DB" "INSERT OR REPLACE INTO access (service, client, client_type, auth_value, auth_reason, auth_version, indirect_object_identifier, flags, last_modified) VALUES ('kTCCServiceReminders', '$APP', 0, 2, 3, 1, 'UNUSED', 0, $JETZT);" >&2 2>&1 \
        && [ "$($SUDO sqlite3 "$DB" "SELECT auth_value FROM access WHERE service='kTCCServiceReminders' AND client='$APP';" 2>/dev/null)" = "2" ] \
        && OK=ja && echo "TCC-Eintrag gesetzt: $DB" >&2
    done
    echo $OK
    ;;
  *) echo "Aufruf: $0 ios <UDID> | mac" >&2; exit 2 ;;
esac
