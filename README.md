# MeshChat Offline-First Messaging (Flutter + Android)

MeshChat is an Android-first, offline-first decentralized messaging app scaffold inspired by WhatsApp UX.

## Current Build Status
This repository now contains a **runnable Flutter application** with:
- modern multi-tab messaging UI (Chats, Nearby, Groups, Mesh Health, Settings)
- one-to-one conversation screen with message composer
- nearby peer discovery screen (mocked mesh peer stream)
- group and settings pages
- mesh health visualization panel
- modular clean folder structure for future production components

> Note: Real transport adapters (Nearby Connections, Wi‑Fi Direct, hotspot/LAN), DTN queue engine, and full cryptographic protocol layers are designed in `docs/architecture.md` and should be implemented next.

## Run
```bash
flutter pub get
flutter run
```

## Architecture Blueprint
See [`docs/architecture.md`](docs/architecture.md).
