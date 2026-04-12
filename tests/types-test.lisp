(defpackage #:cl-mcp-sdk/tests/types-test
  (:use #:cl #:rove)
  (:import-from #:cl-mcp-sdk/src/types
                #:make-tool-descriptor #:tool-descriptor-name #:tool-descriptor-description
                #:make-resource #:resource-uri #:resource-name #:resource-mime-type
                #:make-resource-template #:resource-template-uri-template
                #:make-resource-contents #:resource-contents-uri #:resource-contents-text
                #:make-content #:content-type #:content-text))

(in-package #:cl-mcp-sdk/tests/types-test)

(deftest test-tool-descriptor
  (let ((tool (make-tool-descriptor :name "echo" :description "Echo tool")))
    (ok (string= "echo" (tool-descriptor-name tool)))
    (ok (string= "Echo tool" (tool-descriptor-description tool)))))

(deftest test-resource
  (let ((res (make-resource :uri "test://foo" :name "foo" :description "A resource")))
    (ok (string= "test://foo" (resource-uri res)))
    (ok (string= "foo" (resource-name res)))
    (ok (string= "text/plain" (resource-mime-type res)))))

(deftest test-resource-template
  (let ((tmpl (make-resource-template :uri-template "test://{id}" :name "item")))
    (ok (string= "test://{id}" (resource-template-uri-template tmpl)))))

(deftest test-resource-contents
  (let ((rc (make-resource-contents :uri "test://x" :text "hello")))
    (ok (string= "test://x" (resource-contents-uri rc)))
    (ok (string= "hello" (resource-contents-text rc)))))

(deftest test-content
  (let ((c (make-content :type "text" :text "hi")))
    (ok (string= "text" (content-type c)))
    (ok (string= "hi" (content-text c)))))
