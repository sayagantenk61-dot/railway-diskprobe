FROM ubuntu:24.04
ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update -qq && apt-get install -y -qq --no-install-recommends coreutils procps util-linux >/dev/null && rm -rf /var/lib/apt/lists/*
RUN printf '%s\n' \
  'echo "=== DISKPROBE BEGIN ==="' \
  'echo "--- df -h ---"; df -h' \
  'echo "--- df -h / ---"; df -h /' \
  'echo "--- df -i / ---"; df -i /' \
  'echo "--- stat -f / ---"; stat -f /' \
  'echo "--- overlay mount opts ---"; grep -E " / | /root " /proc/mounts' \
  'echo "--- lsblk ---"; lsblk -o NAME,SIZE,TYPE,MOUNTPOINTS 2>/dev/null || lsblk' \
  'echo "--- cgroup v2 controllers ---"; cat /sys/fs/cgroup/cgroup.controllers 2>/dev/null; echo "--- cgroup subtree ---"; cat /sys/fs/cgroup/cgroup.subtree_control 2>/dev/null' \
  'echo "--- hostname ---"; hostname; echo "--- date ---"; date -u +%FT%TZ' \
  'echo "=== DISKPROBE END ==="' \
  > /probe.sh && chmod +x /probe.sh
CMD ["/bin/bash", "-c", "/probe.sh; sleep infinity"]
