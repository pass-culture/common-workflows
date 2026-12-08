# Setup actionlint

This action installs and runs [`actionlint`](https://github.com/pass-culture/actionlint).

## Example

```
steps:
    - name: setup
    uses: actions/checkout@v6

    - uses: pass-culture/common-workflows/actions/actionlint-check@<commit hash>
      with:
        check-names: true
```

`check-names` is off by default. When enabled, each file in `.github/workflows` must:

- start with `ci_`, `cd_`, `docker_`, `slack_` or `test_`
- contain `_sub_` when it uses `workflow_call`, except `docker_*` and `slack_*` workflows
- have a top-level `name` matching `<digit> [CI|CD|Docker|Slack|test|on_workflow] <text>`
