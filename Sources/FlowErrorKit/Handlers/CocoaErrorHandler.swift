import Foundation

/// Handles `CocoaError`.
struct CocoaErrorHandler: FlowErrorHandler {
    func handle(_ flowError: FlowError) -> FlowErrorHandling {
        // This handler is near the end of the default chain of handlers.
        // Search in underlying errors because we won't have many more
        // opportunities to show something useful to the application user.
        guard let error = unwrapError(flowError.error, as: CocoaError.self) else {
            return .pass(flowError)
        }
        
        switch error.code {
        case .userCancelled:
            if flowError.error is CocoaError {
                // <https://developer.apple.com/documentation/foundation/nsusercancellederror-swift.var>
                // > This code is for errors that do not require a dialog
                // > displayed and might be candidates for special-casing.
                //
                // Don't present the error.
                return .cancel
            } else {
                // Maybe the original error does not represent cancellation.
                // When in doubt, do not cancel and pass the error down the chain.
                return .pass(flowError)
            }
            
        case CocoaError.Code(rawValue: 3010):
            // "remote notifications are not supported in the simulator"
            // The localized message must be shown so that the developer
            // understands what's wrong.
            return .present(ErrorPresentation(
                flowError: flowError.droppingRetryAction(),
                title: error.localizedDescription))
            
        case .fileWriteOutOfSpace,
                .fileWriteVolumeReadOnly,
                .ubiquitousFileNotUploadedDueToQuota,
                .ubiquitousFileUbiquityServerNotAvailable:
            // These errors have a localized message that is meaningful to
            // the user, whatever the failed operation, such as "The file
            // couldn’t be saved because there isn’t enough space."
            //
            // Build the message from the error code only: the message of
            // the error itself may contain file and folder names, which
            // should not be shown to the user.
            return .present(ErrorPresentation(
                flowError: flowError,
                title: CocoaError(error.code).localizedDescription))
            
        default:
            if flowError.error is CocoaError {
                // Present a generic redacted error, because most
                // CocoaErrors have an English or technical message that is
                // not suitable for user display.
                return .present(ErrorPresentation(flowError: flowError))
            } else {
                // Maybe the original error is better handled down the chain.
                return .pass(flowError)
            }
        }
    }
}
