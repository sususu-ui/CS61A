(define (caar x) (car (car x)))
(define (cadr x) (car (cdr x)))
(define (cdar x) (cdr (car x)))
(define (cddr x) (cdr (cdr x)))

;; Problem 15
;; Returns a list of two-element lists
(define (enumerate s)
  ; BEGIN PROBLEM 15
  (define (for index s res)
    ;  Attention ,we can't use (= s '()) !!!
    (if (null? s)
      res
      (for (+ index 1) (cdr s) (append res (list (list index (car s) )) ))
    )
  )
  (for 0 s '())
)
  ; END PROBLEM 15

;; Problem 16

;; Merge two lists LIST1 and LIST2 according to INORDER? and return
;; the merged lists.
(define (merge inorder? list1 list2)
  ; BEGIN PROBLEM 16
  (define (sort list1 list2 res)
    (cond ((and (null? list1) (null? list2))
              res
          )

          ; better to use (append res list1) instead of repeating (append res (list (car list1))) (call the sort function again)
          ((and (not (null? list1)) (null? list2))
              (append res list1)
          )
          ((and (null? list1) (not (null? list2)))
              (append res list2)
          )

          ((inorder? (car list1) (car list2))
              (sort (cdr list1) list2 (append res (list (car list1))))
          )
          (else
              (sort list1 (cdr list2) (append res (list (car list2))))
          
          )


    )
  )
  (sort list1 list2 '())
)
  ; END PROBLEM 16


;; Optional Problem 1

;; Returns a function that checks if an expression is the special form FORM
(define (check-special form)
  (lambda (expr) (equal? form (car expr))))

(define lambda? (check-special 'lambda))
(define define? (check-special 'define))
(define quoted? (check-special 'quote))
(define let?    (check-special 'let))


;  another version

(define (let-to-lambda expr)
  (cond
    ;; 1. Return atomic expressions directly
    ((atom? expr)
     expr)

    ;; 2. Preserve quoted expressions
    ((quoted? expr)
     expr)

    ;; 3. Recursively transform lambda bodies
    ((lambda? expr)
     (cons 'lambda
           (cons (cadr expr)
                 (map let-to-lambda (cddr expr)))))

    ;; 4. Recursively transform define expressions
    ((define? expr)
     (cons (car expr)
           (cons (cadr expr)
                 (map let-to-lambda (cddr expr)))))

    ;; 5. Transform let expressions into lambda applications
    ((let? expr)
     (let ((bindings (cadr expr))
           (body (cddr expr)))
       (let-to-lambda
        (cons
         (cons 'lambda
               (cons (map car bindings) body))
         (map cadr bindings))))

    ;; 6. Recursively transform other expressions
    (else
     (map let-to-lambda expr)))))

  ; another version end

;; Converts all let special forms in EXPR into equivalent forms using lambda
(define (let-to-lambda expr)
  (cond ((atom? expr)
          ;; 1. Return atomic expressions directly
         ; BEGIN PROBLEM 17
            expr
         ; END PROBLEM 17
         )

         ;; 2. Preserve quoted expressions
        ((quoted? expr)
         ; BEGIN PROBLEM 17
            expr
         ; END PROBLEM 17
         )
        ((or (lambda? expr)
             (define? expr))
         (let ((form   (car expr))
               (params (cadr expr))
               (body   (cddr expr)))

          ;; Preserve the original form and parameters.
          ;; Recursively transform each expression in the body.
           ; BEGIN PROBLEM 17
           (cons form
                 (cons params
                       (map let-to-lambda body)))
           ; END PROBLEM 17
           ))
        ((let? expr)
         (let ((values (cadr expr))
               (body   (cddr expr)))

            ;; Extract variable names from the bindings.
           ;; Convert the let expression into a lambda application.
           ;; Recursively transform the resulting expression.
           

           ; BEGIN PROBLEM 17
           (let-to-lambda
            (cons
             (cons 'lambda
                   (cons (map car values) body))
             (map cadr values)))
           ; END PROBLEM 17
           ))
        (else
            ; Recursively transform every element of a general expression.
         
          ; BEGIN PROBLEM 17
          (map let-to-lambda expr)
         ; END PROBLEM 17
         )))



;; Problem 21 (optional)
;; Draw the hax image using turtle graphics.
(define (hax d k)
  ; BEGIN Question 21
  'replace-this-line
  )

