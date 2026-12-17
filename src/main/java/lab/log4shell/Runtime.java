package lab.log4shell;

import java.io.IOException;
import java.io.InputStream;
import java.util.Properties;

/** Informations sur l'exécution : versions réellement chargées depuis le JAR. */
public final class Runtime {
    private Runtime() {
    }

    /** Version d'un artefact Log4j lue dans son pom.properties, présent dans le JAR chargé. */
    public static String versionLog4j(String artefact) {
        String ressource = "/META-INF/maven/org.apache.logging.log4j/" + artefact + "/pom.properties";
        try (InputStream in = Runtime.class.getResourceAsStream(ressource)) {
            if (in == null) {
                return "inconnue";
            }
            Properties p = new Properties();
            p.load(in);
            return p.getProperty("version", "inconnue");
        } catch (IOException e) {
            return "inconnue";
        }
    }

    public static String versionApplication() {
        String v = Runtime.class.getPackage().getImplementationVersion();
        return v == null ? "0.1.0" : v;
    }

    public static String versionJava() {
        return System.getProperty("java.version");
    }

    /** Document JSON plat servi par /version. */
    public static String versionJson() {
        return "{\"app\":\"" + versionApplication() + "\","
                + "\"log4j_core\":\"" + versionLog4j("log4j-core") + "\","
                + "\"log4j_api\":\"" + versionLog4j("log4j-api") + "\","
                + "\"java\":\"" + versionJava() + "\"}";
    }
}
