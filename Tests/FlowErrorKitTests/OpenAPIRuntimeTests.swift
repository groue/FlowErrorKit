#if OpenAPIRuntime
@testable import FlowErrorKit
import Foundation
import OpenAPIRuntime
import Testing

@MainActor @Suite
struct OpenAPIRuntimeTests {
    struct TestError: Error { }
    
    private func makeClientError(underlyingError: any Error) -> ClientError {
        ClientError(
            operationID: "test",
            operationInput: "input",
            causeDescription: "Transport threw an error.",
            underlyingError: underlyingError)
    }
    
    private func handle(_ error: any Error) -> FlowErrorHandling {
        FlowErrorHandlerChain.default.handle(FlowError(error: error))
    }
    
    @Test
    func client_error_wrapping_cancellation_is_cancelled() {
        let handling = handle(makeClientError(underlyingError: URLError(.cancelled)))
        guard case .cancel = handling else {
            Issue.record("Expected .cancel")
            return
        }
    }
    
    @Test
    func client_error_wrapping_url_error_is_presented_as_url_error() {
        let urlError = URLError(.notConnectedToInternet)
        let handling = handle(makeClientError(underlyingError: urlError))
        guard case let .present(presentation) = handling else {
            Issue.record("Expected .present")
            return
        }
        #expect(presentation.title == .verbatim(urlError.localizedDescription))
    }
    
    @Test
    func client_error_is_unwrappable() {
        let error = makeClientError(underlyingError: URLError(.timedOut))
        #expect(unwrapError(error, as: URLError.self) != nil)
    }
}
#endif
