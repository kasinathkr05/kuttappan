import Foundation

/// Spoken numbers and sums, in digits, English, Malayalam or Malayalam in Latin letters. Fixed rules only, no AI model.
enum Numbers {
    private static let units: [[String]] = [
        ["zero", "poojyam", "pujyam", "പൂജ്യം"], ["one", "onnu", "onn", "ഒന്ന്", "ഒന്നു"], ["two", "randu", "rand", "രണ്ട്", "രണ്ടു"],
        ["three", "moonnu", "moonu", "munnu", "മൂന്ന്", "മൂന്നു"], ["four", "naalu", "nalu", "naal", "നാല്", "നാലു"],
        ["five", "anchu", "anju", "anch", "anj", "അഞ്ച്", "അഞ്ചു"], ["six", "aaru", "aar", "ആറ്", "ആറു"],
        ["seven", "ezhu", "eezhu", "ezh", "ഏഴ്", "ഏഴു"], ["eight", "ettu", "ett", "എട്ട്", "എട്ടു"],
        ["nine", "onpathu", "ombathu", "onpath", "ombath", "ഒൻപത്", "ഒമ്പത്"]]
    private static let teens: [[String]] = [
        ["ten", "pathu", "path", "പത്ത്", "പത്തു"], ["eleven", "pathinonnu", "pathinonn", "പതിനൊന്ന്"],
        ["twelve", "panthrandu", "pantrandu", "panthrand", "പന്ത്രണ്ട്"], ["thirteen", "pathimoonnu", "pathimoonu", "പതിമൂന്ന്"],
        ["fourteen", "pathinaalu", "pathinalu", "pathinaal", "പതിനാല്"], ["fifteen", "pathinanchu", "pathinanju", "pathinanch", "pathinanj", "പതിനഞ്ച്"],
        ["sixteen", "pathinaaru", "pathinaru", "pathinaar", "പതിനാറ്"], ["seventeen", "pathinezhu", "pathinezh", "പതിനേഴ്"],
        ["eighteen", "pathinettu", "pathinett", "പതിനെട്ട്"], ["nineteen", "pathonpathu", "pathombathu", "pathonpath", "പത്തൊൻപത്", "പത്തൊമ്പത്"]]
    /// Whole tens, and the stem that joins to a unit: irupathi + anchu, ഇരുപത്തി + അഞ്ച്.
    private static let tens: [(Int, [String], [String])] = [
        (20, ["twenty", "irupathu", "irupath", "ഇരുപത്"], ["irupathi", "irupath", "ഇരുപത്തി", "ഇരുപത്ത"]),
        (30, ["thirty", "muppathu", "muppath", "മുപ്പത്"], ["muppathi", "muppath", "മുപ്പത്തി", "മുപ്പത്ത"]),
        (40, ["forty", "naalpathu", "nalpathu", "naalpath", "നാൽപത്", "നാല്പത്", "നാൽപ്പത്"], ["naalpathi", "nalpathi", "naalpath", "നാൽപത്തി", "നാല്പത്തി", "നാൽപ്പത്തി"]),
        (50, ["fifty", "anpathu", "ambathu", "anpath", "അൻപത്", "അമ്പത്"], ["anpathi", "ambathi", "anpath", "അൻപത്തി", "അമ്പത്തി"]),
        (60, ["sixty", "arupathu", "arupath", "അറുപത്"], ["arupathi", "arupath", "അറുപത്തി"]),
        (70, ["seventy", "ezhupathu", "ezhupath", "എഴുപത്"], ["ezhupathi", "ezhupath", "എഴുപത്തി"]),
        (80, ["eighty", "enpathu", "enpath", "embathu", "എൺപത്", "എണ്‍പത്"], ["enpathi", "enpath", "embathi", "എൺപത്തി"]),
        (90, ["ninety", "thonnooru", "thonnoor", "തൊണ്ണൂറ്"], ["thonnootti", "thonnootti", "തൊണ്ണൂറ്റി"])]

    static let words: [String: Int] = {
        var w: [String: Int] = ["hundred": 100, "nooru": 100, "noor": 100, "നൂറ്": 100, "നൂറു": 100]
        for (n, l) in units.enumerated() { l.forEach { w[$0] = n } }
        for (n, l) in teens.enumerated() { l.forEach { w[$0] = 10 + n } }
        // Malayalam vowels become signs after a consonant: ഇരുപത്ത + ഞ്ച്, ഇരുപത്തി + രണ്ട്, ഇരുപത്തി + യ + ഏഴ്.
        let script: [Int: [String]] = [1: ["യൊന്ന്", "ഒന്ന്"], 5: ["യഞ്ച്", "അഞ്ച്"], 6: ["യാറ്", "ആറ്"], 7: ["യേഴ്", "ഏഴ്"], 8: ["യെട്ട്", "എട്ട്"], 9: ["യൊൻപത്", "യൊമ്പത്", "ഒൻപത്"]]
        for (t, whole, stems) in tens {
            whole.forEach { w[$0] = t }
            for s in stems {
                if w[s] == nil { w[s] = t }                         // irupathi anchu, said as two words
                for n in 1...9 { for u in units[n].dropFirst() + (script[n] ?? []) { w[s + u] = t + n } }
                if s.hasSuffix("ത്ത") { w[s + "ഞ്ച്"] = t + 5; w[String(s) + "ാറ്"] = t + 6 }
            }
            let bare = whole.last!                                  // മുപ്പത്തഞ്ച് for every tens word ending in ത്
            if bare.hasSuffix("ത്") { w[String(bare.dropLast(0)) + "തഞ്ച്"] = t + 5; w[bare + "താറ്"] = t + 6 }
        }
        return w.reduce(into: [:]) { $0[$1.key.precomposedStringWithCanonicalMapping] = $1.value }
    }()

    private static let operators: [String: String] = {
        var o: [String: String] = [:]
        for (name, l) in ["plus": ["plus", "add", "+", "koottu", "koottuka", "kootti", "കൂട്ടുക", "കൂട്ട്", "കൂട്ടി", "പ്ലസ്"],
                          "minus": ["minus", "subtract", "-", "−", "kuraykku", "kurakku", "kuraykkuka", "കുറയ്ക്കുക", "കുറയ്ക്ക്", "മൈനസ്"],
                          "multiply": ["multiply", "times", "into", "x", "×", "*", "gunikku", "gunikkuka", "gunam", "ഗുണിക്കുക", "ഗുണിക്ക്", "ഗുണം", "ഇന്റു", "ഇൻ്റു"],
                          "divide": ["divide", "divided", "÷", "/", "harikku", "harikkuka", "ഹരിക്കുക", "ഹരിക്ക്", "ഹരണം"],
                          "equal": ["equal", "equals", "=", "samam", "സമം", "ഈക്വൽ"]] {
            l.forEach { o[$0.precomposedStringWithCanonicalMapping] = name }
        }
        return o
    }()
    private static let from: Set<String> = ["ninnu", "ninn", "നിന്ന്", "നിന്നു"]
    private static let filler: Set<String> = Set(["calculator", "calculatoril", "calculatorilu", "കാൽക്കുലേറ്റർ", "കാൽക്കുലേറ്ററിൽ", "il", "ഇൽ", "by",
        "ethra", "ethraya", "ethrayaanu", "ethrayanu", "എത്ര", "എത്രയാണ്", "aanu", "ആണ്", "kanakku", "കണക്ക്", "nokku", "നോക്ക്", "thurannu", "തുറന്ന്"]
        .map(\.precomposedStringWithCanonicalMapping)).union(Phrase.filler).union(Phrase.clickVerbs)

    enum Token: Equatable { case number(String, word: Int?), op(String), from }

    /// nil when the words contain anything that is not a number, an operator or known filler.
    static func tokens(_ phrase: String) -> [Token]? {
        var text = phrase.lowercased().precomposedStringWithCanonicalMapping
        // "15+20" and "5-3" are one word to the speech model; split the signs from the digits.
        text = text.replacingOccurrences(of: #"(?<=\d)\s*([+\-−×x*/÷=])\s*(?=\d|$)"#, with: " $1 ", options: .regularExpression)
        text = text.replacingOccurrences(of: #"(?<=\d),(?=\d{2,3}\b)"#, with: "", options: .regularExpression)
        var out: [Token] = []
        for raw in text.split(whereSeparator: \.isWhitespace) {
            let w = operators[String(raw)] != nil ? String(raw) : raw.trimmingCharacters(in: CharacterSet(charactersIn: ".,?!"))
            if w.isEmpty { continue }
            if let o = operators[w] { out.append(.op(o)); continue }
            if from.contains(w) { out.append(.from); continue }
            if filler.contains(w) { continue }
            guard let n = number(w) else { return nil }
            // "irupathi anchu", "twenty five": tens then a unit is one number.
            if case .number(_, let p?)? = out.last, let u = n.word, p % 10 == 0, p > 0, u > 0, u < (p % 100 == 0 ? 100 : 10), p <= 100 {
                out[out.count - 1] = .number(String(p + u), word: p + u)
            } else if case .number(_, let p?)? = out.last, let u = n.word, u == 100, (1...9).contains(p) {
                out[out.count - 1] = .number(String(p * 100), word: p * 100)
            } else { out.append(.number(n.text, word: n.word)) }
        }
        return out
    }

    private static func number(_ w: String) -> (text: String, word: Int?)? {
        var forms = [w]
        // Case endings: anchum, 5um, pathil. Compared by code point, because a Malayalam vowel sign is not a character of its own.
        for end in ["um", "il"] where w.hasSuffix(end) { let s = String(w.dropLast(2)); forms += [s, s + "u"] }
        for end in ["\u{0D41}\u{0D02}", "\u{0D3F}\u{0D7D}"] {
            if let r = w.range(of: end, options: [.literal, .backwards, .anchored]) {
                forms += [String(w[..<r.lowerBound]) + "\u{0D4D}", String(w[..<r.lowerBound])]
            }
        }
        for c in forms {
            if c.range(of: #"^[0-9]{1,12}(\.[0-9]{1,8})?$"#, options: .regularExpression) != nil { return (c, nil) }
            if let n = words[c] { return (String(n), n) }
        }
        return nil
    }

    /// "15", "anju": just a number.
    static func single(_ phrase: String) -> String? {
        guard let t = tokens(phrase), t.count == 1, case .number(let n, _) = t[0] else { return nil }
        return n
    }

    /// A sum with a few badly heard words around it: "Calculator aisle 15 +20 GU".
    static func looseSum(_ phrase: String) -> [String]? {
        guard !Sites.isMentioned(in: phrase) else { return nil }
        let w = phrase.split(whereSeparator: \.isWhitespace).map(String.init)
        guard w.count > 1, w.count <= 20 else { return nil }
        for size in stride(from: w.count - 1, through: max(1, w.count - 4), by: -1) {
            for i in 0...(w.count - size) {
                guard let s = sum(w[i..<i + size].joined(separator: " ")) else { continue }
                // A number outside the sum means the sum was not understood completely.
                let outside = w[..<i] + w[(i + size)...]
                let clean = outside.allSatisfy { x in !x.contains(where: \.isNumber) && tokens(x)?.isEmpty != false }
                if clean { return s }
            }
        }
        return nil
    }

    /// "5 plus 6", "anchum aarum koottu", "10 il ninnu 3 kuraykku" become 5 plus 6 equal. nil if it is not a complete sum.
    static func sum(_ phrase: String) -> [String]? {
        guard var t = tokens(phrase) else { return nil }
        let hasFrom = t.contains(.from)
        t.removeAll { $0 == .from }
        if t.last == .op("equal") { t.removeLast() }
        if t.count == 3, case .number = t[0], case .number = t[1], case .op(let o) = t[2], o != "equal" {
            // The verb comes last in Malayalam. For minus and divide the order is only certain with "ninnu".
            guard o == "plus" || o == "multiply" || (o == "minus" && hasFrom) else { return nil }
            t.swapAt(1, 2)
        }
        guard t.count >= 3, t.count % 2 == 1, t.count <= 13 else { return nil }
        var out: [String] = []
        for (i, x) in t.enumerated() {
            switch x {
            case .number(let n, _) where i % 2 == 0: out.append(n)
            case .op(let o) where i % 2 == 1 && o != "equal": out.append(o)
            default: return nil
            }
        }
        return out + ["equal"]
    }
}
