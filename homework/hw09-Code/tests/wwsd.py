test = {
  'name': 'wwsd',
  'points': 0,
  'suites': [
    {
      'cases': [
        {
          'code': r"""
          scm> +
          a7f7d74f28a40ca8191b42609922a13b
          # locked
          scm> list
          254962ecddd06d658272b9949a33dbbf
          # locked
          scm> (define-macro (f x) (car x))
          42e726e029609bc1a5010845fb295617
          # locked
          scm> (f (2 3 4)) ; type SchemeError for error, or Nothing for nothing
          2a32e409bbc9fcb5e9cfa09aa7ffe4d1
          # locked
          scm> (f (+ 2 3))
          a7f7d74f28a40ca8191b42609922a13b
          # locked
          scm> (define x 2000)
          98286c1cbcac0219798ff48484d3b869
          # locked
          scm> (f (x y z))
          83b9688c5f2647b7550d512baa4e8723
          # locked
          scm> (f (list 2 3 4))
          254962ecddd06d658272b9949a33dbbf
          # locked
          scm> (f (quote (2 3 4)))
          390985daa50679aeb007b01d2a62cbbb
          # locked
          scm> (define quote 7000)
          e80bf5abc7aaff5e0141f9cfd3e86b11
          # locked
          scm> (f (quote (2 3 4)))
          27d83cfa6c4cc291827611499ef97444
          # locked
          scm> (define-macro (g x) (+ x 2))
          6a474a543a7d869378478e556550ab5e
          # locked
          scm> (g 2)
          a69f887490c537488063589f4949e928
          # locked
          scm> (g (+ 2 3))
          390985daa50679aeb007b01d2a62cbbb
          # locked
          scm> (define-macro (h x) (list '+ x 2))
          7626e0d0b376878498003642dca93771
          # locked
          scm> (h (+ 2 3))
          b99a43e7af52bdf107fc1bb94d064a82
          # locked
          scm> (define-macro (if-else-5 condition consequent) `(if ,condition ,consequent 5))
          7c8aad13a5e642f8a9947be7c8f39104
          # locked
          scm> (if-else-5 #t 2)
          2a32e409bbc9fcb5e9cfa09aa7ffe4d1
          # locked
          scm> (if-else-5 #f 3)
          d3cecabe2aa01a1da122bd09059d6a23
          # locked
          scm> (if-else-5 #t (/ 1 0))
          390985daa50679aeb007b01d2a62cbbb
          # locked
          scm> (if-else-5 #f (/ 1 0))
          d3cecabe2aa01a1da122bd09059d6a23
          # locked
          scm> (if-else-5 (= 1 1) 2)
          2a32e409bbc9fcb5e9cfa09aa7ffe4d1
          # locked
          scm> '(1 x 3)
          0eaf91fcd1eab04ee558662d55d540f9
          # locked
          scm> (define x 2)
          98286c1cbcac0219798ff48484d3b869
          # locked
          scm> `(1 x 3)
          0eaf91fcd1eab04ee558662d55d540f9
          # locked
          scm> `(1 ,x 3)
          7b7b1001f791a42c179ef457c3390ad6
          # locked
          scm> '(1 ,x 3)
          aacd69b2abf058298fecdc22f0adfbf1
          # locked
          scm> `(,1 x 3)
          0eaf91fcd1eab04ee558662d55d540f9
          # locked
          scm> `,(+ 1 x 3)
          8eaebc40cb7443b38ef40baec07091e3
          # locked
          scm> `(1 (,x) 3)
          0bbf42451765f49cea82b621ba65b165
          # locked
          scm> `(1 ,(+ x 2) 3)
          b80c01d4c3c3a947d1e86babc24870d2
          # locked
          scm> (define y 3)
          1d598df4c6be37b6a4f133392fa723a7
          # locked
          scm> `(x ,(* y x) y)
          3e7b80616229d187745c3e331b60656f
          # locked
          scm> `(1 ,(cons x (list y 4)) 5)
          79ec0e0c3f817b071f170dee50d5a85b
          # locked
          """,
          'hidden': False,
          'locked': True,
          'multiline': False
        }
      ],
      'scored': False,
      'setup': r"""
      
      """,
      'teardown': '',
      'type': 'scheme'
    }
  ]
}
