///|
/// Classification applies after choosing the current revision. Absence of
/// a numeric score is a visible state, never implicitly a zero.
#derive(Eq, Debug)
pub(all) enum Reason {
  InvalidEvent(Invalid)
  OutsideWindow
  Awaiting
  Unscored
  Zero
  Candidate(Int32)
}

///|
/// The caller supplies the first excluded tick. A post-deadline verdict on a
/// pre-deadline submission stays eligible because its submitted tick is fixed.
pub fn Event::classify(self : Event, before~ : Int32) -> Reason {
  if self.validate() is Some(problem) {
    return InvalidEvent(problem)
  }
  if self.at >= before {
    return OutsideWindow
  }
  match self.verdict {
    Pending => Awaiting
    Failed => Unscored
    Scored(0) => Zero
    Scored(v) => Candidate(v)
  }
}
