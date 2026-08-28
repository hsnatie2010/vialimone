import os
import tempfile

import pytest
from fastapi.testclient import TestClient


@pytest.fixture()
def client(monkeypatch: pytest.MonkeyPatch):
    db_path = os.path.join(tempfile.mkdtemp(), "test.db")
    monkeypatch.setenv("DATABASE_URL", f"sqlite:///{db_path}")

    # Import after DATABASE_URL is set so the engine points at the temp file.
    for module in ("app.main", "app.database"):
        import sys

        sys.modules.pop(module, None)

    from app.main import app

    with TestClient(app) as test_client:
        yield test_client


def test_menu_is_seeded(client: TestClient) -> None:
    response = client.get("/api/menu")
    assert response.status_code == 200
    menu = response.json()
    assert len(menu) >= 4
    assert all(item["sizes"] for item in menu)
    assert {item["category"] for item in menu} >= {"lemonade", "gelato"}


def test_pickup_order_is_priced_and_stored(client: TestClient) -> None:
    item = client.get("/api/menu").json()[0]
    size = item["sizes"][1]

    response = client.post(
        "/api/orders",
        json={
            "fulfillment": "pickup",
            "customer_name": "Hasan",
            "phone": "+15550100000",
            "pickup_time": "17:30",
            "items": [
                {"menu_item_id": item["id"], "size_id": size["id"], "quantity": 2}
            ],
        },
    )

    assert response.status_code == 201
    order = response.json()
    assert order["payment_method"] == "cod"
    assert order["delivery_fee"] == 0
    assert order["total"] == pytest.approx(size["price"] * 2)
    assert client.get(f"/api/orders/{order['reference']}").status_code == 200


def test_delivery_order_adds_fee(client: TestClient) -> None:
    item = client.get("/api/menu").json()[0]

    response = client.post(
        "/api/orders",
        json={
            "fulfillment": "delivery",
            "customer_name": "Hasan",
            "phone": "+15550100000",
            "address_line1": "1 Test Street",
            "city": "Testville",
            "items": [{"menu_item_id": item["id"], "quantity": 1}],
        },
    )

    assert response.status_code == 201
    order = response.json()
    assert order["delivery_fee"] > 0
    assert order["total"] == pytest.approx(order["subtotal"] + order["delivery_fee"])


def test_delivery_requires_address(client: TestClient) -> None:
    item = client.get("/api/menu").json()[0]

    response = client.post(
        "/api/orders",
        json={
            "fulfillment": "delivery",
            "customer_name": "Hasan",
            "phone": "+15550100000",
            "items": [{"menu_item_id": item["id"], "quantity": 1}],
        },
    )

    assert response.status_code == 422


def test_pickup_requires_time(client: TestClient) -> None:
    item = client.get("/api/menu").json()[0]

    response = client.post(
        "/api/orders",
        json={
            "fulfillment": "pickup",
            "customer_name": "Hasan",
            "phone": "+15550100000",
            "items": [{"menu_item_id": item["id"], "quantity": 1}],
        },
    )

    assert response.status_code == 422
