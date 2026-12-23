JOB = {"mode": "both", "jobs": [
    {"mode": "search", "batch": "fx04", "start": 0, "end": 1, "queue": "queue_fix4.json"},
    {"mode": "process", "batch": "nb10"},
    {"mode": "search", "batch": "nb12", "start": 3000, "end": 3300, "queue": "queue_nb2.json"}]}
