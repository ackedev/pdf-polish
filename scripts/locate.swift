// Uso: swift locate.swift salida.pdf "frase uno" "frase dos" ...
// Para cada frase imprime: página (1-based) y altura aproximada en la página (0% = arriba, 100% = abajo).
// Sirve para decir al usuario DÓNDE caería una figura ("pág. 6, hacia la mitad") tras un primer render.
// Si la frase no aparece (cortada entre páginas o con otra grafía), imprime "NOT FOUND".
import PDFKit
import Foundation

let a = CommandLine.arguments
guard a.count >= 3, let doc = PDFDocument(url: URL(fileURLWithPath: a[1])) else {
    FileHandle.standardError.write("Uso: swift locate.swift salida.pdf \"frase\" [\"frase\" ...]\n".data(using: .utf8)!)
    exit(1)
}

func norm(_ s: String) -> String {
    s.replacingOccurrences(of: "\u{2011}", with: "-")
     .replacingOccurrences(of: "\u{00AD}", with: "")
     .components(separatedBy: .whitespacesAndNewlines).filter { !$0.isEmpty }.joined(separator: " ")
     .lowercased()
}

let pages = (0..<doc.pageCount).map { norm(doc.page(at: $0)?.string ?? "") }

for phrase in a.dropFirst(2) {
    let key = norm(phrase)
    guard let idx = pages.firstIndex(where: { $0.contains(key) }) else {
        print("NOT FOUND\t\(phrase)"); continue
    }
    // Altura: buscamos las primeras palabras con findString para obtener la posición real.
    var pct = -1
    let head = key.split(separator: " ").prefix(4).joined(separator: " ")
    if let page = doc.page(at: idx) {
        let sels = doc.findString(head, withOptions: [.caseInsensitive]).filter { $0.pages.contains(page) }
        if let s = sels.first {
            let r = s.bounds(for: page), h = page.bounds(for: .mediaBox).height
            pct = Int(((h - r.midY) / h * 100).rounded())
        }
    }
    print("PAGE \(idx + 1)\t" + (pct >= 0 ? "~\(pct)% from top\t" : "\t") + phrase)
}
