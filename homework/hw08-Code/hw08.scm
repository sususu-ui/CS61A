;;; Homework 08: Scheme

;;; Required Problems

(define (square x) (* x x))

;; Problem 1: Quick Pow

(define (quick-pow base n)
  (cond ((= n 0) 1)
        ((even? n) (square (quick-pow base (/ n 2))))
        (else (* base (square (quick-pow base (/ (- n 1) 2)))))
  )
)

;; Problem 2: Quicker Pow

(define (quicker-pow base n)
  (define (helper base n acc)
      (cond ((= n 0) acc)
            ((even? n)  (helper (square base) (/ n 2) acc))
            (else (helper base (- n 1) (* base acc)))
      )
  )
  (helper base n 1)
)

;; Problem 3: Find

(define (find predicate lst)
  (if (null? lst)
        #f
        (if (predicate (car lst))
            (car lst)
            (find predicate (cdr lst))
        )
  )
)


;; Problem 4: Count Change III


(define (make-change total biggest)
  (cond
    ; case 1  return empty to end a proper combination
    ( (= total 0) '(()) )

    ; the returned '()' will make the func map without something to process
    ; case 2 improper
    ( (or (= biggest 0) (< total 0)) nil )

    (else
      (append

        (map (lambda (change)
               (cons biggest change))
               ;change is the result of recrusion that tell us what will happen if minus the biggest
               ;change itself is a list
             (make-change (- total biggest) biggest))

        (make-change total (- biggest 1))
      )
    )
  )
)

;; Problem 5: Enumerate

(define (enumerate lst)
  (define (helper index lst result)
        (if (null? lst)
            result
            (helper (+ index 1) (cdr lst) (append result (list (cons index (car lst)))))
        )
  )
  (helper 0 lst nil)
)

;; Problem 6: Substitute


(define (substitute bindings s)
  (if (null? s)
      nil
      (cons
        ; deal with the first element
        (if (list? (car s))
            ; if head is a list
            (substitute bindings (car s))
            ; if head is a atom
            (if (find (lambda (binding)
                        (equal? (car binding) (car s)))
                      bindings)

                ;if found , repeat the if clause to make a pair which contain what is new
                (cdr (find (lambda (binding)
                             (equal? (car binding) (car s)))
                           bindings))

                ;just add if not found
                (car s)))

        ; recrusion to deal with the rest part , use cons to combine
        (substitute bindings (cdr s))
        )
  )
)


;; Problem 7: Tree in Scheme

(define (tree label branches)
  (cons label branches)
)

(define (label t)
  (car t)
)

(define (branches t)
  (cdr t)
)

(define (is-leaf t)
  (null? (cdr t))
)

; A tree for test

(define t1 (tree 1
  (list
    (tree 2
      (list
        (tree 5 nil)
        (tree 6 (list
          (tree 8 nil)))))
    (tree 3 nil)
    (tree 4
      (list
        (tree 7 nil))))))

;; Problem 8: Label Sum



(define (label-sum t)


                (define (count-all-the-branches t result)
                  (if (null? t)

                      ; if only a branch left
                      result

                      ; if there are more than one branch
                      (count-all-the-branches (cdr t) (+ result (helper (car t) 0)))
                  )
                )


  (define (helper t acc)
      (if (is-leaf t)
          (+ acc (label t))

          ;otherwise
          (+  (label t )
              
              (count-all-the-branches (branches t) 0)
              
          )
      )
  )

  (helper t 0)
)


;functional programming
(define (label-sum t)
  (+ (label t)
     (apply + (map label-sum (branches t))))
)

; find all the labels and then add them up 

(define (labels t)
  (cons (label t)
        (labels-in-branches (branches t)))
)

(define (labels-in-branches bs)
  (if (null? bs)
      nil
      (append (labels (car bs))
              (labels-in-branches (cdr bs)))
  )
)

(define (sum-list lst)
  (if (null? lst)
      0
      (+ (car lst)
         (sum-list (cdr lst)))
  )
)

(define (label-sum t)
  (sum-list (labels t))
)

;use fold , abstract the sum progress
(define (fold f initial lst)
  (if (null? lst)
      initial
      (fold f
            (f initial (car lst))
            (cdr lst)))
)
(define (label-sum t)
  (+ (label t)
     (fold
       (lambda (total branch)
         (+ total (label-sum branch)))
         
       0
       (branches t)))
)