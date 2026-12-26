///|
/// A line and a column, both one-based. Column 0 denotes a malformed row.
#derive(Eq, Debug)
pub(all) struct InputError {
  line : Int32
  column : Int32
}

///|
/// Parse headerless TSV: id, player, submitted tick, revision, outcome.
/// Keep the physical line number even for blank lines and CRLF files.
pub fn parse_tsv(text : String) -> Result[Array[Event], InputError] {
  let out : Array[Event] = []
  let mut line = 0
  for raw in text.split("\n") {
    line += 1
    let row = raw.trim_end(chars="\r")
    if row.length() == 0 {
      continue
    }
    let fields = row.split("\t").to_array()
    if fields.length() != 5 {
      return Err({ line, column: 0, })
    }
    guard decimal(fields[0].to_owned(), 2147483647) is Some(id) && id > 0 else {
      return Err({ line, column: 1, })
    }
    let player = fields[1].to_owned()
    if player.length() == 0 ||
      player.trim().length() != player.length() ||
      player.contains_char('\r') {
      return Err({ line, column: 2, })
    }
    guard decimal(fields[2].to_owned(), 2147483647) is Some(at) else {
      return Err({ line, column: 3, })
    }
    guard decimal(fields[3].to_owned(), 2147483647) is Some(revision) else {
      return Err({ line, column: 4, })
    }
    let verdict : Verdict = match fields[4].to_owned() {
      "PENDING" => Pending
      "FAILED" => Failed
      score => {
        guard parse_points(score) is Some(value) else {
          return Err({ line, column: 5, })
        }
        Scored(value)
      }
    }
    out.push({ id, player, at, revision, verdict, })
  }
  Ok(out)
}
