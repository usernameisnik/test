.PHONY: verify

# Verify the context-resilience guardrails that prevent mid-implementation
# loss on context overflow.
verify:
	@bash scripts/verify_context_resilience.sh
