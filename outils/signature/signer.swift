// Signature des versions de Portulan (2026-12-06, décision du 2026-11-30).
//
// La clé privée est créée dans la Secure Enclave du Mac et n'en sort jamais (CryptoKit, SecureEnclave.P256.Signing).
// Le fichier de la clé ne contient qu'une forme chiffrée, utilisable seulement par la Secure Enclave de ce Mac : copié
// ailleurs, il ne sert à rien. Clé principale sur le MacBook (clé du Mac mini retirée le
// 2026-12-19, Mac mini effacé); la clé publique est inscrite dans source/Portulan/Machines/Script.md (CLES_SIGNATURE).
//
// Usage, dans le dossier outils :
//   swift signature/signer.swift creer-cle          crée la clé de ce Mac et affiche sa clé publique
//   swift signature/signer.swift cle-publique       affiche la clé publique de ce Mac
//   swift signature/signer.swift signer FICHIER     affiche la signature du fichier (base64), vérifiée avant
// Format : clé publique en DER (SubjectPublicKeyInfo), signature ECDSA P-256 sur SHA-256, r et s bout à bout (64 octets),
// le format que Node vérifie avec dsaEncoding « ieee-p1363 ».
// Exige les outils de développement d'Apple (xcode-select --install) et un Mac avec Secure Enclave.
import CryptoKit
import Foundation

let fichierCle = (("~/Library/Application Support/Portulan/cle-signature.bin") as NSString).expandingTildeInPath

func arreter(_ message: String) -> Never {
    FileHandle.standardError.write((message + "\n").data(using: .utf8)!)
    exit(1)
}

func lireCle() throws -> SecureEnclave.P256.Signing.PrivateKey {
    guard FileManager.default.fileExists(atPath: fichierCle) else {
        arreter("Aucune clé sur ce Mac (\(fichierCle)). La créer : swift signature/signer.swift creer-cle")
    }
    return try SecureEnclave.P256.Signing.PrivateKey(dataRepresentation: Data(contentsOf: URL(fileURLWithPath: fichierCle)))
}

let arguments = CommandLine.arguments
guard arguments.count >= 2 else { arreter("Commandes : creer-cle, cle-publique, signer FICHIER.") }
do {
    switch arguments[1] {
    case "creer-cle":
        guard SecureEnclave.isAvailable else { arreter("Ce Mac n'a pas de Secure Enclave.") }
        if FileManager.default.fileExists(atPath: fichierCle) {
            arreter("Une clé existe déjà sur ce Mac (\(fichierCle)). Rien n'a été changé.")
        }
        let cle = try SecureEnclave.P256.Signing.PrivateKey()
        try FileManager.default.createDirectory(atPath: (fichierCle as NSString).deletingLastPathComponent,
                                                withIntermediateDirectories: true)
        guard FileManager.default.createFile(atPath: fichierCle, contents: cle.dataRepresentation,
                                             attributes: [.posixPermissions: 0o600]) else {
            arreter("Impossible d'écrire \(fichierCle).")
        }
        print(cle.publicKey.derRepresentation.base64EncodedString())
    case "cle-publique":
        print(try lireCle().publicKey.derRepresentation.base64EncodedString())
    case "signer":
        guard arguments.count == 3 else { arreter("Usage : swift signature/signer.swift signer FICHIER") }
        let cle = try lireCle()
        let donnees = try Data(contentsOf: URL(fileURLWithPath: arguments[2]))
        let signature = try cle.signature(for: donnees)
        guard cle.publicKey.isValidSignature(signature, for: donnees) else { arreter("Signature invalide.") }
        print(signature.rawRepresentation.base64EncodedString())
    default:
        arreter("Commande inconnue : \(arguments[1]). Commandes : creer-cle, cle-publique, signer FICHIER.")
    }
} catch {
    arreter("Échec : \(error)")
}
