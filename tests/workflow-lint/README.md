# Planted workflows

Inputs of `scripts/test-workflow-lint.sh`: the workflow lint of CI must reject
each `bad-*.yml` for the reason in its name and accept `good.yml`. They are
not in `.github/workflows`, so GitHub never runs them.
