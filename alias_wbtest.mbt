///|
test "programmatic entry must reject aliases that cannot round-trip as one field" {
  let base : Event = {
    id: 1,
    player: "A",
    at: 1,
    revision: 0,
    verdict: Pending,
  }
  for name in [" ", " A", "A ", "A\tB", "A\nB", "A\rB"] {
    let e = { ..base, player: name, }
    assert_true(e.validate() != None)
  }
  for name in ["A", "Ada Lovelace", "选手一", "A_B"] {
    let e = { ..base, player: name, }
    assert_true(e.validate() == None)
  }
}
