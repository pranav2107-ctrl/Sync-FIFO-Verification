# Regression results

Tool: Questa Sim-64 10.6_1 | Script: `scripts/run_fifo.pl` | Runs: 3

| Run | Licenses checked out | Result |
| --- | --- | --- |
| 1 | msimhdlsim, mtiverification, svverification | PASS |
| 2 | msimhdlsim, mtiverification, svverification | PASS |
| 3 | msimhdlsim, mtiverification, svverification | PASS |

All three runs finished with zero errors.

## Directed test plan

| Scenario | Stimulus | Expected outcome |
| --- | --- | --- |
| Normal write | `write_data(10, 20, 30)` | Data stored, count increments |
| Normal read | `read_data()` x 3 | Correct data returned in order |
| Underflow | `read_data()` on empty FIFO | Read blocked, no error raised |
| Overflow | Write to full FIFO (depth = 4) | Write blocked, no data lost |
| Interleaved | Write x 4, read x 4 | All data matched against reference model |

## What the passing run shows

- Every read matched the reference model (`READ CORRECT` for every read).
- Full and empty flags blocked illegal writes and reads (`WRITE BLOCKED`, `READ BLOCKED`).
- No SVA assertion fired.
- Run ended with `PASS: FIFO working correctly` at 546 ns.
