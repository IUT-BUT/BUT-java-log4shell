#!/usr/bin/env bash
# Vérifie le SBOM CycloneDX : version de log4j-core / log4j-api et état attendu.
# Usage : scripts/verify-sbom.sh <sbom.cdx.json> <vulnerable|remediated>
set -uo pipefail
sbom="${1:?SBOM requis}"; attendu="${2:?vulnerable|remediated}"
[ -s "$sbom" ] || { echo "FAIL SBOM absent ou vide : $sbom"; exit 1; }
grep -q '"bomFormat": *"CycloneDX"' "$sbom" && echo "ok   format CycloneDX" || { echo "FAIL format CycloneDX"; exit 1; }
core="$(grep -o 'pkg:maven/org.apache.logging.log4j/log4j-core@[0-9][0-9A-Za-z.-]*' "$sbom" | head -1 | sed 's/.*@//')"
api="$(grep -o 'pkg:maven/org.apache.logging.log4j/log4j-api@[0-9][0-9A-Za-z.-]*' "$sbom" | head -1 | sed 's/.*@//')"
[ -n "$core" ] && echo "ok   log4j-core dans le SBOM : $core" || { echo "FAIL log4j-core absent du SBOM"; exit 1; }
[ -n "$api" ] && echo "ok   log4j-api dans le SBOM : $api" || { echo "FAIL log4j-api absent du SBOM"; exit 1; }
ge() { [ "$(printf '%s\n%s\n' "$1" "$2" | sort -V | head -1)" = "$2" ]; }
case "$attendu" in
  vulnerable) ! ge "$core" 2.16.0 && echo "ok   état vulnérable (log4j-core $core)" || { echo "FAIL $core n'est pas vulnérable"; exit 1; } ;;
  remediated) ge "$core" 2.17.1 && echo "ok   log4j-core corrigé ($core)" || { echo "FAIL log4j-core $core < 2.17.1"; exit 1; } ;;
  *) echo "mode inconnu : $attendu"; exit 2 ;;
esac
