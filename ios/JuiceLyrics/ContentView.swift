import SwiftUI

struct ContentView: View {
    @State private var query = ""
    @State private var title = "Juice Lyrics"
    @State private var source = ""
    @State private var lyrics = "Wpisz Wykonawca - Tytuł (np. Eminem - Stan) albo sam tytuł Juice WRLD i tapnij Szukaj."
    @State private var originalLyrics = ""
    @State private var showingPolish = false
    @State private var loading = false
    @AppStorage("gemini_api_key") private var apiKey = ""
    @State private var showingKeyPrompt = false
    @State private var keyDraft = ""

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            VStack(alignment: .leading, spacing: 12) {
                header
                Text(title)
                    .font(.system(size: 32, weight: .bold))
                    .foregroundColor(.white)
                if !source.isEmpty {
                    Text("Źródło: \(source)")
                        .font(.system(size: 13))
                        .foregroundColor(.gray)
                }
                ScrollView {
                    Text(lyrics)
                        .font(.system(size: 18))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .textSelection(.enabled)
                }
                if loading {
                    ProgressView().tint(.white)
                }
                HStack(spacing: 8) {
                    TextField("Szukaj, np. Rental", text: $query)
                        .textFieldStyle(.plain)
                        .padding(12)
                        .background(Color(white: 0.15))
                        .foregroundColor(.white)
                        .cornerRadius(8)
                        .submitLabel(.search)
                        .onSubmit { Task { await search() } }
                    Button("Szukaj") { Task { await search() } }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .background(Color.white)
                        .foregroundColor(.black)
                        .cornerRadius(8)
                    Button(showingPolish ? "EN" : "PL") {
                        Task { await togglePolish() }
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 12)
                    .background(Color(white: 0.2))
                    .foregroundColor(.white)
                    .cornerRadius(8)
                }
                Button(apiKey.isEmpty
                       ? "Klucz API Gemini: brak · tapnij, aby dodać"
                       : "Klucz API Gemini: zapisany · tapnij, aby zmienić") {
                    keyDraft = apiKey
                    showingKeyPrompt = true
                }
                .font(.system(size: 12))
                .foregroundColor(.gray)
                .frame(maxWidth: .infinity)
            }
            .padding(20)
        }
        .preferredColorScheme(.dark)
        .alert("Klucz API Gemini", isPresented: $showingKeyPrompt) {
            TextField("Klucz z aistudio.google.com/apikey", text: $keyDraft)
            Button("Zapisz") { apiKey = keyDraft.trimmingCharacters(in: .whitespaces) }
            Button("Anuluj", role: .cancel) {}
        } message: {
            Text("Klucz jest przechowywany tylko na tym urządzeniu i służy do tłumaczenia tekstów na polski.")
        }
    }

    private var header: some View {
        (Text("999").foregroundColor(.red)
         + Text(" · JUICE LYRICS").foregroundColor(.gray))
            .font(.system(size: 12, weight: .semibold))
            .kerning(3)
    }

    private func search() async {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty, !loading else { return }
        loading = true
        showingPolish = false
        if let result = await LyricsService.search(query: q) {
            title = result.title
            source = result.source
            lyrics = result.text
            originalLyrics = result.text
        } else {
            title = q
            source = ""
            lyrics = "Nie znaleziono tekstu dla „\(q)”."
            originalLyrics = ""
        }
        loading = false
    }

    private func togglePolish() async {
        guard !originalLyrics.isEmpty, !loading else { return }
        if showingPolish {
            lyrics = originalLyrics
            showingPolish = false
            return
        }
        guard !apiKey.isEmpty else {
            keyDraft = ""
            showingKeyPrompt = true
            return
        }
        loading = true
        if let translated = await LyricsService.translateToPolish(
            originalLyrics, apiKey: apiKey) {
            lyrics = translated
            showingPolish = true
        } else {
            lyrics = originalLyrics + "\n\n[Tłumaczenie nie udało się — sprawdź klucz API Gemini.]"
        }
        loading = false
    }
}
