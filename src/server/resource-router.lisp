(defpackage #:cl-mcp-sdk/src/server/resource-router
  (:use #:cl)
  (:import-from #:cl-mcp-sdk/src/server/registry
                #:registry-resources #:registry-resource-handlers
                #:registry-resource-templates #:registry-resource-template-handlers
                #:find-resource-handler #:find-resource-template-handler
                #:registry-lock)
  (:import-from #:cl-mcp-sdk/src/uri-template #:match-uri-template)
  (:import-from #:cl-mcp-sdk/src/types
                #:make-resource-contents)
  (:export #:resolve-resource))

(in-package #:cl-mcp-sdk/src/server/resource-router)

(defun resolve-resource (registry uri)
  "Resolve a resource URI. First checks static resources, then templates.
Returns a RESOURCE-CONTENTS struct or NIL."
  (let ((handler (find-resource-handler registry uri)))
    (when handler
      (let ((text (funcall handler)))
        (return-from resolve-resource
          (make-resource-contents :uri uri :text text)))))
  ;; Try templates
  (bt2:with-lock-held ((registry-lock registry))
    (maphash (lambda (tmpl-uri _tmpl)
               (declare (ignore _tmpl))
               (let ((bindings (match-uri-template tmpl-uri uri)))
                 (when bindings
                   (let ((tmpl-handler (gethash tmpl-uri
                                                (registry-resource-template-handlers registry))))
                     (when tmpl-handler
                       (let ((text (funcall tmpl-handler bindings)))
                         (return-from resolve-resource
                           (make-resource-contents :uri uri :text text))))))))
             (registry-resource-templates registry)))
  nil)
