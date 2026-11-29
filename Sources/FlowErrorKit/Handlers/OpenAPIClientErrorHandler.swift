#if OpenAPIRuntime
import OpenAPIRuntime

struct OpenAPIClientErrorHandler: FlowErrorHandler {
    func handle(_ flowError: FlowError) -> FlowErrorHandling {
        guard let error = flowError.error as? ClientError else {
            return .pass(flowError)
        }
        
        // Pass the underlying error, so that cancellation errors are not
        // presented to the user.
        return .pass(flowError.withError(error.underlyingError))
    }
}

// Allow error handlers to find something useful to present to the app user
// from application-defined `UnwrappableError` types.
extension ClientError: UnwrappableError {
    public func unwrapUnderlyingError<T>(ofType: T.Type) -> T? {
        unwrapError(underlyingError, as: T.self)
    }
}
#endif
