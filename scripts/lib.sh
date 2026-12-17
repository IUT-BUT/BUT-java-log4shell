#!/usr/bin/env bash
# Fonctions communes aux scripts de vérification.
BASE_URL="${BASE_URL:-http://localhost:8080}"
SONDE='${java:version}'   # Recherche de substitution : inoffensive, sans JNDI ni réseau.

ok()   { echo "ok   $*"; }
ko()   { echo "FAIL $*"; ECHECS=$((${ECHECS:-0} + 1)); }
json() { # json <clé> <document> : valeur d'une clé d'un JSON plat
  echo "$2" | grep -o "\"$1\":\"\?[^,\"}]*" | head -1 | sed "s/\"$1\":\"\?//"
}
wait_http() { # attend la disponibilité (60 s max)
  for _ in $(seq 1 60); do curl -fs -o /dev/null "$1" && return 0; sleep 1; done
  echo "Service indisponible : $1"; return 1
}
ver_ge() { # ver_ge A B : vrai si A >= B (comparaison de versions)
  [ "$(printf '%s\n%s\n' "$1" "$2" | sort -V | head -1)" = "$2" ]
}
# Envoie la sonde au point d'accès /log et rapporte si Log4j l'a substituée dans le journal.
# Résultat : "substituee" ou "litterale" (nécessite APP_LOG).
tester_substitution() {
  curl -s -G --data-urlencode "msg=$SONDE" "$BASE_URL/log" > /dev/null
  sleep 1
  if grep -q 'Message reçu : Java version' "$APP_LOG"; then echo substituee
  elif grep -qF "Message reçu : $SONDE" "$APP_LOG"; then echo litterale
  else echo absente; fi
}
