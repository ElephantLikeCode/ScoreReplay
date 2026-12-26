///|
/// Unsigned base-10 only. Check before multiplying so wrapping is impossible.
fn decimal(text : String, cap : Int32) -> Int32? {
  if text.length() == 0 {
    return None
  }
  let mut n = 0
  for ch in text {
    if !ch.is_ascii_digit() {
      return None
    }
    let digit = ch.to_int() - '0'.to_int()
    if n > cap / 10 || (n == cap / 10 && digit > cap % 10) {
      return None
    }
    n = n * 10 + digit
  }
  Some(n)
}

///|
/// Exact fixed point. Reject unsupported precision rather than rounding a tie.
/// The maximum value is 2147483.647, i.e. 2147483647 milli-points.
pub fn parse_points(text : String) -> Int32? {
  let parts = text.split(".").to_array()
  if parts.length() > 2 {
    return None
  }
  guard decimal(parts[0].to_owned(), 2147483) is Some(whole) else {
    return None
  }
  let fraction = if parts.length() == 1 {
    0
  } else {
    let tail = parts[1].to_owned()
    guard decimal(tail, 999) is Some(raw) else { return None }
    match tail.length() {
      1 => raw * 100
      2 => raw * 10
      3 => raw
      _ => return None
    }
  }
  if whole == 2147483 && fraction > 647 {
    return None
  }
  Some(whole * 1000 + fraction)
}
