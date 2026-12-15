# Startup baseline

On the local Apple Silicon Mac, five runs of `/usr/bin/time -p zsh -ic exit` before migration took 250, 240, 240, 240 and 240 ms. Median startup was 240 ms. The target for this Mac is a warm median of 390 ms or less.

Run `scripts/baseline.sh` on each machine before cutover. It keeps the package inventory, runtime versions, file copies and timings in a private directory under the user's home. Measure again with plugins installed and the completion cache warm. No other machine measurements have been recorded.
