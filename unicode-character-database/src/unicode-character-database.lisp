
(defpackage #:unicode-character-database
  (:use #:common-lisp)

  ;; "unicode-character-database/src/ucd/unicodedata.lisp"
  (:export #:write-unicodedata-tables)

  ;; "unicode-character-database/src/ucd/proplist.lisp"
  (:export #:write-proplist-tables)

  ;; "unicode-character-database/src/ucd/hangulsyllabletype.lisp"
  (:export #:write-hangul-syllable-type-table)

  ;; "unicode-character-database/src/common-lisp-standard-characters.lisp"
  (:export #:write-common-lisp-tables))
