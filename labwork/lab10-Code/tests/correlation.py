test = {
  'name': 'correlation',
  'points': 0,
  'suites': [
    {
      'cases': [
        {
          'code': r"""
          sqlite> SELECT ai_q1_correlation FROM correlation;
          0.16860307822631793
          sqlite> SELECT ai_q2_correlation FROM correlation;
          0.25227657690378436
          sqlite> SELECT ai_q3_correlation FROM correlation;
          0.017360252576954987
          sqlite> SELECT ai_q4_correlation FROM correlation;
          0.00818649925544072
          """,
          'hidden': False,
          'locked': False,
          'multiline': False
        }
      ],
      'ordered': False,
      'scored': True,
      'setup': r"""
      sqlite> .read lab10.sql
      """,
      'teardown': '',
      'type': 'sqlite'
    }
  ]
}
