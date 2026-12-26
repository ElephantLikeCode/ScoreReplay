///|
test "preflight counts include only the effective revision, before the strict cutoff" {
  let text = "1\tA\t8\t0\t0\n1\tA\t8\t1\t1.2\n1\tA\t8\t1\t1.2\n2\tB\t9\t0\tPENDING\n3\tA\t10\t0\tPENDING\n4\tC\t1\t0\tFAILED\n5\tC\t2\t0\t0"
  guard @score_replay.audit_tsv(text, before=10) is Ok(report) else {
    fail("fixture failed")
  }
  assert_true(report.rows == 7 && report.submissions == 5)
  assert_true(report.superseded == 1 && report.repeated == 1)
  assert_true(report.late == 1 && report.pending == 1)
  assert_true(report.failed == 1 && report.zero == 1 && report.eligible == 1)
}

///|
test "preflight propagates errors without returning partial totals" {
  assert_true(@score_replay.audit_tsv("", before=-1) == Err(InvalidDeadline))
  assert_true(
    @score_replay.audit_tsv("bad", before=0) ==
    Err(BadInput({ line: 1, column: 0, })),
  )
  let changed = "1\tA\t0\t0\t0\n1\tB\t0\t1\t0"
  assert_true(
    @score_replay.audit_tsv(changed, before=1) ==
    Err(BadHistory(IdentityChanged(1))),
  )
}
