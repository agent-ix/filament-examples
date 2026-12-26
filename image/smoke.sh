#!/bin/sh
# Smoke test, run inside the image: tool versions, the baked-in examples, and
# the driver's typed response for verbs this build does not route.
set -eu

fsl --version
command -v fsl-plugin-launch >/dev/null
quire --version | grep '^quire '   # the Markdown tool, not the driver
quoin --version
jq --version
make --version | head -1
git --version
node --version

# Check the driver's routed usage refusals and its unknown-verb response.
for verb in prove generate inspect render; do
  status=0
  result=$(fsl "$verb" --format json 2>&1) || status=$?
  [ "$status" -eq 20 ] || { echo "fsl $verb exited $status, expected 20"; exit 1; }
  case "$verb" in
    prove)
      printf '%s\n' "$result" | jq -e -s '
        length == 1 and
        .[0].operation == "prove" and
        .[0].category == "refusal" and
        .[0].diagnostics[0].code == "invalid-request" and
        .[0].diagnostics[0].cause == null and
        .[0].diagnostics[0].details == null and
        .[0].diagnostics[0].message == "usage: fsl prove [options] <request-file>"
      ' >/dev/null || { echo "fsl prove returned an unexpected response"; exit 1; }
      ;;
    generate)
      printf '%s\n' "$result" | jq -e -s '
        length == 1 and
        .[0].operation == "generate" and
        .[0].category == "refusal" and
        .[0].diagnostics[0].code == "invalid-request" and
        .[0].diagnostics[0].cause == null and
        .[0].diagnostics[0].details == null and
        .[0].diagnostics[0].message == "usage: fsl generate [options] <request-file>"
      ' >/dev/null || { echo "fsl generate returned an unexpected response"; exit 1; }
      ;;
    inspect)
      printf '%s\n' "$result" | jq -e -s '
        length == 1 and
        .[0].operation == "inspect" and
        .[0].category == "refusal" and
        .[0].diagnostics[0].code == "invalid-request" and
        .[0].diagnostics[0].cause == null and
        .[0].diagnostics[0].details == null and
        .[0].diagnostics[0].message == "inspect requires --handoff <directory>"
      ' >/dev/null || { echo "fsl inspect returned an unexpected response"; exit 1; }
      ;;
    render)
      [ "$result" = 'unknown verb `render`; verbs are parse, format, check, compile, run, export, analyze, monitor, prove, replay, generate, inspect, version; run `fsl --help` for usage' ] || {
        echo "fsl render returned an unexpected unknown-verb response"
        exit 1
      }
      ;;
  esac
done

# The examples write into their folders, so run a scratch copy.
work=$(mktemp -d)
cp -R /opt/filament-examples/. "$work"
FSL=fsl fsl-examples --root "$work" check \
  --exclude-case declarations-models/qsl-2755-dangling-model-reference-refused \
  --exclude-case rover/control-loop-overloaded \
  --exclude-case rover/staged-control-loop-schedulable

# Licence notices: the licence directory, Node's licence and the Ubuntu copyright files.
lic=/usr/share/licenses/filament-toolchain
for f in README.md THIRD-PARTY.md THIRD-PARTY-LICENSES.txt BUILD-FACTS.txt DRIVER-TAG DRIVER-REVISION \
         NPM-PACKAGES.txt texts/filament-driver.LICENSE \
         texts/filament-examples.LICENSE texts/nodejs.LICENSE; do
  [ -s "$lic/$f" ] || { echo "missing $lic/$f"; exit 1; }
done
grep -q '^@agent-ix/quire-cli ' "$lic/NPM-PACKAGES.txt" || { echo "missing quire package record"; exit 1; }
grep -q '^@agent-ix/quoin ' "$lic/NPM-PACKAGES.txt" || { echo "missing quoin package record"; exit 1; }
[ -s /opt/npm/node_modules/@agent-ix/quire-cli/LICENSE ] || { echo "missing quire-cli licence"; exit 1; }
[ -s /opt/npm/node_modules/@agent-ix/quoin/LICENSE ] || { echo "missing quoin licence"; exit 1; }
[ -s "$lic/npm/@agent-ix/quire-cli/LICENSE" ] || { echo "missing copied quire-cli licence"; exit 1; }
[ -s "$lic/npm/@agent-ix/quoin/LICENSE" ] || { echo "missing copied quoin licence"; exit 1; }
[ -s /usr/local/LICENSE ] || { echo "missing /usr/local/LICENSE"; exit 1; }
[ -s /usr/share/doc/git/copyright ] || { echo "missing /usr/share/doc/git/copyright"; exit 1; }
