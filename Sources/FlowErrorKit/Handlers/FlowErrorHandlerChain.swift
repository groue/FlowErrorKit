import Foundation

/// A chain of flow error handlers.
///
/// A chain is itself a flow error handler, which lets you register
/// several handlers at once:
///
/// ```swift
/// ContentView()
///     .handleError(with: FlowErrorHandlerChain([
///         MyErrorHandler(),
///         CLErrorHandler(),
///     ]))
/// ```
///
/// To register the same handlers in an app and in its previews, see
/// <doc:FlowErrorHandler#Sharing-Handlers-Between-the-App-and-Its-Previews>.
///
/// The chain of handlers that apply to a view is available in the
/// ``SwiftUICore/EnvironmentValues/errorHandler`` environment value.
public struct FlowErrorHandlerChain: FlowErrorHandler {
    /// All handlers in the chain. The first element in the array is invoked
    /// first by `handle(_:)`.
    private(set) var handlers: [any FlowErrorHandler]
    
    /// Creates a chain of flow error handlers.
    ///
    /// The first element in the `handlers` array is invoked first by
    /// ``handle(_:)``.
    ///
    /// - parameter handlers: The handlers in the chain.
    public init(_ handlers: [any FlowErrorHandler] = []) {
        self.handlers = handlers
    }

    /// Returns a chain extended with flow error handlers.
    ///
    /// The first element in the `handlers` array is invoked first by
    /// ``handle(_:)``, and all of them are invoked before the handlers of
    /// the extended chain.
    ///
    /// - parameter handlers: The handlers to invoke first.
    func prepending(_ handlers: [any FlowErrorHandler]) -> Self {
        FlowErrorHandlerChain(handlers + self.handlers)
    }
    
    /// Returns how the flow error should be handled.
    ///
    /// This method iterates registered handlers until one of them returns
    /// `.present` or `.cancel`, and returns the same result.
    ///
    /// If no registered handler returns `.present` or `.cancel`, the
    /// result is `.pass`.
    public func handle(_ flowError: FlowError) -> FlowErrorHandling {
        var flowError = flowError
        
        for handler in handlers {
            let handling = handler.handle(flowError)
            switch handling {
            case let .pass(newFlowError):
                flowError = newFlowError
            case .present, .cancel:
                return handling
            }
        }
        
        return .pass(flowError)
    }
}

extension FlowErrorHandlerChain {
    /// The default chain handles `CancellationError`, `URLError`, and
    /// other SDK errors. The chain of handlers in the SwiftUI
    /// environment always ends with it.
    static let `default` = FlowErrorHandlerChain(defaultFlowErrorHandlers())
}

private func defaultFlowErrorHandlers() -> [any FlowErrorHandler] {
    var handlers: [any FlowErrorHandler] = []
    
#if OpenAPIRuntime
    handlers.append(OpenAPIClientErrorHandler())
#endif
#if canImport(AuthenticationServices)
    handlers.append(ASAuthorizationErrorHandler())
#endif
#if canImport(AuthenticationServices) && !os(tvOS)
    handlers.append(ASWebAuthenticationSessionErrorHandler())
#endif
#if canImport(AuthenticationServices) && !os(watchOS) && !os(tvOS)
    handlers.append(ASExtensionErrorHandler())
#endif
#if canImport(HealthKit)
    handlers.append(HealthKitErrorHandler())
#endif
#if canImport(PassKit)
    handlers.append(SecureElementPassErrorHandler())
#endif
#if canImport(StoreKit)
    handlers.append(StoreKitErrorHandler())
    handlers.append(SKErrorHandler())
#endif
#if canImport(WebKit)
    handlers.append(WebPageNavigationErrorHandler())
    handlers.append(WebKitErrorDomainHandler())
#endif
    
    handlers.append(contentsOf: [
        URLErrorHandler(),
        CocoaErrorHandler(),
        POSIXErrorHandler(),
        CancellationErrorHandler(),
    ] as [any FlowErrorHandler])
    return handlers
}
