JOB = {"mode": "both", "jobs": [
    {"mode": "process", "batch": "ry01", "picks": "picks_keep.txt"},
    {"mode": "process", "batch": "ry02", "picks": "picks_keep.txt"},
    {"mode": "process", "batch": "ry04"},
    {"mode": "search", "batch": "ry06", "start": 1500, "end": 1800, "queue": "queue_rayhon.json"}]}
