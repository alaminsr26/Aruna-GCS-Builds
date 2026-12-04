# Aruna GCS Rust, stress test

Version 0.9.37, 60 s per level

| Level | CPU avg % | CPU max % | RAM max MB | Loop gap p95 ms | Loop gap max ms | UI work max ms | Redraws /s | Telemetry loss % | Result |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 3.0 | 17.9 | 123 | 27.5 | 31 | 1.1 | 0 | 0.00 | PASS |
| 2 | 4.3 | 18.7 | 297 | 30.6 | 43 | 9.7 | 0 | 0.00 | PASS |
| 3 | 6.3 | 25.3 | 387 | 41.3 | 65 | 65.4 | 0 | 0.00 | FAIL |
| 4 | 6.4 | 22.6 | 233 | 41.5 | 80 | 37.0 | 0 | 0.00 | FAIL |

Slowest main-loop parts per level (max ms):

- Level 1: dashboard + logs 0.8, map 0.8, network, roles, license, airspace, voice 0.8, camera, tracking, AI 0.7, SETUP 0.7
- Level 2: PLAN ground check 8.0, simulator 6.7, map 1.9, PLAN 0.8, dashboard + logs 0.8
- Level 3: simulator 65.3, PLAN ground check 14.3, PLAN table rows 2.9, PLAN 1.6, map 1.1
- Level 4: PLAN ground check 20.7, PLAN table rows 7.6, PLAN 5.4, PLAN table to the screen 3.5, map 2.5
