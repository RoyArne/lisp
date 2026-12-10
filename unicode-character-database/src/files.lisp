;;;; This is "unicode-character-database/src/files.lisp".

(defpackage #:unicode-character-database.files
  (:use #:common-lisp
        #:unicode-character-database)

  (:local-nicknames (#:output #:unicode.files)
                    (#:table #:unicode.table))

  (:export #:input-pathname
           #:with-input-data-stream)
  
  (:export #:output-pathname
           #:with-table-output-stream
           #:write-tables))

(in-package #:unicode-character-database.files)

;;; ============================================================================
;;; Input Files
;;; ============================================================================

(defun data-directory-pathname ()
  "Return the pathname to the 'data/' directory."
  (asdf:system-relative-pathname (asdf:find-system "unicode-character-database") "../data/"))

(defun input-pathname (filespec)
  "Return the pathname for FILESPEC. The result will be a file or directory in
the 'data/' directory."
  (merge-pathnames filespec (data-directory-pathname)))

(defmacro with-input-data-stream ((stream filespec) &body body)
  `(with-open-file (,stream
                    (input-pathname ,filespec)
                    :direction :input
                    :element-type 'character
                    :external-format :utf-8)
     ,@body))


;;; ============================================================================
;;; Output Files
;;; ============================================================================

(defun path-from-data-directory (pathname)
  "Return a path relative to the 'data/' directory. Note that PATHNAME must point
to a location inside the 'data/' directory."
  (let ((result ""))
    (loop for directory in (subseq (pathname-directory pathname) (length (pathname-directory (data-directory-pathname))))
          do (setf result (concatenate 'string result directory "/")))
    result))

(defun output-pathname (pathname table-name)
  "Return the pathname for TABLE-NAME given PATHNAME.

PATHNAME is the pathname returned by (INPUT-PATHNAME filespec).
TABLE-NAME is a symbol naming the table."
  (output:table-pathname (concatenate 'string
                                      (path-from-data-directory pathname)
                                      (pathname-name pathname) "/"
                                      (string-downcase table-name) ".lisp")))

(defmacro with-table-output-stream ((stream input-pathname table-name) &body body)
  `(with-open-file (,stream
                    (output-pathname ,input-pathname ,table-name)
                    :direction :output
                    :if-exists :supersede
                    :if-does-not-exist :create
                    :external-format :utf-8)
     ,@body))

(defun write-tables (input-pathname names tables)
  (loop for name in names
        for table in tables
        do (with-table-output-stream (stream input-pathname name)
             (table:write-table table stream)))
  t)
