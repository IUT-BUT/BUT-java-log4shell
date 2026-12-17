package lab.log4shell;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNotEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;

import org.junit.jupiter.api.Test;

class RuntimeTest {
    @Test
    void versionsLog4jLuesDepuisLeClasspath() {
        // La version lue doit correspondre à celle résolue par Maven (propriété log4j.version).
        assertNotEquals("inconnue", Runtime.versionLog4j("log4j-core"));
        assertEquals(Runtime.versionLog4j("log4j-core"), Runtime.versionLog4j("log4j-api"));
    }

    @Test
    void artefactInconnu() {
        assertEquals("inconnue", Runtime.versionLog4j("n-existe-pas"));
    }

    @Test
    void jsonVersion() {
        String json = Runtime.versionJson();
        assertTrue(json.startsWith("{\"app\":\""));
        assertTrue(json.contains("\"log4j_core\":\"" + Runtime.versionLog4j("log4j-core") + "\""));
        assertTrue(json.contains("\"java\":\""));
    }
}
