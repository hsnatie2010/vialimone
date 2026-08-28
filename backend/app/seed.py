"""Seed the menu with the shop's starting line-up.

Safe to re-run: it only inserts when the menu is empty.
"""

from sqlalchemy import select
from sqlalchemy.orm import Session

from app.models import MenuItem, MenuItemSize

_IMAGE_BASE = "https://images.unsplash.com/"

MENU: list[dict] = [
    {
        "name": "Classic Lemonade",
        "description": "Hand pressed lemons, cane sugar and still water.",
        "category": "lemonade",
        "base_price": 4.50,
        "image_url": f"{_IMAGE_BASE}photo-1621263764928-df1444c5e859?w=800&q=70",
        "sizes": [("Small", 4.50), ("Medium", 5.50), ("Large", 6.50)],
    },
    {
        "name": "Mint Lemonade",
        "description": "Classic lemonade blended with fresh mint leaves.",
        "category": "lemonade",
        "base_price": 5.00,
        "image_url": f"{_IMAGE_BASE}photo-1556679343-c7306c1976bc?w=800&q=70",
        "sizes": [("Small", 5.00), ("Medium", 6.00), ("Large", 7.00)],
    },
    {
        "name": "Strawberry Lemonade",
        "description": "Lemonade with a strawberry purée swirl.",
        "category": "lemonade",
        "base_price": 5.25,
        "image_url": f"{_IMAGE_BASE}photo-1497534446932-c925b458314e?w=800&q=70",
        "sizes": [("Small", 5.25), ("Medium", 6.25), ("Large", 7.25)],
    },
    {
        "name": "Pistachio Gelato",
        "description": "Slow churned Bronte pistachio gelato.",
        "category": "gelato",
        "base_price": 5.00,
        "image_url": f"{_IMAGE_BASE}photo-1567206563064-6f60f40a2b57?w=800&q=70",
        "sizes": [("1 scoop", 5.00), ("2 scoops", 8.00), ("Tub 500ml", 16.00)],
    },
    {
        "name": "Dark Chocolate Gelato",
        "description": "70% cocoa gelato, dairy based and intensely rich.",
        "category": "gelato",
        "base_price": 5.00,
        "image_url": f"{_IMAGE_BASE}photo-1560008581-09826d1de69e?w=800&q=70",
        "sizes": [("1 scoop", 5.00), ("2 scoops", 8.00), ("Tub 500ml", 16.00)],
    },
    {
        "name": "Strawberry Sorbet",
        "description": "Dairy free sorbet made with whole strawberries.",
        "category": "gelato",
        "base_price": 4.75,
        "image_url": f"{_IMAGE_BASE}photo-1488900128323-21503983a07e?w=800&q=70",
        "sizes": [("1 scoop", 4.75), ("2 scoops", 7.50), ("Tub 500ml", 15.00)],
    },
    {
        "name": "Limone Affogato",
        "description": "Lemon gelato drowned in chilled lemonade.",
        "category": "special",
        "base_price": 6.25,
        "image_url": f"{_IMAGE_BASE}photo-1497636577773-f1231844b336?w=800&q=70",
        "sizes": [("Regular", 6.25), ("Large", 8.25)],
    },
    {
        "name": "Gelato Sandwich",
        "description": "Your gelato of choice between two brioche halves.",
        "category": "special",
        "base_price": 6.50,
        "image_url": f"{_IMAGE_BASE}photo-1505394033641-40c6ad1178d7?w=800&q=70",
        "sizes": [("Regular", 6.50)],
    },
]


def seed_menu(session: Session) -> int:
    """Insert the starting menu when none exists. Returns rows inserted."""
    existing = session.scalar(select(MenuItem).limit(1))
    if existing is not None:
        return 0

    for order, entry in enumerate(MENU):
        item = MenuItem(
            name=entry["name"],
            description=entry["description"],
            category=entry["category"],
            base_price=entry["base_price"],
            image_url=entry["image_url"],
            sort_order=order,
            sizes=[
                MenuItemSize(label=label, price=price, sort_order=index)
                for index, (label, price) in enumerate(entry["sizes"])
            ],
        )
        session.add(item)

    session.commit()
    return len(MENU)
