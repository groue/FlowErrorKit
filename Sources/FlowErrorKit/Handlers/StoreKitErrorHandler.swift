#if canImport(StoreKit)
import StoreKit

struct StoreKitErrorHandler: FlowErrorHandler {
    func handle(_ flowError: FlowError) -> FlowErrorHandling {
        guard let error = flowError.error as? StoreKitError else {
            return .pass(flowError)
        }
        
        switch error {
        case .userCancelled:
            return .cancel
            
        default:
            // Don't pass underlying errors (the networkError and
            // systemError cases) down the chain, so that they are not
            // mistaken for cancellation errors, which are not presented
            // to the user.
            return .pass(flowError)
        }
    }
}

struct SKErrorHandler: FlowErrorHandler {
    func handle(_ flowError: FlowError) -> FlowErrorHandling {
        guard let error = flowError.error as? SKError else {
            return .pass(flowError)
        }

        switch error.code {
        case .paymentCancelled:
            return .cancel

        default:
            return .pass(flowError)
        }
    }
}

#endif
