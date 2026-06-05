#!/usr/bin/env python3
# -*- coding: utf-8 -*-

"""
upload_cleaned_gtfs_to_firebase.py

Limpia un GTFS local y sube a Firebase Firestore:

Colección rutas:
- id
- numeroLinea
- nombre
- tipo
- recorrido
- paradaSalida
- paradaFinal
- circulacion
- horarioInicio
- horarioFinal
- fotoTrufi
- fotoMapa
- color
- activa
- shape_points

Colección paradas:
- id
- ruta_id
- nombre
- coordenadas
- orden
- tipo

Uso modo prueba:
    python scripts/upload_cleaned_gtfs_to_firebase.py --dry-run

Subir a Firebase:
    python scripts/upload_cleaned_gtfs_to_firebase.py \
      --project-id=trufi-track-app \
      --service-account=./serviceAccountKey.json

Cambiar límite:
    python scripts/upload_cleaned_gtfs_to_firebase.py \
      --project-id=trufi-track-app \
      --service-account=./serviceAccountKey.json \
      --limit=20

Subir todas:
    python scripts/upload_cleaned_gtfs_to_firebase.py \
      --project-id=trufi-track-app \
      --service-account=./serviceAccountKey.json \
      --limit=0
"""

from __future__ import annotations

import argparse
import csv
import sys
from collections import defaultdict
from pathlib import Path
from typing import Any, Dict, List, Optional, Tuple


DEFAULT_RAW_DIR = Path("assets/gtfs/raw")
DEFAULT_CLEAN_DIR = Path("assets/gtfs/data")


def read_csv(path: Path) -> List[Dict[str, str]]:
    if not path.exists():
        raise FileNotFoundError(f"No existe el archivo: {path}")

    with path.open("r", encoding="utf-8-sig", newline="") as f:
        return list(csv.DictReader(f))


def write_csv(path: Path, rows: List[Dict[str, Any]], fieldnames: List[str]) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)

    with path.open("w", encoding="utf-8", newline="") as f:
        writer = csv.DictWriter(f, fieldnames=fieldnames)
        writer.writeheader()

        for row in rows:
            clean_row = {field: row.get(field, "") for field in fieldnames}
            writer.writerow(clean_row)


def safe_float(value: str, default: float = 0.0) -> float:
    try:
        return float(value)
    except Exception:
        return default


def safe_int(value: str, default: int = 0) -> int:
    try:
        return int(float(value))
    except Exception:
        return default


def normalize_color(value: str) -> str:
    value = (value or "").strip()
    if not value:
        return "#2196F3"
    if value.startswith("#"):
        return value
    return f"#{value}"


def pick_best_trip_for_route(
    route_id: str,
    trips_by_route: Dict[str, List[Dict[str, str]]],
    stop_times_by_trip: Dict[str, List[Dict[str, str]]],
) -> Optional[Dict[str, str]]:
    """
    Escoge el trip con más paradas para representar la ruta.
    Así evitamos agarrar un recorrido incompleto.
    """
    trips = trips_by_route.get(route_id, [])
    if not trips:
        return None

    return max(
        trips,
        key=lambda trip: len(stop_times_by_trip.get(trip.get("trip_id", ""), [])),
    )


def get_sorted_stop_times_for_trip(
    trip_id: str,
    stop_times_by_trip: Dict[str, List[Dict[str, str]]],
) -> List[Dict[str, str]]:
    stop_times = stop_times_by_trip.get(trip_id, [])
    return sorted(stop_times, key=lambda item: safe_int(item.get("stop_sequence", "0")))


def get_shape_points(
    shape_id: str,
    shapes_by_shape_id: Dict[str, List[Dict[str, str]]],
    shape_step: int = 1,
) -> List[Dict[str, Any]]:
    """
    Devuelve puntos de la polilínea en formato compatible con Firestore.
    shape_step permite reducir puntos si la ruta tiene demasiados.
    """
    if not shape_id:
        return []

    points = sorted(
        shapes_by_shape_id.get(shape_id, []),
        key=lambda item: safe_int(item.get("shape_pt_sequence", "0")),
    )

    if shape_step < 1:
        shape_step = 1

    if shape_step > 1:
        points = points[::shape_step]

    return [
        {
            "lat": safe_float(point.get("shape_pt_lat", "0")),
            "lng": safe_float(point.get("shape_pt_lon", "0")),
            "sequence": safe_int(point.get("shape_pt_sequence", "0")),
        }
        for point in points
    ]


def build_clean_dataset(
    raw_dir: Path,
    limit: int = 10,
    shape_step: int = 1,
) -> Tuple[List[Dict[str, Any]], List[Dict[str, Any]]]:
    routes = read_csv(raw_dir / "routes.txt")
    trips = read_csv(raw_dir / "trips.txt")
    stops = read_csv(raw_dir / "stops.txt")
    stop_times = read_csv(raw_dir / "stop_times.txt")
    shapes = read_csv(raw_dir / "shapes.txt")

    stops_by_id = {stop.get("stop_id", ""): stop for stop in stops}

    trips_by_route: Dict[str, List[Dict[str, str]]] = defaultdict(list)
    for trip in trips:
        trips_by_route[trip.get("route_id", "")].append(trip)

    stop_times_by_trip: Dict[str, List[Dict[str, str]]] = defaultdict(list)
    for stop_time in stop_times:
        stop_times_by_trip[stop_time.get("trip_id", "")].append(stop_time)

    shapes_by_shape_id: Dict[str, List[Dict[str, str]]] = defaultdict(list)
    for shape in shapes:
        shapes_by_shape_id[shape.get("shape_id", "")].append(shape)

    selected_routes = routes if limit == 0 else routes[:limit]

    cleaned_routes: List[Dict[str, Any]] = []
    cleaned_stops: List[Dict[str, Any]] = []

    for route in selected_routes:
        route_id = route.get("route_id", "").strip()
        if not route_id:
            continue

        trip = pick_best_trip_for_route(route_id, trips_by_route, stop_times_by_trip)
        if not trip:
            print(f"ADVERTENCIA: ruta {route_id} sin trips. Se omite.")
            continue

        trip_id = trip.get("trip_id", "")
        sorted_stop_times = get_sorted_stop_times_for_trip(trip_id, stop_times_by_trip)

        if len(sorted_stop_times) < 2:
            print(f"ADVERTENCIA: ruta {route_id} sin suficientes paradas. Se omite.")
            continue

        first_stop_time = sorted_stop_times[0]
        last_stop_time = sorted_stop_times[-1]

        first_stop = stops_by_id.get(first_stop_time.get("stop_id", ""))
        last_stop = stops_by_id.get(last_stop_time.get("stop_id", ""))

        if not first_stop or not last_stop:
            print(f"ADVERTENCIA: ruta {route_id} tiene stop_id no encontrado. Se omite.")
            continue

        route_short_name = route.get("route_short_name", "").strip()
        route_long_name = route.get("route_long_name", "").strip()
        route_desc = route.get("route_desc", "").strip()
        route_color = normalize_color(route.get("route_color", ""))

        shape_points = get_shape_points(
            trip.get("shape_id", ""),
            shapes_by_shape_id,
            shape_step=shape_step,
        )

        parada_salida = first_stop.get("stop_name", "Salida").strip()
        parada_final = last_stop.get("stop_name", "Final").strip()

        cleaned_route = {
            "id": route_id,
            "numeroLinea": route_short_name or route_id,
            "nombre": route_long_name or f"Línea {route_short_name or route_id}",
            "tipo": "normal",
            "recorrido": f"{parada_salida} -> {parada_final}",
            "paradaSalida": parada_salida,
            "paradaFinal": parada_final,
            "circulacion": "Ida y Vuelta",
            "horarioInicio": "06:00",
            "horarioFinal": "22:00",
            "fotoTrufi": "assets/images/trufi_default.png",
            "fotoMapa": "",
            "color": route_color,
            "activa": True,
            "shape_points": shape_points,
        }

        cleaned_routes.append(cleaned_route)

        cleaned_stops.append(
            {
                "id": f"{route_id}_inicio",
                "ruta_id": route_id,
                "nombre": parada_salida,
                "coordenadas": {
                    "lat": safe_float(first_stop.get("stop_lat", "0")),
                    "lng": safe_float(first_stop.get("stop_lon", "0")),
                },
                "orden": 1,
                "tipo": "inicio",
            }
        )

        cleaned_stops.append(
            {
                "id": f"{route_id}_fin",
                "ruta_id": route_id,
                "nombre": parada_final,
                "coordenadas": {
                    "lat": safe_float(last_stop.get("stop_lat", "0")),
                    "lng": safe_float(last_stop.get("stop_lon", "0")),
                },
                "orden": 2,
                "tipo": "fin",
            }
        )

    return cleaned_routes, cleaned_stops


def write_clean_gtfs_files(clean_dir: Path, routes: List[Dict[str, Any]], stops: List[Dict[str, Any]]) -> None:
    """
    Guarda un dataset reducido en assets/gtfs/data:
    - routes.txt
    - stops.txt

    Estos archivos quedan como respaldo limpio. La app debe leer desde Firebase.
    """
    route_rows = [
        {
            "route_id": route["id"],
            "route_short_name": route["numeroLinea"],
            "route_long_name": route["nombre"],
            "route_desc": route["recorrido"],
            "route_color": str(route["color"]).replace("#", ""),
        }
        for route in routes
    ]

    stop_rows = [
        {
            "stop_id": stop["id"],
            "stop_name": stop["nombre"],
            "stop_lat": stop["coordenadas"]["lat"],
            "stop_lon": stop["coordenadas"]["lng"],
            "route_id": stop["ruta_id"],
            "orden": stop["orden"],
            "tipo": stop["tipo"],
        }
        for stop in stops
    ]

    write_csv(
        clean_dir / "routes.txt",
        route_rows,
        ["route_id", "route_short_name", "route_long_name", "route_desc", "route_color"],
    )

    write_csv(
        clean_dir / "stops.txt",
        stop_rows,
        ["stop_id", "stop_name", "stop_lat", "stop_lon", "route_id", "orden", "tipo"],
    )


def init_firestore(project_id: str, service_account_path: Path):
    try:
        import firebase_admin
        from firebase_admin import credentials, firestore
    except ImportError as exc:
        raise ImportError(
            "Falta instalar firebase-admin. Ejecuta: pip install firebase-admin"
        ) from exc

    if not service_account_path.exists():
        raise FileNotFoundError(f"No existe la cuenta de servicio: {service_account_path}")

    cred = credentials.Certificate(str(service_account_path))

    if not firebase_admin._apps:
        firebase_admin.initialize_app(cred, {"projectId": project_id})

    return firestore.client()


def to_firestore_stop(stop: Dict[str, Any]):
    from firebase_admin import firestore

    data = dict(stop)
    coords = data["coordenadas"]
    data["coordenadas"] = firestore.GeoPoint(coords["lat"], coords["lng"])
    return data


def upload_to_firestore(
    project_id: str,
    service_account_path: Path,
    routes: List[Dict[str, Any]],
    stops: List[Dict[str, Any]],
    clear_before_upload: bool = False,
) -> None:
    db = init_firestore(project_id, service_account_path)

    if clear_before_upload:
        print("Eliminando documentos existentes de rutas y paradas...")
        delete_collection(db.collection("paradas"))
        delete_collection(db.collection("rutas"))

    batch = db.batch()
    operations = 0

    for route in routes:
        doc_ref = db.collection("rutas").document(route["id"])
        batch.set(doc_ref, route)
        operations += 1

        if operations >= 450:
            batch.commit()
            batch = db.batch()
            operations = 0

    for stop in stops:
        doc_ref = db.collection("paradas").document(stop["id"])
        batch.set(doc_ref, to_firestore_stop(stop))
        operations += 1

        if operations >= 450:
            batch.commit()
            batch = db.batch()
            operations = 0

    if operations > 0:
        batch.commit()


def delete_collection(collection_ref, batch_size: int = 200) -> None:
    docs = list(collection_ref.limit(batch_size).stream())

    while docs:
        batch = collection_ref._client.batch()

        for doc in docs:
            batch.delete(doc.reference)

        batch.commit()
        docs = list(collection_ref.limit(batch_size).stream())


def print_summary(routes: List[Dict[str, Any]], stops: List[Dict[str, Any]]) -> None:
    print("")
    print("RESUMEN")
    print("=======")
    print(f"Rutas limpias: {len(routes)}")
    print(f"Paradas limpias: {len(stops)}")
    print("")

    for route in routes[:10]:
        print(
            f"- {route['id']} | {route['nombre']} | "
            f"{route['paradaSalida']} -> {route['paradaFinal']} | "
            f"shape_points: {len(route['shape_points'])}"
        )

    if len(routes) > 10:
        print(f"... y {len(routes) - 10} rutas más")

    print("")


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Limpia GTFS y sube rutas/paradas a Firebase Firestore."
    )

    parser.add_argument(
        "--project-id",
        default="trufi-track-app",
        help="ID del proyecto Firebase. Por defecto: trufi-track-app",
    )

    parser.add_argument(
        "--service-account",
        default="./serviceAccountKey.json",
        help="Ruta al JSON de cuenta de servicio.",
    )

    parser.add_argument(
        "--raw-dir",
        default=str(DEFAULT_RAW_DIR),
        help="Carpeta con GTFS original completo. Por defecto: assets/gtfs/raw",
    )

    parser.add_argument(
        "--clean-dir",
        default=str(DEFAULT_CLEAN_DIR),
        help="Carpeta donde se guardará GTFS reducido. Por defecto: assets/gtfs/data",
    )

    parser.add_argument(
        "--limit",
        type=int,
        default=5,
        help="Cantidad de rutas a procesar. Usa 0 para todas. Por defecto: 10",
    )

    parser.add_argument(
        "--shape-step",
        type=int,
        default=1,
        help="Reduce puntos del shape. 1 = todos, 2 = uno cada dos, etc.",
    )

    parser.add_argument(
        "--dry-run",
        action="store_true",
        help="Solo procesa y muestra resumen. No sube a Firebase.",
    )

    parser.add_argument(
        "--clear",
        action="store_true",
        help="Elimina primero las colecciones rutas y paradas antes de subir.",
    )

    parser.add_argument(
        "--no-write-clean-files",
        action="store_true",
        help="No genera assets/gtfs/data/routes.txt ni stops.txt reducidos.",
    )

    return parser.parse_args()


def main() -> int:
    args = parse_args()

    raw_dir = Path(args.raw_dir)
    clean_dir = Path(args.clean_dir)
    service_account = Path(args.service_account)

    try:
        routes, stops = build_clean_dataset(
            raw_dir=raw_dir,
            limit=args.limit,
            shape_step=args.shape_step,
        )

        if not args.no_write_clean_files:
            write_clean_gtfs_files(clean_dir, routes, stops)
            print(f"Dataset reducido guardado en: {clean_dir}")

        print_summary(routes, stops)

        if args.dry_run:
            print("Modo prueba activado: no se subió nada a Firebase.")
            return 0

        upload_to_firestore(
            project_id=args.project_id,
            service_account_path=service_account,
            routes=routes,
            stops=stops,
            clear_before_upload=args.clear,
        )

        print("Carga completada correctamente en Firebase Firestore.")
        return 0

    except Exception as exc:
        print(f"ERROR: {exc}", file=sys.stderr)
        return 1


if __name__ == "__main__":
    raise SystemExit(main())
