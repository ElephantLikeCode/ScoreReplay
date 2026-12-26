///|
/// A numeric result uses exact integer milli-points. Zero is a real score.
#derive(Eq, Debug)
pub(all) enum Verdict {
  Pending
  Failed
  Scored(Int32)
}

///|
/// The submission ID is unique across contestants. The submission time is
/// immutable across revisions. All times are nonnegative contest ticks.
#derive(Eq, Debug)
pub(all) struct Event {
  id : Int32
  player : String
  at : Int32
  revision : Int32
  verdict : Verdict
}

///|
#derive(Eq, Debug)
pub(all) enum Invalid {
  BadId
  MissingPlayer
  MalformedPlayer
  BadTime
  BadRevision
  NegativeScore
}

///|
fn valid_alias(name : String) -> Bool {
  name.length() > 0 &&
  name.trim().length() == name.length() &&
  !name.contains_char('\r') &&
  !name.contains_char('\n') &&
  !name.contains_char('\t')
}

///|
/// Report the first broken invariant before the event enters a history.
pub fn Event::validate(self : Event) -> Invalid? {
  if self.id <= 0 {
    return Some(BadId)
  }
  if self.player.length() == 0 {
    return Some(MissingPlayer)
  }
  if !valid_alias(self.player) {
    return Some(MalformedPlayer)
  }
  if self.at < 0 {
    return Some(BadTime)
  }
  if self.revision < 0 {
    return Some(BadRevision)
  }
  match self.verdict {
    Scored(v) if v < 0 => Some(NegativeScore)
    _ => None
  }
}
