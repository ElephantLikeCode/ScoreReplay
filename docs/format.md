# Submission log format

Input is headerless tab-separated text. Blank lines are ignored. LF and CRLF are accepted. Each row has five fields, in order.

| Field | Rule |
|---|---|
| Submission ID | Positive decimal integer, globally unique per submission |
| Player | Non-empty exact alias, no padding or tabs. Unicode is retained verbatim. |
| Submitted tick | Nonnegative integer in a single documented time unit |
| Revision | Nonnegative integer. Larger numbers replace prior verdicts. |
| Outcome | PENDING, FAILED or nonnegative decimal points with up to three fractional digits |

Integer fields fit in a signed 32-bit value. The largest score is 2147483.647. The point parser rejects scientific notation, signs, and extra precision. Choose a common time origin before import. Rejudging does not change the original submission tick.

A parse failure returns a physical line and column, counting from one. Column zero means the number of fields was wrong. The result contains no row text. Do not upload real participant identities.
