(defpackage #:cl-mcp-sdk/src/serialization
  (:use #:cl)
  (:import-from #:cl-mcp-sdk/src/types
                #:tool-descriptor-name #:tool-descriptor-description
                #:tool-descriptor-input-schema
                #:resource-uri #:resource-name #:resource-description
                #:resource-mime-type
                #:resource-template-uri-template #:resource-template-name
                #:resource-template-description #:resource-template-mime-type
                #:resource-contents-uri #:resource-contents-text
                #:resource-contents-mime-type #:resource-contents-blob
                #:prompt-name #:prompt-description #:prompt-arguments
                #:capabilities-tools #:capabilities-resources #:capabilities-prompts
                #:content-type #:content-text)
  (:export #:tool-to-hash #:resource-to-hash #:resource-template-to-hash
           #:resource-contents-to-hash #:prompt-to-hash
           #:capabilities-to-hash #:content-to-hash))

(in-package #:cl-mcp-sdk/src/serialization)

(defun tool-to-hash (tool)
  (let ((h (make-hash-table :test 'equal)))
    (setf (gethash "name" h) (tool-descriptor-name tool))
    (setf (gethash "description" h) (tool-descriptor-description tool))
    (when (tool-descriptor-input-schema tool)
      (setf (gethash "inputSchema" h) (tool-descriptor-input-schema tool)))
    h))

(defun resource-to-hash (res)
  (let ((h (make-hash-table :test 'equal)))
    (setf (gethash "uri" h) (resource-uri res))
    (setf (gethash "name" h) (resource-name res))
    (when (plusp (length (resource-description res)))
      (setf (gethash "description" h) (resource-description res)))
    (setf (gethash "mimeType" h) (resource-mime-type res))
    h))

(defun resource-template-to-hash (tmpl)
  (let ((h (make-hash-table :test 'equal)))
    (setf (gethash "uriTemplate" h) (resource-template-uri-template tmpl))
    (setf (gethash "name" h) (resource-template-name tmpl))
    (when (plusp (length (resource-template-description tmpl)))
      (setf (gethash "description" h) (resource-template-description tmpl)))
    (setf (gethash "mimeType" h) (resource-template-mime-type tmpl))
    h))

(defun resource-contents-to-hash (rc)
  (let ((h (make-hash-table :test 'equal)))
    (setf (gethash "uri" h) (resource-contents-uri rc))
    (setf (gethash "mimeType" h) (resource-contents-mime-type rc))
    (cond
      ((resource-contents-text rc)
       (setf (gethash "text" h) (resource-contents-text rc)))
      ((resource-contents-blob rc)
       (setf (gethash "blob" h) (resource-contents-blob rc))))
    h))

(defun prompt-to-hash (p)
  (let ((h (make-hash-table :test 'equal)))
    (setf (gethash "name" h) (prompt-name p))
    (when (plusp (length (prompt-description p)))
      (setf (gethash "description" h) (prompt-description p)))
    (when (prompt-arguments p)
      (setf (gethash "arguments" h) (prompt-arguments p)))
    h))

(defun capabilities-to-hash (cap)
  (let ((h (make-hash-table :test 'equal)))
    (when (capabilities-tools cap)
      (setf (gethash "tools" h) (make-hash-table :test 'equal)))
    (when (capabilities-resources cap)
      (let ((rh (make-hash-table :test 'equal)))
        (setf (gethash "subscribe" rh) t)
        (setf (gethash "resources" h) rh)))
    (when (capabilities-prompts cap)
      (setf (gethash "prompts" h) (make-hash-table :test 'equal)))
    h))

(defun content-to-hash (c)
  (let ((h (make-hash-table :test 'equal)))
    (setf (gethash "type" h) (content-type c))
    (setf (gethash "text" h) (content-text c))
    h))
