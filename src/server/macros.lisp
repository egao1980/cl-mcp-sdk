(defpackage #:cl-mcp-sdk/src/server/macros
  (:use #:cl)
  (:import-from #:cl-mcp-sdk/src/server/registry
                #:register-tool #:register-resource #:register-resource-template
                #:register-prompt)
  (:export #:define-tool #:define-resource #:define-resource-template #:define-prompt))

(in-package #:cl-mcp-sdk/src/server/macros)

(defmacro define-tool (name (&key description input-schema) (registry-var args-var) &body body)
  "Define and register an MCP tool.
ARGS-VAR is bound to the parsed arguments hash-table when called."
  (let ((handler-fn (gensym "TOOL-HANDLER-")))
    `(progn
       (defun ,handler-fn (,args-var)
         ,@body)
       (defun ,(intern (format nil "REGISTER-~A" name)) (,registry-var)
         (register-tool ,registry-var
                        ,(string-downcase (symbol-name name))
                        ,description
                        ,input-schema
                        #',handler-fn)))))

(defmacro define-resource (name (&key uri description (mime-type "text/plain"))
                           (registry-var) &body body)
  "Define and register a static MCP resource.
BODY is called with no arguments and should return the resource text content."
  (let ((handler-fn (gensym "RESOURCE-HANDLER-")))
    `(progn
       (defun ,handler-fn ()
         ,@body)
       (defun ,(intern (format nil "REGISTER-~A" name)) (,registry-var)
         (register-resource ,registry-var
                            ,uri
                            ,(string-downcase (symbol-name name))
                            ,description
                            ,mime-type
                            #',handler-fn)))))

(defmacro define-resource-template (name (&key uri-template description (mime-type "text/plain"))
                                    (registry-var bindings-var) &body body)
  "Define and register a parameterized MCP resource template.
BINDINGS-VAR is bound to an alist of (var-name . value) from the URI match."
  (let ((handler-fn (gensym "RESOURCE-TMPL-HANDLER-")))
    `(progn
       (defun ,handler-fn (,bindings-var)
         ,@body)
       (defun ,(intern (format nil "REGISTER-~A" name)) (,registry-var)
         (register-resource-template ,registry-var
                                     ,uri-template
                                     ,(string-downcase (symbol-name name))
                                     ,description
                                     ,mime-type
                                     #',handler-fn)))))

(defmacro define-prompt (name (&key description arguments) (registry-var args-var) &body body)
  "Define and register an MCP prompt.
ARGS-VAR is bound to the parsed arguments hash-table."
  (let ((handler-fn (gensym "PROMPT-HANDLER-")))
    `(progn
       (defun ,handler-fn (,args-var)
         ,@body)
       (defun ,(intern (format nil "REGISTER-~A" name)) (,registry-var)
         (register-prompt ,registry-var
                          ,(string-downcase (symbol-name name))
                          ,description
                          ,arguments
                          #',handler-fn)))))
