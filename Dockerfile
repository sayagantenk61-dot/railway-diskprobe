FROM ubuntu:24.04
ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update -qq && apt-get install -y -qq --no-install-recommends coreutils procps util-linux >/dev/null && rm -rf /var/lib/apt/lists/*
RUN printf '%s\n' \
  '#!/bin/bash' \
  'echo "=== PROBE BEGIN ==="' \
  'df -h /' \
  'df -i /' \
  'stat -f /' \
  'grep " / " /proc/mounts | head -3' \
  'head -3 /proc/self/mountinfo' \
  'echo "--- cgroup ---"' \
  'cat /sys/fs/cgroup/memory.max 2>/dev/null || echo NO_CGROUP_MEM' \
  'cat /sys/fs/cgroup/io.max 2>/dev/null || echo NO_IO_MAX' \
  'echo "=== PROBE END ==="' \
  'sleep infinity' \
  > /probe.sh && chmod +x /probe.sh
CMD ["/bin/bash", "/probe.sh"]
