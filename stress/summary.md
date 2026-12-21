# Aruna GCS Rust, stress test

Version 0.9.83, 60 s per level

| Level | CPU avg % | CPU max % | RAM max MB | Loop gap p95 ms | Loop gap max ms | UI work max ms | Redraws /s | Telemetry loss % | Result |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 2.6 | 12.2 | 124 | 33.8 | 39 | 16.7 | 0 | 0.00 | FAIL |
| 2 | 3.8 | 12.4 | 151 | 39.9 | 50 | 11.9 | 0 | 0.00 | FAIL |
| 3 | 5.0 | 19.0 | 186 | 91.1 | 122 | 35.6 | 0 | 0.00 | FAIL |
| 4 | 5.7 | 17.9 | 189 | 68.3 | 216 | 64.8 | 0 | 0.00 | FAIL |

Slowest main-loop parts per level (max ms):

- Level 1: network, roles, license, voice 16.3, SETUP 2.0, dashboard + logs 1.0, map 1.0, link 0.4
- Level 2: map 4.1, dashboard + logs 1.4, camera, tracking, AI 0.5, network, roles, license, voice 0.5, ADS-B 0.1
- Level 3: map 35.5, forward, stress test 3.8, dashboard + logs 1.0, camera, tracking, AI 1.0, network, roles, license, voice 0.8
- Level 4: map 64.3, forward, stress test 3.8, simulator 1.1, dashboard + logs 1.0, ADS-B 1.0
