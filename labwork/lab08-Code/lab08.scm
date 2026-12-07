;;; Lab08: Scheme

(define (over-or-under a b)
  (cond((< a b) -1)
      ((= a b) 0)
      ((> a b) 1))
)


(define (make-adder n)
  (lambda (x) (+ x n))
)


(define (composed f g)
  (lambda (x) (f (g x)))
)


(define (remainder a b)
  (- a (* b (quotient a b))))

(define (gcd a b)
  (if (= b 0)
    a
    (gcd b (remainder a b)))
)


(define lst
  '((1) 2 (3 4) 5)
)

(define lst
  (list (list 1) 2 (list 3 4) 5)
)

(define lst
  (cons (cons 1 nil)
        (cons 2 
            (cons (cons 3 (cons 4 nil))
                  (cons 5 nil))))
)


(define (ordered s)
  (define (helper fir sec)
    (if (null? sec)
        #t
        (if (> fir (car sec))
            #f
            (helper (car sec) (cdr sec)))))
  (helper (car s) (cdr s))
)
;another way to use cond to complete
(define (ordered s)
  (define (helper fir sec)
    (cond ((null? sec) #t)
          ((> fir (car sec)) #f)
          (else (helper (car sec) (cdr sec)))))
  (helper (car s) (cdr s)))
(define (reverse lst)
  (define (helper rest acc)
      (if (null? rest)
          acc
          (helper (cdr rest) (cons (car rest) acc))
      )
  )
  (helper lst nil)
)
