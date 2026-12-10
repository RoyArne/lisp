;;;; This is "unicode-character-database/src/ucd/derivednormalizationprops.lisp".

(defpackage #:unicode-character-database.derivednormalizationprops
  (:use #:common-lisp
        #:unicode-character-database)

  (:local-nicknames (#:parser #:unicode-character-database.parser))

  (:export #:fc-nfkc
           #:full-composition-exclusion
           #:nfd-qc
           #:nfc-qc
           #:nfkd-qc
           #:nfkc-qc
           #:expands-on-nfd
           #:expands-on-nfc
           #:expands-on-nfkd
           #:expands-on-nfkc
           #:nfkc-cf
           #:nfkc-scf
           #:changes-when-nfkc-casefolded)
  
  (:documentation
   "The #:unicode-character-database.derivednormalizationprops is only used to
provide a list of code points that have the Full_Composition_Exclusion
property. It is returned by the full-composition-exclusion function.

See (Table 9. Property Table,
DerivedNormalizationProps.txt)[https://www.unicode.org/reports/tr44/#DerivedNormalizationProps.txt]
for a description of the named properties.."))

(in-package #:unicode-character-database.derivednormalizationprops)

(parser:define-source "UCD/DerivedNormalizationProps.txt"
    ((property-name (lambda (field)
                      (parser:parse-symbol field "UNICODE-CHARACTER-DATABASE.DERIVEDNORMALIZATIONPROPS")))
     (optional-property-dependant-field)))
  
(defun full-composition-exclusion ()
  "Return a list of code point fields for which the FULL-COMPOSITION-EXCLUSION
property is true."
  (sort (mapcar 'parser:code-point-field (parser:filter-lines 'full-composition-exclusion
                                                              'property-name "UCD/DerivedNormalizationProps.txt"))
        'parser:code-point-field< ))
