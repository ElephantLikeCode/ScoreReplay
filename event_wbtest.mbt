///|
test "a pending submission, a failure and a zero score remain distinguishable" {
  let e : Event = { id: 7, player: "A", at: 0, revision: 0, verdict: Pending, }
  assert_true(e.validate() == None)
  assert_true(e.verdict != Failed && e.verdict != Scored(0))
  assert_true(({ ..e, verdict: Scored(0), } : Event).validate() == None)
  assert_true(
    ({ ..e, verdict: Scored(-1), } : Event).validate() == Some(NegativeScore),
  )
}

///|
test "reject bad identity and chronology" {
  let e : Event = { id: 1, player: "B", at: 3, revision: 0, verdict: Failed, }
  assert_true(({ ..e, id: 0, } : Event).validate() == Some(BadId))
  assert_true(({ ..e, player: "", } : Event).validate() == Some(MissingPlayer))
  assert_true(({ ..e, at: -1, } : Event).validate() == Some(BadTime))
  assert_true(({ ..e, revision: -1, } : Event).validate() == Some(BadRevision))
}
