#!/usr/bin/env bash
# pre_verify-Hook: Hermes darf erst aufhören, wenn `flutter test` grün ist.
set -uo pipefail

input=$(cat)
# Zum Debuggen: tatsächliche Hook-Eingabe mitschreiben
echo "$input" > /tmp/hermes-pre-verify-input.json

# Projekt-Root = zwei Ebenen über diesem Skript (.hermes/hooks/..)
repo_root=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)
cwd=$(jq -r '.cwd // empty' <<<"$input")
[[ -n "$cwd" && -f "$cwd/pubspec.yaml" ]] || cwd="$repo_root"
coding=$(jq -r '.extra.coding // false' <<<"$input")

# Nur in Flutter-Projekten und nur wenn Code geändert wurde
[[ "$coding" == "true" ]] || exit 0
[[ -n "$cwd" && -f "$cwd/pubspec.yaml" ]] || exit 0

# Nur wenn Dart-Dateien (oder pubspec) geändert wurden
if ! jq -e '[.extra.changed_paths[]? | select(test("\\.dart$|pubspec\\.yaml$"))] | length > 0' \
     <<<"$input" >/dev/null; then
  exit 0
fi

if ! command -v flutter >/dev/null 2>&1; then
  jq -n '{decision: "block", reason: "`flutter` ist nicht installiert oder nicht im PATH – Tests konnten nicht laufen. Bitte dem Nutzer melden statt weiterzuarbeiten."}'
  exit 0
fi

cd "$cwd" || exit 0
output=$(timeout 280 flutter test --reporter compact 2>&1)
status=$?

if [[ $status -eq 0 ]]; then
  exit 0   # grün → keine Ausgabe → Turn darf enden
fi

# rot → Agent muss weitermachen; letzte 80 Zeilen als Begründung
tail_out=$(tail -n 80 <<<"$output")
jq -n --arg out "$tail_out" --arg code "$status" '{
  decision: "block",
  reason: ("`flutter test` schlägt fehl (Exit " + $code + "). Behebe die Ursache im Code, nicht durch Abschwächen, Überspringen oder Löschen der Tests. Danach erneut prüfen.\n\n" + $out)
}'
exit 0
