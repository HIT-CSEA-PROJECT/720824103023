package com.campusevent.finance.api;

import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.server.ResponseStatusException;

import java.net.InetAddress;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.nio.charset.StandardCharsets;
import java.time.Duration;
import java.util.Map;

@RestController
@RequestMapping("/api/rss")
public class RssProxyController {
    private static final int MAX_RESPONSE_BYTES = 2_000_000;

    @GetMapping("/fetch")
    public Map<String, Object> fetch(@RequestParam String url) {
        if (url == null || url.isBlank()) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "RSS URL is required.");
        }
        final URI uri;
        try {
            uri = URI.create(url.trim());
        } catch (RuntimeException exception) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Invalid RSS URL.");
        }
        if (!("http".equalsIgnoreCase(uri.getScheme())
                || "https".equalsIgnoreCase(uri.getScheme()))
                || uri.getHost() == null) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST,
                    "Only public HTTP(S) RSS URLs are allowed.");
        }
        validatePublicHost(uri.getHost());

        try {
            HttpClient client = HttpClient.newBuilder()
                    .connectTimeout(Duration.ofSeconds(10))
                    .followRedirects(HttpClient.Redirect.NORMAL)
                    .build();
            HttpRequest request = HttpRequest.newBuilder(uri)
                    .timeout(Duration.ofSeconds(20))
                    .header("Accept", "application/rss+xml, application/xml, text/xml")
                    .header("User-Agent", "CampusEventPro-RSS/1.0")
                    .GET()
                    .build();
            HttpResponse<String> response = client.send(
                    request,
                    HttpResponse.BodyHandlers.ofString(StandardCharsets.UTF_8));
            if (response.statusCode() < 200 || response.statusCode() >= 300) {
                throw new ResponseStatusException(
                        HttpStatus.BAD_GATEWAY,
                        "RSS source returned HTTP " + response.statusCode() + ".");
            }
            String body = response.body();
            if (body == null || body.isBlank()) {
                throw new ResponseStatusException(
                        HttpStatus.BAD_GATEWAY,
                        "RSS source returned an empty response.");
            }
            if (body.length() > MAX_RESPONSE_BYTES) {
                throw new ResponseStatusException(
                        HttpStatus.PAYLOAD_TOO_LARGE,
                        "RSS response is too large.");
            }
            return Map.of("body", body);
        } catch (ResponseStatusException exception) {
            throw exception;
        } catch (java.net.UnknownHostException exception) {
            throw new ResponseStatusException(
                    HttpStatus.BAD_GATEWAY,
                    "RSS host could not be resolved.");
        } catch (Exception exception) {
            throw new ResponseStatusException(
                    HttpStatus.BAD_GATEWAY,
                    "Could not fetch RSS source.");
        }
    }

    private void validatePublicHost(String host) {
        try {
            InetAddress[] addresses = InetAddress.getAllByName(host);
            for (InetAddress address : addresses) {
                if (address.isAnyLocalAddress()
                        || address.isLoopbackAddress()
                        || address.isLinkLocalAddress()
                        || address.isSiteLocalAddress()) {
                    throw new ResponseStatusException(
                            HttpStatus.BAD_REQUEST,
                            "Private and local RSS hosts are not allowed.");
                }
            }
        } catch (ResponseStatusException exception) {
            throw exception;
        } catch (Exception exception) {
            throw new ResponseStatusException(
                    HttpStatus.BAD_REQUEST,
                    "RSS host could not be validated.");
        }
    }
}
