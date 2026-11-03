# VPN Sync — Secure Setup

This document explains how to set up and test the secure sync flow over a VPN. The app can still use its TLS + pinning trust model, but the connection target must be reachable over the VPN rather than only on a local LAN.

## Recommended free VPN options

1) Tailscale free tier
2) ZeroTier free tier
3) WireGuard if you already have a reachable host or router

For the first working version, Tailscale is the fastest choice because it gives both devices a stable private address without any server setup.

## Steps

1) Generate TLS certificate and key (self-signed for POC):

```bash
openssl req -x509 -newkey rsa:4096 -nodes -keyout sync_server.key -out sync_server.crt -days 365 \
  -subj "/CN=vasion-vpn" \
  -addext "subjectAltName = IP:100.64.0.10"
openssl x509 -noout -fingerprint -sha256 -in sync_server.crt
```

Replace `100.64.0.10` with the VPN address of your Windows machine. Save `sync_server.crt` and `sync_server.key` in the app Documents directory for the Windows build.

2) Join both devices to the same VPN.

3) On the Windows machine, open the app and go to the VPN setup screen.
   - Enter the VPN host/IP of the Windows machine.
   - Save it.

4) Start the app on the Windows device (server). It will attempt to load certs and start secure server on port 7890.

5) On the phone (client), open the VPN setup screen if needed and make sure the same VPN host is saved.

6) Open the pairing screen and scan the QR containing payload `{ip,host,port,fingerprint,pin}`.
   - Use `host` if it is present.
   - Call `pair(serverHost, deviceName, pin: scannedPin, serverFingerprint: scannedFingerprint)`.

7) After pairing the server stores the paired device record in Isar DB (`SyncDevice`) with fingerprint and `isTrusted=true`.

8) The client stores `server_fingerprint` and the VPN host in `SharedPreferences` and uses them for strict certificate pinning.

9) Test sync by opening the app on both devices and performing a small data change on one side, then syncing on the other side.

Notes & next steps:
- For production, replace self-signed workflow with a proper CA or implement mTLS.
- mDNS discovery is now only a convenience path; VPN host is the primary connection target for cross-network sync.
- UI screens: `PairingScreen`, `DevicesScreen`, and `VpnSetupScreen` exist under `lib/features/sync/`.
- To run tests, add a VPN-host persistence test and integration tests for the pairing/sync flows.
