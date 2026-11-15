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

## Product image storage on Render
Product images are saved under `UPLOADS_DIR/products` and served from `/uploads`.
For persistent uploads on Render, attach a persistent disk to the API service
(for example, mounted at `/var/data`) and set `UPLOADS_DIR` to
`/var/data/uploads`. Keep the mount path and environment variable stable across
deployments. The default `app/uploads` directory is intended for local
development and is not persistent on a hosted container.
Image files that were already lost from the hosted container must be uploaded
again after the persistent disk is configured.

## First API workflow
1. Register a wholesaler: `POST /api/v1/auth/register` with role `wholesaler`.
2. Register a buyer: `POST /api/v1/auth/register` with role `buyer`.
3. Login: `POST /api/v1/auth/login` using form fields `username` (email) and `password`.
4. Copy the bearer token into Swagger's Authorize dialog.
5. Wholesaler creates products: `POST /api/v1/products`.
6. Buyer browses: `GET /api/v1/products`.
7. Buyer places an order: `POST /api/v1/orders`.
8. Users can record market price observations: `POST /api/v1/prices`.

## Main endpoints
- `POST /api/v1/auth/register`, `POST /api/v1/auth/login`, `GET /api/v1/auth/me`
- `GET/POST /api/v1/products`
- `POST /api/v1/orders`, `GET /api/v1/orders/mine`, `PATCH /api/v1/orders/{id}/status`
- `POST /api/v1/prices`, `GET /api/v1/prices`, `GET /api/v1/prices/summary`
- `POST /api/v1/assistant/chat` (placeholder; no external AI provider is connected yet)

## Database tables
`users`, `products`, `orders`, `order_items`, `price_observations`.

## Important before production
This is a development scaffold, not a production-ready deployment. Before real users/data:
- Replace JWT secret; keep secrets outside source control.
- Add Alembic migrations (do not rely on `create_all`).
- Add role/ownership tests, rate limiting, audit logs, phone verification, password reset.
- Validate stock/order transitions under database transactions and row locks.
- Add image storage, moderation, notifications, payment/delivery workflows.
- Add privacy policy and Tunisian personal-data compliance review.
- Add AI provider only with explicit budget, prompt-injection controls, data minimization, and trusted database tools.
- Add observability, backups, TLS, and deployment hardening.
