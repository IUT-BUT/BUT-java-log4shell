#!/usr/bin/env bash
# Vérifie l'état vulnérable : log4j-core dans la plage affectée ET substitution active dans le journal.
# Succès sur main, échec sur une branche corrigée. Nécessite APP_LOG.
. "$(dirname "$0")/lib.sh"
ECHECS=0
wait_http "$BASE_URL/version" || exit 1
v="$(curl -s "$BASE_URL/version")"; echo "runtime : $v"
core="$(json log4j_core "$v")"
! ver_ge "$core" 2.16.0 && ver_ge "$core" 2.0 && ok "log4j-core $core dans la plage affectée (< 2.16.0)" || ko "log4j-core $core hors plage affectée"
[ "$(tester_substitution)" = substituee ] && ok "substitution de lookup active (comportement vulnérable)" || ko "substitution de lookup inactive"
exit "$ECHECS"
