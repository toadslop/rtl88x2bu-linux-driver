# Semantic equivalence

Treat the original C driver as the reference implementation unless the PR explicitly states otherwise.

Look for differences in:

- initialization order
- cleanup order
- error paths
- callback registration
- interrupt handling
- locking
- allocation strategy
- reference counting
- device lifetime
- power management
- suspend/resume
- DMA behavior
- memory barriers
- ordering guarantees
- timeout behavior
- retry logic
- probe/remove behavior

Any behavioral change should either be intentional and documented or reported.
