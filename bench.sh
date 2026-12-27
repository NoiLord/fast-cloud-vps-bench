#!/usr/bin/env bash
# Fast Cloud VPS Bench — quick CPU, NVMe and RU/EU IX latency check
# https://fast-clouds.xyz/ping-test
set -euo pipefail

echo "=========================================="
echo "  FAST CLOUD — Quick KVM VPS Benchmark"
echo "=========================================="
echo "CPU:    $(awk -F: '/model name/{print $2; exit}' /proc/cpuinfo | xargs)"
echo "Cores:  $(nproc) vCPU"
echo "RAM:    $(free -h | awk '/^Mem:/{print $2}')"
echo "Kernel: $(uname -r)"
echo "TCP CC: $(sysctl -n net.ipv4.tcp_congestion_control 2>/dev/null || echo unknown)"
echo ""

echo "--- Disk Write (256 MB direct) ---"
dd if=/dev/zero of=/tmp/.fc_bench_test bs=1M count=256 oflag=direct 2>&1 | tail -n 1 || true
rm -f /tmp/.fc_bench_test
echo ""

echo "--- RU / EU Latency (3 ICMP pings) ---"
for pair in \
  "Moscow (MSK-IX):77.88.8.8" \
  "Cloudflare Anycast:1.1.1.1" \
  "Google Anycast:8.8.8.8" \
  "Frankfurt (DE):dynamodb.eu-central-1.amazonaws.com" \
  "Stockholm (SE):dynamodb.eu-north-1.amazonaws.com" \
  "Helsinki (FI):fast-clouds.xyz"; do
  name="${pair%%:*}"
  host="${pair#*:}"
  avg=$(ping -c 3 -W 2 "$host" 2>/dev/null | awk -F'/' 'END{if ($5) printf "%.1f ms", $5; else print "timeout"}')
  printf "  %-24s %s\n" "$name" "$avg"
done
echo ""
echo "More locations & Looking Glass: https://fast-clouds.xyz/ping-test"
