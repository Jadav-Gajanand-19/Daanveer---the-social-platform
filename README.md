<p align="center">
  <img src="assets/images/daanveer_logo.jpg" width="120" alt="DaanVeer Logo" />
</p>

# DaanVeer - Bridging Donors and NGOs

**DaanVeer** is a mobile application designed to bridge the gap between donors with surplus resources (food, clothes, books) and verified Non-Governmental Organizations (NGOs). By facilitating seamless donation requests, real-time tracking, and efficient connections, DaanVeer aims to reduce waste and enhance the efficiency of charitable giving.

> **Note:** The website serves exclusively as a landing page for distributing the mobile application.

-----

## Quick Links

  - **Landing Page & Distribution:** [Visit DaanVeer Web](https://daanveertc.netlify.app/)
  - **Download Android App:** [Get the APK](https://daanveertc.netlify.app/downloads/base_v2.7z)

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

DaanVeer is a mobile-first solution designed to address critical inefficiencies in social volunteering. It facilitates a seamless connection between donors and NGOs using a "Smart Local Discovery" engine and real-time tracking to ensure that resources like food and clothing reach those in need efficiently. The platform includes a verification system for NGOs to ensure trust and transparency.

## Problem Statement

  * **Resource Wastage:** Large amounts of food and goods are wasted due to a lack of awareness and access to distribution channels.
  * **Discovery Issues:** Donors do not know which NGOs are nearby or currently accepting specific types of donations.
  * **Operational Inefficiency:** NGOs struggle with outreach and donor engagement.
  * **Trust Deficit:** A lack of centralized platforms results in a trust deficit regarding where contributions actually go.

-----

## Features

### For Donors

  * **Smart Discovery:** View nearby verified NGOs on an interactive mobile map.
  * **Easy Donation:** Create donation requests for Food, Clothes, or Books with image uploads.
  * **Auto-Location:** Automatic detection of pickup locations.
  * **Real-Time Tracking:** Track the status of your donation from `Pending` to `Completed`.
  * **Gamification:** Earn badges and certificates for contributions.

<p align="center">
  <img src="assets/mdimg/map_navigation.jpeg" width="200" alt="Map Navigation" style="margin-right: 10px;" />
  <img src="assets/mdimg/donate_window.jpeg" width="200" alt="Donate Window" />
</p>

### For NGOs

  * **Mobile Dashboard:** A central hub to manage requests and profile settings.
  * **Live Requests:** Receive and manage donation requests in real-time.
  * **Verification System:** Secure document upload (Registration Certificate, ID Proof) to earn a "Verified" badge.
  * **Actionable Insights:** Set accepted item categories and pickup availability.
  * **Social Feed:** Post updates and urgent needs to the community feed.

<p align="center">
  <img src="assets/mdimg/ngo_dashboard.jpeg" width="200" alt="NGO Dashboard" style="margin-right: 10px;" />
  <img src="assets/mdimg/ngo_profile.jpeg" width="200" alt="NGO Profile" />
</p>

-----

## Tech Stack

| Category | Technology | Description |
| :--- | :--- | :--- |
| **Mobile Framework** | **Flutter (Dart)** | Native Android application codebase. |
| **Backend (BaaS)** | **Supabase** | Handles Auth, PostgreSQL Database, Real-time subscriptions, and Storage. |
| **State Management** | **Flutter Riverpod** | Robust and scalable state handling for the mobile client. |
| **Maps & Location** | **Geolocator & MapTiler** | For precise location fetching and mapping integration. |
| **Design** | **Custom Material** | Primary palette: Green (\#00A86B). |

-----

## Architecture & Workflows

### Authentication

<p align="center">
  <img src="assets/mdimg/login.jpeg" width="200" alt="Login Screen" />
</p>

  - **Splash Screen:** Checks auth state.
  - **Role Selection:** Users sign up as either **Donor** or **NGO**.
  - **Routing:** Donors route to `DonorHome`, NGOs route to `NgoDashboard`.

### Donor Workflow

1.  **Dashboard:** View stats and map.
2.  **Create Donation:** Upload images via `ImageService`, set details, and submit.
3.  **Database:** Data is saved to the `donations` table in Supabase.
4.  **Tracking:** Monitor the status lifecycle (`Pending` -\> `Accepted` -\> `Picked Up` -\> `Completed`).

### NGO Workflow

1.  **Registration:** Upload verification docs using `XFile`.
2.  **Feed:** View updates and real-time donation requests via `pendingDonationsProvider`.
3.  **Action:** Accept requests to lock them and start logistics.
4.  **Analytics:** Track impact and resource distribution.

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
| `id` | UUID | Primary Key (matches Auth ID) |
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

  - [ ] **Push Notifications:** Alert NGOs when a donation is posted nearby.
  - [ ] **In-App Chat:** Direct communication between Donor and NGO after acceptance.
  - [ ] **Admin Panel:** Web portal for verifying NGO documents.
  - [ ] **Geo-Hashing:** Advanced `GeoQueryService` for radius-based filtering.