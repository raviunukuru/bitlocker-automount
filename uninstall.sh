#!/bin/bash
exec "$(cd "$(dirname "$0")" && pwd)/bin/bitlocker-automount" uninstall
