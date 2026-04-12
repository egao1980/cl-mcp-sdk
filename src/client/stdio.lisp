(defpackage #:cl-mcp-sdk/src/client/stdio
  (:use #:cl)
  (:import-from #:cl-mcp-sdk/src/client/client
                #:make-mcp-client #:start-client #:stop-client
                #:mcp-client-running #:mcp-client-transport)
  (:import-from #:cl-json-rpc2/src/transport/ndjson
                #:make-ndjson-transport)
  (:export #:connect-stdio #:connect-process))

(in-package #:cl-mcp-sdk/src/client/stdio)

(defun connect-stdio (client &key (input *standard-input*) (output *standard-output*))
  "Connect an MCP client using raw stdio streams."
  (let ((transport (make-ndjson-transport :input input :output output)))
    (start-client client transport)))

(defun connect-process (client command &rest args)
  "Spawn a subprocess and connect an MCP client to its stdio.
Returns (values client process-info)."
  (let ((process (uiop:launch-program (cons command args)
                                       :input :stream :output :stream
                                       :error-output :interactive)))
    (let ((transport (make-ndjson-transport
                      :input (uiop:process-info-output process)
                      :output (uiop:process-info-input process))))
      (values (start-client client transport) process))))
