#if canImport(PassKit)
import PassKit

struct SecureElementPassErrorHandler: FlowErrorHandler {
    func handle(_ flowError: FlowError) -> FlowErrorHandling {
        guard let error = flowError.error as? PKAddSecureElementPassError else {
            return .pass(flowError)
        }

        switch error.code {
        case .userCanceledError:
            return .cancel

        default:
            return .pass(flowError)
        }
    }
}
#endif
