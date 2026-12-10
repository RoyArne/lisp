;;;; This is "unicode/src/table/ucd/hangulsyllabletype.lisp
;;;;
;;;; "hangulsyllabletype.lisp" defines the hangul syllable type property map
;;;; for data in "UCD/HangulSyllableType.txt" in the Unicode Character
;;;; Database.

(in-package #:unicode.table)

;;; ============================================================================
;;; Property Maps and Lookup Functions
;;; ============================================================================

(declaim (type property-map *hangul-syllable-type*)

         (ftype (function (utf-8:octets vector:index)
                          (or null keyword))
                hangul-syllable-type-of))

(defparameter *hangul-syllable-type* (load-table "UCD/HangulSyllableType/hangul-syllable-type.lisp" *empty-property-map*))

(defun hangul-syllable-type-of (octets start)
  "Return one of the keywords :l, :v, :t, :lv or :lvt. Return nil if the code
point at start in octets is not a hangul character.

  :l Leading_Jamo
  :v Vowel_Jamo
  :t Trailing_Jamo
 :lv LV_Syllable
:lvt LVT_Syllable"
  (property-mapping-of octets start *hangul-syllable-type*))
