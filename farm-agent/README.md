# Home Assistant App: Farm Agent

![Supports aarch64 Architecture][aarch64-shield] ![Supports amd64 Architecture][amd64-shield]

The LAN agent of **Farm**, a print-farm service (orders, recipes, stock) that drives BamBuddy.
It keeps one outbound WebSocket to Farm and executes a fixed whitelist of BamBuddy REST calls
(queue batches, library, inventory, notifications, "Sign in with BamBuddy"). It opens no ports.

Install it next to the BamBuddy app. Configuration: see the Documentation tab.

[aarch64-shield]: https://img.shields.io/badge/aarch64-yes-green.svg
[amd64-shield]: https://img.shields.io/badge/amd64-yes-green.svg
