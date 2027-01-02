# Concurrency

Look for:

- races
- deadlocks
- lock ordering
- missing synchronization
- atomic ordering
- reference count races
- interrupt races
- workqueue interactions
- timer interactions
- async callbacks
- completion ordering

Assume code may execute concurrently unless the kernel guarantees otherwise.

# Lifetime semantics

Verify that:

- references never outlive objects
- device objects remain valid
- callbacks cannot observe freed memory
- cleanup cannot race with users
- registrations match deregistrations
- ownership transitions are explicit

Pay special attention to:

- Arc
- Pin
- Box
- references into kernel-owned memory
- self-referential structures
- intrusive data structures
