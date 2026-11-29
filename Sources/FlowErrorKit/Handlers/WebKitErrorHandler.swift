#if canImport(WebKit)
import WebKit

/// Handles `WebPage.NavigationError`.
struct WebPageNavigationErrorHandler: FlowErrorHandler {
    func handle(_ flowError: FlowError) -> FlowErrorHandling {
#if os(iOS) || os(macOS) || os(visionOS)
        guard #available(iOS 26, macOS 26, visionOS 26, *),
              let error = flowError.error as? WebPage.NavigationError
        else {
            return .pass(flowError)
        }
        
        switch error {
        case .failedProvisionalNavigation(let underlyingError):
            // Pass the underlying error, so that cancellation errors are
            // not presented to the user.
            return .pass(flowError.withError(underlyingError))
            
        default:
            return .pass(flowError)
        }
#else
        return .pass(flowError)
#endif
    }
}

/// Handles the errors of the "WebKitErrorDomain" domain, that a
/// `WKWebView` or a `WebPage` reports for some navigations.
struct WebKitErrorDomainHandler: FlowErrorHandler {
    func handle(_ flowError: FlowError) -> FlowErrorHandling {
        let error = flowError.error as NSError
        guard error.domain == "WebKitErrorDomain" else {
            return .pass(flowError)
        }
        
        switch error.code {
        case 102: // WebKitErrorFrameLoadInterruptedByPolicyChange
            // "Frame load interrupted": the navigation was cancelled by the
            // navigation policy of the app, or turned into a download.
            return .cancel
            
        case 204: // WebKitErrorPlugInWillHandleLoad
            // "Plug-in handled load": a media player handles the content.
            return .cancel
            
        default:
            return .pass(flowError)
        }
    }
}
#endif
