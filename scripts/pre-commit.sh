#!/bin/sh
# Anti-leak pre-commit hook.  Install:  ln -sf ../../scripts/pre-commit.sh .git/hooks/pre-commit
# (Windows: works from Git Bash; or copy the file to .git/hooks/pre-commit)
# 1) author email must be GitHub noreply   2) no risky file types staged
# 3) gitleaks on staged changes (.gitleaks.toml)   4) personal forbidden strings from a file OUTSIDE the repo
set -u
fail() { printf '\n\033[31mCOMMIT BLOCKED:\033[0m %s\n' "$1" >&2; exit 1; }
warn() { printf '\033[33mwarning:\033[0m %s\n' "$1" >&2; }

email=$(git config user.email || true)
case "$email" in
  *@users.noreply.github.com) ;;
  *) fail "user.email ('$email') is not your GitHub noreply address.
  Set it: git config user.email 'ID+USERNAME@users.noreply.github.com' (GitHub → Settings → Emails)";;
esac

bad=$(git diff --cached --name-only --diff-filter=ACMR | grep -iE '\.(png|jpe?g|webp|heic|gif|csv|vcf|ovpn|env|pem|key|p12|pfx|kdbx|pcapng?)$' || true)
[ -n "$bad" ] && [ "${ALLOW_FILES:-0}" != 1 ] && fail "risky files staged:
$bad
  (if reviewed and anonymised: ALLOW_FILES=1 git commit ...)"

command -v gitleaks >/dev/null || fail "gitleaks not installed (https://github.com/gitleaks/gitleaks)"
gitleaks git --pre-commit --staged --redact --no-banner -c .gitleaks.toml >&2 || fail "gitleaks found possible sensitive data (see above)"

F="${FORBIDDEN_FILE:-$HOME/.config/home-security-audit/forbidden.txt}"
if [ ! -r "$F" ]; then
  warn "no personal forbidden-strings file at $F — create one (public IP, SSIDs, name, email, serials; one per line)"
  exit 0
fi
added=$(git diff --cached -U0 --no-color | grep -E '^\+' | grep -vE '^\+\+\+ ')
names=$(git diff --cached --name-only)
hits=$(grep -vE '^\s*(#|$)' "$F" | while IFS= read -r pat; do
  printf '%s\n%s\n' "$added" "$names" | grep -qiF -- "$pat" && echo "  - line $(grep -nxF -- "$pat" "$F" | cut -d: -f1) of $F"
done)
[ -n "$hits" ] && fail "personal forbidden strings found:
$hits"
exit 0
