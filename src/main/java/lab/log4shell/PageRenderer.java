package lab.log4shell;

/** Génère la page pédagogique. */
public final class PageRenderer {
    private PageRenderer() {
    }

    public static String echapper(String valeur) {
        if (valeur == null) {
            return "";
        }
        return valeur.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")
                .replace("\"", "&quot;").replace("'", "&#39;");
    }

    /** Niveau d'alerte d'après la version de log4j-core (format X.Y.Z). */
    public static String statut(String version) {
        int[] v = decouper(version);
        if (v == null) {
            return "inconnu";
        }
        // Affecté : de 2.0 à 2.15.0 inclus (hors versions de sécurité 2.12.2, 2.12.3, 2.3.1).
        boolean securite = (v[1] == 12 && (v[2] == 2 || v[2] == 3)) || (v[1] == 3 && v[2] == 1);
        boolean affecte = v[0] == 2 && v[1] <= 15 && !securite && !(v[1] == 15 && v[2] > 0);
        return affecte ? "vulnérable" : "corrigé";
    }

    static int[] decouper(String version) {
        if (version == null) {
            return null;
        }
        String[] p = version.split("[.-]");
        if (p.length < 3) {
            return null;
        }
        try {
            return new int[] {Integer.parseInt(p[0]), Integer.parseInt(p[1]), Integer.parseInt(p[2])};
        } catch (NumberFormatException e) {
            return null;
        }
    }

    public static String page(String core, String api, String java) {
        String etat = statut(core);
        StringBuilder h = new StringBuilder();
        h.append("<!DOCTYPE html>\n<html lang=\"fr\">\n<head>\n<meta charset=\"utf-8\">\n");
        h.append("<title>Log4Shell – laboratoire SBOM Sentinel</title>\n");
        h.append("<style>body{font-family:sans-serif;max-width:52rem;margin:2rem auto;padding:0 1rem;line-height:1.5}");
        h.append("table{border-collapse:collapse}td,th{border:1px solid #ccc;padding:.25rem .6rem;text-align:left}</style>\n");
        h.append("</head>\n<body>\n");
        h.append("<h1 id=\"titre\">Log4Shell : exécution de code via la journalisation</h1>\n");
        h.append("<p id=\"intro\">Cette application Java journalise ce qu'elle reçoit avec Log4j. ");
        h.append("Elle sert de cible de test à SBOM Sentinel et ne doit jamais être exposée sur Internet.</p>\n");
        h.append("<h2>CVE-2021-44228</h2>\n");
        h.append("<p>Les fonctions JNDI de Log4j 2 ne protègent pas contre des serveurs LDAP ou JNDI contrôlés par un attaquant. ");
        h.append("Versions affectées de <code>log4j-core</code> : 2.0-beta9 à 2.15.0 (hors 2.12.2, 2.12.3 et 2.3.1). Score CVSS : 10.0.</p>\n");
        h.append("<h2>Versions chargées</h2>\n<table id=\"versions\">\n");
        h.append("<tr><th>log4j-core</th><td id=\"log4j-core\">").append(echapper(core)).append("</td></tr>\n");
        h.append("<tr><th>log4j-api</th><td id=\"log4j-api\">").append(echapper(api)).append("</td></tr>\n");
        h.append("<tr><th>Java</th><td id=\"java\">").append(echapper(java)).append("</td></tr>\n");
        h.append("<tr><th>État</th><td id=\"etat\">").append(echapper(etat)).append("</td></tr>\n");
        h.append("</table>\n");
        h.append("<h2>Journalisation</h2>\n");
        h.append("<p>Le point d'accès <code>/log?msg=...</code> journalise le message reçu.</p>\n");
        h.append("</body>\n</html>\n");
        return h.toString();
    }
}
