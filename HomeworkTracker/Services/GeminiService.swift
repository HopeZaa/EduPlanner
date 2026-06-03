import Foundation
import UIKit

enum GeminiServiceError: LocalizedError {
    case invalidImage
    case invalidURL
    case emptyResponse
    case requestFailed(String)

    var errorDescription: String? {
        switch self {
        case .invalidImage:
            "The selected image could not be prepared."
        case .invalidURL:
            "The Gemini API URL is invalid."
        case .emptyResponse:
            "Gemini did not return a title."
        case let .requestFailed(message):
            message
        }
    }
}

struct GeminiService {
    private let endpoint = "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent"

    func suggestHomeworkTitle(from image: UIImage, apiKey: String) async throws -> String {
        guard let imageData = image.resizedForGemini().jpegData(compressionQuality: 0.78) else {
            throw GeminiServiceError.invalidImage
        }

        guard let url = URL(string: endpoint) else {
            throw GeminiServiceError.invalidURL
        }

        let requestBody = GeminiGenerateContentRequest(
            contents: [
                GeminiContent(
                    role: "user",
                    parts: [
                        .image(mimeType: "image/jpeg", data: imageData.base64EncodedString()),
                        .text("""
                        You are an advanced academic AI assistant. Your sole task is to analyze the text, equations, and context inside this image (which is a student's homework, worksheet, or textbook) and create a specific title for it.

                        CRITICAL INSTRUCTION FOR OUTPUT:
                        - You must ONLY output the final title in THAI language.
                        - DO NOT use generic words like "เอกสาร", "รูปภาพ", "ข้อความ", "การบ้าน", or "หนังสือ" alone.
                        - The title must be structured as: "การบ้านวิชา[ชื่อวิชา] เรื่อง[หัวข้อย่อย]" (e.g., "การบ้านวิชาคณิตศาสตร์ เรื่องเศษส่วน", "การบ้านวิชาฟิสิกส์ เรื่องแรงโน้มถ่วง", "แบบฝึกหัดวิชาภาษาอังกฤษ เรื่อง Tense").
                        - If you cannot clearly read the topic, identify the main subject/language and guess the closest specific topic from the visible keywords.
                        - Return ONLY the raw Thai text string. No intro, no explanation, no quotes, no markdown.
                        """)
                    ]
                )
            ],
            generationConfig: GeminiGenerationConfig(
                temperature: 0.1,
                maxOutputTokens: 2000
            )
        )

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue(apiKey, forHTTPHeaderField: "x-goog-api-key")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(requestBody)

        let (data, response) = try await URLSession.shared.data(for: request)

        if let httpResponse = response as? HTTPURLResponse, !(200...299).contains(httpResponse.statusCode) {
            let errorMessage = GeminiErrorResponse.decodeMessage(from: data)
            throw GeminiServiceError.requestFailed(errorMessage ?? "Gemini API request failed with status \(httpResponse.statusCode).")
        }

        let decodedResponse = try JSONDecoder().decode(GeminiGenerateContentResponse.self, from: data)
        guard let title = decodedResponse.bestText?.cleanedGeminiTitle, !title.isEmpty else {
            throw GeminiServiceError.emptyResponse
        }

        return title
    }
}

private struct GeminiGenerateContentRequest: Encodable {
    let contents: [GeminiContent]
    let generationConfig: GeminiGenerationConfig

    enum CodingKeys: String, CodingKey {
        case contents
        case generationConfig
    }
}

private struct GeminiContent: Encodable {
    let role: String
    let parts: [GeminiPart]
}

private struct GeminiPart: Encodable {
    let text: String?
    let inlineData: GeminiInlineData?

    enum CodingKeys: String, CodingKey {
        case text
        case inlineData = "inline_data"
    }

    static func text(_ value: String) -> GeminiPart {
        GeminiPart(text: value, inlineData: nil)
    }

    static func image(mimeType: String, data: String) -> GeminiPart {
        GeminiPart(text: nil, inlineData: GeminiInlineData(mimeType: mimeType, data: data))
    }
}

private struct GeminiInlineData: Encodable {
    let mimeType: String
    let data: String

    enum CodingKeys: String, CodingKey {
        case mimeType = "mime_type"
        case data
    }
}

private struct GeminiGenerationConfig: Encodable {
    let temperature: Double
    let maxOutputTokens: Int

    enum CodingKeys: String, CodingKey {
        case temperature
        case maxOutputTokens
    }
}

private struct GeminiGenerateContentResponse: Decodable {
    let candidates: [Candidate]?

    var bestText: String? {
        candidates?
            .compactMap { candidate in
                candidate.content.parts.compactMap(\.text).joined(separator: " ")
            }
            .first(where: { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty })
    }

    struct Candidate: Decodable {
        let content: Content
    }

    struct Content: Decodable {
        let parts: [Part]
    }

    struct Part: Decodable {
        let text: String?
    }
}

private struct GeminiErrorResponse: Decodable {
    let error: GeminiAPIError?

    struct GeminiAPIError: Decodable {
        let message: String?
    }

    static func decodeMessage(from data: Data) -> String? {
        let decoded = try? JSONDecoder().decode(GeminiErrorResponse.self, from: data)
        return decoded?.error?.message
    }
}

private extension String {
    var cleanedGeminiTitle: String {
        trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "\n", with: " ")
            .replacingOccurrences(of: "\"", with: "")
            .replacingOccurrences(of: "*", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

private extension UIImage {
    func resizedForGemini(maxDimension: CGFloat = 1400) -> UIImage {
        let longestSide = max(size.width, size.height)
        guard longestSide > maxDimension else { return self }

        let scale = maxDimension / longestSide
        let newSize = CGSize(width: size.width * scale, height: size.height * scale)

        let renderer = UIGraphicsImageRenderer(size: newSize)
        return renderer.image { _ in
            draw(in: CGRect(origin: .zero, size: newSize))
        }
    }
}
