#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

 blood --version
 blood pkg fetch
 blood check --all-errors
 blood test
blood build bloodnews.main -o bloodnews
./bloodnews --version
