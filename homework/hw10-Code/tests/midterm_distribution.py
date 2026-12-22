test = {
  'name': 'midterm_distribution',
  'points': 100,
  'suites': [
    {
      'cases': [
        {
          'code': r"""
          sqlite> select * from midterm_distribution;
          100|1
          90|9
          80.0|13
          70.0|16
          60.0|18
          50.0|12
          40.0|20
          30.0|9
          20|15
          10|6
          0|1
          """,
          'hidden': False,
          'locked': False,
          'multiline': False
        }
      ],
      'ordered': False,
      'scored': True,
      'setup': r"""
      sqlite> .read hw10.sql
      """,
      'teardown': '',
      'type': 'sqlite'
    }
  ]
}
