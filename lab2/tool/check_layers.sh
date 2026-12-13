#!/usr/bin/env bash
# Layer check (R10). Prints every violation; prints NOTHING when clean.
# Run from anywhere:  bash tool/check_layers.sh
cd "$(dirname "$0")/.." || exit 1

# 1. package:http only in core/api/ and *_repository.dart
grep -rl "package:http" lib/ | grep -vE '^lib/core/api/|_repository\.dart$'

# 2. Http… repositories are named only in main.dart (R19) and their own files
grep -rlE "Http(Country|Trip|Auth)Repository" lib/ \
  | grep -vE '^lib/main\.dart$|/http_[a-z]+_repository\.dart$'

# 3. fromEnvironment only in core/env.dart (R41)
grep -rl "fromEnvironment" lib/ | grep -v '^lib/core/env\.dart$'

# 4. no swallowed errors (R6) and no print (R38)
grep -rnE 'catch \(e\) *\{ *\}' lib/
grep -rnE '(^|[^A-Za-z_.])print\(' lib/

# 5. no BuildContext, Navigator or SnackBar in a ChangeNotifier (R17)
grep -lE 'BuildContext|Navigator|SnackBar|mounted' lib/features/*/*_model.dart

exit 0
