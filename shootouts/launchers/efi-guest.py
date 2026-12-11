#!/usr/bin/env python3
"""Measure a fresh OVMF boot through neboot or GRUB to the same guest marker."""
import json
import os
from pathlib import Path
import selectors
import shutil
import subprocess
import sys
import tempfile
import time


def main():
    mode = Path(sys.argv[0]).stem
    if mode not in ('neboot', 'grub') or len(sys.argv) != 2:
        raise SystemExit('invoke as neboot or grub with one fixture JSON path')
    fixture = json.loads(Path(sys.argv[1]).read_text())
    logs = Path(fixture['logs_dir'])
    logs.mkdir(parents=True, exist_ok=True)
    log_path = logs / f'{mode}-{time.time_ns()}.log'
    with tempfile.TemporaryDirectory(prefix='efi-shootout-', dir=fixture['scratch_dir']) as scratch:
        disk_path = Path(scratch) / 'guest.img'
        shutil.copyfile(fixture['disks'][mode], disk_path)
        argv = [fixture.get('qemu', 'qemu-system-x86_64'),
                '-machine', 'q35,accel=kvm', '-cpu', 'host', '-m', '1024',
                '-no-reboot', '-nographic', '-monitor', 'none', '-serial', 'stdio',
                '-bios', fixture['ovmf'],
                '-device', 'qemu-xhci,id=xhci',
                '-drive', f'if=none,format=raw,file={disk_path},id=esp',
                '-device', 'usb-storage,bus=xhci.0,drive=esp,removable=on,bootindex=1',
                '-nic', 'none']
        proc = subprocess.Popen(argv, stdin=subprocess.PIPE, stdout=subprocess.PIPE,
                                stderr=subprocess.STDOUT, start_new_session=True)
        data = bytearray()
        deadline = time.monotonic() + 120
        phase = 'menu' if mode == 'neboot' else 'shell'
        try:
            with log_path.open('wb') as log, selectors.DefaultSelector() as selector:
                selector.register(proc.stdout, selectors.EVENT_READ)
                while time.monotonic() < deadline:
                    if not selector.select(max(.01, deadline - time.monotonic())):
                        break
                    chunk = os.read(proc.stdout.fileno(), 65536)
                    if not chunk:
                        raise RuntimeError(f'QEMU exited {proc.poll()} before {phase}')
                    log.write(chunk)
                    log.flush()
                    data.extend(chunk)
                    if len(data) > 4 * 1024 * 1024:
                        raise RuntimeError('serial transcript exceeded 4 MiB')
                    if phase == 'menu' and b'Cascadia EFI menu' in data:
                        proc.stdin.write(b'1')
                        proc.stdin.flush()
                        phase = 'shell'
                        data.clear()
                    elif phase == 'shell' and b'cascadia# ' in data:
                        command = ('test "$(cat /proc/1/comm)" = theseus-init && '
                                   "printf 'NELUA_%s\\n' SHOOTOUT_READY\r")
                        proc.stdin.write(command.encode())
                        proc.stdin.flush()
                        phase = 'marker'
                        data.clear()
                    elif phase == 'marker' and b'NELUA_SHOOTOUT_READY\r\n' in data:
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
