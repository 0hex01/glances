#!/bin/sh
set -u

make clean
make html
LC_ALL=C make man
