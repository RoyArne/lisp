
(defpackage #:unicode-character-database.normalizationtest
  (:use #:common-lisp
        #:unicode-character-database)
  
  (:local-nicknames (#:files #:unicode-character-database.files)
                    (#:parser #:unicode-character-database.parser)
                    (#:code-point #:unicode.code-point)
                    (#:utf-8 #:unicode.utf-8)
                    (#:table #:unicode.table)
                    (#:normalize #:unicode.normalization))

  (:export #:run-tests
           #:nfc-conforms?
           #:nfd-conforms?
           #:nfkc-conforms?
           #:nfkd-conforms?))

(in-package #:unicode-character-database.normalizationtest)

(parser:define-source "UCD/NormalizationTest.txt"
    ((c2)
     (c3)
     (c4)
     (c5))
  (:preprocessor (lambda (lines)
                   (loop for line in lines
                         collect (cons (parser:code-point-field-to-octets (first line))
                                       (mapcar (lambda (field)
                                                 (if (null field)
                                                     utf-8:*empty*
                                                     (parser:code-point-field-to-octets (parser:parse-code-point-field field))))
                                               (rest line)))))))
                   

(defun text (field)
  (utf-8:octets-to-string (etypecase field
                            (vector (coerce field 'utf-8:octets))
                            (list (parser:code-point-field-to-octets field))
                            (integer (parser:code-point-field-to-octets field)))))

(defun code-points (field)
  (etypecase field
    (vector (loop with octets = (coerce field 'utf-8:octets)
                  with i = 0
                  while (< i (length octets))
                  collect (multiple-value-bind (code-point next)
                              (utf-8:decode-code-point octets i)
                            (setf i next)
                            code-point)))
    (list field)
    (integer (list field))))

(defun utf-8 (field)
  (etypecase field
    (string (utf-8:string-to-octets field))
    (vector (coerce field 'utf-8:octets))
    (integer (parser:code-point-field-to-octets field))
    (list (parser:code-point-field-to-octets field))))

(defun to-hex (field)
  (pprint-logical-block (*standard-output* (code-points field) :prefix "(" :suffix ")")
    (loop (pprint-exit-if-list-exhausted)
          (format *standard-output* "~X " (pprint-pop)))))

(defun c1 (line)
  (first line))

(defun c2 (line)
  (second line))

(defun c3 (line)
  (third line))

(defun c4 (line)
  (fourth line))

(defun c5 (line)
  (fifth line))

;; 1. The following invariants must be true for all conformant implementations
;; #
;; # 2. For every code point X assigned in this version of Unicode that is not specifically
;; #    listed in Part 1, the following invariants must be true for all conformant
;; #    implementations:
;; #
;; #      X == toNFC(X) == toNFD(X) == toNFKC(X) == toNFKD(X)


(defun test/report (fn-name expected-name expected from-name from result)
  (unless (utf-8:octets= expected result)
    (format t "~A ≠ (~A ~A): ~S ≠ ~S ← (~A ~S)~%" 
            expected-name fn-name from-name
            (code-points expected) (code-points result) fn-name (code-points from))))

(defun test-nfc (line &optional (fn 'normalize:to-nfc))
  (destructuring-bind (c1 c2 c3 c4 c5)
      line
    (let ((nfc-c1 (funcall fn c1))
          (nfc-c2 (funcall fn c2))
          (nfc-c3 (funcall fn c3)))
      ;; c2 ==  toNFC(c1) ==  toNFC(c2) ==  toNFC(c3)
      (test/report "to-nfc" "c2" c2 "c1" c1 nfc-c1)
      (test/report "to-nfc" "c2" c2 "c2" c2 nfc-c2)
      (test/report "to-nfc" "c2" c2 "c3" c3 nfc-c3))
    (let ((nfc-c4 (funcall fn c4))
          (nfc-c5 (funcall fn c5)))
      ;; c4 ==  toNFC(c4) ==  toNFC(c5)
      (test/report "to-nfc" "c4" c4 "c4" c4 nfc-c4)
      (test/report "to-nfc" "c4" c4 "c5" c5 nfc-c5))))

(defun test-nfd (line &optional (fn 'normalize:to-nfd))
  (destructuring-bind (c1 c2 c3 c4 c5)
      line
    (let ((nfd-c1 (funcall fn c1))
          (nfd-c2 (funcall fn c2))
          (nfd-c3 (funcall fn c3)))
      ;; c3 ==  toNFD(c1) ==  toNFD(c2) ==  toNFD(c3)
      (test/report "to-nfd" "c3" c3 "c1" c1 nfd-c1)
      (test/report "to-nfd" "c3" c3 "c2" c2 nfd-c2)
      (test/report "to-nfd" "c3" c3 "c3" c3 nfd-c3))
    (let ((nfd-c4 (funcall fn c4))
          (nfd-c5 (funcall fn c5)))
      ;; c5 ==  toNFD(c4) ==  toNFD(c5)
      (test/report "to-nfd" "c5" c5 "c4" c4 nfd-c4)
      (test/report "to-nfd" "c5" c5 "c5" c5 nfd-c5))))

(defun test-nfkc (line &optional (fn 'normalize:to-nfkc))
  (destructuring-bind (c1 c2 c3 c4 c5)
      line
    (let ((nfkc-c1 (funcall fn c1))
          (nfkc-c2 (funcall fn c2))
          (nfkc-c3 (funcall fn c3))
          (nfkc-c4 (funcall fn c4))
          (nfkc-c5 (funcall fn c5)))
      ;; c4 == toNFKC(c1) == toNFKC(c2) == toNFKC(c3) == toNFKC(c4) == toNFKC(c5)
      (test/report "to-nfkc" "c4" c4 "c1" c1 nfkc-c1)
      (test/report "to-nfkc" "c4" c4 "c2" c2 nfkc-c2)
      (test/report "to-nfkc" "c4" c4 "c3" c3 nfkc-c3)
      (test/report "to-nfkc" "c4" c4 "c4" c4 nfkc-c4)
      (test/report "to-nfkc" "c4" c4 "c5" c5 nfkc-c5))))

(defun test-nfkd (line &optional (fn 'normalize:to-nfkd))
  (destructuring-bind (c1 c2 c3 c4 c5)
      line
    (let ((nfkd-c1 (funcall fn c1))
          (nfkd-c2 (funcall fn c2))
          (nfkd-c3 (funcall fn c3))
          (nfkd-c4 (funcall fn c4))
          (nfkd-c5 (funcall fn c5)))
      ;; c5 == toNFKD(c1) == toNFKD(c2) == toNFKD(c3) == toNFKD(c4) == toNFKD(c5)
      (test/report "to-nfkd" "c5" c5 "c1" c1 nfkd-c1)
      (test/report "to-nfkd" "c5" c5 "c2" c2 nfkd-c2)
      (test/report "to-nfkd" "c5" c5 "c3" c3 nfkd-c3)
      (test/report "to-nfkd" "c5" c5 "c4" c4 nfkd-c4)
      (test/report "to-nfkd" "c5" c5 "c5" c5 nfkd-c5))))

(defun run-tests (&key (functions '(test-nfc test-nfd test-nfkc test-nfkd)) (parts '(1 2 3 4 5 6)))
  (loop for function in functions
        do (loop initially (format t "Testing ~S.~%" function)
                 for part in parts
                 do (loop for line in (parser:data-part part "UCD/NormalizationTest.txt")
                          do (funcall function line))
                 finally (format t "~S done.~%" function))))
