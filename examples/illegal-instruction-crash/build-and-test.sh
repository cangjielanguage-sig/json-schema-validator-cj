#!/usr/bin/env bash

set -eux

cjpm build --lint --verbose
cjpm test --verbose
