///|
/// Synthetic records. The cutoff is 19:00, measured in minutes after 18:00.
fn main {
  let lines = [
    "1\tA\t10\t0\t95", "2\tA\t30\t0\t90", "3\tA\t50\t0\tFAILED", "4\tB\t15\t0\t93",
    "5\tB\t59\t0\t0", "6\tC\t40\t0\t90", "7\tC\t60\t0\t99", "8\tA\t58\t0\tPENDING",
    "8\tA\t58\t0\tPENDING",
  ]
  let before = lines.join("\n")
  let after = before + "\n8\tA\t58\t1\t96"
  for (label, log) in [("initial", before), ("rejudged", after)] {
    match @replay.audit_tsv(log, before=60) {
      Err(_) => abort("synthetic log should be valid")
      Ok(a) => {
        println(
          "\{label}   rows=\{a.rows} repeated=\{a.repeated} superseded=\{a.superseded} submissions=\{a.submissions}",
        )
        println(
          "  eligible=\{a.eligible} pending=\{a.pending} zero=\{a.zero} failed=\{a.failed} late=\{a.late}",
        )
      }
    }
  }
}
