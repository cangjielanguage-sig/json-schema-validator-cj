#!/usr/bin/env bash -v

# Use byte-wise collation to match String.compare semantics (ASCII order)
SEED=12345 ./generate-random-strings.sh 5000 4 12 | LC_ALL=C sort > ./sorted_random_strings.txt

cjpm bench
