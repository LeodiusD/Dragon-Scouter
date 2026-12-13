
import json
from pathlib import Path

INVENTORY_FILE = Path("assets/data/portrait_inventory.json")
POINTS_FILE = Path("assets/data/default_character_points.json")

MIN_POINTS = 3
MAX_POINTS = 12


def load_json(path):
    with path.open("r", encoding="utf-8") as file:
        return json.load(file)


def main():
    characters = load_json(INVENTORY_FILE)
    points_data = load_json(POINTS_FILE)

    errors = []

    character_ids = {
        character["id"] for character in characters
    }

    points_by_id = {}

    for entry in points_data:
        character_id = entry.get("characterId")
        points = entry.get("points")

        if not isinstance(character_id, str):
            errors.append("Hay un identificador no válido.")
            continue

        if character_id in points_by_id:
            errors.append(f"ID duplicado: {character_id}")
            continue

        points_by_id[character_id] = points

        if type(points) is not int:
            errors.append(
                f"Los puntos de {character_id} no son un entero."
            )
        elif not MIN_POINTS <= points <= MAX_POINTS:
            errors.append(
                f"Puntos fuera de rango para {character_id}: {points}"
            )

    points_ids = set(points_by_id)

    missing = character_ids - points_ids
    unknown = points_ids - character_ids

    for character_id in sorted(missing):
        errors.append(f"Faltan puntos para: {character_id}")

    for character_id in sorted(unknown):
        errors.append(f"Personaje desconocido: {character_id}")

    print("\n--- VALIDACIÓN DE PUNTOS ---")
    print(f"Personajes del inventario: {len(character_ids)}")
    print(f"Entradas de puntos: {len(points_data)}")
    print(f"IDs con puntos: {len(points_ids)}")

    if errors:
        print("\nERRORES:")
        for error in errors:
            print(f"- {error}")
        print("\nVALIDACIÓN FALLIDA.")
    else:
        print("\nVALIDACIÓN CORRECTA.")
        print(f"Todos tienen entre {MIN_POINTS} y {MAX_POINTS} puntos.")


if __name__ == "__main__":
    main()
