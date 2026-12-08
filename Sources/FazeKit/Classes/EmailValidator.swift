//
//  EmailValidator.swift
//  FazeKit
//

import Foundation

/// Checks email addresses for format errors and for common domain typos.
public enum EmailValidator {
    /// The result of a domain check.
    public enum DomainCheck: Equatable {
        /// The domain is not a known typo or a blocked domain.
        case valid
        /// The domain looks like a typo. `suggestion` is the full address with the corrected domain.
        case typo(suggestion: String)
        /// The domain is a placeholder or a service that does not deliver email, for example `example.com`.
        case blocked
    }
    
    /// Returns true when the address has a valid format.
    ///
    /// Leading and trailing whitespace is ignored. Trim the address before you store it.
    ///
    /// - parameter strict: When true, uses a strict ASCII pattern: no dot at the start or end of the
    ///   local part, no double dots, and no hyphen at the start or end of a domain label.
    ///   When false, accepts any characters except whitespace and a second "@", which allows
    ///   international addresses.
    public static func isValid(_ emailAddress: String, strict: Bool = true) -> Bool {
        let address = emailAddress.trimmingCharacters(in: .whitespacesAndNewlines)
        let regex = strict ? self.strictRegex : self.laxRegex
        let range = NSRange(address.startIndex..., in: address)
        return regex.firstMatch(in: address, options: [], range: range) != nil
    }
    
    // Discussion http://blog.logichigh.com/2010/09/02/validating-an-e-mail-address/
    // The TLD has no upper length: `.photography` and `.international` are real.
    private static let strictRegex = try! NSRegularExpression(pattern:
        "^[A-Za-z0-9_%+'-]+(\\.[A-Za-z0-9_%+'-]+)*" +
        "@([A-Za-z0-9]([A-Za-z0-9-]*[A-Za-z0-9])?\\.)+[A-Za-z]{2,}$")
    
    private static let laxRegex = try! NSRegularExpression(pattern: "^[^@\\s]+@[^@\\s]+\\.\\p{L}{2,}$")
    
    /// Checks the domain of an address for common typos, for example `foo@gmial.com`, and for blocked domains.
    ///
    /// The check uses a list of known typos, then looks for a popular domain that is one edit away
    /// (one letter added, removed, changed, or two letters swapped). Some real domains are one edit
    /// away from a popular domain, so show a typo as a "Did you mean" prompt and do not block the address.
    ///
    /// The check ignores leading and trailing whitespace and the case of the domain.
    /// A suggestion keeps the local part as typed and has the corrected domain in lowercase.
    ///
    /// - parameter allowedDomains: Extra domains that are never reported as typos, in lowercase.
    public static func checkDomain(_ emailAddress: String, allowedDomains: Set<String> = []) -> DomainCheck {
        let address = emailAddress.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let atIndex = address.lastIndex(of: "@") else { return .valid }
        let localPart = address[..<atIndex]
        let domain = address[address.index(after: atIndex)...].lowercased()
        guard !allowedDomains.contains(domain) else { return .valid }
        
        var corrected = self.correctedTLD(domain)
        if let entry = self.knownDomainErrors.first(where: { $0.0 == corrected }) {
            guard let suggestedDomain = entry.1 else { return .blocked }
            corrected = suggestedDomain
        } else if !self.knownGoodDomains.contains(corrected) && !allowedDomains.contains(corrected),
                  let popular = self.popularDomains.first(where: { self.editDistance(corrected, $0) == 1 }) {
            corrected = popular
        }
        return corrected == domain ? .valid : .typo(suggestion: localPart + "@" + corrected)
    }
    
    /// Popular domains for the edit-distance check. Short domains such as `me.com` and `aol.com`
    /// are not here, because many real domains are one edit away from them.
    private static let popularDomains = [
        "gmail.com",
        "yahoo.com",
        "hotmail.com",
        "outlook.com",
        "icloud.com",
        "googlemail.com",
        "protonmail.com",
        "hotmail.co.uk",
        "yahoo.co.uk",
        "yahoo.com.au",
    ]
    
    /// Real domains that are one edit away from a popular domain.
    private static let knownGoodDomains: Set<String> = [
        "mail.com",
        "email.com",
        "ymail.com",
        "cloud.com",
        "wahoo.com",
        "yahoo.com.ar",
    ]
    
    /// The optimal string alignment distance: the number of insertions, deletions,
    /// substitutions and swaps of adjacent characters to change `a` into `b`.
    private static func editDistance(_ a: String, _ b: String) -> Int {
        let a = Array(a), b = Array(b)
        if a.isEmpty { return b.count }
        if b.isEmpty { return a.count }
        var d = Array(repeating: Array(repeating: 0, count: b.count + 1), count: a.count + 1)
        for i in 0...a.count { d[i][0] = i }
        for j in 0...b.count { d[0][j] = j }
        for i in 1...a.count {
            for j in 1...b.count {
                let cost = a[i - 1] == b[j - 1] ? 0 : 1
                d[i][j] = min(d[i - 1][j] + 1, d[i][j - 1] + 1, d[i - 1][j - 1] + cost)
                if i > 1 && j > 1 && a[i - 1] == b[j - 2] && a[i - 2] == b[j - 1] {
                    d[i][j] = min(d[i][j], d[i - 2][j - 2] + 1)
                }
            }
        }
        return d[a.count][b.count]
    }
    
    /// Corrects `.coom` labels and a doubled `.com.com` at the end of a domain.
    private static func correctedTLD(_ domain: String) -> String {
        var labels = domain.split(separator: ".", omittingEmptySubsequences: false).map { $0 == "coom" ? "com" : String($0) }
        while labels.count > 2 && labels[labels.count - 1] == "com" && labels[labels.count - 2] == "com" {
            labels.removeLast()
        }
        return labels.joined(separator: ".")
    }
    
    /// Known typo domains and their corrections. A nil correction means the domain is blocked.
    private static let knownDomainErrors: [(String, String?)] = [
        ("ail.com", "aol.com"),
            ("895gmail.com", "gmail.com"), // regex would be better here
            ("gmail01.com", "gmail.com"),  // regex would be better here
        ("gamail.com", "gmail.com"),
        ("gamali.com", "gmail.com"),
        ("gamil.co", "gmail.com"),
        ("gamil.com", "gmail.com"),
        ("gimail.com", "gmail.com"),
        ("giml.com", "gmail.com"),
        ("gmaail.com", "gmail.com"),
        ("gmai.com", "gmail.com"),
        ("gmaiil.com", "gmail.com"),
        ("gmaik.com", "gmail.com"),
        ("gmail.cm", "gmail.com"),
        ("gmail.co", "gmail.com"),
        ("gmail.co.id", "gmail.com"),
        ("gmail.co.uk", "gmail.com"),
        ("gmail.com.au", "gmail.com"),
        ("gmail.com.br", "gmail.com"),
        ("gmail.con", "gmail.com"),
        ("gmail.de", "gmail.com"),
        ("gmail.fr", "gmail.com"),
        ("gmailc.com", "gmail.com"),
        ("gmaill.com", "gmail.com"),
        ("gmain.com", "gmail.com"),
        ("gmaio.com", "gmail.com"),
        ("gmakl.com", "gmail.com"),
        ("gmal.com", "gmail.com"),
        ("gmali.com", "gmail.com"),
        ("gmaol.com", "gmail.com"),
        ("gmaul.com", "gmail.com"),
        ("gmeil.com", "gmail.com"),
        ("gmial.com", "gmail.com"),
        ("gmil.co", "gmail.com"),
        ("gmil.com", "gmail.com"),
        ("gmil.com.br", "gmail.com"),
        ("gmila.com", "gmail.com"),
        ("gmile.com", "gmail.com"),
        ("gmill.com", "gmail.com"),
        ("gmll.com", "gmail.com"),
        ("gmmail.com", "gmail.com"),
        ("gnail.com", "gmail.com"),
        ("ynail.com", "gmail.com"),
        ("gotmail.com", "hotmail.com"),
        ("hitmail.com", "hotmail.com"),
        ("hhotmail.com", "hotmail.com"),
        ("hotail.com", "hotmail.com"),
        ("homail.com", "hotmail.com"),
        ("hormail.com", "hotmail.com"),
        ("hotamil.com", "hotmail.com"),
        ("hotmaail.com", "hotmail.com"),
        ("hotmai.com", "hotmail.com"),
        ("hotmaik.com", "hotmail.com"),
        ("hotmail.co", "hotmail.com"),
        ("hotmail.con", "hotmail.com"),
        ("hotmaill.com", "hotmail.com"),
        ("hotmal.com", "hotmail.com"),
        ("hotmaiil.com", "hotmail.com"),
        ("hotmeil.com", "hotmail.com"),
        ("hotmil.com", "hotmail.com"),
        ("hotmmail.com", "hotmail.com"),
        ("hotmqil.com", "hotmail.com"),
        ("hotmsil.com", "hotmail.com"),
        ("hotnail.com", "hotmail.com"),
        ("hoymail.com", "hotmail.com"),
        ("hptmail.com", "hotmail.com"),
        ("htmail.com", "hotmail.com"),
        ("otmail.com", "hotmail.com"),
        ("icloid.com", "icloud.com"),
        ("icloud.de", "icloud.com"),
        ("in.com", nil),
        ("jotmail.com", "hotmail.com"),
        ("nomail.com", nil),
        ("ovi.com", nil),
        ("outloo.com", "outlook.com"),
        ("outlok.com", "outlook.com"),
        ("outllok.com", "outlook.com"),
        ("ayhoo.com", "yahoo.com"),
        ("tahoo.com", "yahoo.com"),
        ("yaahoo.com", "yahoo.com"),
        ("yaboo.com", "yahoo.com"),
        ("yahho.com", "yahoo.com"),
        ("yaho.com", "yahoo.com"),
        ("yahoo.co", "yahoo.com"),
        ("yahoo.con", "yahoo.com"),
        ("yahooo.com", "yahoo.com"),
        ("yajoo.com", "yahoo.com"),
        ("yanoo.com", "yahoo.com"),
        ("yaoo.com", "yahoo.com"),
        ("yhaoo.com", "yahoo.com"),
        ("yhoo.com", "yahoo.com"),
        ("yshoo.com", "yahoo.com"),
        ("hggg.com", nil),
        ("test.com", nil),
        ("example.com", nil),
    ]
}
