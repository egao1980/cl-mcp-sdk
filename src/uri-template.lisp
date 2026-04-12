(defpackage #:cl-mcp-sdk/src/uri-template
  (:use #:cl)
  (:import-from #:alexandria #:when-let)
  (:export #:extract-template-vars #:match-uri-template))

(in-package #:cl-mcp-sdk/src/uri-template)

(defun extract-template-vars (template)
  "Extract variable names from a URI template like \"foo/{bar}/baz/{qux}\"."
  (let ((vars nil)
        (start 0))
    (loop
      (let ((open (position #\{ template :start start)))
        (unless open (return (nreverse vars)))
        (let ((close (position #\} template :start (1+ open))))
          (unless close (return (nreverse vars)))
          (push (subseq template (1+ open) close) vars)
          (setf start (1+ close)))))))

(defun match-uri-template (template uri)
  "Match URI against a URI template. Returns an alist of (var . value) or NIL.
Template: \"demiurge://workspaces/{name}\" matches \"demiurge://workspaces/main\"
yielding ((\"name\" . \"main\"))."
  (let ((vars (extract-template-vars template))
        (bindings nil)
        (tpos 0)
        (upos 0))
    (loop
      (let ((open (position #\{ template :start tpos)))
        (cond
          ;; No more variables: remaining literal must match
          ((null open)
           (let ((remaining (subseq template tpos)))
             (if (string= remaining (subseq uri upos))
                 (return (nreverse bindings))
                 (return nil))))
          ;; Match literal prefix before this variable
          (t
           (let ((literal (subseq template tpos open)))
             (unless (and (<= (+ upos (length literal)) (length uri))
                          (string= literal (subseq uri upos (+ upos (length literal)))))
               (return nil))
             (incf upos (length literal)))
           (let* ((close (position #\} template :start (1+ open)))
                  (var (subseq template (1+ open) close))
                  (next-tpos (1+ close))
                  (next-literal-start (position #\{ template :start next-tpos))
                  (next-literal (if next-literal-start
                                    (subseq template next-tpos next-literal-start)
                                    (subseq template next-tpos)))
                  (val-end (if (plusp (length next-literal))
                               (search next-literal uri :start2 upos)
                               (length uri))))
             (declare (ignore var))
             (unless val-end (return nil))
             (push (cons (pop vars) (subseq uri upos val-end)) bindings)
             (setf upos val-end)
             (setf tpos next-tpos))))))))
