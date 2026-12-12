#!/usr/bin/env python3
"""Offline queue tests for the DAIMOS host worker dispatcher."""

import importlib.util
import os
from pathlib import Path
import threading
import unittest

repo = Path(os.environ.get("DAIMOS_REPO", str(Path.home() / "git/DAIMOS")))
spec = importlib.util.spec_from_file_location(
    "worker_dispatch_v1", repo / ".devspace/kcore-v1/worker-dispatch-v1.py")
dispatcher = importlib.util.module_from_spec(spec)
spec.loader.exec_module(dispatcher)


class WorkerQueueTests(unittest.TestCase):
    def test_parallel_slots_and_unique_assignments(self):
        barrier = threading.Barrier(2, timeout=5)
        lock = threading.Lock()
        active = set()
        used = set()

        def execute(host, index, job):
            with lock:
                self.assertNotIn(host, active)
                active.add(host)
                first = host not in used
                used.add(host)
            if first:
                barrier.wait()
            with lock:
                active.remove(host)
            return {"host": host, "index": index, "job": job, "exit_code": 0}

        jobs = list(dispatcher.JOBS)
        results = dispatcher.dispatch(jobs, dispatcher.HOSTS, execute)
        self.assertEqual(used, set(dispatcher.HOSTS))
        self.assertEqual([r["index"] for r in results], list(range(len(jobs))))
        self.assertEqual([r["job"] for r in results], jobs)
        self.assertTrue(all(r["exit_code"] == 0 for r in results))

    def test_unreachable_worker_leaves_unassigned_jobs_visible(self):
        def execute(host, index, job):
            return {"host": host, "index": index, "job": job, "exit_code": 255}

        results = dispatcher.dispatch(list(dispatcher.JOBS[:3]), ("android",), execute)
        self.assertEqual([r["exit_code"] for r in results], [255, 125, 125])
        self.assertIsNone(results[1]["host"])

    def test_build_failure_is_not_hidden(self):
        def execute(host, index, job):
            return {"host": host, "index": index, "job": job,
                    "exit_code": 1 if index == 0 else 0}

        results = dispatcher.dispatch(list(dispatcher.JOBS[:2]), ("basilisk",), execute)
        self.assertEqual([r["exit_code"] for r in results], [1, 0])


if __name__ == "__main__":
    unittest.main()
