#!/usr/bin/env bash
# Legt die Ergebnisse eines CI-Jobs (Ordner ci/) im Branch «ci-ergebnisse» ab, unter laeufe/<sha7>/ und neueste/.
# Mehrere Jobs laufen parallel: Jeder ersetzt nur seine eigenen Dateien und versucht es bei einem Konflikt erneut.
# Aufruf: tools/ci-ergebnisse-ablegen.sh <job-name> <status>   (GH_TOKEN, GITHUB_* aus der Actions-Umgebung)
set -u
JOB=$1; STATUS=$2
SHA7=${GITHUB_SHA::7}
QUELLE="$GITHUB_WORKSPACE/ci"
[ -d "$QUELLE" ] || exit 0
echo "$JOB: $STATUS" > "$QUELLE/status-$JOB.txt"
for versuch in 1 2 3 4 5; do
  ARBEIT="$RUNNER_TEMP/ergebnisse-$versuch"
  rm -rf "$ARBEIT"; mkdir -p "$ARBEIT"; cd "$ARBEIT"
  git init -q
  git config user.name "zielgerade-ci"
  git config user.email "41898282+github-actions[bot]@users.noreply.github.com"
  git remote add origin "https://x-access-token:${GH_TOKEN}@github.com/${GITHUB_REPOSITORY}.git"
  if git fetch -q --depth 1 origin ci-ergebnisse; then git checkout -q -b ci-ergebnisse FETCH_HEAD; else git checkout -q --orphan ci-ergebnisse; fi
  # «neueste» gehört nur Läufen auf main: Sonst überschreiben sich PR- und main-Läufe gegenseitig (die Website liest «neueste»).
  ZIELE="laeufe/$SHA7"; [ "${GITHUB_EVENT_NAME:-}" = pull_request ] || ZIELE="$ZIELE neueste"
  for ZIEL in $ZIELE; do
    # «neueste» gehört dem jüngsten Lauf: Stammt es von einem anderen Commit, zuerst leeren.
    if [ "$ZIEL" = neueste ] && [ -f neueste/commit.txt ] && [ "$(cat neueste/commit.txt)" != "$SHA7" ]; then rm -rf neueste; fi
    mkdir -p "$ZIEL"
    for eintrag in "$QUELLE"/*; do rm -rf "$ZIEL/$(basename "$eintrag")"; done
    cp -R "$QUELLE/." "$ZIEL/"
    echo "$SHA7" > "$ZIEL/commit.txt"
    {
      echo "# CI $SHA7"
      echo
      echo "Branch: ${GITHUB_HEAD_REF:-$GITHUB_REF_NAME} · Lauf: ${GITHUB_SERVER_URL}/${GITHUB_REPOSITORY}/actions/runs/${GITHUB_RUN_ID}"
      echo
      cat "$ZIEL"/status-*.txt 2>/dev/null | sed 's/^/- /'
      echo
      (cd "$ZIEL" && for f in *.png */*.png; do [ -e "$f" ] && echo "![$f]($f)"; done)
    } > "$ZIEL/README.md"
  done
  git add -A
  git commit -qm "CI $SHA7 $JOB ($STATUS)" || exit 0
  git push -q origin ci-ergebnisse && exit 0
  sleep $((versuch * 4))
done
echo "::warning::Ergebnisse von $JOB konnten nicht abgelegt werden"
