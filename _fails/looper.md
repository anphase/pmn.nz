---
title: Looper
published: false # draft: the owner approves this entry before it goes live
when: "2026"
what: "A small background program that watched my development machines and flagged problems before they caused trouble."
cost: "295 commits and roughly 18,000 lines of Go with tests, written between February and November 2026."
cause: "A bigger tool I was building for the same machines grew its own version of almost every check. Running both meant two alarms for every problem, so I moved the useful checks across and archived Looper in November 2026."
revival: "If the bigger tool ever gets too heavy for a small machine, a light watcher that runs on its own would earn its place again."
---

Looper is the kind of fail that feels like progress, because its checks still run inside something else. Writing it was how I learned which checks mattered, and the ones that never fired were easy to leave behind.
