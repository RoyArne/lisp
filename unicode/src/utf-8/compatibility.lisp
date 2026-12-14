;;;; This is "unicode/src/utf-8/compatibility.lisp".

(in-package #:unicode.utf-8)

;;; ============================================================================
;;; Compatibilty functions are defined to interop with SBCL during testing.
;;; ============================================================================

(declaim (ftype (function (string &optional index end-index)
                          octets)
                string-to-octets)

          (ftype (function (octets &optional index end-index)
                          string)
                 octets-to-string))

(defun string-to-octets (string &optional (start 0) end)
  "Encodes string as an octet vector through sb-ext:string-to-octets."
  (coerce (sb-ext:string-to-octets string :start start :end end :external-format :utf-8)
          'octets))

(defun octets-to-string (vector &optional (start 0) end)
  "Decodes the octet vector into a string through sb-ext:string-to-octets."
  (sb-ext:octets-to-string vector :start start :end end :external-format :utf-8))


(defun to-character (object)
  "Return object as a common lisp character. Object may be a

· common-lisp:string,
· common-lisp:character,
· common-lisp:list where each element is a code point or a character,
· code-point, or an
· octets vector.

If the given object is a sequence of some sort, then the returned object is a
list of characters."
  (etypecase object
    (common-lisp:string (map 'list
                             (lambda (c)
                               c)
                             object))
    (common-lisp:character object)
    (common-lisp:list (mapcar (lambda (c)
                                (etypecase c
                                  (common-lisp:character c)
                                  (code-point:code-point (code-char c))))
                              object))
    (code-point:code-point (code-char object))
    (octets (to-character (octets-to-string object)))
    (common-lisp:vector (to-character (octets-to-string (coerce object 'octets))))))

(defun to-code-point (object)
  "Return object as a code point. Object may be a

· common-lisp:string,
· common-lisp:character,
· common-lisp:list where each element is a code point or a character,
· code-point, or an
· octets vector.

If the given object is a sequence of some sort, then the returned object is a
list of code points."
  (etypecase object
    (common-lisp:string (map 'list
                             (lambda (c)
                               (char-code c))
                             object))
    (common-lisp:character (char-code object))
    (common-lisp:list (mapcar (lambda (c)
                                (etypecase c
                                  (common-lisp:character (char-code c))
                                  (code-point:code-point c)))
                              object))
    (code-point:code-point object)
    (octets (to-code-point (octets-to-string object)))
    (common-lisp:vector (to-code-point (octets-to-string (coerce object 'octets))))))

(defun to-string (object)
  "Return object as a common lisp string. Object may be a

· common-lisp:string,
· common-lisp:character,
· common-lisp:list where each element is a code point or a character,
· code-point, or an
· octets vector."
  (etypecase object
    (common-lisp:string object)
    (common-lisp:character (string object))
    (common-lisp:list (map 'string
                           (lambda (c)
                             (etypecase c
                               (common-lisp:character c)
                               (code-point:code-point (code-char c))))
                           object))
    (code-point:code-point (string (code-char object)))
    (octets (octets-to-string object))
    (common-lisp:vector (octets-to-string (coerce object 'octets)))))

(defun to-octets (object)
  "Return object as an octet vector. Object may be a

· common-lisp:string,
· common-lisp:character,
· common-lisp:list where each element is a code point or a character,
· code-point, or an
· octets vector."
  (etypecase object
    (common-lisp:string (string-to-octets object))
    (common-lisp:character (let ((octets (make-octets (encoded-length (char-code object)))))
                             (encode-code-point (char-code object) octets 0)
                             octets))
    (common-lisp:list (string-to-octets (to-string object)))
    (code-point:code-point (let ((octets (make-octets (encoded-length object))))
                             (encode-code-point object octets 0)
                             octets))
    (octets object)
    (common-lisp:vector (coerce object 'octets))))

(defun to-list (object)
  "Return object as a common lisp list. Object may be a

· common-lisp:string,
· common-lisp:character,
· common-lisp:list where each element is a code point or a character,
· code-point, or an
· octets vector.

The returned object is a list of code points."
  (etypecase object
    (common-lisp:string (map 'list
                             (lambda (c)
                               (char-code c))
                             object))
    (common-lisp:character (list (char-code object)))
    (common-lisp:list (mapcar (lambda (c)
                                (etypecase c
                                  (common-lisp:character (char-code c))
                                  (code-point:code-point c)))
                              object))
    (code-point:code-point (list object))
    (octets (to-list (octets-to-string object)))
    (common-lisp:vector (to-list (octets-to-string (coerce object 'octets))))))
