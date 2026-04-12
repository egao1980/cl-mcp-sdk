(defpackage #:cl-mcp-sdk/src/server/subscriptions
  (:use #:cl)
  (:export #:make-subscription-manager #:subscription-manager-notification-fn
           #:subscribe #:unsubscribe #:subscribed-p #:list-subscriptions
           #:notify-updated))

(in-package #:cl-mcp-sdk/src/server/subscriptions)

(defstruct subscription-manager
  (subscriptions (make-hash-table :test 'equal))
  (notification-fn nil :type (or null function))
  (lock (bt2:make-lock :name "mcp-subscriptions")))

(defun subscribe (mgr uri)
  (bt2:with-lock-held ((subscription-manager-lock mgr))
    (setf (gethash uri (subscription-manager-subscriptions mgr)) t)))

(defun unsubscribe (mgr uri)
  (bt2:with-lock-held ((subscription-manager-lock mgr))
    (remhash uri (subscription-manager-subscriptions mgr))))

(defun subscribed-p (mgr uri)
  (bt2:with-lock-held ((subscription-manager-lock mgr))
    (gethash uri (subscription-manager-subscriptions mgr))))

(defun list-subscriptions (mgr)
  (bt2:with-lock-held ((subscription-manager-lock mgr))
    (let ((uris nil))
      (maphash (lambda (k v) (declare (ignore v)) (push k uris))
               (subscription-manager-subscriptions mgr))
      uris)))

(defun notify-updated (mgr uri)
  "Notify that a resource was updated. Calls the notification-fn if subscribed."
  (when (subscribed-p mgr uri)
    (let ((fn (subscription-manager-notification-fn mgr)))
      (when fn
        (funcall fn uri)))))
