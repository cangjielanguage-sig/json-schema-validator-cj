#!/usr/bin/env bash
set -euo pipefail

usage() {
  echo "Usage: $0 J K L" >&2
  echo "Generates J random strings. Each string length is random in [K, L]." >&2
  echo "Optional: set CHARSET to override the character set (default: a-zA-Z0-9)." >&2
  echo "Optional: set SEED to make output reproducible (e.g., SEED=123)." >&2
  exit 1
}

if (( $# != 3 )); then usage; fi

J="$1"; K="$2"; L="$3"

re='^[0-9]+$'
if ! [[ $J =~ $re && $K =~ $re && $L =~ $re ]]; then
  echo "Error: J, K, L must be non-negative integers." >&2; exit 2
fi
if (( J <= 0 )); then echo "Error: J must be > 0." >&2; exit 2; fi
if (( K <= 0 )); then echo "Error: K must be > 0." >&2; exit 2; fi
if (( L < K )); then echo "Error: L must be >= K." >&2; exit 2; fi

# Optional reproducibility: seed bash PRNG if SEED is provided
if [[ -n "${SEED:-}" ]]; then
  # Bash RANDOM is 15-bit; mask to avoid errors with large SEED
  RANDOM=$(( SEED & 0x7fff ))
fi

# Default character set: a-zA-Z0-9 (override via env: CHARSET='abc123...')
CHARSET="${CHARSET:-abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789}"
CSLEN=${#CHARSET}
if (( CSLEN == 0 )); then
  echo "Error: CHARSET must not be empty." >&2; exit 2
fi

gen_str() {
  local len=$1 out="" idx
  for (( i=0; i<len; i++ )); do
    idx=$(( RANDOM % CSLEN ))
    out+="${CHARSET:idx:1}"
  done
  printf '%s\n' "$out"
}

range=$(( L - K + 1 ))
for (( n=0; n<J; n++ )); do
  len=$(( (RANDOM % range) + K ))
  gen_str "$len"
done
