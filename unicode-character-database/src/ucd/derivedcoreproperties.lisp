;;;; This is "unicode-character-database/src/ucd/derivedcorepropereties.lisp".

(defpackage #:unicode-character-database.derivedcorepropereties
  (:use #:common-lisp
        #:unicode-character-database)

  (:local-nicknames (#:parser #:unicode-character-database.parser))
  
  (:import-from #:unicode
                #:alphabetic
                #:case-ignorable
                #:cased
                #:changes-when-casefolded
                #:changes-when-casemapped
                #:changes-when-lowercased
                #:changes-when-titlecased
                #:changes-when-uppercased
                #:default-ignorable-code-point
                #:grapheme-base
                #:grapheme-extend
                #:grapheme-link
                #:id-continue
                #:id-start
                #:incb
                #:lowercase
                #:math
                #:uppercase
                #:xid-continue
                #:xid-start)

  (:documentation
   "The #:unicode-character-database.derivedcorepropereties creates property
tables from the 'data/UCD/DerivedCoreProperties.txt' file.

The file format is '<code point field>;<property name field>'.

See (Table 9. Property Table,
DerivedCoreProperties.txt)[https://www.unicode.org/reports/tr44/#DerivedCoreProperties.txt]
for a description of the named properties."))

(in-package #:unicode-character-database.derivedcorepropereties)

(parser:define-source "UCD/DerivedCoreProperties.txt"
    ((property-name (lambda (field) (parser:parse-symbol field "UNICODE")))))

(parser:write-property-tables 'property-name
                              (parser:distinct-values 'property-name "UCD/DerivedCoreProperties.txt")
                              "UCD/DerivedCoreProperties.txt")
