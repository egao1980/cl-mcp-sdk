(defpackage #:cl-mcp-sdk/src/types
  (:use #:cl)
  (:export #:make-tool-descriptor #:tool-descriptor-name #:tool-descriptor-description
           #:tool-descriptor-input-schema
           #:make-resource #:resource-uri #:resource-name #:resource-description
           #:resource-mime-type
           #:make-resource-template #:resource-template-uri-template
           #:resource-template-name #:resource-template-description
           #:resource-template-mime-type
           #:make-resource-contents #:resource-contents-uri #:resource-contents-text
           #:resource-contents-mime-type #:resource-contents-blob
           #:make-prompt #:prompt-name #:prompt-description #:prompt-arguments
           #:make-capabilities #:capabilities-tools #:capabilities-resources
           #:capabilities-prompts
           #:make-content #:content-type #:content-text))

(in-package #:cl-mcp-sdk/src/types)

;;; Tool
(defstruct tool-descriptor
  (name "" :type string)
  (description "" :type string)
  (input-schema nil))

;;; Resource (static, listed via resources/list)
(defstruct resource
  (uri "" :type string)
  (name "" :type string)
  (description "" :type string)
  (mime-type "text/plain" :type string))

;;; Resource template (parameterized, listed via resources/templates/list)
(defstruct resource-template
  (uri-template "" :type string)
  (name "" :type string)
  (description "" :type string)
  (mime-type "text/plain" :type string))

;;; Resource contents (returned by resources/read)
(defstruct resource-contents
  (uri "" :type string)
  (mime-type "text/plain" :type string)
  (text nil)
  (blob nil))

;;; Prompt
(defstruct prompt
  (name "" :type string)
  (description "" :type string)
  (arguments nil))

;;; Server capabilities
(defstruct capabilities
  (tools nil)
  (resources nil)
  (prompts nil))

;;; Content block
(defstruct content
  (type "text" :type string)
  (text "" :type string))
