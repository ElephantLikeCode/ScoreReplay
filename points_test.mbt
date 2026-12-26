///|
test "fixed point accepts mixed precision without floating point" {
  for
    (literal, expected) in [
      ("0", 0),
      ("0.001", 1),
      ("7.1", 7100),
      ("07.10", 7100),
      ("7.100", 7100),
      ("921.017", 921017),
      ("2147483.647", 2147483647),
    ] {
    assert_true(@score_replay.parse_points(literal) == Some(expected))
  }
}

///|
test "reject lossy decimals or invalid numbers" {
  for
    value in [
      "", ".", "1.", ".2", "2.0.0", "-1", "+1", "1.9999", " 2", "1e2", "2147483.648",
      "2147484", "999999999999999999999",
    ] {
    assert_true(@score_replay.parse_points(value) == None)
  }
}
