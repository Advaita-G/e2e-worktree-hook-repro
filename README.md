# e2e skips a failing test in a linked worktree's git hook

`e2e run --since-last-run` runs in a `pre-push` hook, from `packages/app`. The test imports `packages/ui/button.ts`.

```sh
npm install
sh repro.sh
```

The script clones this repository to a temporary folder, adds a linked worktree, and pushes twice to a local bare repository. No browser or network is needed.

1. The label is right. The test passes and the push goes through.
2. The label is broken. The test should fail and block the push. Instead it is left out, and the push goes through.

In the main checkout the second push is blocked, as expected. Run `sh repro.sh main` to see that.
