JOB = {"mode": "both", "jobs": [
    {"mode": "process", "batch": "s004"},
    {"mode": "search", "batch": "sp01", "start": 0, "end": 42, "queue": "queue_split.json"},
    {"mode": "search", "batch": "s006", "start": 1500, "end": 1800, "queue": "queue_bc2.json"}]}
