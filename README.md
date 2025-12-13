# DaanVeer - Bridging Donors and NGOs

[cite_start]**DaanVeer** is a hybrid mobile and web application designed to bridge the gap between donors with surplus resources (food, clothes, books) and verified Non-Governmental Organizations (NGOs)[cite: 3]. [cite_start]By facilitating seamless donation requests, real-time tracking, and efficient connections, DaanVeer aims to reduce waste and enhance the efficiency of charitable giving[cite: 4, 7].

-----

## Quick Links

  - **Landing Page:** [Visit DaanVeer Web](https://polite-dieffenbachia-c7a897.netlify.app/)
  - **Download Android App:** [Get the APK](https://polite-dieffenbachiac7a897.netlify.app/downloads/daanveer_app.apk)

-----

## Table of Contents

  - [Abstract](https://www.google.com/search?q=%23abstract)
  - [Problem Statement](https://www.google.com/search?q=%23problem-statement)
  - [Features](https://www.google.com/search?q=%23features)
  - [Tech Stack](https://www.google.com/search?q=%23tech-stack)
  - [Architecture & Workflows](https://www.google.com/search?q=%23architecture--workflows)
  - [Database Schema](https://www.google.com/search?q=%23database-schema)
  - [Future Roadmap](https://www.google.com/search?q=%23future-roadmap)

-----

## Abstract

DaanVeer facilitates a seamless connection between donors and NGOs using modern technology. [cite_start]It leverages a "Smart Local Discovery" engine [cite: 21] and real-time tracking to ensure that resources like food and clothing reach those in need efficiently. [cite_start]The platform includes a verification system for NGOs to ensure trust and transparency[cite: 26].

## Problem Statement

  * [cite_start]**Resource Wastage:** Surplus food and goods often go to waste due to a lack of efficient distribution channels[cite: 64].
  * [cite_start]**Discovery Issues:** Donors struggle to find nearby, verified NGOs that accept specific types of donations[cite: 65].
  * [cite_start]**Operational Inefficiency:** NGOs often lack the resources to reach potential donors effectively[cite: 66].
  * [cite_start]**Trust Deficit:** A lack of transparency can deter potential donors from contributing[cite: 13].

-----

## Features

### For Donors

  * [cite_start]**Smart Discovery:** View nearby verified NGOs on an interactive map[cite: 21].
  * [cite_start]**Easy Donation:** Create donation requests for Food, Clothes, or Books with image uploads[cite: 78].
  * [cite_start]**Auto-Location:** Automatic detection of pickup locations[cite: 20].
  * [cite_start]**Real-Time Tracking:** Track the status of your donation from `Pending` to `Completed`[cite: 81].
  * [cite_start]**History:** View a log of all past contributions[cite: 31].

### For NGOs

  * [cite_start]**Dashboard:** A central hub to manage requests and profile settings[cite: 126].
  * [cite_start]**Live Requests:** Real-time stream of incoming donation offers from nearby donors[cite: 88].
  * [cite_start]**Verification System:** Secure document upload (Registration Certificate, ID Proof) to earn a "Verified" badge[cite: 86].
  * [cite_start]**Actionable Insights:** Accept or Reject requests instantly[cite: 126].
  * [cite_start]**Analytics:** Visual breakdown of received donations (e.g., Food vs. Clothes)[cite: 90].

-----

## Tech Stack

| Category | Technology | Description |
| :--- | :--- | :--- |
| **Framework** | **Flutter (Dart)** | [cite_start]Single codebase for Android, iOS, and Web[cite: 98]. |
| **Backend (BaaS)** | **Supabase** | Handles Auth, PostgreSQL Database, Real-time subscriptions, and Storage. |
| **State Management** | **Flutter Riverpod** | Robust and scalable state handling. |
| **Maps & Location** | **Geolocator & MapTiler** | For precise location fetching and mapping integration (MapTiler replaces Google Maps). |
| **Design** | **Custom Material** | Primary palette: Green (\#00A86B). |

-----

## Architecture & Workflows

### Authentication

  - **Splash Screen:** Checks auth state.
  - [cite_start]**Role Selection:** Users sign up as either **Donor** or **NGO**[cite: 95].
  - **Routing:** Donors route to `DonorHome`, NGOs route to `NgoDashboard`.

### Donor Workflow

1.  **Dashboard:** View stats and map.
2.  [cite_start]**Create Donation:** Upload images via `ImageService`, set details, and submit[cite: 124].
3.  **Database:** Data is saved to the `donations` table in Supabase.
4.  [cite_start]**Tracking:** Monitor the status lifecycle (`Pending` -\> `Accepted` -\> `Picked Up` -\> `Completed`)[cite: 124].

### NGO Workflow

1.  [cite_start]**Registration:** Upload verification docs using `XFile` (cross-platform support)[cite: 126].
2.  [cite_start]**Feed:** View updates and real-time donation requests via `pendingDonationsProvider`[cite: 126].
3.  [cite_start]**Action:** Accept requests to lock them and start logistics[cite: 126].
4.  [cite_start]**Analytics:** Track impact and resource distribution[cite: 90].

### Folder Structure (Key Layers)

  - **lib/services/**
      - `SupabaseAuthService`: Login, Registration, Session management.
      - `DonationService`: CRUD operations with RLS (Row Level Security).
      - `ImageService`: Image compression and upload to Supabase Storage.
  - **lib/providers/**
      - `currentUserProvider`: User profile stream.
      - `pendingDonationsStreamProvider`: Real-time donation stream.

-----

## Database Schema

### users Table

| Column | Type | Description |
| :--- | :--- | :--- |
| `id` | UUID | [cite_start]Primary Key (matches Auth ID) [cite: 116] |
| `role` | Text | 'donor' or 'ngo' |
| `is_verified` | Boolean | NGO verification status |
| `ngo_details` | JSONB | Stores address, reg number, mission, etc. |

### donations Table

| Column | Type | Description |
| :--- | :--- | :--- |
| `id` | UUID | Primary Key |
| `donor_id` | UUID | Foreign Key to users |
| `category` | Text | Food, Clothes, etc. |
| `status` | Text | pending, accepted, picked\_up, completed |
| `location` | Lat/Lng | Pickup geolocation |

-----

## Future Roadmap

  - [ ] [cite_start]**Push Notifications:** Alert NGOs when a donation is posted nearby[cite: 99].
  - [ ] [cite_start]**In-App Chat:** Direct communication between Donor and NGO after acceptance[cite: 120].
  - [ ] [cite_start]**Admin Panel:** Web portal for verifying NGO documents[cite: 107].
  - [ ] **Geo-Hashing:** Advanced `GeoQueryService` for radius-based filtering.