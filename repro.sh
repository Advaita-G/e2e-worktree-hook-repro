#!/bin/sh
# Pushes good code, then broken code, through a pre-push hook.
# Uses a linked worktree, or the main checkout with: sh repro.sh main
# The second push should be blocked by the failing test.
set -u
repo=$(cd "$(dirname "$0")" && pwd)
work=$(mktemp -d)
git clone -q "$repo" "$work/main"
git init -q --bare "$work/origin.git"
git -C "$work/main" remote set-url origin "$work/origin.git"
git -C "$work/main" config user.name repro
git -C "$work/main" config user.email repro@example.test
git -C "$work/main" config commit.gpgsign false
cat > "$work/main/.git/hooks/pre-push" <<'HOOK'
#!/bin/sh
cd packages/app && npx e2e run --since-last-run
HOOK
chmod +x "$work/main/.git/hooks/pre-push"
if [ "${1:-worktree}" = main ]; then
  checkout="$work/main"
  git -C "$checkout" switch -q -c feature
else
  checkout="$work/linked"
  git -C "$work/main" worktree add -q -b feature "$checkout"
fi
ln -s "$repo/node_modules" "$checkout/node_modules"

echo "== push 1: the label is right"
git -C "$checkout" push -q origin feature
echo "exit $?"

echo 'export const label = "Broken";' > "$checkout/packages/ui/button.ts"
git -C "$checkout" commit -qam "break the label"
echo "== push 2: the label is broken, so the test should fail and block the push"
git -C "$checkout" push -q origin feature
echo "exit $?"
