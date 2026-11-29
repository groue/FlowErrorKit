# ``FlowErrorKit``

Error handling for SwiftUI apps

## Links

- [GitHub repository](https://github.com/groue/FlowErrorKit)

## Overview

FlowErrorKit helps you catch runtime errors, define how they should be presented in the user interface, and how to respond to user actions after an error has occurred.

For example, your application may:

- Display an alert in response to a failed network operation.
- Display validation error messages directly in a form view.
- Display a login screen in response to a 401 Unauthorized HTTP error.
- Let the user retry a failed operation.
- Let the user open the Settings application and grant a necessary permission.

## Package Traits

FlowErrorKit comes with ready-made handling of `CancellationError`, `URLError`, and other SDK errors. Package traits extend this handling to the errors of other libraries:

- `OpenAPIRuntime`: enables handling of [`ClientError`](https://swiftpackageindex.com/apple/swift-openapi-runtime/documentation/openapiruntime/clienterror) thrown by clients generated with [Swift OpenAPI Generator](https://github.com/apple/swift-openapi-generator).

## Topics

### Getting Started

- <doc:Usage>
- ``FlowError``

### Presenting Errors from SwiftUI Views

Presenting a flow error means displaying the error in SwiftUI views.

- ``SwiftUICore/View/presentError(_:with:)``
- ``FlowErrorPresenter``

### Handling Errors from SwiftUI Views

Handling a flow error means performing side effects and determining how the error should be presented to the user.

- ``SwiftUICore/View/handleError(with:)``
- ``SwiftUI/Scene/handleError(with:)``
- ``SwiftUICore/View/handleError(handling:)``
- ``SwiftUICore/View/handleError(ofType:matching:handling:)``

### FlowError Handlers

- ``FlowErrorHandler``
- ``UnwrappableError``
- ``unwrapError(_:as:)``

### SwiftUI Environment

- ``SwiftUICore/EnvironmentValues/errorHandler``
- ``FlowErrorHandlerChain``

### Supporting Types

- ``ErrorPresentation``
- ``ErrorPresentationView``
- ``ErrorPresentationLabel``
- ``ErrorPresentationDescription``
- ``ErrorPresentationActions``
- ``TextSource``
