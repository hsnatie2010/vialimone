# Vialimone API

FastAPI + SQLAlchemy service backing the Flutter app: the menu is read from SQL
and submitted orders are written to SQL.

## Tables

| Table | Purpose |
| --- | --- |
| `menu_items` | name, description, category, base price, image URL, availability |
| `menu_item_sizes` | per-item sizes with their own price |
| `orders` | delivery/pickup, contact details, address or pickup time, totals, COD |
| `order_items` | line items with name/size/price snapshots |

## Endpoints

- `GET /api/menu` (optional `?category=lemonade|gelato|special`)
- `GET /api/menu/{item_id}`
- `POST /api/orders` — validates that delivery orders carry an address and
  pickup orders carry a time, prices lines server side, returns a `VL-XXXXXXXX`
  reference
- `GET /api/orders/{reference}`
- `GET /healthz`

## Local run

```bash
cd backend
poetry install
poetry run uvicorn app.main:app --reload --port 8000
```

Tables are created and the starting menu is seeded on startup when empty.

## Configuration

| Env var | Default | Notes |
| --- | --- | --- |
| `DATABASE_URL` | `sqlite:///./vialimone.db` | any SQLAlchemy URL, e.g. Postgres |
| `DELIVERY_FEE` | `3.00` | added to delivery orders |
| `ALLOWED_ORIGINS` | `*` | comma separated CORS origins |

## Tests

```bash
poetry run pytest
```
