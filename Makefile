.PHONY: test testOpenAPIRuntime

test:
	swift test

testOpenAPIRuntime:
	swift test --traits OpenAPIRuntime
