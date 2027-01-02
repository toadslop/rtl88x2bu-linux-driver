# Host unit tests for the rtw-core domain types (A1; source now lives in
# rust/crates/core/src/types.rs after the C-01 workspace extraction).
# No kernel headers — rustc only.

ROOT      := ../../..
RUST_CORE := $(ROOT)/rust/crates/core
RUST_TYPES := $(RUST_CORE)/src/types.rs

.PHONY: test clean

test: test_domain_types
	./test_domain_types

test_domain_types: $(RUST_TYPES)
	rustc --edition 2021 --test $(RUST_TYPES) -o $@

clean:
	rm -f test_domain_types
