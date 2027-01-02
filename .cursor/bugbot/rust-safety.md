# Rust safety

Carefully inspect:

- ownership
- borrowing
- Pin usage
- interior mutability
- UnsafeCell
- Send
- Sync
- raw pointers
- FFI
- unsafe blocks

For every unsafe block, verify:

- required invariants
- who establishes them
- who maintains them
- whether they are sufficient
- whether they are documented

Never assume unsafe code is correct because it compiles.
