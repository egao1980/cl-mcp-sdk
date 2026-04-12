(defpackage #:cl-mcp-sdk/tests/resources-test
  (:use #:cl #:rove)
  (:import-from #:cl-mcp-sdk/src/uri-template
                #:extract-template-vars #:match-uri-template)
  (:import-from #:cl-mcp-sdk/src/server/registry
                #:make-registry #:register-resource #:register-resource-template
                #:find-resource-handler)
  (:import-from #:cl-mcp-sdk/src/server/resource-router
                #:resolve-resource)
  (:import-from #:cl-mcp-sdk/src/server/subscriptions
                #:make-subscription-manager #:subscribe #:unsubscribe
                #:subscribed-p #:notify-updated)
  (:import-from #:cl-mcp-sdk/src/types
                #:resource-contents-uri #:resource-contents-text))

(in-package #:cl-mcp-sdk/tests/resources-test)

(deftest test-extract-template-vars
  (ok (equal '("name") (extract-template-vars "demiurge://workspaces/{name}")))
  (ok (equal '("a" "b") (extract-template-vars "{a}/and/{b}")))
  (ok (null (extract-template-vars "no-vars-here"))))

(deftest test-match-uri-template
  (let ((result (match-uri-template "demiurge://workspaces/{name}" "demiurge://workspaces/main")))
    (ok result)
    (ok (string= "main" (cdr (assoc "name" result :test #'string=)))))
  (ok (null (match-uri-template "demiurge://workspaces/{name}" "demiurge://other/main"))))

(deftest test-match-multi-var
  (let ((result (match-uri-template "app://{org}/repos/{repo}" "app://egao1980/repos/demiurge")))
    (ok result)
    (ok (string= "egao1980" (cdr (assoc "org" result :test #'string=))))
    (ok (string= "demiurge" (cdr (assoc "repo" result :test #'string=))))))

(deftest test-static-resource-resolve
  (let ((reg (make-registry)))
    (register-resource reg "test://status" "status" "System status" "text/plain"
                       (lambda () "all good"))
    (let ((rc (resolve-resource reg "test://status")))
      (ok rc)
      (ok (string= "test://status" (resource-contents-uri rc)))
      (ok (string= "all good" (resource-contents-text rc))))))

(deftest test-template-resource-resolve
  (let ((reg (make-registry)))
    (register-resource-template reg "test://items/{id}" "item" "Item by ID" "text/plain"
                                (lambda (bindings)
                                  (format nil "item:~A"
                                          (cdr (assoc "id" bindings :test #'string=)))))
    (let ((rc (resolve-resource reg "test://items/42")))
      (ok rc)
      (ok (string= "item:42" (resource-contents-text rc))))
    (ok (null (resolve-resource reg "test://other/42")))))

(deftest test-subscriptions
  (let ((mgr (make-subscription-manager))
        (notified nil))
    (setf (cl-mcp-sdk/src/server/subscriptions:subscription-manager-notification-fn mgr)
          (lambda (uri) (push uri notified)))
    (subscribe mgr "test://x")
    (ok (subscribed-p mgr "test://x"))
    (notify-updated mgr "test://x")
    (ok (equal '("test://x") notified))
    (notify-updated mgr "test://y")
    (ok (= 1 (length notified)))
    (unsubscribe mgr "test://x")
    (ok (not (subscribed-p mgr "test://x")))))
