#!/bin/bash
L=/u/mrubinst/oaierh
until grep -qE "axioms ok|axioms FAILED|build FAILED" $L/STAGES; do sleep 10; done
grep -q "build ok" $L/STAGES && exec $L/compare.sh
