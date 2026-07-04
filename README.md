# JKB Promoters – Real Estate Platform

A full-stack real estate web application for properties in and around **Chennai, Tamil Nadu, India**.
Built with a **Java Spring Boot microservices backend** and a **React + Vite frontend**.

---

## Architecture Overview

```
JKB_Website/
├── promoter-service/   → Spring Boot microservice (port 8081)
├── property-service/   → Spring Boot microservice (port 8082)
├── frontend/           → React + Vite (port 5173)
├── backend/            → Original monolith (reference only)
└── run_server.sh       → One-command startup script
```

### Microservices

| Service | Port | Responsibility |
|---|---|---|
| `promoter-service` | 8081 | Manages promoter profiles, CRUD, TNRERA licensing |
| `property-service` | 8082 | Manages property listings; calls promoter-service for enriched responses |
| `frontend` | 5173 | React SPA; Vite proxies API calls to respective services |

---

## Prerequisites

| Tool | Version |
|---|---|
| Java (JDK) | 17+ (tested on OpenJDK 25) |
| Apache Maven | 3.8+ |
| Node.js | 18+ |
| npm | 9+ |

---

## Quick Start

```bash
cd /path/to/JKB_Website
./run_server.sh
```

The script will:
1. Check all prerequisites
2. Install frontend `node_modules` if missing
3. Build both microservice JARs (compiled to Java 21 bytecode)
4. Start `promoter-service` on port **8081** and wait until ready
5. Start `property-service` on port **8082** and wait until ready
6. Start the React frontend on port **5173**

Open your browser at → **http://localhost:5173**

Press `Ctrl+C` to stop all services.

---

## Application Tabs

| Tab | Description |
|---|---|
| **Property Listings** | 20 sample Chennai properties. Sort by locality/price/area. Filter by locality, promoter, type, listing type. Click any card for full details. |
| **Our Promoters** | 5 Tamil promoters with full profiles, contact details, TNRERA license info, and expandable bios. |
| **Enroll / Register** | Form to list a new property (linked to an existing promoter) or register a new promoter. |
| **Contact Us** | Head office details, individual promoter contacts, enquiry form, and value-added services. |

---

## Sample Data

### Promoters (5)
| Name | Locality | Specialization |
|---|---|---|
| Arumugam Krishnamurthy | T. Nagar | Residential Apartments, Villas |
| Selvakumari Ramasamy | OMR | IT Corridor Apartments, Commercial |
| Murugesan Pillai | Anna Nagar | Independent Houses, Plots |
| Lakshmipriya Sundaresan | Velachery | Affordable Apartments, Rentals |
| Thandapani Natarajan | ECR | Luxury Villas, Beach Houses |

### Properties (20)
20 listings across Chennai localities including T. Nagar, Adyar, Mylapore, OMR, Anna Nagar, Velachery, Tambaram, Chromepet, ECR, and more — spanning apartments, villas, row houses, plots, and commercial spaces.

---

## API Reference

### Promoter Service (`http://localhost:8081`)

| Method | Endpoint | Description |
|---|---|---|
| GET | `/api/promoters` | List all promoters |
| GET | `/api/promoters/{id}` | Get promoter by ID |
| POST | `/api/promoters` | Register a new promoter |
| PUT | `/api/promoters/{id}` | Update a promoter |
| POST | `/api/promoters/{id}/increment-listings` | Internal: increment listing count |

### Property Service (`http://localhost:8082`)

| Method | Endpoint | Description |
|---|---|---|
| GET | `/api/properties` | List all properties (sort: `locality`, `price_asc`, `price_desc`, `area`) |
| GET | `/api/properties?locality=Adyar` | Filter by locality |
| GET | `/api/properties?promoterId=1` | Filter by promoter |
| GET | `/api/properties?type=Apartment` | Filter by property type |
| GET | `/api/properties/{id}` | Get property by ID |
| GET | `/api/properties/localities` | List distinct localities |
| GET | `/api/properties/types` | List distinct property types |
| POST | `/api/properties?promoterId=1` | Create a new property |
| PUT | `/api/properties/{id}?promoterId=1` | Update a property |

---

## Database (H2 In-Memory)

Each service has its own isolated in-memory H2 database.

| Service | H2 Console URL | JDBC URL |
|---|---|---|
| promoter-service | http://localhost:8081/h2-console | `jdbc:h2:mem:promoterdb` |
| property-service | http://localhost:8082/h2-console | `jdbc:h2:mem:propertydb` |

> Username: `sa` | Password: _(leave blank)_

Data is seeded automatically on startup and resets on restart.

---

## Tech Stack

### Backend
- Java 25 (compiled to Java 21 bytecode for Spring compatibility)
- Spring Boot 3.3.4
- Spring Data JPA + Hibernate 6
- H2 In-Memory Database
- Spring Validation (Bean Validation 3)
- RestTemplate (inter-service HTTP communication)

### Frontend
- React 18
- Vite 5
- Axios (API calls)
- react-hot-toast (notifications)
- lucide-react (icons)
- Custom CSS (no UI framework dependency)

---

## Project Notes

- **No external infrastructure required** — everything runs locally with H2 in-memory databases.
- **Java 25 + Spring Boot 3.3.4**: Classes are compiled with `--release 21` to stay within Spring's ASM bytecode parser support.
- **Inter-service communication**: `property-service` calls `promoter-service` via `RestTemplate` to enrich property responses with full promoter details — maintaining the same JSON contract the frontend expects.
- **RERA compliance**: Listings are flagged with TNRERA registration numbers where applicable.

---

## Contact

**JKB Promoters Pvt. Ltd.**
No. 45, Anna Salai (Mount Road), 3rd Floor, Teynampet, Chennai – 600 018
📞 +91 44 4567 8900 | ✉ info@jkbpromoters.in
