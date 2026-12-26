///|
#derive(Eq, Debug)
pub(all) enum HistoryError {
  BadEvent(Int32, Invalid)
  IdentityChanged(Int32)
  ConflictingRevision(Int32, Int32)
}

///|
/// Each unique submission appears once, ordered by submission ID.
/// All prior revisions are checked, even if a newer revision exists.
#derive(Eq, Debug)
pub(all) struct History {
  current : Array[Event]
  duplicates : Int32
  superseded : Int32
}

///|
/// Never mutate the caller's log. Use adjacent pairs after sorting instead
/// of choosing the last row received, which is unsafe for delayed rejudges.
pub fn reconcile(events : Array[Event]) -> Result[History, HistoryError] {
  let ordered = events.copy()
  ordered.sort_by(fn(a, b) {
    if a.id == b.id {
      a.revision.compare(b.revision)
    } else {
      a.id.compare(b.id)
    }
  })
  let current : Array[Event] = []
  let mut duplicates = 0
  let mut superseded = 0
  for e in ordered {
    if e.validate() is Some(problem) {
      return Err(BadEvent(e.id, problem))
    }
    let idx = current.length() - 1
    if idx < 0 || current[idx].id != e.id {
      current.push(e)
      continue
    }
    let prev = current[idx]
    if prev.player != e.player || prev.at != e.at {
      return Err(IdentityChanged(e.id))
    }
    if prev.revision == e.revision {
      if prev.verdict != e.verdict {
        return Err(ConflictingRevision(e.id, e.revision))
      }
      duplicates += 1
    } else {
      current[idx] = e
      superseded += 1
    }
  }
  Ok({ current, duplicates, superseded, })
}
