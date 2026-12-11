#!/usr/bin/env python3
"""Boot the same Core developer image through Theseus or a direct Linux shell."""
import base64
import json
import os
from pathlib import Path
import re
import selectors
import subprocess
import sys
import time


def main():
    mode = Path(sys.argv[0]).stem
    if mode not in ('cascadia', 'reference') or len(sys.argv) != 2:
        raise SystemExit('invoke as cascadia or reference with one fixture JSON path')
    fixture = json.loads(Path(sys.argv[1]).read_text())
    encoded = base64.b64encode(Path(fixture['source']).read_bytes()).decode()
    logs = Path(fixture['logs_dir'])
    logs.mkdir(parents=True, exist_ok=True)
    log_path = logs / f'{mode}-{time.time_ns()}.log'
    init = '/init theseus.pid1=1' if mode == 'cascadia' else '/bin/sh'
    argv = [fixture.get('qemu', 'qemu-system-x86_64'), '-accel', 'kvm',
            '-smp', '2', '-m', '4G', '-nodefaults', '-display', 'none',
            '-serial', 'stdio', '-nic', 'none', '-no-reboot', '-kernel', fixture['kernel'],
            '-initrd', fixture['initrd'], '-append', f'console=ttyS0 rdinit={init} quiet']
    proc = subprocess.Popen(argv, stdin=subprocess.PIPE, stdout=subprocess.PIPE,
                            stderr=subprocess.STDOUT, start_new_session=True)
    data = bytearray()
    deadline = time.monotonic() + 180
    phase = 'shell'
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
                if len(data) > 8 * 1024 * 1024:
                    raise RuntimeError('serial transcript exceeded 8 MiB')
                if phase == 'shell' and re.search(rb'[$#] \r', data):
                    # A source transfer, compilation and run are all inside the timed interval.
                    setup = ('export PATH=/bin:/usr/bin:/sbin:/usr/sbin HOME=/root TMPDIR=/tmp; '
                             'mount -t proc proc /proc && ') if mode == 'reference' else ''
                    command = (setup + f"printf '%s' '{encoded}' | base64 -d > /tmp/shootout.nelua && "
                               'necc /tmp/shootout.nelua -o /tmp/shootout && '
                               "/tmp/shootout && printf 'NELUA_%s\\n' SHOOTOUT_READY\r")
                    proc.stdin.write(command.encode())
                    proc.stdin.flush()
                    phase = 'marker'
                    data.clear()
                elif phase == 'marker' and b'NELUA_SHOOTOUT_READY\r\n' in data:
                    if b'7760\r\n' not in data:
                        raise RuntimeError('guest marker arrived without the expected program output')
                    print('7760')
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
