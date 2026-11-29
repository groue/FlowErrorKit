#if canImport(AuthenticationServices) && !os(watchOS) && !os(tvOS)
import AuthenticationServices

struct ASExtensionErrorHandler: FlowErrorHandler {
    func handle(_ flowError: FlowError) -> FlowErrorHandling {
        guard let error = flowError.error as? ASExtensionError else {
            return .pass(flowError)
        }

        switch error.code {
        case .userCanceled:
            return .cancel

        default:
            return .pass(flowError)
        }
    }
}
#endif
