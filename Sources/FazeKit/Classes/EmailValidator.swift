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
    /// The check ignores leading and trailing whitespace and the case of the domain.
    /// A suggestion keeps the local part as typed and has the corrected domain in lowercase.
    public static func checkDomain(_ emailAddress: String) -> DomainCheck {
        let address = emailAddress.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let atIndex = address.lastIndex(of: "@") else { return .valid }
        let localPart = address[..<atIndex]
        let domain = address[address.index(after: atIndex)...].lowercased()
        
        var corrected = self.correctedTLD(domain)
        if let entry = self.knownDomainErrors.first(where: { $0.0 == corrected }) {
            guard let suggestedDomain = entry.1 else { return .blocked }
            corrected = suggestedDomain
        }
        return corrected == domain ? .valid : .typo(suggestion: localPart + "@" + corrected)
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
