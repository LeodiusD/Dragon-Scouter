
import json
import re
from pathlib import Path

SOURCE_DIR = Path("assets/characters")
OUTPUT_FILE = Path("assets/data/portrait_inventory.json")


def create_id(filename):
    name = Path(filename).stem.lower()
    identifier = re.sub(r"[^a-z0-9]+", "_", name)
    return identifier.strip("_")


def create_display_name(filename):
    name = Path(filename).stem

    # Elimina sufijos de numeración como "01" o "02",
    # conservando las indicaciones entre paréntesis.
    name = re.sub(r"\s+\d{2}(?=\s+\(|$)", "", name)

    return name.strip()


def main():
    if not SOURCE_DIR.exists():
        raise FileNotFoundError(
            f"No existe el directorio: {SOURCE_DIR}"
        )

    OUTPUT_FILE.parent.mkdir(parents=True, exist_ok=True)

    image_files = sorted(
        file for file in SOURCE_DIR.iterdir()
        if file.is_file() and file.suffix.lower() == ".png"
    )

    inventory = []
    used_ids = set()

    for image_file in image_files:
        identifier = create_id(image_file.name)

        if identifier in used_ids:
            raise ValueError(
                f"Identificador duplicado: {identifier}"
            )

        used_ids.add(identifier)

        inventory.append({
            "id": identifier,
            "name": create_display_name(image_file.name),
            "imagePath": image_file.as_posix(),
        })

    OUTPUT_FILE.write_text(
        json.dumps(inventory, ensure_ascii=False, indent=2),
        encoding="utf-8",
    )

    print("Inventario generado correctamente.")
    print(f"Retratos encontrados: {len(inventory)}")
    print(f"Archivo generado: {OUTPUT_FILE}")


if __name__ == "__main__":
    main()
