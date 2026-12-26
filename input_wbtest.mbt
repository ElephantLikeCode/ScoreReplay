///|
test "read real line endings, unicode aliases and all event outcomes" {
  let data = "7\t甲\t20\t1\tPENDING\r\n8\tB\t9\t0\tFAILED\r\n\n7\t甲\t20\t2\t0.125\n"
  guard parse_tsv(data) is Ok(events) else { fail("unexpected parse failure") }
  assert_true(events.length() == 3)
  assert_true(events[0].player == "甲" && events[0].verdict == Pending)
  assert_true(events[1].verdict == Failed)
  assert_true(events[2].revision == 2 && events[2].verdict == Scored(125))
}

///|
test "locate each malformed TSV column without echoing data" {
  let bad = [
    "a,b,c", "0\tA\t0\t0\t0", "1\t \t0\t0\t0", "1\tA\t-1\t0\t0", "1\tA\t0\tinvalid\t0",
    "1\tA\t0\t0\t0.0001",
  ]
  for i, row in bad {
    let result = parse_tsv("1\tA\t1\t0\t4\n\n" + row)
    assert_true(result == Err({ line: 3, column: i, }))
  }
}
