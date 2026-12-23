JOB = {"mode": "both", "jobs": [
    {"mode": "process", "batch": "s011"},
    {"mode": "process", "batch": "nb04"},
    {"mode": "search", "batch": "fx02", "start": 0, "end": 2, "queue": "queue_fix2.json"},
    {"mode": "search", "batch": "s013", "start": 3600, "end": 3900, "queue": "queue_bc2.json"},
    {"mode": "search", "batch": "nb06", "start": 1200, "end": 1500, "queue": "queue_nb2.json"}]}
