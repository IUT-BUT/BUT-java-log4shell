#!/usr/bin/env bash
# Vérifie la remédiation : log4j >= 2.17.1, versions cohérentes, plus de substitution dans les messages.
# Succès sur une branche corrigée, échec sur main. Nécessite APP_LOG.
. "$(dirname "$0")/lib.sh"
ECHECS=0
wait_http "$BASE_URL/version" || exit 1
v="$(curl -s "$BASE_URL/version")"; echo "runtime : $v"
core="$(json log4j_core "$v")"; api="$(json log4j_api "$v")"
ver_ge "$core" 2.17.1 && ok "log4j-core $core >= 2.17.1" || ko "log4j-core $core < 2.17.1"
[ "$core" = "$api" ] && ok "log4j-api aligné ($api)" || ko "log4j-api ($api) != log4j-core ($core)"
[ "$(tester_substitution)" = litterale ] && ok "aucune substitution de lookup dans les messages" || ko "substitution de lookup encore active"
exit "$ECHECS"
