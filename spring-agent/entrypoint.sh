#!/bin/bash
set -e

service postgresql start
exec /usr/local/bin/setup-sshd "$@"