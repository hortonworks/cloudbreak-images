#!/bin/bash
set -ex -o pipefail -o errexit

BUILD_ARGS="$@"

function version { echo "$@" | awk -F. '{ printf("%d%03d%03d%03d\n", $1,$2,$3,$4); }'; }

if [ "$(version "$PACKER_VERSION")" -ge "$(version "1.11.0")" ]; then
  # from v1.11.0 Packer can install the plugins declared in the
  # template's required_plugins block (the template file is always
  # the last argument)
  packer init "${@: -1}"
fi

packer $BUILD_ARGS
