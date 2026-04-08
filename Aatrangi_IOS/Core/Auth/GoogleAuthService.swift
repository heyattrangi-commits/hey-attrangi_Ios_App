import Foundation
import UIKit

#if canImport(GoogleSignIn)
import GoogleSignIn
#endif

enum GoogleAuthError: LocalizedError {
    case sdkMissing
    case idTokenMissing
    case presentingControllerMissing
    case missingClientID

    var errorDescription: String? {
        switch self {
        case .sdkMissing:
            return "Google Sign-In SDK is not configured in this target."
        case .idTokenMissing:
            return "Failed to fetch Google ID token."
        case .presentingControllerMissing:
            return "Unable to find a view controller to present Google Sign-In."
        case .missingClientID:
            return "Google client ID is missing. Add GoogleService-Info.plist to the app target."
        }
    }
}

final class GoogleAuthService {
    static let shared = GoogleAuthService()
    private init() {}
    
    // Web client ID used by backend token verification.
    private let webClientID = "132642896276-qceu7dn7hstcj4ghcl9meg3mlajoolto.apps.googleusercontent.com"

    func signIn(completion: @escaping (Result<String, Error>) -> Void) {
        #if canImport(GoogleSignIn)
        guard let rootVC = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .flatMap({ $0.windows })
            .first(where: { $0.isKeyWindow })?.rootViewController else {
            completion(.failure(GoogleAuthError.presentingControllerMissing))
            return
        }
        
        let iosClientID = Bundle.main.object(forInfoDictionaryKey: "CLIENT_ID") as? String
            ?? loadClientIDFromGoogleServiceInfoPlist()
        guard let iosClientID, !iosClientID.isEmpty else {
            completion(.failure(GoogleAuthError.missingClientID))
            return
        }
        
        GIDSignIn.sharedInstance.configuration = GIDConfiguration(
            clientID: iosClientID,
            serverClientID: webClientID
        )

        GIDSignIn.sharedInstance.signIn(withPresenting: rootVC) { result, error in
            if let error {
                completion(.failure(error))
                return
            }

            guard let token = result?.user.idToken?.tokenString else {
                completion(.failure(GoogleAuthError.idTokenMissing))
                return
            }

            completion(.success(token))
        }
        #else
        completion(.failure(GoogleAuthError.sdkMissing))
        #endif
    }
    
    private func loadClientIDFromGoogleServiceInfoPlist() -> String? {
        guard let path = Bundle.main.path(forResource: "GoogleService-Info", ofType: "plist"),
              let dict = NSDictionary(contentsOfFile: path) as? [String: Any]
        else {
            return nil
        }
        return dict["CLIENT_ID"] as? String
    }
}

