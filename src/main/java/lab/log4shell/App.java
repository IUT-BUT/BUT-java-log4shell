package lab.log4shell;

import com.sun.net.httpserver.HttpExchange;
import com.sun.net.httpserver.HttpServer;
import java.io.IOException;
import java.io.OutputStream;
import java.net.InetSocketAddress;
import java.net.URLDecoder;
import java.nio.charset.StandardCharsets;
import org.apache.logging.log4j.LogManager;
import org.apache.logging.log4j.Logger;

public final class App {
    private static final Logger LOG = LogManager.getLogger(App.class);

    private App() {
    }

    public static void main(String[] args) throws IOException {
        int port = Integer.parseInt(System.getenv().getOrDefault("PORT", "8080"));
        HttpServer serveur = HttpServer.create(new InetSocketAddress(port), 0);
        serveur.createContext("/", App::racine);
        serveur.createContext("/health", ex -> repondre(ex, 200, "text/plain; charset=utf-8", "ok\n"));
        serveur.createContext("/version", ex -> repondre(ex, 200, "application/json; charset=utf-8", Runtime.versionJson() + "\n"));
        serveur.createContext("/log", App::journaliser);
        serveur.start();
        LOG.info("Démarrage sur le port {} (log4j-core {})", port, Runtime.versionLog4j("log4j-core"));
    }

    private static void racine(HttpExchange ex) throws IOException {
        if (!"/".equals(ex.getRequestURI().getPath())) {
            repondre(ex, 404, "text/plain; charset=utf-8", "introuvable\n");
            return;
        }
        String page = PageRenderer.page(Runtime.versionLog4j("log4j-core"), Runtime.versionLog4j("log4j-api"), Runtime.versionJava());
        repondre(ex, 200, "text/html; charset=utf-8", page);
    }

    /** Journalise le message reçu : c'est le schéma exposé par Log4Shell sur les versions affectées. */
    private static void journaliser(HttpExchange ex) throws IOException {
        String requete = ex.getRequestURI().getRawQuery();
        String msg = "";
        if (requete != null) {
            for (String couple : requete.split("&")) {
                if (couple.startsWith("msg=")) {
                    msg = URLDecoder.decode(couple.substring(4), StandardCharsets.UTF_8);
                }
            }
        }
        LOG.info("Message reçu : {}", msg);
        repondre(ex, 200, "text/plain; charset=utf-8", "journalisé\n");
    }

    private static void repondre(HttpExchange ex, int code, String type, String corps) throws IOException {
        byte[] octets = corps.getBytes(StandardCharsets.UTF_8);
        ex.getResponseHeaders().set("Content-Type", type);
        ex.sendResponseHeaders(code, octets.length);
        try (OutputStream os = ex.getResponseBody()) {
            os.write(octets);
        }
    }
}
