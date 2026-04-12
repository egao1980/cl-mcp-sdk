(defpackage #:cl-mcp-sdk/src/client/client
  (:use #:cl)
  (:import-from #:alexandria #:when-let)
  (:import-from #:cl-json-rpc2
                #:make-request #:make-notification #:make-response
                #:request-id #:request-p #:notification-p
                #:encode-message #:decode-message
                #:send-message #:receive-message
                #:response-result #:response-error #:response-id)
  (:import-from #:cl-json-rpc2/src/client/pending
                #:make-pending-requests #:add-pending
                #:resolve-pending #:wait-for-response)
  (:import-from #:cl-mcp-sdk/src/protocol
                #:+mcp-version+
                #:+method-initialize+ #:+method-initialized+
                #:+method-tools-list+ #:+method-tools-call+
                #:+method-resources-list+ #:+method-resources-read+
                #:+method-resources-templates-list+
                #:+method-ping+)
  (:export #:mcp-client #:make-mcp-client
           #:client-initialize #:client-list-tools #:client-call-tool
           #:client-list-resources #:client-read-resource
           #:client-list-resource-templates
           #:client-ping #:client-request
           #:start-client #:stop-client))

(in-package #:cl-mcp-sdk/src/client/client)

(defstruct mcp-client
  (name "cl-mcp-client" :type string)
  (version "0.1.0" :type string)
  (transport nil)
  (pending (make-pending-requests))
  (next-id 0 :type integer)
  (id-lock (bt2:make-lock :name "mcp-client-id"))
  (running nil :type boolean)
  (receiver-thread nil)
  (server-capabilities nil)
  (notification-handler nil :type (or null function)))

(defun next-request-id (client)
  (bt2:with-lock-held ((mcp-client-id-lock client))
    (incf (mcp-client-next-id client))))

(defun client-request (client method &optional params)
  "Send a JSON-RPC request and wait for the response."
  (let* ((id (next-request-id client))
         (req (make-request :id id :method method :params params))
         (transport (mcp-client-transport client)))
    (add-pending (mcp-client-pending client) id)
    (send-message transport (encode-message req))
    (let ((response (wait-for-response (mcp-client-pending client) id :timeout 30)))
      (if response
          (let ((decoded (decode-message response)))
            (if (response-error decoded)
                (values nil (response-error decoded))
                (response-result decoded)))
          (error "Timeout waiting for response to request ~A" id)))))

(defun client-notify (client method &optional params)
  "Send a JSON-RPC notification (no response expected)."
  (let ((notif (make-notification :method method :params params)))
    (send-message (mcp-client-transport client) (encode-message notif))))

(defun start-receiver (client)
  "Start background thread to read responses from server."
  (setf (mcp-client-running client) t)
  (setf (mcp-client-receiver-thread client)
        (bt2:make-thread
         (lambda ()
           (loop while (mcp-client-running client) do
             (handler-case
                 (let ((raw (receive-message (mcp-client-transport client))))
                   (unless raw
                     (setf (mcp-client-running client) nil)
                     (return))
                   (let ((msg (decode-message raw)))
                     (cond
                       ((notification-p msg)
                        (when-let (handler (mcp-client-notification-handler client))
                          (funcall handler msg)))
                       ((request-p msg)
                        nil)
                       (t
                        (when-let (id (response-id msg))
                          (resolve-pending (mcp-client-pending client) id raw))))))
               (end-of-file ()
                 (setf (mcp-client-running client) nil))
               (error ()
                 nil))))
         :name "mcp-client-receiver")))

(defun client-initialize (client)
  "Perform the MCP initialize handshake."
  (let ((params (make-hash-table :test 'equal))
        (info (make-hash-table :test 'equal))
        (cap (make-hash-table :test 'equal)))
    (setf (gethash "name" info) (mcp-client-name client))
    (setf (gethash "version" info) (mcp-client-version client))
    (setf (gethash "protocolVersion" params) +mcp-version+)
    (setf (gethash "capabilities" params) cap)
    (setf (gethash "clientInfo" params) info)
    (let ((result (client-request client +method-initialize+ params)))
      (setf (mcp-client-server-capabilities client) result)
      (client-notify client +method-initialized+)
      result)))

(defun client-list-tools (client)
  (client-request client +method-tools-list+))

(defun client-call-tool (client name arguments)
  (let ((params (make-hash-table :test 'equal)))
    (setf (gethash "name" params) name)
    (setf (gethash "arguments" params) arguments)
    (client-request client +method-tools-call+ params)))

(defun client-list-resources (client)
  (client-request client +method-resources-list+))

(defun client-read-resource (client uri)
  (let ((params (make-hash-table :test 'equal)))
    (setf (gethash "uri" params) uri)
    (client-request client +method-resources-read+ params)))

(defun client-list-resource-templates (client)
  (client-request client +method-resources-templates-list+))

(defun client-ping (client)
  (client-request client +method-ping+))

(defun start-client (client transport)
  "Attach transport to client and start receiver thread."
  (setf (mcp-client-transport client) transport)
  (start-receiver client)
  client)

(defun stop-client (client)
  (setf (mcp-client-running client) nil)
  (when-let (thread (mcp-client-receiver-thread client))
    (ignore-errors (bt2:destroy-thread thread))
    (setf (mcp-client-receiver-thread client) nil)))
