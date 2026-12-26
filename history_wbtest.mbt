///|
test "use revision, keep submission time, count retransmissions independently" {
  let a : Event = { id: 3, player: "A", at: 15, revision: 0, verdict: Pending, }
  let b = { ..a, revision: 2, verdict: Scored(400), }
  let c = { ..a, id: 1, at: 18, verdict: Failed, }
  let raw = [b, c, a, a, b]
  let expected : History = { current: [c, b], duplicates: 2, superseded: 1, }
  assert_true(reconcile(raw) == Ok(expected))
  assert_true(reconcile(raw.rev()) == Ok(expected))
  assert_true(raw[0] == b)
  assert_true(
    reconcile([]) == Ok({ current: [], duplicates: 0, superseded: 0, }),
  )
}

///|
test "a late revision cannot hide conflicting earlier evidence" {
  let a : Event = { id: 2, player: "A", at: 0, revision: 0, verdict: Pending, }
  let b = { ..a, revision: 1, verdict: Scored(1), }
  assert_true(
    reconcile([a, b, { ..a, verdict: Failed, }]) ==
    Err(ConflictingRevision(2, 0)),
  )
  assert_true(reconcile([a, { ..b, at: 1, }]) == Err(IdentityChanged(2)))
  assert_true(reconcile([a, { ..b, player: "X", }]) == Err(IdentityChanged(2)))
  assert_true(
    reconcile([{ ..a, revision: -2, }]) == Err(BadEvent(2, BadRevision)),
  )
}
