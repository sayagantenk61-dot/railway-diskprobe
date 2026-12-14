FROM ubuntu:24.04
ENV DEBIAN_FRONTEND=noninteractive
# NOTE: python3-minimal does NOT ship the stdlib http module -> use python3 (full stdlib)
RUN apt-get update -qq && apt-get install -y -qq --no-install-recommends coreutils procps util-linux python3 >/dev/null && rm -rf /var/lib/apt/lists/*
RUN printf '%s\n' '#!/bin/bash' \
  'set -u' \
  'echo "=== PROBE $(date -u +%FT%TZ) ==="' \
  'echo "--- df -h ---"' \
  'df -h / /root 2>/dev/null || df -h /' \
  'echo "--- stat -f / ---"' \
  'stat -f /' \
  'echo "--- mount root ---"' \
  'grep -E " / | /root " /proc/mounts | head -4' \
  'echo "--- cgroup io.max (disk quota) ---"' \
  'cat /sys/fs/cgroup/io.max 2>/dev/null || echo "(no io.max)"' \
  'echo "--- cgroup memory.max (ram quota) ---"' \
  'cat /sys/fs/cgroup/memory.max 2>/dev/null || echo "(none)"' \
  'echo "--- hostname ---"' \
  'hostname' \
  'echo "=== END PROBE ==="' \
  > /probe.sh && chmod +x /probe.sh && echo OK
CMD ["/bin/bash","-c","/probe.sh > /df.txt 2>&1; cd / && exec python3 -m http.server 8080 --bind 0.0.0.0"]
