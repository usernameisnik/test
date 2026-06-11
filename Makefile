.PHONY: verify

# Verify the asset-fidelity guardrails that prevent the agent from substituting
# its own UI components for user-provided image assets.
verify:
	@bash scripts/verify_asset_fidelity.sh
