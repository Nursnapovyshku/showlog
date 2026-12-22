#!/usr/bin/env bash
# Architecture check (R10, R34, F13). Prints NOTHING when the code is clean;
# every printed line is a violation. Run from anywhere: bash tool/check_layers.sh
cd "$(dirname "$0")/.." || exit 1

# 1. package:http only in core/api/* and *_repository.dart
grep -rl "package:http" lib/ | grep -vE "^lib/core/api/|_repository\.dart$" | sed 's/^/http outside data layer: /'

# 2. Http…Repository is constructed only in main.dart (composition root)
grep -rlE "Http[A-Z][a-z]+Repository\(" lib/ | grep -vE "^lib/main\.dart$|http_[a-z]+_repository\.dart$" | sed 's/^/Http repository named outside main.dart: /'

# 3. fromEnvironment only in core/env.dart
grep -rl "fromEnvironment" lib/ | grep -v "^lib/core/env.dart$" | sed 's/^/fromEnvironment outside env.dart: /'

# 4. ChangeNotifiers have no BuildContext / Navigator / SnackBar / mounted (comments skipped)
grep -rnE "BuildContext|Navigator|SnackBar|mounted" lib/features/*/providers/ 2>/dev/null | grep -vE "^[^:]+:[0-9]+: *//" | sed 's/^/UI in a notifier: /'

# 5. core/ never imports features/
grep -rn "features/" lib/core/ | grep "import" | sed 's/^/core imports a feature: /'

# 6. screens never import HTTP repositories or the ApiClient
grep -rnE "import .*(http_[a-z]+_repository|api_client)\.dart" lib/features/*/screens/ 2>/dev/null | sed 's/^/screen imports data layer: /'

# 7. no print(), no empty catch, no temporary directory, no utils.dart
grep -rnE "(^|[^A-Za-z_.])print\(" lib/ | sed 's/^/print(): /'
grep -rnE "catch \([a-z]+\) *\{ *\}" lib/ | sed 's/^/empty catch: /'
grep -rn "getTemporaryDirectory" lib/ | sed 's/^/temporary directory: /'
find lib -name "utils.dart" | sed 's/^/utils.dart: /'

# 8. a null assertion `x!` needs a comment on the same line (F13)
grep -rnE "[A-Za-z0-9_)]![.;,)]" lib/ | grep -v "//" | sed 's/^/! without a comment: /'

# 9. no build() longer than 60 lines
for f in $(find lib -name "*.dart"); do
  awk -v file="$f" '
    /Widget build\(BuildContext/ { start = NR; depth = 0; inside = 1 }
    inside {
      n = gsub(/\{/, "{"); m = gsub(/\}/, "}");
      depth += n - m;
      if (depth == 0 && NR > start && (n + m) > 0) {
        if (NR - start + 1 > 60) print "build() over 60 lines: " file ":" start " (" NR - start + 1 ")";
        inside = 0
      }
    }' "$f"
done
