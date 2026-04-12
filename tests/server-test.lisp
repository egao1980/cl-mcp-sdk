(defpackage #:cl-mcp-sdk/tests/server-test
  (:use #:cl #:rove)
  (:import-from #:cl-mcp-sdk/src/server/server
                #:make-mcp-server #:mcp-server-registry #:handle-message)
  (:import-from #:cl-mcp-sdk/src/server/registry
                #:register-tool #:register-resource #:register-resource-template)
  (:import-from #:cl-mcp-sdk/src/protocol
                #:+method-initialize+ #:+method-tools-list+ #:+method-tools-call+
                #:+method-resources-list+ #:+method-resources-read+
                #:+method-resources-templates-list+
                #:+method-ping+))

(in-package #:cl-mcp-sdk/tests/server-test)

(defun empty-params ()
  (make-hash-table :test 'equal))

(deftest test-initialize
  (let* ((server (make-mcp-server :name "test-server" :version "1.0"))
         (result (handle-message server +method-initialize+ (empty-params))))
    (ok result)
    (ok (string= "2025-03-26" (gethash "protocolVersion" result)))
    (let ((info (gethash "serverInfo" result)))
      (ok (string= "test-server" (gethash "name" info))))))

(deftest test-ping
  (let* ((server (make-mcp-server))
         (result (handle-message server +method-ping+ (empty-params))))
    (ok (hash-table-p result))))

(deftest test-tools-list-empty
  (let* ((server (make-mcp-server))
         (result (handle-message server +method-tools-list+ (empty-params))))
    (ok (null (gethash "tools" result)))))

(deftest test-tools-call
  (let* ((server (make-mcp-server))
         (reg (mcp-server-registry server)))
    (register-tool reg "echo" "Echo back" nil
                   (lambda (args)
                     (list (gethash "text" args "no text"))))
    (let ((params (make-hash-table :test 'equal))
          (args (make-hash-table :test 'equal)))
      (setf (gethash "text" args) "hello")
      (setf (gethash "name" params) "echo")
      (setf (gethash "arguments" params) args)
      (let ((result (handle-message server +method-tools-call+ params)))
        (ok result)
        (let* ((content (gethash "content" result))
               (first-block (first content)))
          (ok (string= "hello" (gethash "text" first-block))))))))

(deftest test-tools-call-not-found
  (let* ((server (make-mcp-server))
         (params (make-hash-table :test 'equal)))
    (setf (gethash "name" params) "nonexistent")
    (multiple-value-bind (result err)
        (handle-message server +method-tools-call+ params)
      (declare (ignore result))
      (ok err)
      (ok (= -32601 (gethash "code" err))))))

(deftest test-resources-list
  (let* ((server (make-mcp-server))
         (reg (mcp-server-registry server)))
    (register-resource reg "test://foo" "foo" "A test" "text/plain"
                       (lambda () "data"))
    (let ((result (handle-message server +method-resources-list+ (empty-params))))
      (ok (= 1 (length (gethash "resources" result)))))))

(deftest test-resources-read
  (let* ((server (make-mcp-server))
         (reg (mcp-server-registry server)))
    (register-resource reg "test://foo" "foo" "A test" "text/plain"
                       (lambda () "hello world"))
    (let ((params (make-hash-table :test 'equal)))
      (setf (gethash "uri" params) "test://foo")
      (let ((result (handle-message server +method-resources-read+ params)))
        (ok result)
        (let ((contents (gethash "contents" result)))
          (ok (= 1 (length contents)))
          (ok (string= "hello world" (gethash "text" (first contents)))))))))

(deftest test-resources-read-template
  (let* ((server (make-mcp-server))
         (reg (mcp-server-registry server)))
    (register-resource-template reg "test://items/{id}" "item" "By ID" "text/plain"
                                (lambda (bindings)
                                  (format nil "got:~A"
                                          (cdr (assoc "id" bindings :test #'string=)))))
    (let ((params (make-hash-table :test 'equal)))
      (setf (gethash "uri" params) "test://items/99")
      (let ((result (handle-message server +method-resources-read+ params)))
        (ok result)
        (ok (string= "got:99" (gethash "text" (first (gethash "contents" result)))))))))

(deftest test-resources-templates-list
  (let* ((server (make-mcp-server))
         (reg (mcp-server-registry server)))
    (register-resource-template reg "test://{x}" "x" "X" "text/plain" #'identity)
    (let ((result (handle-message server +method-resources-templates-list+ (empty-params))))
      (ok (= 1 (length (gethash "resourceTemplates" result)))))))

(deftest test-method-not-found
  (multiple-value-bind (result err)
      (handle-message (make-mcp-server) "bogus/method" (empty-params))
    (declare (ignore result))
    (ok err)
    (ok (= -32601 (gethash "code" err)))))
