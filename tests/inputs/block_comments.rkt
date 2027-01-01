#lang racket
#|
 Racket block comment
 (define hidden 1)
|#

#| one line block comment |#
;; line comment
(define (square x)    ; inline comment
  (* x x))

(define (cube x) #| a block comment after code
  ends here |#
  (* x x x))
