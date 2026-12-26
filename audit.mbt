///|
/// The two accounting identities are
/// rows = repeated + superseded + submissions and
/// submissions = late + pending + failed + zero + eligible.
#derive(Eq, Debug)
pub(all) struct Audit {
  rows : Int32
  repeated : Int32
  superseded : Int32
  submissions : Int32
  late : Int32
  pending : Int32
  failed : Int32
  zero : Int32
  eligible : Int32
}

///|
#derive(Eq, Debug)
pub(all) enum AuditError {
  InvalidDeadline
  BadInput(InputError)
  BadHistory(HistoryError)
}

///|
/// Produce only counts. No player aliases or raw submissions leave the audit.
pub fn audit_tsv(text : String, before~ : Int32) -> Result[Audit, AuditError] {
  if before < 0 {
    return Err(InvalidDeadline)
  }
  let events = match parse_tsv(text) {
    Err(err) => return Err(BadInput(err))
    Ok(data) => data
  }
  let h = match reconcile(events) {
    Err(err) => return Err(BadHistory(err))
    Ok(data) => data
  }
  let mut late = 0
  let mut pending = 0
  let mut failed = 0
  let mut zero = 0
  let mut eligible = 0
  for e in h.current {
    match e.classify(before~) {
      InvalidEvent(err) => return Err(BadHistory(BadEvent(e.id, err)))
      OutsideWindow => late += 1
      Awaiting => pending += 1
      Unscored => failed += 1
      Zero => zero += 1
      Candidate(_) => eligible += 1
    }
  }
  Ok({
    rows: events.length(),
    repeated: h.duplicates,
    superseded: h.superseded,
    submissions: h.current.length(),
    late,
    pending,
    failed,
    zero,
    eligible,
  })
}
