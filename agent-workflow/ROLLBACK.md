# Rollback plan

1. Identify the last good tag: `git describe --tags --abbrev=0 HEAD^`
2. Revert the bad change: `git revert --no-edit <bad_sha>` (never rewrite shared history)
3. Re-run the gate: `bash agent-workflow/commands/ci-check.sh .`
4. Redeploy the reverted commit, or check out the last good tag and deploy it.
5. Confirm readiness/health endpoint returns OK after rollback.
6. Record the incident and the evidence log from `deploy-gate`.
