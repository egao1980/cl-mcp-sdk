(defpackage #:cl-mcp-sdk/src/server/server
  (:use #:cl)
  (:import-from #:alexandria #:when-let #:if-let)
  (:import-from #:cl-json-rpc2
                #:make-request #:make-response #:make-notification
                #:request-id #:request-method #:request-params
                #:notification-p #:request-p
                #:encode-message #:decode-message
                #:send-message #:receive-message)
  (:import-from #:cl-mcp-sdk/src/protocol
                #:+mcp-version+
                #:+method-initialize+ #:+method-initialized+
                #:+method-tools-list+ #:+method-tools-call+
                #:+method-resources-list+ #:+method-resources-read+
                #:+method-resources-templates-list+
                #:+method-resources-subscribe+ #:+method-resources-unsubscribe+
                #:+method-notify-resource-updated+
                #:+method-prompts-list+ #:+method-prompts-get+
                #:+method-ping+)
  (:import-from #:cl-mcp-sdk/src/types
                #:make-capabilities #:make-content)
  (:import-from #:cl-mcp-sdk/src/serialization
                #:tool-to-hash #:resource-to-hash #:resource-template-to-hash
                #:resource-contents-to-hash #:prompt-to-hash
                #:capabilities-to-hash #:content-to-hash)
  (:import-from #:cl-mcp-sdk/src/server/registry
                #:make-registry #:registry-tools #:registry-resources
                #:registry-resource-templates #:registry-prompts
                #:find-tool-handler #:find-prompt-handler #:registry-lock)
  (:import-from #:cl-mcp-sdk/src/server/resource-router
                #:resolve-resource)
  (:import-from #:cl-mcp-sdk/src/server/subscriptions
                #:make-subscription-manager #:subscribe #:unsubscribe
                #:notify-updated)
  (:export #:mcp-server #:make-mcp-server
           #:server-registry #:server-name #:server-version
           #:server-subscriptions
           #:handle-message #:run-stdio-server
           #:send-notification))

(in-package #:cl-mcp-sdk/src/server/server)

(defstruct mcp-server
  (name "cl-mcp-sdk" :type string)
  (version "0.1.0" :type string)
  (registry (make-registry))
  (subscriptions (make-subscription-manager))
  (transport nil)
  (running nil :type boolean))

(defun hash-table-values (ht)
  (let ((vals nil))
    (maphash (lambda (k v) (declare (ignore k)) (push v vals)) ht)
    vals))

(defun make-error-result (code message &optional data)
  (let ((h (make-hash-table :test 'equal)))
    (setf (gethash "code" h) code)
    (setf (gethash "message" h) message)
    (when data (setf (gethash "data" h) data))
    h))

(defun handle-initialize (server params)
  (declare (ignore params))
  (let ((result (make-hash-table :test 'equal))
        (info (make-hash-table :test 'equal))
        (cap (make-capabilities
              :tools t
              :resources (plusp (+ (hash-table-count
                                    (registry-resources (mcp-server-registry server)))
                                   (hash-table-count
                                    (registry-resource-templates (mcp-server-registry server)))))
              :prompts (plusp (hash-table-count
                               (registry-prompts (mcp-server-registry server)))))))
    (setf (gethash "protocolVersion" result) +mcp-version+)
    (setf (gethash "capabilities" result) (capabilities-to-hash cap))
    (setf (gethash "name" info) (mcp-server-name server))
    (setf (gethash "version" info) (mcp-server-version server))
    (setf (gethash "serverInfo" result) info)
    result))

(defun handle-tools-list (server _params)
  (declare (ignore _params))
  (let ((result (make-hash-table :test 'equal))
        (reg (mcp-server-registry server)))
    (bt2:with-lock-held ((registry-lock reg))
      (setf (gethash "tools" result)
            (mapcar #'tool-to-hash (hash-table-values (registry-tools reg)))))
    result))

(defun handle-tools-call (server params)
  (let* ((name (gethash "name" params))
         (args (or (gethash "arguments" params) (make-hash-table :test 'equal)))
         (handler (find-tool-handler (mcp-server-registry server) name)))
    (unless handler
      (return-from handle-tools-call
        (values nil (make-error-result -32601 (format nil "Tool not found: ~A" name)))))
    (handler-case
        (let ((texts (funcall handler args)))
          (let ((result (make-hash-table :test 'equal)))
            (setf (gethash "content" result)
                  (mapcar (lambda (txt)
                            (content-to-hash (make-content :type "text" :text txt)))
                          (if (listp texts) texts (list texts))))
            result))
      (error (e)
        (let ((result (make-hash-table :test 'equal)))
          (setf (gethash "content" result)
                (list (content-to-hash
                       (make-content :type "text"
                                     :text (format nil "Error: ~A" e)))))
          (setf (gethash "isError" result) t)
          result)))))

(defun handle-resources-list (server _params)
  (declare (ignore _params))
  (let ((result (make-hash-table :test 'equal))
        (reg (mcp-server-registry server)))
    (bt2:with-lock-held ((registry-lock reg))
      (setf (gethash "resources" result)
            (mapcar #'resource-to-hash (hash-table-values (registry-resources reg)))))
    result))

(defun handle-resources-templates-list (server _params)
  (declare (ignore _params))
  (let ((result (make-hash-table :test 'equal))
        (reg (mcp-server-registry server)))
    (bt2:with-lock-held ((registry-lock reg))
      (setf (gethash "resourceTemplates" result)
            (mapcar #'resource-template-to-hash
                    (hash-table-values (registry-resource-templates reg)))))
    result))

(defun handle-resources-read (server params)
  (let* ((uri (gethash "uri" params))
         (contents (resolve-resource (mcp-server-registry server) uri)))
    (unless contents
      (return-from handle-resources-read
        (values nil (make-error-result -32602 (format nil "Resource not found: ~A" uri)))))
    (let ((result (make-hash-table :test 'equal)))
      (setf (gethash "contents" result)
            (list (resource-contents-to-hash contents)))
      result)))

(defun handle-resources-subscribe (server params)
  (let ((uri (gethash "uri" params)))
    (subscribe (mcp-server-subscriptions server) uri)
    (make-hash-table :test 'equal)))

(defun handle-resources-unsubscribe (server params)
  (let ((uri (gethash "uri" params)))
    (unsubscribe (mcp-server-subscriptions server) uri)
    (make-hash-table :test 'equal)))

(defun handle-prompts-list (server _params)
  (declare (ignore _params))
  (let ((result (make-hash-table :test 'equal))
        (reg (mcp-server-registry server)))
    (bt2:with-lock-held ((registry-lock reg))
      (setf (gethash "prompts" result)
            (mapcar #'prompt-to-hash (hash-table-values (registry-prompts reg)))))
    result))

(defun handle-prompts-get (server params)
  (let* ((name (gethash "name" params))
         (args (or (gethash "arguments" params) (make-hash-table :test 'equal)))
         (handler (find-prompt-handler (mcp-server-registry server) name)))
    (unless handler
      (return-from handle-prompts-get
        (values nil (make-error-result -32601 (format nil "Prompt not found: ~A" name)))))
    (let ((result (make-hash-table :test 'equal)))
      (setf (gethash "messages" result) (funcall handler args))
      result)))

(defun handle-ping (_server _params)
  (declare (ignore _server _params))
  (make-hash-table :test 'equal))

(defun handle-message (server method params)
  "Dispatch an MCP method. Returns (values result error)."
  (cond
    ((string= method +method-initialize+)    (handle-initialize server params))
    ((string= method +method-tools-list+)    (handle-tools-list server params))
    ((string= method +method-tools-call+)    (handle-tools-call server params))
    ((string= method +method-resources-list+)
     (handle-resources-list server params))
    ((string= method +method-resources-read+)
     (handle-resources-read server params))
    ((string= method +method-resources-templates-list+)
     (handle-resources-templates-list server params))
    ((string= method +method-resources-subscribe+)
     (handle-resources-subscribe server params))
    ((string= method +method-resources-unsubscribe+)
     (handle-resources-unsubscribe server params))
    ((string= method +method-prompts-list+)  (handle-prompts-list server params))
    ((string= method +method-prompts-get+)   (handle-prompts-get server params))
    ((string= method +method-ping+)          (handle-ping server params))
    (t (values nil (make-error-result -32601 (format nil "Method not found: ~A" method))))))

(defun send-notification (server method &optional params)
  "Send a JSON-RPC notification through the server's transport."
  (when-let (transport (mcp-server-transport server))
    (let ((msg (encode-message (make-notification :method method :params params))))
      (send-message transport msg))))

(defun run-stdio-server (server &key (input *standard-input*) (output *standard-output*))
  "Run the MCP server on stdio using NDJSON framing."
  (let ((transport (cl-json-rpc2/src/transport/ndjson:make-ndjson-transport
                    :input input :output output)))
    (setf (mcp-server-transport server) transport)
    (setf (mcp-server-running server) t)
    ;; Wire subscription notifications
    (setf (cl-mcp-sdk/src/server/subscriptions:subscription-manager-notification-fn
           (mcp-server-subscriptions server))
          (lambda (uri)
            (let ((params (make-hash-table :test 'equal)))
              (setf (gethash "uri" params) uri)
              (send-notification server +method-notify-resource-updated+ params))))
    (unwind-protect
         (loop while (mcp-server-running server) do
           (handler-case
               (let ((raw (receive-message transport)))
                 (unless raw
                   (setf (mcp-server-running server) nil)
                   (return))
                 (let ((msg (decode-message raw)))
                   (when (notification-p msg)
                     (cond
                       ((string= (request-method msg) +method-initialized+)
                        nil)
                       (t nil)))
                   (when (request-p msg)
                     (multiple-value-bind (result err)
                         (handle-message server
                                         (request-method msg)
                                         (or (request-params msg)
                                             (make-hash-table :test 'equal)))
                       (let ((resp (if err
                                       (make-response :id (request-id msg) :error err)
                                       (make-response :id (request-id msg) :result result))))
                         (send-message transport (encode-message resp)))))))
             (end-of-file ()
               (setf (mcp-server-running server) nil))
             (error (e)
               (format *error-output* "MCP server error: ~A~%" e))))
      (setf (mcp-server-running server) nil))))
