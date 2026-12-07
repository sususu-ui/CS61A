test = {
  'name': 'reverse',
  'points': 1,
  'suites': [
    {
      'cases': [
        {
          'code': r"""
          scm> (reverse '(1 2 3 4 5))
          (5 4 3 2 1)
          scm> (reverse '(#t #f #t #f))
          (#f #t #f #t)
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
