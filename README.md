# cl-mcp-sdk

Common Lisp implementation of the [Model Context Protocol](https://modelcontextprotocol.io/) (MCP).

## Features

- **Server**: Tool, resource (static + templated), prompt registration via macros (`define-tool`, `define-resource`, `define-resource-template`, `define-prompt`)
- **Client**: Initialize, tools/list, tools/call, resources/list, resources/read, ping
- **Resources**: URI template matching, subscriptions with `notifications/resources/updated`
- **Transport**: NDJSON stdio (via `cl-json-rpc2`), subprocess spawning
- **Protocol**: MCP 2025-03-26

## Dependencies

- `cl-json-rpc2` — JSON-RPC 2.0 transport and codec
- `alexandria`, `yason`, `bordeaux-threads`

## Quick Start

```lisp
;; Server
(let* ((server (cl-mcp-sdk:make-mcp-server :name "my-server")))
  (cl-mcp-sdk:register-tool
    (cl-mcp-sdk:server-registry server)
    "echo" "Echo text" nil
    (lambda (args) (list (gethash "text" args))))
  (cl-mcp-sdk:run-stdio-server server))

;; Client (connect to subprocess)
(let ((client (cl-mcp-sdk:make-mcp-client)))
  (cl-mcp-sdk:connect-process client "npx" "-y" "@modelcontextprotocol/server-everything")
  (cl-mcp-sdk:client-initialize client)
  (cl-mcp-sdk:client-list-tools client))
```

## License

MIT
