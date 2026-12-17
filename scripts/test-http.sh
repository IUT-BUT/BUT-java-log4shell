#!/usr/bin/env bash
# Tests HTTP d'intégration et de non-régression.
# Usage : BASE_URL=http://localhost:8080 [APP_LOG=/tmp/app.log] scripts/test-http.sh
. "$(dirname "$0")/lib.sh"
ECHECS=0
wait_http "$BASE_URL/health" || exit 1

# --- Intégration ---
[ "$(curl -s -o /dev/null -w '%{http_code}' "$BASE_URL/health")" = 200 ] && ok "/health 200" || ko "/health 200"
[ "$(curl -s "$BASE_URL/health" | tr -d '\r\n')" = ok ] && ok "/health = ok" || ko "/health = ok"
version="$(curl -s "$BASE_URL/version")"
echo "$version" | grep -Eq '"log4j_core":"[0-9]+\.[0-9]+\.[0-9]+' && ok "/version contient log4j-core" || ko "/version contient log4j-core"
echo "$version" | grep -Eq '"log4j_api":"[0-9]+\.[0-9]+\.[0-9]+' && ok "/version contient log4j-api" || ko "/version contient log4j-api"
[ "$(json log4j_core "$version")" = "$(json log4j_api "$version")" ] && ok "log4j-core = log4j-api" || ko "log4j-core != log4j-api"
[ "$(curl -s -o /dev/null -w '%{http_code}' "$BASE_URL/inexistant")" = 404 ] && ok "404 sur URL inconnue" || ko "404 sur URL inconnue"
[ "$(curl -s -G --data-urlencode 'msg=bonjour' "$BASE_URL/log" | tr -d '\r\n')" = "journalisé" ] && ok "/log répond" || ko "/log répond"

# --- Non-régression : page HTML ---
tmp=".page.$$.html"
code="$(curl -s -o "$tmp" -w '%{http_code}' "$BASE_URL/")"
[ "$code" = 200 ] && ok "page 200" || ko "page $code"
[ -s "$tmp" ] && ok "page non vide" || ko "page vide"
check()  { grep -q "$1" "$tmp" && ok "présent : $2" || ko "présent : $2"; }
absent() { grep -Eqi "$1" "$tmp" && ko "absent : $2" || ok "absent : $2"; }
check '<title>Log4Shell' "titre"
check 'id="titre"' "h1"
check 'CVE-2021-44228' "CVE-2021-44228"
check 'id="log4j-core">[0-9]' "version log4j-core affichée"
check 'id="log4j-api">[0-9]' "version log4j-api affichée"
check 'id="java">[0-9]' "version Java affichée"
check 'id="etat">\(vulnérable\|corrigé\)<' "état affiché"
absent 'undefined|\[object Object\]' "undefined / [object Object]"
absent 'Exception|Stack trace|at [a-z]+\.[A-Za-z.]+\(' "stack trace"
absent 'Internal Server Error|HTTP ERROR|>null<' "erreur serveur / null"
v_page="$(grep -o 'id="log4j-core">[^<]*' "$tmp" | sed 's/.*>//')"
[ "$v_page" = "$(json log4j_core "$version")" ] && ok "version page = /version ($v_page)" || ko "version page ($v_page) != /version"
rm -f "$tmp"

# --- Journal de l'application ---
if [ -n "${APP_LOG:-}" ]; then
  if grep -Eq 'ERROR|Exception|SEVERE' "$APP_LOG"; then ko "journal : erreurs présentes"; grep -E 'ERROR|Exception|SEVERE' "$APP_LOG" | head -5
  else ok "journal : aucune erreur"; fi
fi

echo; [ "$ECHECS" -eq 0 ] && echo "Tous les tests HTTP passent" || echo "$ECHECS échec(s)"
exit "$ECHECS"
