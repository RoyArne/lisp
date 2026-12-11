
(defpackage #:unicode

  ;; normalization.lisp
  (:export #:to-nfc #:to-nfd #:to-nfkc #:to-nfkd)
  
  ;; UCD/UnicodeData.txt
  ;; ===================
  (:export #:mirrored?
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

  (:export #:mirrored)

  (:export #:letter-uppercase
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


  ;; UCD/PropList.txt
  ;; ================
  (:export #:ascii-hex-digit?
           #:bidi-control?
           #:dash?
           #:deprecated?
           #:diacritic?
           #:extender?
           #:hex-digit?
           #:hyphen?
           #:ideographic?
           #:id-compat-math-start?
           #:id-compat-math-continue?
           #:ids-unary-operator?
           #:ids-binary-operator?
           #:ids-trinary-operator?
           #:join-control?
           #:logical-order-exception?
           #:modifier-combining-mark?
           #:noncharacter-code-point?
           #:other-alphabetic?
           #:other-default-ignorable-code-point?
           #:other-grapheme-extend?
           #:other-id-continue?
           #:other-id-start?
           #:other-lowercase?
           #:other-math?
           #:other-uppercase?
           #:pattern-syntax?
           #:pattern-white-space?
           #:prepended-concatenation-mark?
           #:quotation-mark?
           #:radical?
           #:regional-indicator?
           #:sentence-terminal?
           #:soft-dotted?
           #:terminal-punctuation?
           #:unified-ideograph?
           #:variation-selector?
           #:white-space?)
           
  (:export #:ascii-hex-digit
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

  ;; UCD/DerivedCoreProperties.txt
  ;; =============================
  (:export #:alphabetic?
           #:case-ignorable?
           #:cased?
           #:changes-when-casefolded?
           #:changes-when-casemapped?
           #:changes-when-lowercased?
           #:changes-when-titlecased?
           #:changes-when-uppercased?
           #:default-ignorable-code-point?
           #:grapheme-base?
           #:grapheme-extend?
           #:grapheme-link?
           #:id-continue?
           #:id-start?
           #:incb?
           #:lowercase?
           #:math?
           #:uppercase?
           #:xid-continue?
           #:xid-start?)

  (:export #:alphabetic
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
  
  ;; UCD/HangulSyllableType.txt
  ;; ===================
  (:export #:hangul-syllable-type-of)
  
  (:export #:hangul-syllable-type))
