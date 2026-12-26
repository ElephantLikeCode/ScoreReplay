///|
test "evaluate the cutoff on the submission, not on the rejudge" {
  let e : Event = { id: 5, player: "P", at: 99, revision: 0, verdict: Pending, }
  assert_true(e.classify(before=99) == OutsideWindow)
  assert_true(e.classify(before=100) == Awaiting)
  let revised = { ..e, revision: 8, verdict: Scored(1200), }
  guard reconcile([revised, e]) is Ok(h) else { fail("valid history rejected") }
  assert_true(h.current[0].classify(before=100) == Candidate(1200))
  assert_true(h.current[0].classify(before=99) == OutsideWindow)
}

///|
test "distinguish failure from zero with no implicit grace period" {
  let e : Event = { id: 5, player: "P", at: 0, revision: 0, verdict: Failed, }
  assert_true(
    ({ ..e, verdict: Scored(-2), } : Event).classify(before=1) ==
    InvalidEvent(NegativeScore),
  )
  assert_true(e.classify(before=0) == OutsideWindow)
  assert_true(e.classify(before=1) == Unscored)
  assert_true(({ ..e, verdict: Scored(0), } : Event).classify(before=1) == Zero)
}
