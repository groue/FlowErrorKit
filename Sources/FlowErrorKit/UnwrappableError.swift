/// An error type that has one or several underlying errors.
///
/// Conform to this protocol so that FlowErrorKit can present meaningful
/// error messages to the application user from an underlying error,
/// such as a `URLError` or a `CocoaError`.
///
/// Conforming to `UnwrappableError` is not enough when the error
/// represents a user cancellation whenever its underlying error does.
/// In this case, it is necessary to register a custom ``FlowErrorHandler``,
/// regardless of the `UnwrappableError` conformance. For example:
///
/// ```swift
/// import FlowErrorKit
///
/// // An error type that represents user cancellation when its
/// // underlying error does:
/// enum APIError: Error {
///     case transport(any Error)
///     case server(statusCode: Int)
/// }
///
/// // UnwrappableError conformance helps FlowErrorKit find meaningful
/// // errors in APIError and other UnwrappableError types that wrap it.
/// extension APIError: UnwrappableError {
///     func unwrapUnderlyingError<T>(ofType: T.Type) -> T? {
///         switch self {
///         case .transport(let underlyingError):
///             unwrapError(underlyingError, as: T.self)
///         case .server:
///             nil
///         }
///     }
/// }
///
/// // A custom handler makes sure cancellation errors are not presented
/// // to the application user.
/// struct APIErrorHandler: FlowErrorHandler {
///     func handle(_ flowError: FlowError) -> FlowErrorHandling {
///         guard let error = flowError.error as? APIError else {
///             return .pass(flowError)
///         }
///
///         switch error {
///         case .transport(let underlyingError):
///             // Pass the underlying error down the chain, so that error
///             // handlers down the chain can avoid presenting cancellation
///             // errors to the application user.
///             return .pass(flowError.withError(underlyingError))
///         case .server:
///             return .pass(flowError)
///         }
///     }
/// }
/// ```
public protocol UnwrappableError: Error {
    /// Returns an underlying error of type `T`, if it exists.
    ///
    /// In the implementation of this method, make sure to call the
    /// ``unwrapError(_:as:)`` function with underlying errors, as in the
    /// example below:
    ///
    /// ```swift
    /// struct MyError: Error {
    ///     var underlyingErrors: [any Error]
    /// }
    ///
    /// extension MyError: UnwrappableError {
    ///     func unwrapUnderlyingError<T>(ofType: T.Type) -> T? {
    ///         for underlyingError in underlyingErrors {
    ///             if let error = unwrapError(underlyingError, as: T.self) {
    ///                 return error
    ///             }
    ///         }
    ///         return nil
    ///     }
    /// }
    /// ```
    func unwrapUnderlyingError<T>(ofType: T.Type) -> T?
}

/// Returns an error of type `T`, if `error` is of type `T` or if it
/// contains an underlying error of type `T`.
///
/// Call this function in the implementation of a ``FlowErrorHandler``
/// type, when you want to find something useful to present to the
/// application user. Do not interpret the result as a cancellation,
/// unless the original `error` is known to represent a cancellation.
public func unwrapError<T>(_ error: any Error, as: T.Type) -> T? {
    if let result = error as? T {
        return result
    } else if let unwrappableError = error as? UnwrappableError {
        return unwrappableError.unwrapUnderlyingError(ofType: T.self)
    } else {
        return nil
    }
}
