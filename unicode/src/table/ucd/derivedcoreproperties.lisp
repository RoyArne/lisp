;;;; This is "src/table/ucd/derivedcoreproperties.lisp". It deals with tables
;;;; generated from UCD/DerivedCoreProperties.txt in the Unicode Character
;;;; Database.

(in-package #:unicode.table)

;;; ============================================================================
;;; Property Tables and Lookup Functions
;;; ===========================================================================

(declaim (type property-table
               *alphabetic*
               *case-ignorable*
               *cased*
               *changes-when-casefolded*
               *changes-when-casemapped*
               *changes-when-lowercased*
               *changes-when-titlecased*
               *changes-when-uppercased*
               *default-ignorable-code-point*
               *grapheme-base*
               *grapheme-extend*
               *grapheme-link*
               *id-continue*
               *id-start*
               *incb*
               *lowercase*
               *math*
               *uppercase*
               *xid-continue*
               *xid-start*)

         (ftype (function (utf-8:octets vector:index)
                          (or null symbol))
                alphabetic?
                case-ignorable?
                cased?
                changes-when-casefolded?
                changes-when-casemapped?
                changes-when-lowercased?
                changes-when-titlecased?
                changes-when-uppercased?
                default-ignorable-code-point?
                grapheme-base?
                grapheme-extend?
                grapheme-link?
                id-continue?
                id-start?
                incb?
                lowercase?
                math?
                uppercase?
                xid-continue?
                xid-start?))



(defparameter *alphabetic* (load-table "UCD/DerivedCoreProperties/alphabetic.lisp" *empty-property-table*))
(defparameter *case-ignorable* (load-table "UCD/DerivedCoreProperties/case-ignorable.lisp" *empty-property-table*))
(defparameter *cased* (load-table "UCD/DerivedCoreProperties/cased.lisp" *empty-property-table*))
(defparameter *changes-when-casefolded* (load-table "UCD/DerivedCoreProperties/changes-when-casefolded.lisp" *empty-property-table*))
(defparameter *changes-when-casemapped* (load-table "UCD/DerivedCoreProperties/changes-when-casemapped.lisp" *empty-property-table*))
(defparameter *changes-when-lowercased* (load-table "UCD/DerivedCoreProperties/changes-when-lowercased.lisp" *empty-property-table*))
(defparameter *changes-when-titlecased* (load-table "UCD/DerivedCoreProperties/changes-when-titlecased.lisp" *empty-property-table*))
(defparameter *changes-when-uppercased* (load-table "UCD/DerivedCoreProperties/changes-when-uppercased.lisp" *empty-property-table*))
(defparameter *default-ignorable-code-point* (load-table "UCD/DerivedCoreProperties/default-ignorable-code-point.lisp"
                                                         *empty-property-table*))
(defparameter *grapheme-base* (load-table "UCD/DerivedCoreProperties/grapheme-base.lisp" *empty-property-table*))
(defparameter *grapheme-extend* (load-table "UCD/DerivedCoreProperties/grapheme-extend.lisp" *empty-property-table*))
(defparameter *grapheme-link* (load-table "UCD/DerivedCoreProperties/grapheme-link.lisp" *empty-property-table*))
(defparameter *id-continue* (load-table "UCD/DerivedCoreProperties/id-continue.lisp" *empty-property-table*))
(defparameter *id-start* (load-table "UCD/DerivedCoreProperties/id-start.lisp" *empty-property-table*))
(defparameter *incb* (load-table "UCD/DerivedCoreProperties/incb.lisp" *empty-property-table*))
(defparameter *lowercase* (load-table "UCD/DerivedCoreProperties/lowercase.lisp" *empty-property-table*))
(defparameter *math* (load-table "UCD/DerivedCoreProperties/math.lisp" *empty-property-table*))
(defparameter *uppercase* (load-table "UCD/DerivedCoreProperties/uppercase.lisp" *empty-property-table*))
(defparameter *xid-continue* (load-table "UCD/DerivedCoreProperties/xid-continue.lisp" *empty-property-table*))
(defparameter *xid-start* (load-table "UCD/DerivedCoreProperties/xid-start.lisp" *empty-property-table*))

(defun alphabetic? (octets start)
  (has-property? octets start *alphabetic*))

(defun case-ignorable? (octets start)
  (has-property? octets start *case-ignorable*))

(defun cased? (octets start)
  (has-property? octets start *cased*))

(defun changes-when-casefolded? (octets start)
  (has-property? octets start *changes-when-casefolded*))

(defun changes-when-casemapped? (octets start)
  (has-property? octets start *changes-when-casemapped*))

(defun changes-when-lowercased? (octets start)
  (has-property? octets start *changes-when-lowercased*))

(defun changes-when-titlecased? (octets start)
  (has-property? octets start *changes-when-titlecased*))

(defun changes-when-uppercased? (octets start)
  (has-property? octets start *changes-when-uppercased*))

(defun default-ignorable-code-point? (octets start)
  (has-property? octets start *default-ignorable-code-point*))

(defun grapheme-base? (octets start)
  (has-property? octets start *grapheme-base*))

(defun grapheme-extend? (octets start)
  (has-property? octets start *grapheme-extend*))

(defun grapheme-link? (octets start)
  (has-property? octets start *grapheme-link*))

(defun id-continue? (octets start)
  (has-property? octets start *id-continue*))

(defun id-start? (octets start)
  (has-property? octets start *id-start*))

(defun incb? (octets start)
  (has-property? octets start *incb*))

(defun lowercase? (octets start)
  (has-property? octets start *lowercase*))

(defun math? (octets start)
  (has-property? octets start *math*))

(defun uppercase? (octets start)
  (has-property? octets start *uppercase*))

(defun xid-continue? (octets start)
  (has-property? octets start *xid-continue*))

(defun xid-continue ()
  (code-points-in-table *xid-continue*))

(defun xid-start? (octets start)
  (has-property? octets start *xid-start*))

(defun xid-start ()
  (code-points-in-table *xid-start*))
