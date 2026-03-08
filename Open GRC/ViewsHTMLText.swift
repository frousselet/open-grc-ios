//
//  ViewsHTMLText.swift
//  Open GRC
//
//  Created by François Rousselet on 08/03/2026.
//

import SwiftUI

// MARK: - HTML Text View

/// Renders an HTML string as styled attributed text.
/// Falls back to plain text if the string contains no HTML or parsing fails.
struct HTMLText: View {
    let html: String

    var body: some View {
        if html.containsHTML, let attributed = Self.render(html) {
            Text(attributed)
        } else {
            Text(html)
        }
    }

    private static func render(_ html: String) -> AttributedString? {
        let wrapped = """
        <style>
        body { font-family: -apple-system, system-ui; font-size: 17px; }
        p:last-child { margin-bottom: 0; }
        </style>
        \(html)
        """
        guard let data = wrapped.data(using: .utf8) else { return nil }

        let nsAttr: NSAttributedString
        do {
            nsAttr = try NSAttributedString(
                data: data,
                options: [
                    .documentType: NSAttributedString.DocumentType.html,
                    .characterEncoding: String.Encoding.utf8.rawValue,
                ],
                documentAttributes: nil
            )
        } catch {
            return nil
        }

        // Remove foreground color so SwiftUI .foregroundStyle() applies
        let mutable = NSMutableAttributedString(attributedString: nsAttr)
        mutable.removeAttribute(.foregroundColor, range: NSRange(location: 0, length: mutable.length))

        // Trim trailing newlines added by HTML conversion
        var result = AttributedString(mutable)
        while result.characters.last?.isNewline == true {
            result.characters.removeLast()
        }
        return result
    }
}

// MARK: - String HTML Helpers

extension String {
    /// Returns true if the string appears to contain HTML tags.
    var containsHTML: Bool {
        range(of: "<[a-zA-Z][^>]*>", options: .regularExpression) != nil
    }

    /// Strips HTML tags and decodes common entities, returning plain text.
    func strippingHTML() -> String {
        guard containsHTML else { return self }
        return replacingOccurrences(of: "<[^>]+>", with: " ", options: .regularExpression)
            .replacingOccurrences(of: "&amp;", with: "&")
            .replacingOccurrences(of: "&lt;", with: "<")
            .replacingOccurrences(of: "&gt;", with: ">")
            .replacingOccurrences(of: "&quot;", with: "\"")
            .replacingOccurrences(of: "&#39;", with: "'")
            .replacingOccurrences(of: "&nbsp;", with: " ")
            .replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
