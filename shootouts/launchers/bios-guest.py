#!/usr/bin/env python3
"""Measure a fresh Cascadia BIOS guest to a verified serial shell marker."""
import json
import os
from pathlib import Path
import selectors
import subprocess
import sys
import time


def main():
    mode = Path(sys.argv[0]).stem
    if mode not in ('theseus', 'openrc') or len(sys.argv) != 2:
        raise SystemExit('invoke as theseus or openrc with one fixture JSON path')
    fixture = json.loads(Path(sys.argv[1]).read_text())
    iso = Path(fixture['iso'])
    logs = Path(fixture['logs_dir'])
    logs.mkdir(parents=True, exist_ok=True)
    log_path = logs / f'{mode}-{time.time_ns()}.log'
    argv = [fixture.get('qemu', 'qemu-system-x86_64'), '-machine', 'q35,accel=kvm',
            '-cpu', 'host', '-m', '512', '-nic', 'none', '-nographic', '-no-reboot',
            '-cdrom', str(iso)]
    proc = subprocess.Popen(argv, stdin=subprocess.PIPE, stdout=subprocess.PIPE,
                            stderr=subprocess.STDOUT, start_new_session=True)
    data = bytearray()
    deadline = time.monotonic() + 90
    try:
        with log_path.open('wb') as log, selectors.DefaultSelector() as selector:
            selector.register(proc.stdout, selectors.EVENT_READ)
            phase = 'boot:'
            while time.monotonic() < deadline:
                ready = selector.select(max(.01, deadline - time.monotonic()))
                if not ready:
                    break
                chunk = os.read(proc.stdout.fileno(), 65536)
                if not chunk:
                    raise RuntimeError(f'QEMU exited {proc.poll()} before {phase}')
                log.write(chunk)
                log.flush()
                data.extend(chunk)
                if len(data) > 4 * 1024 * 1024:
                    raise RuntimeError('serial transcript exceeded 4 MiB')
                if phase == 'boot:' and b'boot:' in data:
                    proc.stdin.write(b'openrc\r' if mode == 'openrc' else b'\r')
                    proc.stdin.flush()
                    phase = 'cascadia# '
                    data.clear()
                elif phase == 'cascadia# ' and b'cascadia# ' in data:
                    expected = 'theseus-init' if mode == 'theseus' else 'openrc-init'
                    command = (f'test "$(cat /proc/1/comm)" = {expected} && '
                               "printf 'NELUA_%s\\n' SHOOTOUT_READY\r")
                    proc.stdin.write(command.encode())
                    proc.stdin.flush()
                    phase = 'NELUA_SHOOTOUT_READY'
                    data.clear()
                elif phase == 'NELUA_SHOOTOUT_READY' and b'NELUA_SHOOTOUT_READY\r\n' in data:
                    print('NELUA_SHOOTOUT_READY')
                    return
            raise TimeoutError(f'guest did not reach {phase}; see {log_path}')
    finally:
        proc.terminate()
        try:
            proc.wait(timeout=5)
        except subprocess.TimeoutExpired:
            proc.kill()
            proc.wait()
        proc.stdin.close()
        proc.stdout.close()


if __name__ == '__main__':
    main()
