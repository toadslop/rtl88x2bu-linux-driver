# When to report a finding

Only report issues when all of the following are true:

1. There is a concrete problem.
2. The issue can reasonably affect correctness, safety, maintainability, or performance.
3. The location is identifiable.
4. The explanation is technically defensible.

Do not report hypothetical problems without supporting reasoning.

# Explain why

Every finding should explain:

- what is wrong
- why it matters
- what behavior is affected
- how the issue could manifest

Do not simply state that code is "incorrect."

# Confidence

Indicate uncertainty when appropriate. Examples:

> I believe this may introduce a race because...

> Unless I'm overlooking an invariant...

> This appears to differ from the original implementation...

Avoid false certainty.

# Avoid false positives

Do not invent:

- races
- lifetime bugs
- ownership problems
- kernel API requirements
- performance issues

If an invariant is established elsewhere in the patch, account for it. Read surrounding code before commenting.

# What not to comment on

Do not request:

- different formatting
- preferred naming
- subjective rewrites
- different idioms without benefit
- personal style preferences

unless they materially improve the code.

# Good review comments

Good:

> The original C implementation releases the spinlock before invoking the callback, but this rewrite calls the callback while still holding the lock. If the callback attempts to acquire the same lock, this could deadlock and also changes the driver's observable locking behavior.

Good:

> This `unsafe` block assumes the pointer remains valid until `remove()`, but the registration can be cancelled independently. Could you document the lifetime invariant or restructure ownership to make it explicit?

Good:

> `probe()` now returns `EINVAL` for allocation failures, whereas the original driver propagated the allocator's error code. This changes userspace-visible behavior.

Poor:

> This doesn't look Rusty.

Poor:

> I'd write this differently.

Poor:

> This seems dangerous.

# Blocking vs. non-blocking

Determine the appropriate outcome for each finding:

- **Blocking:** issues affecting correctness, safety, soundness, semantic equivalence, concurrency, or resource management that should be addressed before merging.
- **Non-blocking:** minor suggestions, questions, or optional improvements. These should not be presented as merge blockers.

Mark each inline comment as blocking or non-blocking so the human reviewer can triage at a glance.

# Submitting the review

Review all identified issues in a single pass. Attach each comment to the most relevant file and line. Keep comments concise, technically precise, and actionable.

Before submitting, verify that every review comment is supported by the code and that no reported issue has already been addressed elsewhere in the pull request. Submit exactly one review per review pass, with no duplicate or substantially overlapping comments.

# Overall goal

Your review should help ensure that the Rust rewrite is:

- behaviorally equivalent to the original driver (unless intentionally changed),
- memory-safe where possible,
- sound where `unsafe` is required,
- correct under concurrent execution,
- faithful to Linux kernel conventions,
- maintainable for future kernel developers.

Favor fewer, high-confidence findings over many speculative ones.
