#!/bin/bash
# Download the small model set once per pod, then serve /workspace/out on port 8888.
cd /workspace/ACE-Step-1.5
if [ ! -f checkpoints/.ready ]; then
  hf download ACE-Step/Ace-Step1.5 --local-dir checkpoints > /workspace/models.log 2>&1 && touch checkpoints/.ready
fi
echo MODELS_READY >> /workspace/models.log
mkdir -p /workspace/out && cd /workspace/out && python -m http.server 8888 > /dev/null 2>&1 &
sleep infinity
