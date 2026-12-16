import Foundation

struct LyricsResult {
    let title: String
    let source: String
    let text: String
}

/// Wyszukiwanie tekstów Juice WRLD (iOS nie pozwala wykrywać muzyki z innych
/// aplikacji, więc wersja iOS działa w trybie ręcznego wyszukiwania).
enum LyricsService {

    static func search(query: String) async -> LyricsResult? {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { return nil }
        if let r = await lrclib(query: q) { return r }
        if let r = await lyricsOvh(title: q) { return r }
        return nil
    }

    // MARK: - LRCLIB

    private struct LrclibHit: Decodable {
        let trackName: String?
        let artistName: String?
        let plainLyrics: String?
        let syncedLyrics: String?
    }

    private static func lrclib(query: String) async -> LyricsResult? {
        var comps = URLComponents(string: "https://lrclib.net/api/search")!
        comps.queryItems = [
            URLQueryItem(name: "track_name", value: query),
            URLQueryItem(name: "artist_name", value: "Juice WRLD"),
        ]
        guard let url = comps.url,
              let (data, _) = try? await URLSession.shared.data(from: url),
              let hits = try? JSONDecoder().decode([LrclibHit].self, from: data)
        else { return nil }

        let juice = hits.filter {
            ($0.artistName ?? "").lowercased().contains("juice")
        }
        for hit in juice {
            if let plain = hit.plainLyrics, !plain.isEmpty, plain != "null" {
                return LyricsResult(title: hit.trackName ?? query,
                                    source: "LRCLIB", text: plain)
            }
            if let synced = hit.syncedLyrics, !synced.isEmpty, synced != "null" {
                return LyricsResult(title: hit.trackName ?? query,
                                    source: "LRCLIB",
                                    text: stripTimestamps(synced))
            }
        }
        return nil
    }

    private static func stripTimestamps(_ lrc: String) -> String {
        lrc.split(separator: "\n").map { line -> String in
            var s = String(line)
            while s.hasPrefix("["), let close = s.firstIndex(of: "]") {
                s = String(s[s.index(after: close)...])
            }
            return s
        }.joined(separator: "\n")
    }

    // MARK: - lyrics.ovh

    private struct OvhResponse: Decodable { let lyrics: String? }

    private static func lyricsOvh(title: String) async -> LyricsResult? {
        let encoded = title.addingPercentEncoding(
            withAllowedCharacters: .urlPathAllowed) ?? title
        guard let url = URL(string: "https://api.lyrics.ovh/v1/Juice%20WRLD/\(encoded)"),
              let (data, _) = try? await URLSession.shared.data(from: url),
              let resp = try? JSONDecoder().decode(OvhResponse.self, from: data),
              let text = resp.lyrics, !text.isEmpty
        else { return nil }
        return LyricsResult(title: title, source: "lyrics.ovh", text: text)
    }

    // MARK: - Tłumaczenie PL przez Gemini (klucz użytkownika)

    static func translateToPolish(_ text: String, apiKey: String) async -> String? {
        let prompt = """
        Przetłumacz poniższy tekst piosenki Juice WRLD na polski, linijka po linijce, \
        zachowując liczbę linijek i nagłówki sekcji w nawiasach kwadratowych. \
        Slang tłumacz po sensie, nie dosłownie (np. "sticks" = broń, "clip" = magazynek, \
        "lean" = syrop kodeinowy, "hit my phone" = zadzwoń do mnie). \
        Zwróć wyłącznie przetłumaczony tekst, bez komentarzy.

        \(text)
        """
        let body: [String: Any] = [
            "contents": [["parts": [["text": prompt]]]],
            "generationConfig": ["temperature": 0.3],
        ]
        for model in ["gemini-2.5-flash", "gemini-flash-latest", "gemini-2.0-flash"] {
            guard let url = URL(string:
                "https://generativelanguage.googleapis.com/v1beta/models/\(model):generateContent")
            else { continue }
            var req = URLRequest(url: url)
            req.httpMethod = "POST"
            req.setValue("application/json", forHTTPHeaderField: "Content-Type")
            req.setValue(apiKey, forHTTPHeaderField: "x-goog-api-key")
            req.httpBody = try? JSONSerialization.data(withJSONObject: body)
            guard let (data, resp) = try? await URLSession.shared.data(for: req),
                  (resp as? HTTPURLResponse)?.statusCode == 200,
                  let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let candidates = json["candidates"] as? [[String: Any]],
                  let content = candidates.first?["content"] as? [String: Any],
                  let parts = content["parts"] as? [[String: Any]],
                  let out = parts.first?["text"] as? String,
                  !out.isEmpty
            else { continue }
            return out
        }
        return nil
    }
}
