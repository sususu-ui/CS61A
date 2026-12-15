test = {
  'name': 'my-or',
  'points': 1,
  'suites': [
    {
      'cases': [
        {
          'code': r"""
          scm> (my/or ())
          #f
          scm> (my/or (1))
          1
          scm> (my/or (1 (> 1 2) 2))
          1
          scm> (my/or ((> 1 2) (> 0 1)))
          #f
          scm> (define (f x) (print x) (+ x 1))
          f
          scm> (my/or ((f 10) (f 10)))
          10
          11
          """,
          'hidden': False,
          'locked': False,
          'multiline': False
        }
      ],
      'scored': True,
      'setup': r"""
      scm> (load-all ".")
      """,
      'teardown': '',
      'type': 'scheme'
    }
  ]
}
