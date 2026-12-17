package lab.log4shell;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

import org.junit.jupiter.api.Test;

class PageRendererTest {
    @Test
    void statutVulnerable() {
        assertEquals("vulnérable", PageRenderer.statut("2.14.1"));
        assertEquals("vulnérable", PageRenderer.statut("2.15.0"));
        assertEquals("vulnérable", PageRenderer.statut("2.0.2"));
    }

    @Test
    void statutCorrige() {
        assertEquals("corrigé", PageRenderer.statut("2.17.1"));
        assertEquals("corrigé", PageRenderer.statut("2.26.1"));
        assertEquals("corrigé", PageRenderer.statut("2.12.2"));
        assertEquals("corrigé", PageRenderer.statut("2.3.1"));
    }

    @Test
    void statutInconnu() {
        assertEquals("inconnu", PageRenderer.statut(null));
        assertEquals("inconnu", PageRenderer.statut("inconnue"));
    }

    @Test
    void echappementHtml() {
        assertEquals("&lt;b&gt;", PageRenderer.echapper("<b>"));
        assertEquals("", PageRenderer.echapper(null));
    }

    @Test
    void pageContientLesInformations() {
        String html = PageRenderer.page("2.14.1", "2.14.1", "11.0.25");
        assertTrue(html.contains("<title>Log4Shell"));
        assertTrue(html.contains("CVE-2021-44228"));
        assertTrue(html.contains("id=\"log4j-core\">2.14.1<"));
        assertTrue(html.contains("id=\"etat\">vulnérable<"));
        assertFalse(html.contains("undefined"));
        assertFalse(html.contains("null"));
    }
}
