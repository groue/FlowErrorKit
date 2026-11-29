import FlowErrorKit
import Testing

@Suite struct UnwrappableErrorTests {
    struct PlainError: Error { }
    
    struct WrapperError: Error, UnwrappableError {
        var underlyingErrors: [any Error]
        
        func unwrapUnderlyingError<T>(ofType: T.Type) -> T? {
            for underlyingError in underlyingErrors {
                if let error = unwrapError(underlyingError, as: T.self) {
                    return error
                }
            }
            return nil
        }
    }
    
    @Test func test_PlainError() throws {
        let error = PlainError()
        
        #expect(unwrapError(error, as: (any Error).self) is PlainError)
        #expect(unwrapError(error, as: PlainError.self) != nil)
    }
    
    @Test func test_WrapperError_without_underlying_error() throws {
        let error = WrapperError(underlyingErrors: [])
        
        #expect(error.unwrapUnderlyingError(ofType: (any Error).self) == nil)
        #expect(error.unwrapUnderlyingError(ofType: WrapperError.self) == nil)
        
        #expect(unwrapError(error, as: (any Error).self) is WrapperError)
        #expect(unwrapError(error, as: WrapperError.self) != nil)
    }
    
    @Test func test_WrapperError_with_one_underlying_error() throws {
        let error = WrapperError(underlyingErrors: [
            PlainError(),
        ])
        
        #expect(error.unwrapUnderlyingError(ofType: (any Error).self) is PlainError)
        #expect(error.unwrapUnderlyingError(ofType: WrapperError.self) == nil)
        #expect(error.unwrapUnderlyingError(ofType: PlainError.self) != nil)
        
        #expect(unwrapError(error, as: (any Error).self) is WrapperError)
        #expect(unwrapError(error, as: WrapperError.self) != nil)
        #expect(unwrapError(error, as: PlainError.self) != nil)
    }
    
    @Test func test_WrapperError_with_two_underlying_errors() throws {
        let error = WrapperError(underlyingErrors: [
            PlainError(),
            CancellationError(),
            ])
        
        #expect(error.unwrapUnderlyingError(ofType: (any Error).self) is PlainError)
        #expect(error.unwrapUnderlyingError(ofType: WrapperError.self) == nil)
        #expect(error.unwrapUnderlyingError(ofType: PlainError.self) != nil)
        #expect(error.unwrapUnderlyingError(ofType: CancellationError.self) != nil)
        
        #expect(unwrapError(error, as: (any Error).self) is WrapperError)
        #expect(unwrapError(error, as: WrapperError.self) != nil)
        #expect(unwrapError(error, as: PlainError.self) != nil)
        #expect(unwrapError(error, as: CancellationError.self) != nil)
    }
    
    @Test func test_WrapperError_recursive_1() throws {
        let error = WrapperError(underlyingErrors: [
            WrapperError(underlyingErrors: [
                PlainError(),
                ]),
            ])
        
        #expect(error.unwrapUnderlyingError(ofType: (any Error).self) is WrapperError)
        #expect(error.unwrapUnderlyingError(ofType: WrapperError.self) != nil)
        #expect(error.unwrapUnderlyingError(ofType: PlainError.self) != nil)
        
        #expect(unwrapError(error, as: (any Error).self) is WrapperError)
        #expect(unwrapError(error, as: WrapperError.self) != nil)
        #expect(unwrapError(error, as: PlainError.self) != nil)
    }
    
    @Test func test_WrapperError_recursive_2() throws {
        let error = WrapperError(underlyingErrors: [
            WrapperError(underlyingErrors: [
                PlainError(),
            ]),
            WrapperError(underlyingErrors: [
                CancellationError(),
            ]),
            ])
        
        #expect(error.unwrapUnderlyingError(ofType: (any Error).self) is WrapperError)
        #expect(error.unwrapUnderlyingError(ofType: WrapperError.self) != nil)
        #expect(error.unwrapUnderlyingError(ofType: PlainError.self) != nil)
        #expect(error.unwrapUnderlyingError(ofType: CancellationError.self) != nil)
        
        #expect(unwrapError(error, as: (any Error).self) is WrapperError)
        #expect(unwrapError(error, as: WrapperError.self) != nil)
        #expect(unwrapError(error, as: PlainError.self) != nil)
        #expect(unwrapError(error, as: CancellationError.self) != nil)
    }
}
