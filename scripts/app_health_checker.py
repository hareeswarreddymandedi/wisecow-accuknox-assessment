#!/usr/bin/env python3
"""Application Health Checker: checks HTTP status codes and reports UP/DOWN."""

import argparse
import ssl
import sys
import time
import urllib.error
import urllib.request
from datetime import datetime, timezone


def check_health(url: str, timeout: float, retries: int, insecure: bool) -> bool:
    ssl_context = ssl._create_unverified_context() if insecure else ssl.create_default_context()
    last_error = ""

    for attempt in range(1, retries + 1):
        start = time.monotonic()
        timestamp = datetime.now(timezone.utc).strftime("%Y-%m-%d %H:%M:%S UTC")
        req = urllib.request.Request(url, headers={"User-Agent": "AppHealthChecker/1.0"})

        try:
            with urllib.request.urlopen(req, timeout=timeout, context=ssl_context) as resp:
                elapsed_ms = (time.monotonic() - start) * 1000
                status = resp.getcode()
                if 200 <= status < 400:
                    print(f"[{timestamp}] STATUS: UP   | URL: {url} | HTTP {status} | Latency: {elapsed_ms:.1f}ms")
                    return True
                last_error = f"Unexpected HTTP {status}"
        except urllib.error.HTTPError as e:
            elapsed_ms = (time.monotonic() - start) * 1000
            last_error = f"HTTP {e.code} ({e.reason}) in {elapsed_ms:.1f}ms"
        except urllib.error.URLError as e:
            last_error = f"Connection error: {e.reason}"
        except Exception as e:
            last_error = str(e)

        if attempt < retries:
            time.sleep(1)

    timestamp = datetime.now(timezone.utc).strftime("%Y-%m-%d %H:%M:%S UTC")
    print(f"[{timestamp}] STATUS: DOWN | URL: {url} | Reason: {last_error}")
    return False


def main() -> int:
    parser = argparse.ArgumentParser(description="Check HTTP application uptime and health.")
    parser.add_argument("url", help="Target application URL (e.g., https://wisecow.3.107.75.168.nip.io)")
    parser.add_argument("--timeout", type=float, default=5.0, help="Request timeout in seconds (default: 5)")
    parser.add_argument("--retries", type=int, default=3, help="Number of attempts before marking DOWN (default: 3)")
    parser.add_argument("--insecure", action="store_true", help="Skip TLS certificate verification")
    args = parser.parse_args()

    is_up = check_health(args.url, args.timeout, args.retries, args.insecure)
    return 0 if is_up else 1


if __name__ == "__main__":
    sys.exit(main())
