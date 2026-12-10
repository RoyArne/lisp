;;;; This is "unicode-character-database/src/commonlisp.lisp".

(defpackage #:unicode-character-database.commonlisp
  (:use #:common-lisp
        #:unicode-character-database)

  (:local-nicknames (#:files #:unicode-character-database.files)
                    (#:parser #:unicode-character-database.parser)
                    (#:code-point #:unicode.code-point)
                    (#:utf-8 #:unicode.utf-8)
                    (#:table #:unicode.table))

  (:export #:make-commonlisp-character-data-file)

  (:documentation
   "The #:unicode-character-database.commonlisp package creates the source file
'data/CommonLisp.txt' in the unicode-character-database system.

The source file is used to produces the tables in the 'data/CommonLisp/' directory in the unicode system.

The original data is from (2.1.3 Standard
Characters)[https://www.lispworks.com/documentation/HyperSpec/Body/02_ac.htm],
(2.1.4 Character Syntax Types)[https://www.lispworks.com/documentation/HyperSpec/Body/02_ad.htm], and
(2.1.4.2 Constituent Traits)[https://www.lispworks.com/documentation/HyperSpec/Body/02_adb.htm] in
the Common Lisp HyperSpec."))
  
(in-package #:unicode-character-database.commonlisp)


;;; ============================================================================
;;; Creating the CommonLisp.txt Data File
;;; ============================================================================
;;;
;;; The make-common-lisp-character-data-file function writes a data file to
;;; 'data/CommonLisp.txt' in the same format as the Unicode Character Database
;;; files.

(defparameter *common-lisp-characters*
  "a;small_a;LA01;constituent;alphadigit;standard
A;capital_A;LA02;constituent;alphadigit;standard
b;small_b;LB01;constituent;alphadigit;standard
B;capital_B;LB02;constituent;alphadigit;standard
c;small_c;LC01;constituent;alphadigit;standard
C;capital_C;LC02;constituent;alphadigit;standard
d;small_d;LD01;constituent;alphadigit;standard
D;capital_D;LD02;constituent;alphadigit;standard
e;small_e;LE01;constituent;alphadigit;standard
E;capital_E;LE02;constituent;alphadigit;standard
f;small_f;LF01;constituent;alphadigit;standard
F;capital_F;LF02;constituent;alphadigit;standard
g;small_g;LG01;constituent;alphadigit;standard
G;capital_G;LG02;constituent;alphadigit;standard
h;small_h;LH01;constituent;alphadigit;standard
H;capital_H;LH02;constituent;alphadigit;standard
i;small_i;LI01;constituent;alphadigit;standard
I;capital_I;LI02;constituent;alphadigit;standard
j;small_j;LJ01;constituent;alphadigit;standard
J;capital_J;LJ02;constituent;alphadigit;standard
k;small_k;LK01;constituent;alphadigit;standard
K;capital_K;LK02;constituent;alphadigit;standard
l;small_l;LL01;constituent;alphadigit;standard
L;capital_L;LL02;constituent;alphadigit;standard
m;small_m;LM01;constituent;alphadigit;standard
M;capital_M;LM02;constituent;alphadigit;standard
n;small_n;LN01;constituent;alphadigit;standard
N;capital_N;LN02;constituent;alphadigit;standard
o;small_o;LO01;constituent;alphadigit;standard
O;capital_O;LO02;constituent;alphadigit;standard
p;small_p;LP01;constituent;alphadigit;standard
P;capital_P;LP02;constituent;alphadigit;standard
q;small_q;LQ01;constituent;alphadigit;standard
Q;capital_Q;LQ02;constituent;alphadigit;standard
r;small_r;LR01;constituent;alphadigit;standard
R;capital_R;LR02;constituent;alphadigit;standard
s;small_s;LS01;constituent;alphadigit;standard
S;capital_S;LS02;constituent;alphadigit;standard
t;small_t;LT01;constituent;alphadigit;standard
T;capital_T;LT02;constituent;alphadigit;standard
u;small_u;LU01;constituent;alphadigit;standard
U;capital_U;LU02;constituent;alphadigit;standard
v;small_v;LV01;constituent;alphadigit;standard
V;capital_V;LV02;constituent;alphadigit;standard
w;small_w;LW01;constituent;alphadigit;standard
W;capital_W;LW02;constituent;alphadigit;standard
x;small_x;LX01;constituent;alphadigit;standard
X;capital_X;LX02;constituent;alphadigit;standard
y;small_y;LY01;constituent;alphadigit;standard
Y;capital_Y;LY02;constituent;alphadigit;standard
z;small_z;LZ01;constituent;alphadigit;standard
Z;capital_Z;LZ02;constituent;alphadigit;standard
1;digit_1;ND01;constituent;alphadigit;standard
2;digit_2;ND02;constituent;alphadigit;standard
3;digit_3;ND03;constituent;alphadigit;standard
4;digit_4;ND04;constituent;alphadigit;standard
5;digit_5;ND05;constituent;alphadigit;standard
6;digit_6;ND06;constituent;alphadigit;standard
7;digit_7;ND07;constituent;alphadigit;standard
8;digit_8;ND08;constituent;alphadigit;standard
9;digit_9;ND09;constituent;alphadigit;standard
0;digit_0;ND10;constituent;alphadigit;standard
!;exclamation_mark;SP02;constituent;alphabetic;standard
$;dollar_sign;SC03;constituent;alphabetic;standard
\";quotation_mark,_or_double_quote;SP04;terminating_macro_character;alphabetic;standard
';apostrophe,_or_single_quote;SP05;terminating_macro_character;alphabetic;standard
(;left_parenthesis,_or_open_parenthesis;SP06;terminating_macro_character;alphabetic;standard
);right_parenthesis,_or_close_parenthesis;SP07;terminating_macro_character;alphabetic;standard
,;comma;SP08;terminating_macro_character;alphabetic;standard
_;low_line,_or_underscore;SP09;constituent;alphabetic;standard
-;hyphen,_or_minus_sign;SP10;constituent;alphabetic;standard
.;full_stop,_period,_or_dot;SP11;constituent;alphabetic;standard
/;solidus,_or_slash;SP12;constituent;alphabetic;standard
\\;reverse_solidus,_or_backslash;SM07;single_escape;alphabetic;standard
:;colon;SP13;constituent;package_marker;standard
?;question_mark;SP15;constituent;alphabetic;standard
+;plus_sign;SA01;constituent;alphabetic;standard
=;equals_sign;SA04;constituent;alphabetic;standard
<;less-than_sign;SA03;constituent;alphabetic;standard
>;greater-than_sign;SA05;constituent;alphabetic;standard
%;percent_[sign];SM02;constituent;alphabetic;standard
&;ampersand;SM03;constituent;alphabetic;standard
*;asterisk,_or_star;SM04;constituent;alphabetic;standard
@;commercial_at,_or_at-sign;SM05;constituent;alphabetic;standard
[;left_square_bracket;SM06;constituent;alphabetic;standard
];right_square_bracket;SM08;constituent;alphabetic;standard
{;left_curly_bracket,_or_left_brace;SM11;constituent;alphabetic;standard
};right_curly_bracket,_or_right_brace;SM14;constituent;alphabetic;standard
|;vertical_bar;SM13;multiple_escape;alphabetic;standard
`;grave_accent,_or_backquote;SD13;terminating_macro_character;alphabetic;standard
^;circumflex_accent;SD15;constituent;alphabetic;standard
#;number_sign,_or_sharp_sign;SM01;non-terminating_macro_character;alphabetic;standard
~;tilde;SD19;constituent;alphabetic;standard"
  "Fields separated by ';': code-point; name; graphic-id; syntax-type; traits; status")


;;; The *common-lisp-characters* variable holds a string that summarises 2.1.3
;;; Standard Characters (https://www.lispworks.com/documentation/HyperSpec/Body/02_ac.htm),
;;; 2.1.4 Character Syntax Types (https://www.lispworks.com/documentation/HyperSpec/Body/02_ad.htm), and
;;; 2.1.4.2 Constituent Traits (https://www.lispworks.com/documentation/HyperSpec/Body/02_adb.htm)
;;; in the Common Lisp HyperSpec.
;;;
;;; Some characters are omitted from the table because they are annoying to
;;; deal with: ; semicolon, newline, space, tab, linefeed, page, return,
;;; backspace and rubout.
;;;
;;; They are supplied in the functions below.

(defun list-fields (line &optional code-point)
  ;; Accepts a line of fields separated by semi-colons. Optionally, the first
  ;; field may be ommitted from line and supplied as a code point.
  ;;
  ;; The fields are: (code-point name graphic-id syntax-type traits)
  (let ((fields (split-sequence:split-sequence #\; line :test #'char= :remove-empty-subseqs nil)))
    (cons (or code-point
              (char-code (char (first fields) 0)))
          (mapcar #'(lambda (field)
                      (string-trim '(#\Space) field))
                  (if code-point
                      fields
                      (rest fields))))))

(defun read-fields (&optional (data *common-lisp-characters*))
  (sort (with-input-from-string (stream data)
          (append (loop for line = (read-line stream nil nil) while line
                        collect (list-fields line))
                  (list (list-fields "semicolon;SP14;terminating_macro_character;alphabetic;standard" (char-code #\;))
                        (list-fields "newline;not_applicable;whitespace;invalid;standard" (char-code #\Linefeed))
                        (list-fields "space;not_applicable;whitespace;invalid;standard" (char-code #\Space))
                        (list-fields "tabulator;not_applicable;whitespace;invalid;" (char-code #\Tab))
                        (list-fields "page;not_applicable;whitespace;invalid;" (char-code #\Page))
                        (list-fields "return;not_applicable;whitespace;invalid;"  (char-code #\Return))
                        (list-fields "backspace;not_applicable;constituent;invalid;" (char-code #\Backspace))
                        (list-fields "rubout;not_applicable;constituent;invalid;" (char-code #\Rubout)))))
        '<
        :key 'first))

(defun print-character (line &optional (stream *standard-output*))
  ;;      code-point;name;graphic ID;syntax-type;Traits;status
  (destructuring-bind (code-point name graphic-id syntax-type traits status)
      line
    (format stream "~4,'0X;~A;~A;~A;~A;~A~%" code-point name graphic-id syntax-type traits status)))

(defun print-characters (lines &optional (stream *standard-output*))
  (loop for line in lines
        do (print-character line stream)))

(defun make-commonlisp-character-data-file ()
  "Create the file 'data/CommonLisp.txt'."
  (with-open-file (stream
                   (files:input-pathname "CommonLisp.txt")
                   :direction :output
                   :element-type 'character
                   :if-exists :supersede
                   :if-does-not-exist :create)
    (print-characters (read-fields) stream)))


;;; ============================================================================
;;; Producing Tables for the Unicode System
;;; ============================================================================

(parser:define-source "CommonLisp.txt"
    ((name)
     (graphic-id)
     (syntax-type 'parser:parse-keyword)
     (trait 'parser:parse-keyword)
     (status)))

(parser:write-property-maps '(syntax-type trait) "CommonLisp.txt")
