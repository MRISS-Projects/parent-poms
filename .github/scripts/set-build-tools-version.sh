#!/bin/sh
# Rewrites the version at which products/pom.xml names com.mriss:build-tools.
#
# Usage: set-build-tools-version.sh <pom> <from version> <to version>
#
# #116: products names build-tools, a module of this reactor, with a literal version, because a
# property or ${project.version} would be interpolated in the consumer, as the consumer's own
# version. deploy.yml's versions:set does not rewrite it: the root pom's versions-maven-plugin
# configuration sets processDependencies to false, and that is the only setting under which
# versions:set touches a plugin's dependencies. So the release calls this script, once with the
# release version before anything is deployed and once with the next SNAPSHOT afterwards.
#
# It fails, changing nothing, unless the build-tools dependency appears exactly once and at
# <from version>, and it checks the result: a release must never deploy a products that names a
# version of build-tools other than the one it deploys beside it.
set -eu

if [ "$#" -ne 3 ] || [ -z "$1" ] || [ -z "$2" ] || [ -z "$3" ]; then
  echo "Usage: $0 <pom> <from version> <to version>" >&2
  exit 1
fi
pom="$1"; from="$2"; to="$3"

if [ ! -f "$pom" ]; then
  echo "ERROR: $pom does not exist." >&2
  exit 1
fi

# The dependency as products writes it: groupId, artifactId, version, on consecutive lines. Every
# build-tools reference is counted too: a second one, at any version, would be left behind.
# -0777 reads the whole file as one string.
counts=$(FROM="$from" perl -0777 -ne '
  my $at = () = /<groupId>com\.mriss<\/groupId>\s*<artifactId>build-tools<\/artifactId>\s*<version>\Q$ENV{FROM}\E<\/version>/g;
  my $all = () = /<artifactId>build-tools<\/artifactId>/g;
  print "$all $at";
' "$pom")
if [ "$counts" != "1 1" ]; then
  all=${counts% *}; at=${counts#* }
  echo "ERROR: $pom must name com.mriss:build-tools exactly once, at $from" \
    "(found $all references, $at of them at $from)." >&2
  exit 1
fi

tmp="$pom.set-build-tools-version.tmp"
FROM="$from" TO="$to" perl -0777 -pe '
  s/(<groupId>com\.mriss<\/groupId>\s*<artifactId>build-tools<\/artifactId>\s*<version>)\Q$ENV{FROM}\E(<\/version>)/$1$ENV{TO}$2/;
' "$pom" > "$tmp"

after=$(TO="$to" perl -0777 -ne '
  my $n = () = /<artifactId>build-tools<\/artifactId>\s*<version>\Q$ENV{TO}\E<\/version>/g;
  print $n;
' "$tmp")
if [ "$after" != "1" ]; then
  rm -f "$tmp"
  echo "ERROR: rewriting build-tools in $pom from $from to $to did not take." >&2
  exit 1
fi
mv "$tmp" "$pom"
echo "$pom names com.mriss:build-tools at $to (was $from)."
