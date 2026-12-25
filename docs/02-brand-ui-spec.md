# CampusLink UI specification (Stage 2 draft, awaiting approval)
Visuals: design canvas "CampusLink Stage 2 design". Tokens: tokens.dart. All figures shown are MOCK.

## Flows
- First run: Splash > Onboarding (3 steps; only step 2 is drawn) > Register/Login > VPN disclosure and consent (required by Google Play; NOT yet drawn) > system VPN permission > Home.
- Connect: Home: Not connected > Connecting > Connected, only on a real handshake. Failure > Error > retry or Diagnostics.
- Change server: Home server card > Servers > select > reconnect if connected.
- Plan: Settings > Profile and subscription. Diagnostics: Home error or Settings > Help.

## Responsive
- Under 600 dp: bottom tabs, one column, scrollable, 20 dp margins.
- 600-1023 dp: navigation rail, two columns.
- 1024 dp and up: 220 dp sidebar, content max 1040 dp.
- Compact window: 360x520, connect, server, latency only.

## Animation
- Connected: ring pulse 2.4 s ease-out (preview). Connecting: rotating arc, 1.2 s linear (not previewed).
- State and page changes: 250 ms easeOutCubic. Press: 150 ms. Connection line between nodes on success: 600 ms (not previewed).
- Reduce motion: no pulse or rotation; show state in text.

## Accessibility
- Targets at least 48 dp. State always in words, never colour alone.
- Support 200% text scale with scrolling; screen readers announce state changes; visible keyboard focus and logical tab order on desktop.
- Measured contrast (opaque surface): text on surface 15.5:1, muted on surface 7.2:1, cyan on surface 11.1:1, lilac on surface 8.1:1, error on surface 6.3:1, bg on cyan 13.0:1. Recheck on glass over gradients.

## Proposed, NOT approved
3 GB cap, N500/N1,500 passes, London/New York/Lagos order, Connection Doctor scope, naira data meter (N360/GB is one secondary-source example), usage modes, the MVP scope. Accra and Lagos are shown as unavailable.
