
(in-package #:asdf-user)

(defsystem unicode
  :name "unicode"
  :author "Roy Arne Gangstad <roy.gangstad@gmail.com>"
  :maintainer "Roy Arne Gangstad <roy.gangstad@gmail.com>"
  :license "GNU Affero General Public License, version 3."
  :depends-on ("system")
  :serial t
  :components ((:file "unicode")

               (:file "files")

               (:file "code-point")

               (:module utf-8
                :serial t
                :depends-on ("unicode" "code-point")
                :components ((:file "utf-8")
                             (:file "type-definitions")
                             (:file "conditions")
                             (:file "encoding-and-decoding")
                             (:file "vectors")
                             (:file "stream")
                             (:file "comparisons")
                             (:file "fnv-1a")
                             (:file "compatibility")))

               (:module table
                :serial t
                :depends-on ("unicode" "code-point" utf-8)
                :components ((:file "table")
                             (:file "type-definitions")
                             (:file "construction")
                             (:file "lookup")
                             (:file "stream")

                             (:module ucd
                              :serial t
                              :depends-on ("stream")
                              :components ((:file "unicodedata")
                                           (:file "proplist")
                                           (:file "hangulsyllabletype")
                                           (:file "derivedcoreproperties")))
                             
                             (:file "common-lisp")))

               (:file "normalization")

               (:module rope
                :serial t
                :depends-on ("unicode" utf-8)
                :components ((:file "rope")
                             (:file "type-definitions")
                             (:file "operations")
                             (:file "fnv-1a")
                             (:file "compatibility")))))
