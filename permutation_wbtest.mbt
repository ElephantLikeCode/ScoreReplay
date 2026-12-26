///|
/// Enumerate each delivery order, including duplicate packets, without a seed.
fn visit_orders(
  input : Array[Event],
  start : Int32,
  check : (Array[Event]) -> Unit raise,
) -> Int32 raise {
  if start == input.length() {
    check(input)
    return 1
  }
  let mut visits = 0
  for i in start..<input.length() {
    let next = input.copy()
    next[start] = input[i]
    next[i] = input[start]
    visits += visit_orders(next, start + 1, check)
  }
  visits
}

///|
test "the same ledger survives all 120 delivery orders and re-import" {
  let e : Event = { id: 5, player: "A", at: 12, revision: 0, verdict: Pending, }
  let v1 = { ..e, revision: 1, verdict: Scored(45000), }
  let v2 = { ..e, revision: 2, verdict: Failed, }
  let other = { ..e, id: 6, player: "B", }
  let events = [e, v1, v1, v2, other]
  let n = visit_orders(events, 0, delivery => {
    guard reconcile(delivery) is Ok(result) else {
      fail("valid order rejected")
    }
    assert_true(
      result == { current: [v2, other], duplicates: 1, superseded: 2, },
    )
    assert_true(
      result.current.length() + result.duplicates + result.superseded ==
      delivery.length(),
    )
    let doubled = delivery.copy()
    for record in delivery {
      doubled.push(record)
    }
    guard reconcile(doubled) is Ok(repeated) else { fail("repeat rejected") }
    assert_true(repeated.current == result.current)
    assert_true(repeated.duplicates == 6 && repeated.superseded == 2)
  })
  assert_true(n == 120)
}

///|
test "conflicting old verdicts remain visible in every order" {
  let e : Event = { id: 5, player: "A", at: 12, revision: 0, verdict: Pending, }
  let conflict = { ..e, verdict: Scored(100), }
  let replacement = { ..e, revision: 1, verdict: Scored(150), }
  let n = visit_orders([e, conflict, replacement], 0, log => {
    assert_true(reconcile(log) == Err(ConflictingRevision(5, 0)))
  })
  assert_true(n == 6)
}
