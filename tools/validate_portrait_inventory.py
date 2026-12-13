
import json
from pathlib import Path

INVENTORY_FILE = Path("assets/data/portrait_inventory.json")
EXPECTED_COUNT = 135

REQUIRED_FIELDS = {"id", "name", "imagePath"}


def main():
    if not INVENTORY_FILE.exists():
        print(f"ERROR: No existe {INVENTORY_FILE}")
        return

    with INVENTORY_FILE.open("r", encoding="utf-8") as file:
        characters = json.load(file)

    if not isinstance(characters, list):
        print("ERROR: El inventario debe ser una lista.")
        return

    errors = []
    warnings = []

    ids = set()
    image_paths = set()

    for index, character in enumerate(characters):
        position = index + 1

        if not isinstance(character, dict):
            errors.append(f"Entrada {position}: formato incorrecto.")
            continue

        missing_fields = REQUIRED_FIELDS - character.keys()

        if missing_fields:
            errors.append(
                f"Entrada {position}: faltan campos {missing_fields}."
            )
            continue

        character_id = character["id"]
        name = character["name"]
        image_path = character["imagePath"]

        if not isinstance(character_id, str) or not character_id:
            errors.append(f"Entrada {position}: ID no válido.")
        elif character_id in ids:
            errors.append(f"ID duplicado: {character_id}")
        else:
            ids.add(character_id)

        if not isinstance(name, str) or not name.strip():
            errors.append(f"Entrada {position}: nombre no válido.")
        elif name != name.strip():
            warnings.append(
                f"Nombre con espacios sobrantes: {name!r}"
            )

        if not isinstance(image_path, str) or not image_path:
            errors.append(f"Entrada {position}: ruta no válida.")
        else:
            if image_path in image_paths:
                errors.append(f"Ruta duplicada: {image_path}")
            image_paths.add(image_path)

            if not Path(image_path).is_file():
                errors.append(
                    f"Imagen inexistente: {image_path}"
                )

    if len(characters) != EXPECTED_COUNT:
        errors.append(
            f"Se esperaban {EXPECTED_COUNT} personajes, "
            f"pero hay {len(characters)}."
        )

    print("\n--- RESULTADO DE LA VALIDACIÓN ---")
    print(f"Personajes: {len(characters)}")
    print(f"IDs únicos: {len(ids)}")
    print(f"Rutas comprobadas: {len(image_paths)}")

    if warnings:
        print("\nADVERTENCIAS:")
        for warning in warnings:
            print(f"- {warning}")

    if errors:
        print("\nERRORES:")
        for error in errors:
            print(f"- {error}")

        print("\nVALIDACIÓN FALLIDA.")
    else:
        print("\nVALIDACIÓN CORRECTA.")


if __name__ == "__main__":
    main()
