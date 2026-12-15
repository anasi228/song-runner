# ACE-Step 1.5 (small 2B turbo + 1.7B LM) ready to run on a RunPod GPU.
# Software and model weights (~9.5 GB small set) are both baked in: one download per pod.
FROM python:3.12-slim
ENV DEBIAN_FRONTEND=noninteractive PIP_NO_CACHE_DIR=1 UV_LINK_MODE=copy HF_HUB_ENABLE_HF_TRANSFER=0
RUN apt-get update && apt-get install -y --no-install-recommends git ffmpeg curl build-essential \
    && rm -rf /var/lib/apt/lists/*
RUN pip install uv huggingface_hub
WORKDIR /workspace
ARG ACESTEP_COMMIT=2e59c9d00d62c86ddb3d3b779203a20663f001f7
RUN git clone https://github.com/ACE-Step/ACE-Step-1.5.git && cd ACE-Step-1.5 \
    && git checkout ${ACESTEP_COMMIT} && uv sync --frozen && rm -rf /root/.cache .git
RUN cd ACE-Step-1.5 && hf download ACE-Step/Ace-Step1.5 --local-dir checkpoints \
    && rm -rf checkpoints/.cache /root/.cache && touch checkpoints/.ready
COPY gen_pod.py start.sh /workspace/
CMD ["bash", "/workspace/start.sh"]
