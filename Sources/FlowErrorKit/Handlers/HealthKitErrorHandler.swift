#if canImport(HealthKit)
import HealthKit

struct HealthKitErrorHandler: FlowErrorHandler {
    func handle(_ flowError: FlowError) -> FlowErrorHandling {
        guard let error = flowError.error as? HKError else {
            return .pass(flowError)
        }

        switch error.code {
        case .errorUserCanceled:
            return .cancel

        default:
            return .pass(flowError)
        }
    }
}
#endif
