#!/bin/bash
# Convenience wrapper for git-clone users. (Homebrew users get the
# `bitlocker-automount` command directly and run `bitlocker-automount install`.)
exec "$(cd "$(dirname "$0")" && pwd)/bin/bitlocker-automount" install
