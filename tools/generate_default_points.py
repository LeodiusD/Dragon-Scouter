
import json
import random
from pathlib import Path

INVENTORY_FILE = Path("assets/data/portrait_inventory.json")
OUTPUT_FILE = Path("assets/data/default_character_points.json")

MIN_POINTS = 3
MAX_POINTS = 12

# Semilla fija para que los resultados sean reproducibles.
random.seed(42)


def main():
    with INVENTORY_FILE.open("r", encoding="utf-8") as file:
        characters = json.load(file)

    points_data = []

    for character in characters:
        points_data.append({
            "characterId": character["id"],
            "points": random.randint(MIN_POINTS, MAX_POINTS),
        })

    OUTPUT_FILE.write_text(
        json.dumps(points_data, ensure_ascii=False, indent=2),
        encoding="utf-8",
    )

    print("Puntos provisionales generados.")
    print(f"Personajes: {len(points_data)}")
    print(f"Rango: {MIN_POINTS}-{MAX_POINTS}")
    print(f"Archivo: {OUTPUT_FILE}")


if __name__ == "__main__":
    main()
