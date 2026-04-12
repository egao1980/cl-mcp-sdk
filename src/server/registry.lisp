(defpackage #:cl-mcp-sdk/src/server/registry
  (:use #:cl)
  (:import-from #:cl-mcp-sdk/src/types
                #:make-tool-descriptor #:tool-descriptor-name
                #:make-resource #:resource-uri
                #:make-resource-template #:resource-template-uri-template
                #:make-prompt #:prompt-name)
  (:export #:make-registry #:registry-tools #:registry-resources
           #:registry-resource-templates #:registry-prompts
           #:register-tool #:unregister-tool #:find-tool-handler
           #:register-resource #:unregister-resource #:find-resource-handler
           #:register-resource-template #:unregister-resource-template
           #:find-resource-template-handler
           #:register-prompt #:unregister-prompt #:find-prompt-handler))

(in-package #:cl-mcp-sdk/src/server/registry)

(defstruct registry
  (tools (make-hash-table :test 'equal))
  (tool-handlers (make-hash-table :test 'equal))
  (resources (make-hash-table :test 'equal))
  (resource-handlers (make-hash-table :test 'equal))
  (resource-templates (make-hash-table :test 'equal))
  (resource-template-handlers (make-hash-table :test 'equal))
  (prompts (make-hash-table :test 'equal))
  (prompt-handlers (make-hash-table :test 'equal))
  (lock (bt2:make-lock :name "mcp-registry")))

(defun register-tool (registry name description input-schema handler)
  (bt2:with-lock-held ((registry-lock registry))
    (setf (gethash name (registry-tools registry))
          (make-tool-descriptor :name name :description description
                                :input-schema input-schema))
    (setf (gethash name (registry-tool-handlers registry)) handler)))

(defun unregister-tool (registry name)
  (bt2:with-lock-held ((registry-lock registry))
    (remhash name (registry-tools registry))
    (remhash name (registry-tool-handlers registry))))

(defun find-tool-handler (registry name)
  (bt2:with-lock-held ((registry-lock registry))
    (gethash name (registry-tool-handlers registry))))

(defun register-resource (registry uri name description mime-type handler)
  (bt2:with-lock-held ((registry-lock registry))
    (setf (gethash uri (registry-resources registry))
          (make-resource :uri uri :name name :description description
                         :mime-type mime-type))
    (setf (gethash uri (registry-resource-handlers registry)) handler)))

(defun unregister-resource (registry uri)
  (bt2:with-lock-held ((registry-lock registry))
    (remhash uri (registry-resources registry))
    (remhash uri (registry-resource-handlers registry))))

(defun find-resource-handler (registry uri)
  (bt2:with-lock-held ((registry-lock registry))
    (gethash uri (registry-resource-handlers registry))))

(defun register-resource-template (registry uri-template name description mime-type handler)
  (bt2:with-lock-held ((registry-lock registry))
    (setf (gethash uri-template (registry-resource-templates registry))
          (make-resource-template :uri-template uri-template :name name
                                  :description description :mime-type mime-type))
    (setf (gethash uri-template (registry-resource-template-handlers registry)) handler)))

(defun unregister-resource-template (registry uri-template)
  (bt2:with-lock-held ((registry-lock registry))
    (remhash uri-template (registry-resource-templates registry))
    (remhash uri-template (registry-resource-template-handlers registry))))

(defun find-resource-template-handler (registry uri-template)
  (bt2:with-lock-held ((registry-lock registry))
    (gethash uri-template (registry-resource-template-handlers registry))))

(defun register-prompt (registry name description arguments handler)
  (bt2:with-lock-held ((registry-lock registry))
    (setf (gethash name (registry-prompts registry))
          (make-prompt :name name :description description :arguments arguments))
    (setf (gethash name (registry-prompt-handlers registry)) handler)))

(defun unregister-prompt (registry name)
  (bt2:with-lock-held ((registry-lock registry))
    (remhash name (registry-prompts registry))
    (remhash name (registry-prompt-handlers registry))))

(defun find-prompt-handler (registry name)
  (bt2:with-lock-held ((registry-lock registry))
    (gethash name (registry-prompt-handlers registry))))
