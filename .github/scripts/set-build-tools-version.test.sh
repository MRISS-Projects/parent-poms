#!/bin/sh
# Tests for set-build-tools-version.sh. Run: sh set-build-tools-version.test.sh
set -u

DIR="$(dirname "$0")"
SCRIPT="$DIR/set-build-tools-version.sh"
PRODUCTS="$DIR/../../products/pom.xml"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
failures=0

ok() { echo "ok   - $1"; }
fail() { echo "FAIL - $1"; failures=$((failures + 1)); }

# pom <file> <build-tools version>: a products-like POM whose parent is at 3.11.3-SNAPSHOT too,
# so a rewrite that is not scoped to the build-tools dependency shows up.
pom() {
  cat > "$1" <<EOF
<project>
    <parent>
        <groupId>com.mriss</groupId>
        <artifactId>mriss-parent</artifactId>
        <version>3.11.3-SNAPSHOT</version>
    </parent>
    <build>
        <pluginManagement>
            <plugins>
                <plugin>
                    <artifactId>maven-checkstyle-plugin</artifactId>
                    <dependencies>
                        <dependency>
                            <groupId>com.mriss</groupId>
                            <artifactId>build-tools</artifactId>
                            <version>$2</version>
                        </dependency>
                    </dependencies>
                </plugin>
            </plugins>
        </pluginManagement>
    </build>
</project>
EOF
}

# exit_of <args...>: the script's exit code, its output discarded.
exit_of() { sh "$SCRIPT" "$@" >/dev/null 2>&1; echo $?; }

f="$TMP/rewrite.xml"; pom "$f" 3.11.3-SNAPSHOT
if [ "$(exit_of "$f" 3.11.3-SNAPSHOT 3.11.3)" -eq 0 ] \
    && grep -q '<version>3.11.3</version>' "$f" \
    && [ "$(grep -c '<version>3.11.3-SNAPSHOT</version>' "$f")" -eq 1 ]; then
  ok "rewrites the build-tools version and only that one"
else
  fail "rewrites the build-tools version and only that one"
fi

f="$TMP/absent.xml"; pom "$f" 3.11.2; cp "$f" "$f.before"
if [ "$(exit_of "$f" 3.11.3-SNAPSHOT 3.11.3)" -eq 1 ] && cmp -s "$f" "$f.before"; then
  ok "fails, and changes nothing, when build-tools is not at the expected version"
else
  fail "fails, and changes nothing, when build-tools is not at the expected version"
fi

# The second reference is at another version, so only the script's count of every build-tools
# reference can reject it: one at <from> is there, and a rewrite would leave the other behind.
f="$TMP/twice.xml"; pom "$f" 3.11.3-SNAPSHOT
sed 's|</dependencies>|<dependency><groupId>com.mriss</groupId><artifactId>build-tools</artifactId><version>3.11.2</version></dependency></dependencies>|' \
  "$f" > "$f.tmp" && mv "$f.tmp" "$f"; cp "$f" "$f.before"
if [ "$(exit_of "$f" 3.11.3-SNAPSHOT 3.11.3)" -eq 1 ] && cmp -s "$f" "$f.before"; then
  ok "fails, and changes nothing, when build-tools appears more than once"
else
  fail "fails, and changes nothing, when build-tools appears more than once"
fi

# With no build-tools at all, the error says so, rather than calling it a duplicate.
f="$TMP/none.xml"; pom "$f" 3.11.3-SNAPSHOT
sed 's|<artifactId>build-tools</artifactId>|<artifactId>other-tools</artifactId>|' "$f" > "$f.tmp" && mv "$f.tmp" "$f"
if sh "$SCRIPT" "$f" 3.11.3-SNAPSHOT 3.11.3 2>&1 | grep -q 'found 0 references'; then
  ok "reports zero references when build-tools is absent"
else
  fail "reports zero references when build-tools is absent"
fi

if [ "$(exit_of "$TMP/missing.xml" 3.11.3-SNAPSHOT 3.11.3)" -eq 1 ]; then
  ok "fails on a missing file"
else
  fail "fails on a missing file"
fi

if [ "$(exit_of "$TMP/rewrite.xml" 3.11.3)" -eq 1 ]; then
  ok "fails without all three arguments"
else
  fail "fails without all three arguments"
fi

# The real products/pom.xml: names build-tools at the root's version, and round-trips.
f="$TMP/products.xml"; cp "$PRODUCTS" "$f"
# Carriage returns are stripped first, so a checkout with core.autocrlf=true reads the same.
root_version=$(tr -d '\r' < "$DIR/../../pom.xml" | sed -n 's|^    <version>\(.*\)</version>$|\1|p' | head -n 1)
if [ -n "$root_version" ] \
    && [ "$(exit_of "$f" "$root_version" 9.9.9)" -eq 0 ] \
    && [ "$(exit_of "$f" 9.9.9 "$root_version")" -eq 0 ] \
    && cmp -s "$f" "$PRODUCTS"; then
  ok "products/pom.xml names build-tools at the root's version ($root_version) and round-trips"
else
  fail "products/pom.xml names build-tools at the root's version (${root_version:-unread}) and round-trips"
fi

if [ "$failures" -eq 0 ]; then
  echo "All set-build-tools-version tests passed."
else
  echo "$failures set-build-tools-version test(s) failed."
fi
[ "$failures" -eq 0 ]
