;;;; This is "unicode-character-database/src/ucd/proplist.lisp".

(defpackage #:unicode-character-database.proplist
  (:use #:common-lisp
        #:unicode-character-database)

  (:local-nicknames (#:files #:unicode-character-database.files)
                    (#:parser #:unicode-character-database.parser)
                    (#:table #:unicode.table))

  ;; We import these for reference, they are not used in the package.
  (:import-from #:unicode
                #:ascii-hex-digit
                #:bidi-control
                #:dash
                #:deprecated
                #:diacritic
                #:extender
                #:hex-digit
                #:hyphen
                #:ideographic
                #:id-compat-math-start
                #:id-compat-math-continue
                #:ids-unary-operator
                #:ids-binary-operator
                #:ids-trinary-operator
                #:join-control
                #:logical-order-exception
                #:modifier-combining-mark
                #:noncharacter-code-point
                #:other-alphabetic
                #:other-default-ignorable-code-point
                #:other-grapheme-extend
                #:other-id-continue
                #:other-id-start
                #:other-lowercase
                #:other-math
                #:other-uppercase
                #:pattern-syntax
                #:pattern-white-space
                #:prepended-concatenation-mark
                #:quotation-mark
                #:radical
                #:regional-indicator
                #:sentence-terminal
                #:soft-dotted
                #:terminal-punctuation
                #:unified-ideograph
                #:variation-selector
                #:white-space)

  (:export #:write-proplist-tables)
  
  (:documentation
   "The #:unicode-character-database.proplist package creates property tables from
the 'data/UCD/PropList.txt' file.

The file format is '<code point field>;<property name field>'.

Property names are symbols from the #:unicode package.

See (Table 9. Property Table,
PropList.txt)[https://www.unicode.org/reports/tr44/#PropList.txt] for a
description of the named properties."))

(in-package #:unicode-character-database.proplist)

(parser:define-source "UCD/PropList.txt"
    ((property-name (lambda (field) (parser:parse-symbol field "UNICODE")))))

(parser:write-property-tables 'property-name
                              (parser:distinct-values 'property-name "UCD/PropList.txt")
                              "UCD/PropList.txt")
