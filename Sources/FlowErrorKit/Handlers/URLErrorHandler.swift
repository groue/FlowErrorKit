import Foundation

/// Handles `URLError`.
struct URLErrorHandler: FlowErrorHandler {
    func handle(_ flowError: FlowError) -> FlowErrorHandling {
        // This handler is near the end of the default chain of handlers.
        // Search in underlying errors because we won't have many more
        // opportunities to show something useful to the application user.
        guard let error = unwrapError(flowError.error, as: URLError.self) else {
            return .pass(flowError)
        }
        
        switch error.code {
        case .cancelled:
            if flowError.error is URLError {
                return .cancel
            } else {
                // Maybe the original error does not represent cancellation.
                // When in doubt, do not cancel and pass the error down the chain.
                return .pass(flowError)
            }
            
        case .timedOut:
            // "The request timed out."
            // To reproduce: turn Network Link Conditioner on with 100% packet loss
            // This error has a nice localized error message: show it.
            return .present(ErrorPresentation(
                flowError: flowError,
                title: error.localizedDescription,
                systemImage: "wifi.exclamationmark"))
            
        case .notConnectedToInternet:
            // "The Internet connection appears to be offline."
            // To reproduce: turn Airplane Mode on
            // This error has a nice localized error message: show it.
            return .present(ErrorPresentation(
                flowError: flowError,
                title: error.localizedDescription,
                systemImage: "wifi.exclamationmark"))
            
        case .networkConnectionLost:
            // "The network connection was lost."
            // This error has a nice localized error message: show it.
            return .present(ErrorPresentation(
                flowError: flowError,
                title: error.localizedDescription,
                systemImage: "wifi.exclamationmark"))
            
        case .cannotConnectToHost:
            // "Could not connect to the server."
            // To reproduce: turn the server off
            // This error has a nice localized error message: show it.
            return .present(ErrorPresentation(
                flowError: flowError,
                title: error.localizedDescription,
                systemImage: "wifi.exclamationmark"))
            
        case .cannotFindHost:
            // "A server with the specified hostname could not be found."
            // Too helpful for debugging to hide.
            return .present(ErrorPresentation(
                flowError: flowError,
                title: error.localizedDescription,
                message: error.failingURL?.host,
                systemImage: "wifi.exclamationmark"))
            
        case .internationalRoamingOff:
            // Too helpful to hide.
            return .present(ErrorPresentation(
                flowError: flowError,
                title: error.localizedDescription,
                systemImage: "wifi.exclamationmark"))
            
        case .appTransportSecurityRequiresSecureConnection,
                .secureConnectionFailed,
                .serverCertificateHasBadDate,
                .serverCertificateUntrusted,
                .serverCertificateHasUnknownRoot,
                .serverCertificateNotYetValid,
                .clientCertificateRejected,
                .clientCertificateRequired,
                .cannotLoadFromNetwork:
            // TLS and App Transport Security errors (see <NSURLError.h>),
            // and cannotLoadFromNetwork: too helpful for debugging to hide.
            return .present(ErrorPresentation(
                flowError: flowError,
                title: error.localizedDescription,
                message: error.failingURL?.host,
                systemImage: "exclamationmark.shield"))
            
        default:
            if flowError.error is URLError {
                // Most URLErrors have an English or technical message that
                // is not suitable for user display.
                return .present(ErrorPresentation(flowError: flowError))
            } else {
                // Maybe the original error is better handled down the chain.
                return .pass(flowError)
            }
        }
    }
}
