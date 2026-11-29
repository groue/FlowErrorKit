#if canImport(AuthenticationServices)
import AuthenticationServices

struct ASAuthorizationErrorHandler: FlowErrorHandler {
    func handle(_ flowError: FlowError) -> FlowErrorHandling {
        guard let error = flowError.error as? ASAuthorizationError else {
            return .pass(flowError)
        }

        switch error.code {
        case .canceled:
            return .cancel

        default:
            return .pass(flowError)
        }
    }
}
#endif

#if canImport(AuthenticationServices) && !os(tvOS)
struct ASWebAuthenticationSessionErrorHandler: FlowErrorHandler {
    func handle(_ flowError: FlowError) -> FlowErrorHandling {
        guard let error = flowError.error as? ASWebAuthenticationSessionError else {
            return .pass(flowError)
        }

        switch error.code {
        case .canceledLogin:
            return .cancel

        default:
            return .pass(flowError)
        }
    }
}
#endif
