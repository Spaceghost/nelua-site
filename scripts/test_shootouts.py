import subprocess
import sys
import unittest
from unittest.mock import patch

import shootouts


class ProcessTimingTests(unittest.TestCase):
    @unittest.skipUnless(shootouts.USE_PIDFD, 'requires a selectable pidfd')
    def test_reaps_without_a_poll_after_exit(self):
        wait = subprocess.Popen.wait

        def blocking_wait(process, timeout=None):
            self.assertIsNone(timeout)
            return wait(process)

        with patch.object(subprocess.Popen, 'wait', blocking_wait):
            result, _ = shootouts.invoke([sys.executable, '-c', 'print(42)'], {}, 5)
        self.assertEqual(result.stdout, b'42\n')

    def test_deadline_survives_early_output_close(self):
        script = 'import os,time; os.close(1); os.close(2); time.sleep(10)'
        for pidfd in {False, shootouts.USE_PIDFD}:
            with self.subTest(pidfd=pidfd), patch.object(shootouts, 'USE_PIDFD', pidfd):
                with self.assertRaises((TimeoutError, subprocess.TimeoutExpired)):
                    shootouts.invoke([sys.executable, '-c', script], {}, 0.1)

    def test_keeps_output_and_status_from_separate_streams(self):
        script = 'import os; os.write(1, b"out"); os.write(2, b"err"); os._exit(7)'
        for pidfd in {False, shootouts.USE_PIDFD}:
            with self.subTest(pidfd=pidfd), patch.object(shootouts, 'USE_PIDFD', pidfd):
                result, _ = shootouts.invoke([sys.executable, '-c', script], {}, 5, expected_exit=7)
                self.assertEqual((result.stdout, result.stderr), (b'out', b'err'))


if __name__ == '__main__':
    unittest.main()
