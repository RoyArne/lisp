;;;; This is "unicode-character-database/src/ucd/hangulsyllabletype.lisp".

(defpackage #:unicode-character-database.hangul-syllable-type
  (:use #:common-lisp
        #:unicode-character-database)
  
  (:local-nicknames (#:files #:unicode-character-database.files)
                    (#:parser #:unicode-character-database.parser)
                    (#:code-point #:unicode.code-point)
                    (#:table #:unicode.table))

  (:import-from #:unicode
                #:hangul-syllable-type)

  (:export #:write-hangul-syllable-type-table)

  (:documentation
   "The #:unicode-character-database.hangul-syllable-type package creates
'data/UCD/HangulSyllableType.txt' file.

The file format is '<code point field>;<property name field>'.

Property names are keywords: one of :L, :V, :T, :LV and :LVT.

See (Table 9. Property Table,
HangulSyllableType.txt)[https://www.unicode.org/reports/tr44/#HangulSyllableType.txt]
for a description."))

(in-package #:unicode-character-database.hangul-syllable-type)

(parser:define-source "UCD/HangulSyllableType.txt"
    ((hangul-syllable-type 'parser:parse-keyword)))

(parser::write-property-maps 'hangul-syllable-type "UCD/HangulSyllableType.txt")
