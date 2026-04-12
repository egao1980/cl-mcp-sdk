(defpackage #:cl-mcp-sdk/src/protocol
  (:use #:cl)
  (:import-from #:alexandria #:define-constant)
  (:export #:+mcp-version+
           #:+method-initialize+ #:+method-initialized+
           #:+method-tools-list+ #:+method-tools-call+
           #:+method-resources-list+ #:+method-resources-read+
           #:+method-resources-templates-list+
           #:+method-resources-subscribe+ #:+method-resources-unsubscribe+
           #:+method-notify-resource-updated+
           #:+method-prompts-list+ #:+method-prompts-get+
           #:+method-ping+))

(in-package #:cl-mcp-sdk/src/protocol)

(define-constant +mcp-version+ "2025-03-26" :test #'equal)

(define-constant +method-initialize+ "initialize" :test #'equal)
(define-constant +method-initialized+ "notifications/initialized" :test #'equal)

(define-constant +method-tools-list+ "tools/list" :test #'equal)
(define-constant +method-tools-call+ "tools/call" :test #'equal)

(define-constant +method-resources-list+ "resources/list" :test #'equal)
(define-constant +method-resources-read+ "resources/read" :test #'equal)
(define-constant +method-resources-templates-list+ "resources/templates/list" :test #'equal)
(define-constant +method-resources-subscribe+ "resources/subscribe" :test #'equal)
(define-constant +method-resources-unsubscribe+ "resources/unsubscribe" :test #'equal)
(define-constant +method-notify-resource-updated+ "notifications/resources/updated" :test #'equal)

(define-constant +method-prompts-list+ "prompts/list" :test #'equal)
(define-constant +method-prompts-get+ "prompts/get" :test #'equal)

(define-constant +method-ping+ "ping" :test #'equal)
