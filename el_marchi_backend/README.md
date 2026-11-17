# El Marchi Backend — MVP 0.1

Backend starter for a Tunisian wholesale marketplace. Initial scope: wholesalers, professional buyers, product listings, orders, price observations, and an AI assistant placeholder.

## Stack
- FastAPI + SQLAlchemy 2
- PostgreSQL 16
- JWT authentication
- Docker Compose

## Run with Docker
1. Copy `.env.example` to `.env`.
2. For local Docker Compose, keep `DATABASE_URL` host as `db` (the example is already configured).
3. Run: `docker compose up --build`
4. Open API docs: http://localhost:8000/docs
5. Health check: http://localhost:8000/health

## Run locally without Docker
1. Install PostgreSQL and create database/user as in `docker-compose.yml`.
2. Create virtual environment and install requirements:
   `python -m venv .venv`
   `source .venv/bin/activate` (Windows: `.venv\Scripts\activate`)
   `pip install -r requirements.txt`
3. Copy `.env.example` to `.env` and set `DATABASE_URL` host to `localhost`.
4. Run: `uvicorn app.main:app --reload`

## Product image storage
New product images (JPG, PNG, or WEBP, up to 5 MB) are stored as binary data in
the `product_images` PostgreSQL table. `products.image_url` stores the API URL
used to retrieve each image; it does not contain the image bytes. This keeps
product-list queries from loading every image into memory. No Render disk is
required. Legacy `/uploads` URLs are still served when their files exist on the
filesystem; photos already lost from an ephemeral deployment must be uploaded
again.
Apply the schema migration with `alembic upgrade head` before deploying the API.

## Account deletion and order history
Deleting an account anonymizes the user and archives their orders rather than
removing order records. Personal customer contact and delivery details are
cleared. Stock reserved by unfinished orders is restored, and a deleted
wholesaler's products are deactivated. Archived orders are not available in
the app.

## First API workflow
1. Register a client or wholesaler: `POST /api/v1/auth/register` with `full_name`, `phone`, `password`, and role `CLIENT` or `WHOLESALER`. Email is optional.
2. Client and wholesaler accounts are active immediately.
3. Login: `POST /api/v1/auth/login` using form fields `username` (phone number) and `password`.
4. Copy the bearer token into Swagger's Authorize dialog.
5. Wholesalers create products: `POST /api/v1/products`.
6. Clients browse: `GET /api/v1/products`.
7. Clients place orders: `POST /api/v1/orders` (login required).
8. Users can record market price observations: `POST /api/v1/prices`.

## Main endpoints
- `POST /api/v1/auth/register`, `POST /api/v1/auth/login`, `GET /api/v1/auth/me`
- `GET/POST /api/v1/products`
- `POST /api/v1/orders`, `GET /api/v1/orders/mine`, `PATCH /api/v1/orders/{id}/status`
- `GET /api/v1/orders/wholesaler/statistics` (server-side aggregate)
- `POST /api/v1/prices`, `GET /api/v1/prices`, `GET /api/v1/prices/summary`
- `POST /api/v1/assistant/chat` (placeholder; no external AI provider is connected yet)

Product and order lists accept `limit` and `before_id` for keyset pagination.
The mobile app loads later pages as the user scrolls. Product name and city
search use PostgreSQL trigram indexes; short searches use indexed prefix
matching.

## Database tables
`users`, `products`, `orders`, `order_items`, `price_observations`.

## Important before production
This is a development scaffold, not a production-ready deployment. Before real users/data:
- Replace JWT secret; keep secrets outside source control.
- Apply schema changes with `alembic upgrade head`; do not rely on `create_all`.
- Add role/ownership tests, rate limiting, audit logs, phone verification, password reset.
- Validate stock/order transitions under database transactions and row locks.
- Add image storage, moderation, notifications, payment/delivery workflows.
- Add privacy policy and Tunisian personal-data compliance review.
- Add AI provider only with explicit budget, prompt-injection controls, data minimization, and trusted database tools.
- Add observability, backups, TLS, and deployment hardening.
