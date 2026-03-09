Create a comprehensive mobile application for logistics and package tracking using Flutter for the frontend and pure native PHP with MySQL for the backend API. 

Act as an expert software architect and full-stack developer. Begin by generating a detailed Implementation Plan and a Task List before writing any code.

# 1. GOAL & OVERVIEW
The goal is to build a centralized logistics management system. 
- Admin Role: Manages shipments, managers, routing configurations (destination countries, layover/relay countries), and bulk updates package locations (e.g., updating all packages heading to Germany when they reach a specific relay point).
- Client Role (Sender/Receiver): Tracks shipments using a tracking number (e.g., COL2600001) or personal info (email, phone number). The client provides package details (fragility, receiver info, destination).

# 2. TECH STACK
- Frontend: Flutter (Multi-platform). State management using BLoC pattern.
- Backend API: Pure native PHP (No heavy frameworks like Laravel/Symfony).
- Database: MySQL (Relational model with strict foreign key constraints).

# 3. DATABASE ARCHITECTURE (MySQL)
Design the following normalized relational database tables:
- `Utilisateurs`: id, nom, email, telephone, mot_de_passe, role (enum: 'admin', 'gestionnaire', 'client').
- `Pays`: id, nom_pays, type (enum: 'depart', 'destination', 'relais').
- `Colis`: id, numero_suivi (auto-generated unique ID), utilisateur_id (sender), destinataire_nom, destinataire_email, destinataire_telephone, pays_destination_id, est_fragile (boolean), statut_actuel.
- `Etapes_Expedition`: id, colis_id, pays_etape_id, description_statut, date_heure.

# 4. BACKEND ARCHITECTURE (Pure PHP API)
Ensure a modular and secure backend structure:
- Entry Point: Use a single `index.php` for routing all HTTP requests (GET, POST, PUT, DELETE) and handling CORS headers.
- Database Connection: Use PDO for secure database interactions, placed in a `config/database.php` file.
- Endpoints needed:
  - Auth: Login (JWT token generation based on role) and Registration.
  - Shipments (Admin): Create packages, generate unique sequential tracking numbers securely in PHP, and assign layover routes.
  - Tracking (Client): Fetch package status via `numero_suivi`, `email`, or `telephone`.
  - Bulk Update (Admin): A specific endpoint to update the location/status of multiple packages at once based on their `pays_destination_id` and current relay point.
- Standardized JSON responses with appropriate HTTP status codes (200, 201, 404, 500).

# 5. MOBILE ARCHITECTURE (Flutter)
- UI/UX Style: Clean, modern, corporate logistics style. Primary colors: Deep blue and bright yellow/orange for alerts and tracking highlights. 
- Navigation: Role-based routing. Upon login, redirect to `AdminHome` or `ClientHome` depending on the user's role.
- State Management: Implement the BLoC pattern to separate business logic from the UI.
- Screens:
  - Login/Register Screen.
  - Tracking Screen (Public/Client): Search bar for tracking number, email, or phone. Displays a timeline of the package's journey (departure, layovers, arrival).
  - Admin Dashboard: View all shipments, add new packages (form with fragile checkbox, destination, receiver info), configure countries.
  - Admin Bulk Update Screen: Select a destination country, select a current relay point, and apply a status update to all matching packages simultaneously.

# 6. VERIFICATION INSTRUCTIONS
In your task list, please include verification steps to test:
1. The automatic generation of tracking numbers in the PHP API.
2. The role-based login redirection in Flutter.
3. The bulk update functionality updating multiple records in the MySQL database.

# 7. ADVANCED FEATURES TO IMPLEMENT
Please integrate the following advanced features into the architecture and task list:

- **Visual Progress Tracking (Flutter):** Use the 'progress_tracker' package (or similar) on the Tracking Screen to display a visual timeline of the package's journey [1].
- **Local Storage (Flutter):** Implement 'SharedPreferences' for unauthenticated clients to save their recent tracking numbers (Favorites/History) so they don't have to type them repeatedly [4].
- **Interactive Map (Flutter):** Integrate a map view (e.g., Google Maps) showing the last known relay point or destination of the package [2].
- **Admin Dashboard (Flutter/PHP):** Create a statistics dashboard for the admin showing real-time data: active shipments, delayed packages, and total packages delivered today [10].
- **Document Generation (Admin):** Add functionality for the admin to generate printable shipping labels and manifests [11].
- **Financial Tracking (Database/Admin):** Add fields in the `Colis` table for `cout_prevu` (expected cost) and `cout_reel` (actual cost) to allow the admin to track profit margins per shipment [13].
- **Notifications/Alerts:** Create an API endpoint to flag a package as "Delayed/Alert", which will highlight the package in red on the client's tracking screen [6].
- **Support Section:** Add a FAQ and a Contact Form screen for the clients [8].
- **API Security:** Ensure all admin/manager endpoints are strictly protected by JWT authentication and input sanitization [16, 17]. Include an audit trail system where every status update logs the ID of the manager who made the change [14].
