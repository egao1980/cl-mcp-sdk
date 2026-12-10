(defsystem "cl-mcp-sdk"
  :class :package-inferred-system
  :version "0.1.0"
  :license "MIT"
  :author "egao1980"
  :description "Model Context Protocol (MCP) library for Common Lisp"
  :depends-on ("alexandria" "yason" "bordeaux-threads"
               "cl-json-rpc2"
               "cl-mcp-sdk/main")
  :in-order-to ((test-op (test-op "cl-mcp-sdk/tests"))))

(defsystem "cl-mcp-sdk/tests"
  :class :package-inferred-system
  :depends-on ("rove"
               "cl-mcp-sdk"
               "cl-mcp-sdk/tests/types-test"
               "cl-mcp-sdk/tests/resources-test"
               "cl-mcp-sdk/tests/server-test")
  :perform (test-op (o c)
             (unless (symbol-call :rove :run c)
               (error "tests failed for ~A" (component-name c)))))
