# Project Documentation 

## 1. Project Overview and Philosophy

### 1.1 Abstract

This documentation outlines the development and deployment of **Daanveer**, a comprehensive digital platform designed to bridge the operational gap between individual donors, volunteers, Non-Governmental Organizations (NGOs), and charitable institutions within local communities. The system addresses critical inefficiencies in social volunteering and resource distribution by integrating a geo-spatial discovery engine with skill-based matching algorithms. This connects users with relevant, nearby opportunities to donate goods or time.

The proposed solution specifically tackles the lack of trust and transparency in the non-profit sector by implementing an evidence-based **Impact Verification Dashboard** and a verifiable **Digital Resume System**. Through an innovative architecture combining modern cross-platform technologies like Flutter with robust serverless backend solutions, the platform ensures a frictionless, transparent, and emotionally engaging user experience. The system ultimately aims to democratize access to social work, streamline resource coordination, and foster a sustainable culture of local philanthropy aligned with UN SDG 17 (Partnerships for the Goals).

### 1.2 Problem Statement

Modern social volunteering and donation management face significant challenges regarding organization, transparency, and accessibility. The key issues identified are:

- **Resource Wastage due to Accessibility Gaps:** Large amounts of food, clothes, and essential goods are wasted daily simply because potential donors lack awareness of which NGOs nearby are accepting specific items. There is a disconnect between surplus and scarcity.
    
- **The Trust Deficit:** A lack of centralized, transparent platforms results in a significant trust deficit. Potential donors and volunteers are often unable to verify the legitimacy of an organization or see the actual impact of their contributions, leading to hesitation.
    
- **Inefficient Discovery:** Despite a high willingness among individuals to contribute, finding authentic and relevant local opportunities is difficult. Users often have to search across multiple disjointed channels to find a cause that aligns with their location and resources.
    
- **Operational Inefficiency for NGOs:** NGOs and orphanages often struggle to reach reliable volunteers and receive the exact resources they need. They frequently receive unusable items while lacking essential ones, leading to administrative burdens and duplicated efforts.
    

### 1.3 Unique Selling Proposition (USP)

Daanveer distinguishes itself from existing directories or social platforms by offering a unified, high-trust ecosystem focused on hyperlocal efficiency and volunteer credibility:

1. **High-Trust Verification Architecture:** Unlike simple listing platforms, Daanveer implements a rigorous verification layer. This includes an **NGO Verification Badge System** where documents are vetted by admins, and a future-state **Impact Verification Dashboard** that logs verifiable proof (photos, check-ins) of contributions.
    
2. **Hyper-Local "Smart Discovery":** Leveraging **MapTiler** technology, the platform offers precise "Smart Local Discovery." Users can define an operational radius to instantly visualize valid opportunities nearby, eliminating the friction of distance.
    
3. **Tangible Professional Value (Gamification):** The platform gamifies social work by generating a specialized **Impact Resume**. By tracking verified hours and assigning "Karma Points," the system transforms altruism into a verifiable professional asset for students and career-seekers.
    
4. **Micro-Volunteering Framework:** Recognizing the time constraints of modern professionals, Daanveer supports granular, skill-specific tasks (e.g., "Design a logo," "Translate a document") that can be completed remotely or in short bursts.
    

---

## 2. Technical Architecture and Modern Stack

The Daanveer system employs a robust, modular architecture designed to deliver high-trust, location-specific recommendations and management tools. It utilizes a scalable, serverless backend to minimize maintenance overhead while maximizing performance.

### 2.1 Finalized Technology Stack

|**Component**|**Technology**|**Rationale and Key Usage**|
|---|---|---|
|**Frontend Framework**|**Flutter (Dart)**|Chosen for its ability to compile to native code for both Android and iOS from a single codebase. It ensures high performance (60fps) and a consistent, polished Material Design UI. **Currently available as an Android APK.**|
|**Backend (BaaS)**|**Supabase**|A robust, open-source Firebase alternative. It handles Authentication, PostgreSQL Database management, Real-time subscriptions, and File Storage. It was selected for its SQL querying power and seamless real-time capabilities.|
|**Database**|**PostgreSQL**|Leveraged via Supabase, this relational database manages complex data relationships (e.g., linking a User to a Donation, and that Donation to an NGO) with transactional integrity.|
|**Geo-Spatial Engine**|**MapTiler**|Replaces Google Maps/OSM. MapTiler provides the mapping tiles and geocoding services required for the "Smart Local Discovery" feature and precise location pinning.|
|**State Management**|**Riverpod**|Used within Flutter to manage application state. It provides compile-time safety and ensures that the UI stays in sync with the backend data streams without unnecessary rebuilds.|

### 2.2 System Architecture Components

![[SystemArch 1.jpg]]

The application follows a clean "Service-Repository-Provider" pattern to ensure modularity, testability, and code security.

#### Service Layer (`lib/services/`)

This layer contains the raw logic for interacting with external APIs and the backend.

- **`SupabaseAuthService`:** Manages the entire authentication lifecycle. This includes handling email/password registration, secure OTP logins, session persistence, and role assignment (Donor vs. NGO).
    
- **`DonationService`:** The core engine for donation data. It executes CRUD (Create, Read, Update, Delete) operations on the `donations` table. It interacts with Supabase's Row Level Security (RLS) to ensure that users can only modify their own data, while NGOs can only view data relevant to them.
    
- **`ImageService`:** A dedicated handler for media. It compresses images on the client side before securely uploading them to Supabase Storage buckets (e.g., `donation-images`, `verification-docs`). It returns secure public URLs for database storage.
    
- **`GeoQueryService` (Planned):** This service will handle complex spatial queries. It will use geo-hashing techniques to efficiently query the database for "NGOs within 5km," reducing the load on the client device.
    

#### Provider Layer (`lib/providers/`)

Using Riverpod, this layer bridges the UI and the Service Layer.

- **`currentUserProvider`:** A stream that listens to the user's authentication state. It provides the entire app with the active user's profile and role in real-time.
    
- **`pendingDonationsStreamProvider`:** A critical provider for the NGO dashboard. It establishes a real-time WebSocket connection to the `donations` table, pushing new donation requests to the NGO's screen the moment they are created by a donor.
    

---

## 3. Detailed Feature Set and Functionalities

### 3.1 Donor Features: The Giving Experience

Donors are provided with a frictionless, rewarding, and transparent interface for charitable giving.

- **Seamless Onboarding:** Users can sign up via OTP or email. During registration, they select the "Donor" role, which configures their home feed.
    
- **Smart Donation Workflow:**
    
    - **Category Selection:** Donors categorize items (Food, Clothes, Books, Electronics) to ensure they are matched with NGOs accepting those specific goods.
        
    - **Visual Documentation:** Users can upload multiple photos of the items using the device camera or gallery, processed via the `ImageService`.
        
    - **Auto-Location:** The app uses `geolocator` to fetch the current GPS coordinates, pinning the pickup location automatically.
        
    - **Intelligent Matching:** Upon submission, the system queries MapTiler data and the NGO database to suggest the **nearest eligible NGO** that is currently open and accepting the specific category.
        
- **Real-Time Status Lifecycle:** Donors are not left wondering what happened to their items. They can track the status:
    
    1. **Pending:** Waiting for NGO acceptance.
        
    2. **Accepted:** An NGO has committed to the pickup.
        
    3. **Picked Up:** The item is in transit.
        
    4. **Completed:** The item has reached its destination.
        
- **Gamification & Recognition:** Upon the "Completed" status, the system triggers a reward mechanism, granting the donor badges (e.g., "Food Hero") and generating a digital donation certificate.
    

### 3.2 NGO Features: Management & Visibility

The platform empowers NGOs with professional tools to manage logistics and build public trust.

- **Verified Digital Identity:**
    
    - **Document Upload:** During registration, NGOs must upload government registration certificates and ID proofs. These are stored securely using `XFile` handling.
        
    - **Admin Verification:** A "Verified" badge is only unlocked after manual admin review, filtering out fraudulent entities.
        
- **Dynamic Availability Control:** NGOs can toggle their status (Open/Closed) and manage their "Wishlist" (e.g., currently accepting Clothes but not Food) to prevent receiving unwanted items.
    
- **Donation Command Center:**
    
    - **Live Request Stream:** A high-fidelity dashboard displays incoming requests sorted by distance and urgency.
        
    - **Actionable Cards:** NGOs can "Accept" or "Reject" requests with a single tap. Accepting a request locks it, preventing other NGOs from claiming it, and opens the logistics workflow.
        
- **Social Impact Feed:** A built-in social network allows NGOs to post success stories, event photos, and urgent appeals. This feed is visible to all local donors, helping to build a loyal community following.
    
- **Impact Analytics:** A data visualization tab shows the NGO their performance metrics—amount of goods received, number of donors engaged, and categorical breakdown of aid (e.g., 50kg Food, 200 Books).
    

### 3.3 Core Platform Features

- **MapTiler Discovery Map:** A central map interface where Donors see pins for verified NGOs, and NGOs see pins for pending donation pickups.
    
- **Notifications Engine:** Powered by real-time database triggers, this system alerts NGOs immediately when a relevant donation appears in their radius, ensuring rapid response times for perishable goods like food.
    

---

## 4. Technical Requirements

### 4.1 Functional Requirements

1. **Role Management:** The system must strictly separate "Donor" and "NGO" views based on the user profile stored in the `users` table.
    
2. **Geospatial Querying:** The system must be capable of calculating the distance between two coordinate points (Haversine formula) to filter relevant matches.
    
3. **Media Handling:** The system must support the compression and upload of image files (JPEG/PNG) up to 5MB.
    
4. **Real-Time Synchronization:** Any change in donation status (e.g., from 'Pending' to 'Accepted') must reflect on both the Donor's and NGO's screens within 2 seconds.
    
5. **Offline Tolerance:** The app should cache the last known state to allow users to view history even with intermittent internet connectivity.
    

### 4.2 Non-Functional Requirements

1. **Scalability:** The backend must handle concurrent connections from thousands of users relying on Supabase's auto-scaling infrastructure.
    
2. **Security:** All database rows must be protected by Row Level Security (RLS) policies. User authentication tokens must be refreshed automatically.
    
3. **Performance:** The mobile application must maintain 60 frames per second (fps) during scrolling and map interactions.
    
4. **Privacy:** Precise donor location data should only be revealed to an NGO _after_ they have accepted the donation request.
    

---

## 5. Methodology and Implementation

The development of Daanveer follows an **Agile Methodology**, characterized by iterative cycles of development, testing, and feedback.

### 5.1 Implementation Strategy

1. **Phase 1: Foundation (Completed):** Setup of the Flutter environment, integration of Supabase Auth, and basic UI shell implementation.
    
2. **Phase 2: Core Logic (Completed):** Implementation of the `DonationService` and `ImageService`. Migration from Firebase to Supabase was executed here to leverage better SQL capabilities.
    
3. **Phase 3: Geo-Spatial Integration (Current):** Replacement of Google Maps with **MapTiler** for cost-effective and privacy-focused mapping. Implementation of location fetching logic.
    
4. **Phase 4: Optimization:** Refactoring state management to use **Riverpod** for better performance and testing capabilities.
    

### 5.2 Development Standards

- **Clean Architecture:** The code is separated into data, domain, and presentation layers to ensure that business logic is not tightly coupled with UI code.
    
- **Asynchronous Programming:** Extensive use of Dart's `Future` and `Stream` classes ensures that network calls (like uploading an image) never block the main UI thread.
    

---

## 6. Use Cases and Case Studies

### 6.1 Case Study 1: The Surplus Food Rescue

**Scenario:** "City Bakery," a local business, finds itself with 50 loaves of fresh bread at closing time (9 PM). Usually, this would be discarded.

**Daanveer Intervention:**

1. The bakery owner logs in as a **Donor** and selects the "Food" category.
    
2. They take a photo of the bread and the system auto-detects the bakery's location.
    
3. **The Matching:** The system identifies "Hope Orphanage" located 2km away, which has flagged "Food" as a needed category.
    
4. **The Action:** The orphanage receives a "New Food Donation" alert. The manager accepts it instantly.
    
5. **Outcome:** The status changes to "Accepted." The orphanage staff picks up the bread by 9:30 PM. The bakery gets a "Zero Waste" badge, and the children get fresh bread.
    

### 6.2 Case Study 2: The Skill-Based Volunteer

**Scenario:** Priya, a graphic designer, wants to help but cannot physically visit NGOs due to her job.

**Daanveer Intervention:**

1. Priya browses the "Micro-Volunteering" section on the app.
    
2. She finds a request from an NGO needing a "Fundraising Event Flyer."
    
3. She accepts the task, completes the design on her computer, and submits the file through the portal.
    
4. **Outcome:** The NGO approves the work. Priya receives 5 "Karma Points" and her **Impact Resume** is automatically updated with "Volunteer Graphic Designer - 5 Hours."
    

---

## 7. Future Scope and Roadmap

The current release lays the foundation. The roadmap focuses on intelligent automation and deeper community integration.

- **Artificial Intelligence (AI):**
    
    - **NLP Matching:** Future versions will use Natural Language Processing to read NGO mission statements and automatically tag them with relevant categories, reducing manual setup.
        
    - **Route Optimization:** AI algorithms will suggest the most fuel-efficient route for NGOs picking up donations from multiple donors in a single trip.
        
- **Logistics Module:**
    
    - **Volunteer Rider Network:** A "Uber-like" interface for verified volunteers with vehicles to sign up as delivery partners, bridging the transport gap between donors and NGOs.
        
- **Communication:**
    
    - **In-App Chat:** Secure, direct messaging between Donor and NGO to coordinate pickup details without sharing personal phone numbers.
        
- **Enterprise Integration:**
    
    - **CSR Portal:** A web-based dashboard for corporations to track their employee's volunteering hours and match company donations.
        
- **Disaster Response Mode:** A specialized UI mode that activates during emergencies (floods, earthquakes) to coordinate relief materials rapidly.
    

---

## 8. Deployment and Availability

The project is currently in a live beta testing phase.

- **Landing Page:** The project hosts a web landing page at [daanveerco.netlify.app](https://www.google.com/search?q=https://daanveerco.netlify.app). This serves as the central hub for information, updates, and community engagement.
    
- **Mobile Application:** The mobile application is currently available exclusively for the **Android** platform.
    
    - **Distribution:** Users can download the **APK (Android Package Kit)** directly from the landing page or use the direct download link: [Download Daanveer APK](https://daanveerco.netlify.app/downloads/daanveer_app.apk).
        
    - **iOS Status:** The iOS build is currently in development. While the Flutter codebase is compatible, the app is not yet compiled or distributed for Apple devices.
        

---

## 9. Conclusion

Daanveer is more than just an application; it is a technological intervention designed to streamline the chaotic landscape of local philanthropy. By replacing disparate communication channels with a unified, verified, and location-aware platform, Daanveer drastically reduces the friction involved in doing good.

With a modern tech stack centered on **Flutter, Supabase, and MapTiler**, the platform is built for speed, scalability, and security. Whether it is a bakery donating surplus food, a student building their resume through volunteering, or an NGO managing incoming resources, Daanveer provides the necessary digital infrastructure to make every act of kindness count. The project is poised for significant impact, transforming how communities care for their own.