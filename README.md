# Round-Robin Arbiter Verification Lab

An educational, parameterized SystemVerilog request arbiter. A one-hot grant
selects the first pending port in round-robin order. A selection is held under
backpressure and the pointer advances only on acceptance.

**Interface contract:** Hold each request until its grant is accepted on a
rising edge with ready high. Reset is sampled synchronously and suppresses
grant while asserted. PORTS must be at least one. Fairness is measured in
other accepted transfers, not clock cycles: a stalled downstream can delay
every requester indefinitely.

Run with GNU Make and Icarus Verilog (verified using 12.0):

    make test
    sh scripts/negative-controls.sh

The queue-based scoreboard ran 14,400 cycles over ports 1, 2, 3 and 5 with three
seeds. It checks grant identity, stalls, reset, wraparound, and the bound of
PORTS-1 other acceptances for a persistent request. The directed stall case
introduces a higher-priority request while an earlier grant is held. Two
negative controls intentionally break the hold and advance rules and must
fail on a scoreboard mismatch, not a compile error.

This is simulation coverage, not a formal proof, timing sign-off, or a
production IP qualification. Implementation and verification were AI-assisted.
