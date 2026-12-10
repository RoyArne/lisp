
(defpackage #:unicode-character-database.parser
  (:use #:common-lisp
        #:unicode-character-database)
  
  (:local-nicknames (#:files #:unicode-character-database.files)
                    (#:code-point #:unicode.code-point)
                    (#:utf-8 #:unicode.utf-8)
                    (#:table #:unicode.table)
                    (#:vector #:system.sequence.vector))

  (:export #:lookup-data
           #:filespec-of
           #:field-names-of
           #:field-number
           #:field
           #:distinct-values
           #:data-part
           #:data-lines
           #:filter-lines
           #:sort-lines)

  (:export #:write-property-tables
           #:write-property-maps
           #:write-code-point-maps
           #:write-string-maps)

  (:export #:define-source
           #:code-point-field)

  (:export #:parse-code-point
           #:parse-range
           #:parse-sequence
           #:parse-code-point-field
           #:parse-symbol-name
           #:parse-keyword
           #:parse-symbol)
  
  (:export #:code-point-field-to-octets
           #:code-point-field=
           #:code-point-field<
           #:code-point-field>))

(in-package #:unicode-character-database.parser)

;;; ============================================================================
;;; The UNICODE-CHARACTER-DATA Class
;;; ============================================================================

(defgeneric filespec-of (unicode-character-data))
(defgeneric field-names-of (unicode-character-data))
(defgeneric parser-function-of (unicode-character-data))
(defgeneric data-parts-of (unicode-character-data))

(defclass unicode-character-data ()
  ((filespec :reader filespec-of
             :initarg :filespec
             :initform ""
             :type string)
   (field-names :reader field-names-of
                :initarg :field-names
                :initform '()
                :type list)
   (parser-function :reader parser-function-of
                    :initarg :parser-function
                    :initform 'identity
                    :type (or symbol function))
   (preprocessor-function :reader preprocessor-function-of
                          :initarg :preprocessor-function
                          :initform 'identity
                          :type (or symbol function))
   (data-parts :reader data-parts-of
               :initarg :data-parts
               :initform '()
               :type list))
  (:documentation
   "The UNICODE-CHARACTER-DATA class defines how a file in the Unicode Character
Database is processed and stored.

Instances are created by the DEFINE-SOURCE macro and stored in the
*UNICODE-CHARACTER-DATA* hash-table using its FILESPEC slot as a key.

The FILESPEC slot is a FILESPEC suitable for passing to FILES:INPUT-PATHNAME.

FIELD-NAMES hold a list of names (symbols) for the fields in this data
file. The first field is always named CODE-POINT-FIELD.

PARSER-FUNCTION is a function that accepts a list of fields as its argument,
and returns a list of fields as its result. The initial code point field is
never included in the argument.

PREPROCESSOR-FUNCTION is a function that accepts a list of lines as its
argument, and returns a list of lines. Each line is a list of fields,
including the code point field, and it is applied before the PARSER-FUNCTION.

DATA-PARTS is a association list of parts, where each part is a list where
the first element is the part number. Remaining elements are the lines of that
part."))

(defmethod print-object ((data unicode-character-data) stream)
  (print-unreadable-object (data stream :type t)
    (with-slots (filespec data-parts) data
      (format stream "~S ~S"
              filespec
              (loop for part in data-parts
                    summing (length (rest part)))))))

;;; ============================================================================
;;; Code Point Fields
;;; ============================================================================
;;;
;;; Generally, the first field of every line is a code point field.
;;;
;;; · code points are written as four to six hexadecimal digits.
;;;
;;;   examples: "0032", "F0164", and "10FFFD".
;;;
;;; · ranges are written as two code points separated by "..".
;;;
;;;   example: "0032..A0332".
;;;
;;; · sequences are written as two or more code points separated by " ".
;;;
;;;   example: "0032 00F5 01A9 1166 BD022".

(deftype code-point-field ()
  `(or code-point:code-point code-point:range list))

(declaim (ftype (function (t)
                          boolean)
                code-point-field?)

         (ftype (function (list)
                          code-point-field)
                code-point-field))

(defun code-point-field? (object)
  (typecase object
    (code-point:code-point t)
    (code-point:range t)
    (list (every (lambda (elt) (typep elt 'code-point:code-point)) object))))

(defun code-point-field (line)
  (first line))


;;; ============================================================================
;;; Parsing Code Point Fields
;;; ============================================================================
;;;
;;; The PARSE-CODE-POINT-FIELD function is used to parse the first field of
;;; every file in the Unicode Character Database.

(declaim (ftype (function (string &optional vector:index vector:end-index)
                          code-point:code-point)
                parse-code-point)

         (ftype (function (string)
                          code-point:range)
                parse-range)

         (ftype (function (string)
                          list)
                parse-sequence)

         (ftype (function (string)
                          code-point-field)
                parse-code-point-field)

         (ftype (function (code-point-field)
                          utf-8:octets)
                code-point-field-to-octets))

(defun parse-code-point (field &optional (start 0) end)
  "Parse FIELD between START and END as a hecadecimal number."
  (coerce (parse-integer field :start start :end end :radix 16) 'code-point:code-point))

(defun parse-range (field)
  "Parse FIELD as a range of code points in the format
<hexadecimal number>..<hecadecimal number>."
  (let ((end (loop for i from 0 below (length field)
	           while (digit-char-p (char field i) 16)
	           finally (return i))))
    (code-point:make-range (parse-code-point field 0 end)
		           (parse-code-point field (+ end 2)))))

(defun parse-sequence (field)
  "Parse FIELD as a list of space separated hexadecimal numbers."
  (map 'list
       #'parse-code-point
       (split-sequence:split-sequence #\Space field :test #'char= :remove-empty-subseqs t)))

(defun parse-code-point-field (field)
  "Returns either a single code-point, a range, or a list of code-points."
  (cond
    ((search ".." field :test #'string=)
     (parse-range field))
    ((find #\Space field :test #'char=)
     (parse-sequence field))
    (t
     (parse-code-point field))))

(defun code-point-field-to-octets (field)
  "Returns an octet vector corresponding to the code point(s) in field."
  (flet ((encode (code-point)
           (let ((octets (utf-8:make-octets (utf-8:encoded-length code-point))))
             (utf-8:encode-code-point code-point octets 0)
             octets)))
    (etypecase field
      (code-point:code-point (encode field))
      (code-point:range (apply 'concatenate
                               'utf-8:octets
                               (loop for code-point from (code-point:range-start field) upto (code-point:range-end field)
                                     collect (encode code-point))))
       (list (apply 'concatenate 'utf-8:octets (mapcar #'encode field))))))


;;; ============================================================================
;;; Comparing Code Point Fields
;;; ============================================================================
;;;
;;; The CODE-POINT-FIELD< function ensures that our data is sorted by code
;;; point field in ascending order. Our tables (from the #:unicode.table
;;; package) requires that we build them from lowest to highest code point, or
;;; our lookup functions will produce wrong results.
;;;
;;; The other comparison functions are provided for completeness. 

(declaim (ftype (function (list)
                          code-point:code-point)
                sequence-start
                sequence-end)

         (ftype (function (code-point-field code-point-field)
                          boolean)
                code-point-field=
                code-point-field<
                code-point-field>))

(defun sequence-start (field)
  (first field))

(defun sequence-end (field)
  (first (last field)))

(defun code-point-field= (field1 field2)
  "True if field1 is less than field2."
  (etypecase field1
    (code-point:code-point (etypecase field2
                             (code-point:code-point (= field1 field2))
                             (code-point:range (= field1 (code-point:range-start field2) (code-point:range-end field2)))
                             (list (every (lambda (c) (= c field1)) field2))))
    (code-point:range (etypecase field2
                        (code-point:code-point (= (code-point:range-start field1) (code-point:range-end field1) field2))
                        (code-point:range (and (= (code-point:range-start field1) (code-point:range-start field2))
                                               (= (code-point:range-end field1) (code-point:range-end field2))))
                        (list (and (= (code-point:range-start field1) (sequence-start field2))
                                   (= (code-point:range-end field1) (sequence-end field2))
                                   (= (1+ (- (code-point:range-end field1) (code-point:range-start field1))) (length field2))))))
    (list (etypecase field2 
            (code-point:code-point (every (lambda (c) (= c field2)) field1))
            (code-point:range (and (= (sequence-start field1) (code-point:range-start field2))
                                   (= (sequence-end field1) (code-point:range-end field2))
                                   (= (length field1) (1+ (- (code-point:range-end field2) (code-point:range-start field2))))))
            (list (and (= (length field1) (length field2))
                       (every '= field1 field2)))))))

(defun code-point-field< (field1 field2)
  "True if field1 is less than field2."
  (etypecase field1
    (code-point:code-point (etypecase field2
                             (code-point:code-point (< field1 field2))
                             (code-point:range (code-point:less-than-range? field1 field2))
                             (list (< field1 (sequence-start field2)))))
    (code-point:range (etypecase field2
                        (code-point:code-point (code-point:less-than-range? field1 field2))
                        (code-point:range (code-point:less-than-range? field1 field2))
                        (list (code-point:less-than-range? field1 (sequence-start field2)))))
    (list (etypecase field2
            (code-point:code-point (< (sequence-end field1) field2))
            (code-point:range (code-point:less-than-range? (sequence-end field1) field2))
            (list (< (sequence-end field1) (sequence-start field2)))))))

(defun code-point-field> (field1 field2)
  "True if field1 is greater than field2."
  (etypecase field1
    (code-point:code-point (etypecase field2
                             (code-point:code-point (> field1 field2))
                             (code-point:range (code-point:greater-than-range? field1 field2))
                             (list (> field1 (sequence-end field2)))))
    (code-point:range (etypecase field2
                        (code-point:code-point (code-point:greater-than-range? field1 field2))
                        (code-point:range (code-point:greater-than-range? field1 field2))
                        (list (code-point:greater-than-range? field1 (sequence-end field2)))))
    (list (etypecase field2
            (code-point:code-point (> (sequence-start field1) field2))
            (code-point:range (code-point:greater-than-range? (sequence-start field1) field2))
            (list (> (sequence-start field1) (sequence-end field2)))))))


;;; ============================================================================
;;; Parsing Symbol Fields
;;; ============================================================================

(defun parse-symbol-name (field)
  "Return field as a symbol name: any underscores ('_') are replaced by
hyphens ('-'), converting the result to upper case."
  (string-upcase (substitute #\- #\_ (copy-seq field) :test 'char=)))

(defun parse-keyword (field)
  "Parse field as a keyword."
  (intern (parse-symbol-name field) (find-package "KEYWORD")))

(defun parse-symbol (field &optional (package *package*))
  "Parse field as a symbol."
  ;; FIXME: Do we want to use find-symbol? and signal an error if it is not
  ;;        there?
  (intern (parse-symbol-name field) package))

(defun equals-symbol? (symbol field)
  "True if the symbol name of symbol equals field as returned by
parse-symbol-name."
  (string= (symbol-name symbol) (parse-symbol-name field)))


;;; ============================================================================
;;; Reading Database Files
;;; ============================================================================
;;;
;;; Our data files may have comments and empty lines, and they may be split
;;; into multiple parts by lines with an '@partN' statement.
;;;
;;; Apart from the above, every line consists of a code point field followed
;;; by a number of other fields. There may be a comment following the fields.
;;;
;;; The LOAD-UNICODE-CHARACTER-DATA accepts a UNICODE-CHARACTER-DATA instance,
;;; reads the file specified by the FILESPEC slot, applying and preprocessor
;;; and parser functions defined, before filling in the DATA-PARTS slot.

(defun trim-spaces (text-field)
  "Remove any space characters at the beginning and end of TEXT-FIELD."
  (string-trim '(#\Space) text-field))

(defun strip-comment (line)
  "Remove any comment from the end of LINE. The return value has spaces
removed from the beginning and end."
  (trim-spaces (first (split-sequence:split-sequence #\# line :test 'char=))))

(defun split-fields (line)
  "Return a list of fields. Each field is either a string, or NIL. Zero length
strings are substituted by NIL."
  (loop for text-field in (mapcar 'trim-spaces (split-sequence:split-sequence #\; (strip-comment line) :test 'char=))
        collect (unless (zerop (length text-field))
                  text-field)))

(defun @part? (line)
  "True if LINE begins with the string '@part'."
  (and (stringp line)
       (>= (length line) (length "@part"))
       (string-equal line "@part" :end1 (length "@part"))))

(defun unknown-@-option? (line)
  "True if LINE begins with an '@' character."
  (and (stringp line)
       (>= (length line) (length "@"))
       (char= #\@ (char line 0))))

(defun read-line-ignoring-empty-lines (stream)
  "Return the first non-empty line from STREAM. The returned line is stripped for
comments and any spaces at the beginning and end. Lines containing only
comments are considered empty. Signals an error on end of file."
  (loop for line = (strip-comment (read-line stream))
        while (zerop (length line))
        finally (return line)))

(defun read-data-line (stream &optional (eof-error? t) eof-value)
  "Read one text line from STREAM and return one of the following values:

· the supplied eof-value if we hit end of file without reading any line.

· a list of fields. The first field is a code point field. Remaining fields
  are either strings, or the value NIL for a zero length field.

· a string describing an @ option, for example '@part1'."
  (handler-case
      (let ((line (read-line-ignoring-empty-lines stream)))
        (cond
          ((@part? line)
           line)
          ((unknown-@-option? line)
           (error "There is an unknown @ option in the line~%  ~S." line))
          (t
           (let ((fields (split-fields line)))
             (cons (parse-code-point-field (first fields)) (rest fields))))))
    (end-of-file (condition)
      (if eof-error?
          (error condition)
          eof-value))))

(defun read-data-part (stream)
  "Return a list of fields reads from stream until the next @part. Reads the
entire file if there are no @part statements. Returns an empty list if there
are no lines containing fields before the next @part. This usually happens at
the beginning of a file, where there are only comments preceding the initial
'@part0' statement."
  (loop for fields = (read-data-line stream nil nil)
        while fields
        until (@part? fields)
        collect fields))

(defun read-data-parts (stream &optional (part-number 0))
  "Return a list of parts. Each part is a list where the first element is the
part number (an integer), and remaining elements are lists of fields."
  (let ((parts '()))
    (loop for n = part-number then (1+ n)
          for part = (read-data-part stream)
          do (push (cons n part) parts)
          while (peek-char nil stream nil nil))
    (reverse (remove-if (lambda (part) (null (rest part))) parts))))

(defun preprocess-data-parts (preprocessor-function parts)
  "Applies the preprocessor-function to each part in parts, returning a list of
parts."
  (loop for part in parts
        collect (cons (first part) (funcall preprocessor-function (rest part)))))

(defun parse-data-parts (parser-function parts)
  "Applies the parser-function to each list of fields in every part of
parts. Returns a list of parts. Note that the list of fields passed to the
preprocessor function omits the initial code point field."
  (loop for part in parts
        collect (cons (first part)
                      (loop for fields in (rest part)
                            collect (cons (first fields)
                                          (funcall parser-function (rest fields)))))))

(defgeneric load-unicode-character-data (unicode-character-data)
  (:method ((data unicode-character-data))
    (files:with-input-data-stream (stream (filespec-of data))
      (with-slots (preprocessor-function parser-function data-parts) data
        (setf data-parts
              (parse-data-parts parser-function
                                (preprocess-data-parts preprocessor-function
                                                       (read-data-parts stream))))))
    data))


;;; ============================================================================
;;; The *UNICODE-CHARACTER-DATA* Hash Table
;;; ============================================================================

(defparameter *unicode-character-data* (make-hash-table :test 'equal)
  "A HASH-TABLE of UNICODE-CHARACTER-DATA objects using FILESPECs as keys.")

(defgeneric store-data (unicode-character-data)
  (:method ((data unicode-character-data))
    (setf (gethash (filespec-of data) *unicode-character-data*) data)))

(defgeneric lookup-data (filespec &optional reload?)
  (:method ((filespec string) &optional reload?)
    (let ((data (gethash filespec *unicode-character-data*)))
      (cond
        ((not data)
         (error "There is no unicode-character-data instance for~%  ~S." filespec))
        (t
         (when (or reload?
                   (null (data-parts-of data)))
           (load-unicode-character-data data))
         data)))))

(defgeneric remove-data (filespec)
  (:method ((filespec string))
    (remhash filespec *unicode-character-data*)))


;;; ============================================================================
;;; Declaring Unicode Character Database File Formats
;;; ============================================================================
;;;
;;; We assume that the first field of every line is a code point field. It can
;;; hold a single code point, a range of code points, or a sequence of code
;;; points.
;;;
;;; The DEFINE-SOURCE macro is used to create a UNICODE-CHARACTER-DATA
;;; instance with a parser function for the remaining fields, and opåtionally
;;; a preprocessor function.

(defmacro define-source (filespec (&rest fields) &body options)
  "Syntax:
\(define-source filespec \(&rest fields\) &body options\) → data

Arguments and Values:
filespec—a string.
fields—a list of field definitions.
options—a list of options.
data—a unicode-character-data object.

Description:
Create a UNICODE-CHARACTER-DATA instance for FILESPEC, defining how FIELDS are
parsed and optionally supplying a preprocessor function."
  (let ((line (gensym "LINE"))
        (field (gensym "FIELD"))
        (parser-function (gensym "PARSER-FUNCTION")))
    `(store-data (make-instance 'unicode-character-data
                                :filespec ,filespec
                                :field-names (cons 'code-point-field '(,@(loop for field in (mapcar 'first fields)
                                                                               collect field)))
                                ;; The preprocessor function is applied to parts in order.
                                :preprocessor-function ,(or (second (assoc :preprocessor options))
                                                            ''identity)
                                ;; The line argument to the parser function does not
                                ;; include the initial code point field.
                                :parser-function (lambda (,line)
                                                   (loop for ,field in ,line
                                                         for ,parser-function in
                                                            (list ,@(loop for parser in (mapcar 'second fields)
                                                                          collect (or parser ''identity)))
                                                         collect (unless (zerop (length ,field))
                                                                   (funcall ,parser-function ,field))))))))

;;; ============================================================================
;;; Selecting Database Lines and Fields
;;; ============================================================================

(defgeneric data-part (part-number unicode-character-data)
  (:documentation
   "Return the given PART-NUMBER of UNICODE-CHARACTER-DATA as a list of lines.

UNICODE-CHARACTER-DATA may be a filespec or a unicode-character-data instance.")
  
  (:method ((part-number integer) (filespec string))
    (data-part part-number (lookup-data filespec)))
  
  (:method ((part-number integer) (data unicode-character-data))
    (rest (assoc part-number (data-parts-of data)))))


(defgeneric data-lines (unicode-character-data &rest part-numbers)
  (:documentation
   "Return the given PART-NUMBERS of UNICODE-CHARACTER-DATA as a list of
lines. If no PART-NUMBERS are given then all parts are returned.

UNICODE-CHARACTER-DATA may be a filespec or a unicode-character-data instance.")
  
  (:method ((filespec string) &rest parts)
    (apply 'data-lines (lookup-data filespec) parts))
  
  (:method ((data unicode-character-data) &rest part-numbers)
    (apply 'append
           (if (not part-numbers)
               (mapcar 'rest (data-parts-of data))
               (mapcar (lambda (part-number) (data-part part-number data)) part-numbers)))))

(defgeneric field-number (field-name unicode-character-data)
  (:documentation
   "Return the field number corresponding to FIELD-NAME. If FIELD-NAME is an
integer then FIELD-NAME is returned.

UNICODE-CHARACTER-DATA may be a filespec or a unicode-character-data instance.")
  
  (:method (field-name (filespec string))
    (field-number field-name (lookup-data filespec)))

  (:method ((field-number integer) (data unicode-character-data))
    field-number)

  (:method ((field-name symbol) (data unicode-character-data))
    (or (position field-name (field-names-of data))
        (error "There is no field named~%  ~S~%~
                in~%  ~S."
               arguments...))))

(defgeneric field (field-name line unicode-character-data)
  (:method (field-name line (filespec string))
    (field field-name line (lookup-data filespec)))

  (:method ((field-name symbol) line (data unicode-character-data))
    (field (field-number field-name data) line data))

  (:method ((field-number integer) (line list) (data unicode-character-data))
    (nth field-number line)))

(defgeneric distinct-values (field unicode-character-data &key test key part-numbers)
  (:documentation
   "Return a list of distinct values for the given field.

UNICODE-CHARACTER-DATA may be a filespec, a list of lines, or a
unicode-character-data instance.")
  
  (:method (field (filespec string) &key (test 'eql) (key 'identity) part-numbers)
    (distinct-values field (lookup-data filespec) :test test :key key :part-numbers part-numbers))

  (:method ((field-name symbol) (data unicode-character-data) &key (test 'eql) (key 'identity) part-numbers)
    (distinct-values (field-number field-name data) data :test test :key key :part-numbers part-numbers))
    
  (:method ((field-number integer) (data unicode-character-data) &key (test 'eql) (key 'identity) part-numbers)
    (distinct-values field-number (apply 'data-lines data part-numbers) :test test :key key :part-numbers nil))

  (:method ((field-number integer) (lines list) &key (test 'eql) (key 'identity) part-numbers)
    (check-type part-numbers null)
    (loop with distinct-values = '()
          for line in lines
          do (pushnew (nth field-number line) distinct-values :key key :test test)
          finally (return (reverse distinct-values)))))


(defgeneric filter-lines (value field unicode-character-data &key test key part-numbers)
  (:documentation
   "Return a list of lines where FIELD equals VALUE by the TEST function. KEY is
applied to FIELD if supplied, but not to VALUE.

UNICODE-CHARACTER-DATA may be a filespec, a list of lines, or a
unicode-character-data instance.")
  
  (:method (value field (filespec string) &key (test 'eql) (key 'identity) part-numbers)
    (filter-lines value field (lookup-data filespec) :test test :key key :part-numbers part-numbers))

  (:method (value (field-name symbol) (data unicode-character-data) &key (test 'eql) (key 'identity) part-numbers)
    (filter-lines value (field-number field-name data) data :test test :key key :part-numbers part-numbers))
    
  (:method (value (field-number integer) (data unicode-character-data) &key (test 'eql) (key 'identity) part-numbers)
    (filter-lines value field-number (apply 'data-lines data part-numbers) :test test :key key :part-numbers nil))

  (:method (value (field-number integer) (lines list) &key (test 'eql) (key 'identity) part-numbers)
    (check-type part-numbers null)
    (loop for line in lines
          when (funcall test value (funcall key (nth field-number line)))
          collect line)))

(defgeneric sort-lines (unicode-character-data &key field test part-numbers)
  (:documentation
   "Return a list of lines sorted by FIELD according to TEST.

The default is to sort lines by code point field in ascending order.

UNICODE-CHARACTER-DATA may be a filespec, a list of lines, or a
unicode-character-data instance.")
  
  (:method ((filespec string) &key (field 'code-point-field) (test 'code-point-field<) part-numbers)
    (sort-lines (lookup-data filespec) :field field :test test :part-numbers part-numbers))

  (:method ((data unicode-character-data) &key (field 'code-point-field) (test 'code-point-field<) part-numbers)
    (check-type field (or symbol (integer 0 *)))
    (sort-lines (apply 'data-lines data part-numbers) :field (field-number field data) :test test :part-numbers nil))

  (:method ((lines list) &key (field 0) (test 'code-point-field<) part-numbers)
    (check-type part-numbers null)
    (check-type field (integer 0 *))
    (sort (copy-seq lines) test :key (lambda (line) (nth field line)))))


(defgeneric write-property-tables (field property-names unicode-character-data &key test)
  (:documentation
   "Write one PROPERTY-TABLE structure for each value in PROPERTY-NAMES to a file
in a subdirectory of the 'data/' directory in the unicode system.

The directory name is taken from the UNICODE-CHARACTER-DATA instances FILESPEC
slot, filenames are taken from the values in PROPERTY-NAMES.

For example, the filespec 'UCD/PropList.txt' will create files in the
'data/UCD/PropList/' directory. The PROPERTY-NAMES for that file includes
'white-space', which produces the filename 'wite-space.lisp' \(i.e.
'data/UCD/PropList/white-space.lisp' in the unicode system)\.

When creating the tables, values are found in the specified FIELD of each line
and the code point field of that line is written to the table.

The TEST function is used to compare the two values; the default is EQL. It is
assumed that values are symbols, but they don't have to be. Do note that
values are expected to be symbols for the purpose of creating filenames.

WRITE-PROPERTY-TABLES is intended to write PROPERTY-TABLE structures that will
be used by predicate functions to check if a code point has some property.")

  (:method (field (property-name symbol) data &key (test 'eql))
    (write-property-tables field (list property-name) data :test test))
  
  (:method (field (property-names list) (filespec string) &key (test 'eql))
    (write-property-tables field property-names (lookup-data filespec) :test test))

  (:method (field  (property-names list) (data unicode-character-data) &key (test 'eql))
    (files:write-tables (files:input-pathname (filespec-of data))
                        property-names
                        (mapcar (lambda (property-name)
                                  (table:construct-property-table (property-name)
                                    (loop for code-point in (mapcar 'code-point-field
                                                                    (sort-lines (filter-lines property-name
                                                                                              field
                                                                                              data
                                                                                              :test test)))
                                          do (table:add-entry code-point))))
                                property-names))))


(defgeneric write-property-maps (field-names unicode-character-data &key test)
  (:documentation
   "Write one PROPERTY-MAP structure for each name in FIELD-NAMES to a file
in a subdirectory of the 'data/' directory in the unicode system.

The directory name is taken from the UNICODE-CHARACTER-DATA instances FILESPEC
slot, filenames are taken from the values in FIELD-NAMES.

For example, the filespec 'UCD/HangulSyllableType.txt' will create files in
the 'data/UCD/HangulSyllableType/' directory. The FIELD-NAMES for that file
includes only 'hangul-syllable-type', which produces the filename
'hangul-syllable-type.lisp' \(i.e.
'data/UCD/HangulSyllableType/hangul-syllable-type.lisp' in the unicode
system\).

A property map is constructed for every named field, mapping code points to
the values of that field. Code points that map to a value of nil are never
included in the output.")
  
  (:method ((field-name symbol) data &key (test 'eql))
    (write-property-maps (list field-name) data :test test))

  (:method ((field-names list) (filespec string) &key (test 'eql))
    (write-property-maps field-names (lookup-data filespec) :test test))

  (:method ((field-names list) (data unicode-character-data) &key (test 'eql))
    (files:write-tables (files:input-pathname (filespec-of data))
                        field-names
                        (mapcar (lambda (field-name)
                                  (table:construct-property-map (:test test)
                                    (loop with n = (field-number field-name data)
                                          for line in (sort-lines (data-lines data))
                                          for field = (nth n line)
                                          when field
                                          do (table:add-entry (code-point-field line) field))))
                                field-names))))


(defgeneric write-code-point-maps (field-names unicode-character-data)
  (:documentation
   "Write code point maps for each named field.

A code point map is constructed for every named field, mapping code points to
code point values of that field.

Code points that map to fields with a value of nil are never included in the
output.

The output filename is computed from the given unicode character datas
filespec slot and the field name.")

  (:method ((field-name symbol) data)
    (write-code-point-maps (list field-name) data))

  (:method ((field-names list) (filespec string))
    (write-code-point-maps field-names (lookup-data filespec)))

  (:method ((field-names list) (data unicode-character-data))
    (files:write-tables (files:input-pathname (filespec-of data))
                        field-names
                        (mapcar (lambda (field-name)
                                  (table:construct-code-point-map ()
                                    (loop with n = (field-number field-name data)
                                          for line in (sort-lines (data-lines data))
                                          for field = (nth n line)
                                          when field
                                          do (table:add-entry (code-point-field line) field))))
                                field-names))))

(defgeneric write-string-maps (field-names unicode-character-data)
  (:documentation
   "Write string maps for each named field.

A string map is constructed for every named field, mapping code points to
the octet sequences of that field.

Code points that map to fields with a value of nil are never included in the
output.

The output filename is computed from the given unicode character datas
filespec slot and the field name.")

  (:method ((field-name symbol) data)
    (write-string-maps (list field-name) data))

  (:method ((field-names list) (filespec string))
    (write-string-maps field-names (lookup-data filespec)))

  (:method ((field-names list) (data unicode-character-data))
    (files:write-tables (files:input-pathname (filespec-of data))
                        field-names
                        (mapcar (lambda (field-name)
                                  (table:construct-string-map ()
                                    (loop with n = (field-number field-name data)
                                          for line in (sort-lines (data-lines data))
                                          for field = (nth n line)
                                          when field
                                          do (table:add-entry (code-point-field line) field))))
                                field-names))))

