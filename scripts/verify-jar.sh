#!/usr/bin/env bash
# Vérifie que le JAR contient bien la version de log4j-core déclarée par Maven (résolue, pas seulement écrite).
# À lancer à la racine du projet, dans une image Maven + JDK. Usage : scripts/verify-jar.sh
set -uo pipefail
mvn -B -q -DskipTests package || exit 1
decl="$(mvn -B -q dependency:tree -Dincludes=org.apache.logging.log4j:log4j-core -DoutputFile=/dev/stdout | grep -o 'log4j-core:jar:[^:]*' | head -1 | cut -d: -f3)"
rm -rf .jar-check && mkdir .jar-check && (cd .jar-check && jar xf ../target/log4shell-lab.jar META-INF/maven/org.apache.logging.log4j/log4j-core/pom.properties)
dansjar="$(grep '^version=' .jar-check/META-INF/maven/org.apache.logging.log4j/log4j-core/pom.properties | cut -d= -f2)"
rm -rf .jar-check
echo "Maven (arbre de dépendances) : ${decl:-introuvable}"
echo "JAR (pom.properties)         : ${dansjar:-introuvable}"
[ -n "$decl" ] && [ "$decl" = "$dansjar" ] && echo "ok   JAR cohérent avec les dépendances résolues" || { echo "FAIL incohérence"; exit 1; }
