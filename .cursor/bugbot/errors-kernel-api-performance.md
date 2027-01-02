# Error handling

Check that:

- every error path frees resources
- cleanup is symmetric
- errno values are preserved
- partial initialization is handled
- fallible operations cannot leak resources

Compare all error paths against the C implementation.

# Kernel API usage

Verify:

- APIs are used correctly
- required locking is held
- documented preconditions are satisfied
- return values are handled
- callback contracts are respected

Do not assume safe wrappers remove kernel requirements.

# Performance

Only report measurable concerns. Examples:

- unnecessary allocation
- additional copies
- unnecessary reference counting
- lock contention
- cache effects

Do not speculate. Do not optimize at the expense of clarity unless justified.
