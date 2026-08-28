# Software Requirements Specification (SRS)

## Project: Group Riding Navigation & Tracking App (Baikers)

### 1. Introduction

**1.1 Purpose**
This document specifies the software requirements for a real-time group riding Android application. The app facilitates coordinated group travel by providing shared route navigation, live location tracking of all members, and a quick-action alert system.

**1.2 Scope**
The system comprises a mobile client (Android, built with Flutter) and a backend server (FastAPI, Redis, PostgreSQL). It utilizes OpenStreetMap-based routing (OSRM) and MapLibre for free, customizable map rendering.

### 2. Overall Description

**2.1 User Characteristics**
Users are primarily motorcycle riders operating in environments with bright sunlight, wearing gloves, and traveling through areas with variable cellular network coverage. The UI must prioritize high visibility, minimal interaction time, and large touch targets.

**2.2 Operating Environment**

* **Client OS:** Android 8.0 (API level 26) and above.
* **Hardware Sensors Required:** GPS (Location Services), Internet connectivity.
* **Backend:** Linux VPS hosting Dockerized FastAPI, Redis, and PostgreSQL.

### 3. Functional Requirements (FR)

#### FR-1: Group & Role Management

* **FR-1.1 Session Creation:** A user (the "Leader") shall be able to create a new ride session, generating a unique 6-digit alphanumeric join code.
* **FR-1.2 Role Assignment:** The creator is designated the "Leader". Other users joining via the code are designated "Followers".
* **FR-1.3 Group Visibility:** All members in the session shall see a list of connected members and their connection status (Online/Offline/GPS Lost).

#### FR-2: Routing & Navigation

* **FR-2.1 Route Definition:** Only the Leader can define the destination and waypoints.
* **FR-2.2 Route Synchronization:** Once calculated, the route geometry (Polyline) and turn-by-turn instruction nodes shall be automatically distributed to all Followers in the session.
* **FR-2.3 Voice Navigation:** The system shall use the device's native Text-to-Speech (TTS) to announce upcoming turns and maneuvers.

#### FR-3: Offline Resilience & Network Loss

* **FR-3.1 Pre-Caching:** Upon receiving a route, the client must automatically cache the route Polyline, turn-by-turn text instructions, and the bounding box of map vector tiles.
* **FR-3.2 Disconnect Handling:** If the client loses internet connectivity, the active navigation UI must not halt, crash, or freeze.
* **FR-3.3 Local GPS Fallback:** During network loss, the app shall continue to plot the user's current GPS location against the locally cached route Polyline.
* **FR-3.4 Offline Voice Prompts:** The TTS engine shall continue to trigger voice instructions based on GPS proximity to cached maneuver nodes.

#### FR-4: Real-Time Location Tracking

* **FR-4.1 Location Polling:** The app shall poll GPS coordinates every 3-5 seconds using an Android Foreground Service.
* **FR-4.2 WebSocket Broadcasting:** Coordinates shall be pushed to the FastAPI backend via WebSockets and broadcast to all session members.
* **FR-4.3 Offline Data Buffering:** If disconnected, the app shall queue the last 50 location pings locally and burst-send them upon reconnection.

#### FR-5: Quick-Action Alert System

* **FR-5.1 Alert Buttons:** Persistent bottom panel with 6 customizable alert buttons.
* **FR-5.2 Alert Broadcasting:** Tapping a button shall instantly push a priority payload over the WebSocket.
* **FR-5.3 Alert Reception:** Receiving an alert shall trigger an on-screen visual overlay and an audio chime.

### 4. Non-Functional Requirements (NFR)

* **NFR-1:** 64x64 dp touch targets, high-contrast dark mode, wake lock during active ride.
* **NFR-2:** WebSocket latency <200ms on 4G, adaptive GPS polling for battery efficiency.
* **NFR-3:** Session-isolated WebSocket channels, ephemeral Redis location data.
