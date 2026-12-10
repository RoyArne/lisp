;;;; This is "unicode-character-database/src/ucd/unicodedata.lisp".

(defpackage #:unicode-character-database.unicodedata
  (:use #:common-lisp
        #:unicode-character-database)
  
  (:local-nicknames (#:files #:unicode-character-database.files)
                    (#:parser #:unicode-character-database.parser)
                    (#:derived #:unicode-character-database.derivednormalizationprops)
                    (#:code-point #:unicode.code-point)
                    (#:utf-8 #:unicode.utf-8)
                    (#:table #:unicode.table))

  ;; We import all the symbols in the #:unicode package that relate to
  ;; 'UCD/UnicodeData.txt', even if they are not used here.
  (:import-from #:unicode
                #:mirrored?
                #:general-category-of
                #:decimal-digit-value-of
                #:digit-value-of
                #:numeric-value-of
                #:uppercase-of
                #:lowercase-of
                #:titlecase-of
                #:character-name-of
                #:canonical-combining-class-of
                #:bidirectional-category-of
                #:canonical-decomposition-of
                #:compatibility-decomposition-of
                #:primary-composite-of)
  
  (:import-from #:unicode
                #:mirrored)
  
  (:import-from #:unicode
                #:letter-uppercase
                #:letter-lowercase
                #:letter-titlecase
                #:letter-modifier
                #:letter-other
                #:mark-non-spacing
                #:mark-spacing-combining
                #:mark-enclosing
                #:number-decimal-digit
                #:number-letter
                #:number-other
                #:punctuation-connector
                #:punctuation-dash
                #:punctuation-open
                #:punctuation-close
                #:punctuation-initial-quote
                #:punctuation-final-quote
                #:punctuation-other
                #:symbol-math
                #:symbol-currency
                #:symbol-modifier
                #:symbol-other
                #:separator-space
                #:separator-line
                #:separator-paragraph
                #:other-control
                #:other-format
                #:other-surrogate
                #:other-private-use
                #:other-not-assigned)

  (:export #:write-unicodedata))

(in-package #:unicode-character-database.unicodedata)



;;; ============================================================================
;;; Constructing Full Decomposition Mappings from UCD/UnicodeData.txt
;;; ============================================================================

(defun full-decomposition (property-map mapping)
  ;; Recursively expand the given mapping, i.e. for each code point in the
  ;; MAPPING list look up its mapping list. If there is one, call
  ;; FULL-DECOMPOSITION on it. Finally return a list of the full decomposition
  ;; mapping.
  (reduce #'nconc
          (loop for code-point in mapping
                for vector = (utf-8:make-octets (utf-8:encoded-length code-point))
                do (utf-8:encode-code-point code-point vector 0)
                collect (or (full-decomposition property-map (table:property-mapping-of vector 0 property-map))
                            (list code-point)))))

(defun full-decomposition-map (property-map)
  ;; Build a full decomposition string map from the given property map.
  (labels ((encode-code-points (list)
             (loop with octets = (utf-8:make-octets (reduce '+ (mapcar 'utf-8:encoded-length list)))
                   for code-point in list
                   for next = (utf-8:encode-code-point code-point octets 0) then (utf-8:encode-code-point code-point octets next)
                   finally (return octets)))
           (add-bucket (bucket entry-size)
             (loop for i from 0 below (length bucket) by entry-size
                   collect (cons (utf-8:decode-code-point bucket i)
                                 (encode-code-points (full-decomposition property-map
                                                                         (table:property-mapping-of bucket i property-map)))))))
    (let ((entries (append (add-bucket (aref (table::property-map-from property-map) 0) 1)
                           (add-bucket (aref (table::property-map-from property-map) 1) 2)
                           (add-bucket (aref (table::property-map-from property-map) 2) 3)
                           (add-bucket (aref (table::property-map-from property-map) 3) 4))))
      (table:construct-string-map ()
        (loop for entry in entries
              do (table:add-entry (first entry) (rest entry)))))))

(defun canonical-decomposition? (decomposition-mapping)
  (eql (first decomposition-mapping) 'canonical))

(defun compatibility-decomposition? (decomposition-mapping)
  (or (canonical-decomposition? decomposition-mapping)
      (eql (first decomposition-mapping) 'compatibility)))

(defun initial-decomposition-map (&optional (include-mapping? 'canonical-decomposition?))
  ;; Build a property map that will be passed to FULL-DECOMPOSITION-MAP. The
  ;; code points mappings included depends on the INCLUDE-MAPPING?
  ;; predicate. CANONICAL-DECOMPOSITION? (the default) builds a canonical
  ;; decomposition map, otherwise pass COMPATIBILITY-DECOMPOSITION?.
  ;;
  ;; Note that the value being mapped to here is a list of code points. In the
  ;; final canonical/compatibility decomposition maps the values being mapped
  ;; to are strings (vectors utf-8 octets),
  (table:construct-property-map (:test 'eql)
    (loop with n = (parser:field-number 'decomposition-mapping "UCD/UnicodeData.txt")
          for line in (parser:data-lines "UCD/UnicodeData.txt")
          for mapping = (nth n line)
          when (funcall include-mapping? mapping)
          do (table:add-entry (parser:code-point-field line) (rest mapping)))))

(defun canonical-decomposition-mapping ()
  (full-decomposition-map (initial-decomposition-map 'canonical-decomposition?)))

(defun compatibility-decomposition-mapping ()
  (full-decomposition-map (initial-decomposition-map 'compatibility-decomposition?)))


;;; ============================================================================
;;; Constructing Primary Composites
;;; ============================================================================

(defun primary-composites ()
  ;; For any given version of the Unicode Standard, the list of primary
  ;; composites can be computed by extracting all canonical decomposable
  ;; characters from UnicodeData.txt in the Unicode Character Database, adding
  ;; the list of precomposed Hangul syllables (D132), and subtracting the list
  ;; of Full Composition Exclusions.
  (files:with-table-output-stream (stream (files:input-pathname "UCD/UnicodeData.txt") 'primary-composites)
    (let ((exclusions (derived:full-composition-exclusion)))
      (loop for line in (parser:data-lines "UCD/UnicodeData.txt")
            for code-point = (parser:code-point-field line)
            for decomposition-mapping = (parser:field 'decomposition-mapping line "UCD/UnicodeData.txt")
            do (when (canonical-decomposition? decomposition-mapping)
                 (unless (find code-point exclusions :test 'code-point:in-range?)
                   (format stream "~S~%"
                           (list (second decomposition-mapping)
                                 (third decomposition-mapping)
                                 code-point))))))))

;;; ============================================================================
;;; Preprocessing UCD/UnicodeData.txt
;;; ============================================================================

(defun preprocess-unicodedata (lines)
  ;; The 'UCD/UnicodeData.txt' file have some irregular lines:
  ;;
  ;; Code point ranges are defined by two consequtive lines where the first
  ;; line contains the start of the range and the second the end.
  ;;
  ;; These line pairs are distinguished by their name field (field 1) which
  ;; contains the strings ', First>' and ', Last'.
  ;;
  ;; We define a few helper functions to pick out these lines and combine them
  ;; into a single line.
  (labels ((range-start? (field)
             (search ", First>" field :test #'string-equal))
           (range-end? (field)
             (search ", Last" field :test #'string-equal))
           (make-name (field)
             (concatenate 'string (subseq field 0 (search "," field :test #'string=)) ">"))
           (make-line (start-line end-line)
             (cons (code-point:make-range (first start-line)
                                          (first end-line))
                   (cons (make-name (second start-line))
                         (rest (rest start-line))))))
    ;; We remove code points that are in the surrogate range.
    (remove-if #'code-point:in-surrogate-range?
               (loop with start-line = '()
                     for line in lines
                     for name = (nth 1 line)
                     when (range-start? name) do (setf start-line line)
                     unless start-line collect line
                     when (range-end? name) collect (make-line start-line line)
                     when (range-end? name) do (setf start-line '()))
               :key #'first)))

(defparameter *general-categories*
  '(("LU" letter-uppercase)
    ("LL" letter-lowercase)
    ("LT" letter-titlecase)
    ("LM" letter-modifier)
    ("LO" letter-other)

    ("MN" mark-non-spacing)
    ("MC" mark-spacing-combining)
    ("ME" mark-enclosing)

    ("ND" number-decimal-digit)
    ("NL" number-letter)
    ("NO" number-other)

    ("PC" punctuation-connector)
    ("PD" punctuation-dash)
    ("PS" punctuation-open)
    ("PE" punctuation-close)
    ("PI" punctuation-initial-quote)
    ("PF" punctuation-final-quote)
    ("PO" punctuation-other)

    ("SM" symbol-math)
    ("SC" symbol-currency)
    ("SK" symbol-modifier)
    ("SO" symbol-other)

    ("ZS" separator-space)
    ("ZL" separator-line)
    ("ZP" separator-paragraph)
    
    ("CC" other-control)
    ("CF" other-format)
    ("CS" other-surrogate)
    ("CO" other-private-use)
    ("CN" other-not-assigned)))

(parser:define-source "UCD/UnicodeData.txt"
    ((name 'utf-8:string-to-octets)
     (general-category (lambda (field)
                         ;; General category is a symbol using a long form name of the one in
                         ;; UnicodeData.txt. For example, "SM" becomes symbol-math.
                         (or (second (find field *general-categories* :test 'string-equal :key 'first))
                             (error "There is no general category matching~%  ~S." field))))
     (canonical-combining-class 'parse-integer)
     (bidirectional-category 'utf-8:string-to-octets)
     (decomposition-mapping (lambda (field)
                              ;; Compatibility mapping fields are prefixed '<compat> '.
                              (if (char= #\< (char field 0))
                                  (cons 'compatibility
                                        (parser:parse-sequence (subseq field (1+ (position #\> field :test 'char=)))))
                                  (cons 'canonical
                                        (parser:parse-sequence field)))))
     (decimal-digit-value 'parse-integer)
     (digit-value 'parse-integer)
     (numeric-value (lambda (field)
                      (let ((split (position #\/ field :test #'char=)))
                        (if split
                            (/ (parse-integer field :start 0 :end split)
                               (parse-integer field :start (1+ split)))
                            (parse-integer field)))))
     (mirrored (lambda (field)
                 (cond
                   ((char-equal #\Y (char field 0)) 'mirrored)
                   ((char-equal #\N (char field 0)) nil)
                   (t (error "The value for mirrored~%  ~A~%is not 'Y' or 'N'." field)))))
     (unicode-1.0-name)
     (comment-field)
     (uppercase-mapping 'parser:parse-code-point-field)
     (lowercase-mapping 'parser:parse-code-point-field)
     (titlecase-mapping 'parser:parse-code-point-field))
  (:preprocessor 'preprocess-unicodedata))

;; (parser:define-source "UCD/UnicodeData.txt"
;;     (…)
;;   (:preprocessor …)
;;   (:property-tables 'mirrored '(mirrored))
;;   (:property-maps '(general-category))
;;   (:property-maps '(canonical-combining-class decimal-digit-value digit-value numeric-value) :test '=)
;;   (:string-maps '(name bidirectional-category))
;;   (:code-point-maps '(lowercase-mapping uppercase-mapping titlecase-mapping))
;;   (:string-map 'decomposition-mapping 'canonical-decomposition-mapping)
;;   (:string-map 'compatibility-decomposition-mapping 'compatibility-decomposition-mapping))

(defun write-unicodedata ()
  (parser:write-property-tables 'mirrored '(mirrored) "UCD/UnicodeData.txt")
  (parser:write-property-maps '(general-category) "UCD/UnicodeData.txt")
  (parser:write-property-maps '(canonical-combining-class decimal-digit-value digit-value numeric-value) "UCD/UnicodeData.txt" :test '=)
  (parser:write-string-maps '(name bidirectional-category) "UCD/UnicodeData.txt")
  (parser:write-code-point-maps '(lowercase-mapping uppercase-mapping titlecase-mapping) "UCD/UnicodeData.txt")
  (files:with-table-output-stream (stream (files:input-pathname "UCD/UnicodeData.txt") 'canonical-decomposition-mapping)
    (table:write-table (canonical-decomposition-mapping) stream))
  (files:with-table-output-stream (stream (files:input-pathname "UCD/UnicodeData.txt") 'compatibility-decomposition-mapping)
    (table:write-table (compatibility-decomposition-mapping) stream))
  (primary-composites))

