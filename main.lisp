(defpackage #:cl-mcp-sdk/main
  (:nicknames #:cl-mcp-sdk)
  (:use #:cl)
  ;; Types
  (:import-from #:cl-mcp-sdk/src/types
                #:make-tool-descriptor #:tool-descriptor-name #:tool-descriptor-description
                #:tool-descriptor-input-schema
                #:make-resource #:resource-uri #:resource-name #:resource-description
                #:resource-mime-type
                #:make-resource-template #:resource-template-uri-template
                #:resource-template-name #:resource-template-description
                #:resource-template-mime-type
                #:make-resource-contents #:resource-contents-uri #:resource-contents-text
                #:resource-contents-mime-type #:resource-contents-blob
                #:make-prompt #:prompt-name #:prompt-description #:prompt-arguments
                #:make-capabilities #:make-content #:content-type #:content-text)
  ;; Protocol constants
  (:import-from #:cl-mcp-sdk/src/protocol
                #:+mcp-version+)
  ;; URI templates
  (:import-from #:cl-mcp-sdk/src/uri-template
                #:extract-template-vars #:match-uri-template)
  ;; Server
  (:import-from #:cl-mcp-sdk/src/server/registry
                #:make-registry #:register-tool #:unregister-tool
                #:register-resource #:unregister-resource
                #:register-resource-template #:unregister-resource-template
                #:register-prompt #:unregister-prompt)
  (:import-from #:cl-mcp-sdk/src/server/macros
                #:define-tool #:define-resource #:define-resource-template #:define-prompt)
  (:import-from #:cl-mcp-sdk/src/server/resource-router
                #:resolve-resource)
  (:import-from #:cl-mcp-sdk/src/server/subscriptions
                #:make-subscription-manager #:subscribe #:unsubscribe
                #:notify-updated)
  (:import-from #:cl-mcp-sdk/src/server/server
                #:mcp-server #:make-mcp-server #:server-registry
                #:server-name #:server-version
                #:handle-message #:run-stdio-server #:send-notification)
  ;; Client
  (:import-from #:cl-mcp-sdk/src/client/client
                #:mcp-client #:make-mcp-client
                #:client-initialize #:client-list-tools #:client-call-tool
                #:client-list-resources #:client-read-resource
                #:client-list-resource-templates
                #:client-ping #:client-request
                #:start-client #:stop-client)
  (:import-from #:cl-mcp-sdk/src/client/stdio
                #:connect-stdio #:connect-process)
  ;; Re-export
  (:export ;; Types
           #:make-tool-descriptor #:tool-descriptor-name #:tool-descriptor-description
           #:tool-descriptor-input-schema
           #:make-resource #:resource-uri #:resource-name #:resource-description
           #:resource-mime-type
           #:make-resource-template #:resource-template-uri-template
           #:resource-template-name #:resource-template-description
           #:resource-template-mime-type
           #:make-resource-contents #:resource-contents-uri #:resource-contents-text
           #:resource-contents-mime-type #:resource-contents-blob
           #:make-prompt #:prompt-name #:prompt-description #:prompt-arguments
           #:make-capabilities #:make-content #:content-type #:content-text
           ;; Protocol
           #:+mcp-version+
           ;; URI
           #:extract-template-vars #:match-uri-template
           ;; Server
           #:make-registry #:register-tool #:unregister-tool
           #:register-resource #:unregister-resource
           #:register-resource-template #:unregister-resource-template
           #:register-prompt #:unregister-prompt
           #:define-tool #:define-resource #:define-resource-template #:define-prompt
           #:resolve-resource
           #:make-subscription-manager #:subscribe #:unsubscribe #:notify-updated
           #:mcp-server #:make-mcp-server #:server-registry
           #:server-name #:server-version
           #:handle-message #:run-stdio-server #:send-notification
           ;; Client
           #:mcp-client #:make-mcp-client
           #:client-initialize #:client-list-tools #:client-call-tool
           #:client-list-resources #:client-read-resource
           #:client-list-resource-templates
           #:client-ping #:client-request
           #:start-client #:stop-client
           #:connect-stdio #:connect-process))

(in-package #:cl-mcp-sdk/main)
