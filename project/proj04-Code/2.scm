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