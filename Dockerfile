# Laboratoire SBOM Sentinel - projet Log4Shell (état vulnérable initial)
# CVE-2021-44228. Ne jamais publier cette image sur un registre public.
FROM maven:3.9-eclipse-temurin-11 AS build
WORKDIR /build
COPY pom.xml .
COPY src ./src
RUN mvn -B -q -DskipTests package

FROM eclipse-temurin:11-jre
COPY --from=build /build/target/log4shell-lab.jar /app/app.jar
EXPOSE 8080
CMD ["java", "-jar", "/app/app.jar"]
