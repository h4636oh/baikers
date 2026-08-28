from typing import Any

import httpx

from app.config import settings


async def calculate_route(waypoints: list[tuple[float, float]]) -> dict[str, Any]:
    """Calculate route via OSRM. Waypoints are (lng, lat) pairs."""
    if len(waypoints) < 2:
        raise ValueError("At least two waypoints required")

    coords = ";".join(f"{lng},{lat}" for lng, lat in waypoints)
    url = f"{settings.osrm_url}/route/v1/driving/{coords}"
    params = {"steps": "true", "geometries": "polyline6", "overview": "full"}

    async with httpx.AsyncClient(timeout=30.0) as client:
        try:
            response = await client.get(url, params=params)
            response.raise_for_status()
            data = response.json()
        except httpx.HTTPError:
            # Fallback mock route for dev when OSRM is unavailable
            return _mock_route(waypoints)

    if data.get("code") != "Ok" or not data.get("routes"):
        return _mock_route(waypoints)

    route = data["routes"][0]
    maneuvers: list[dict[str, Any]] = []
    for leg in route.get("legs", []):
        for step in leg.get("steps", []):
            maneuver = step.get("maneuver", {})
            location = maneuver.get("location", [0.0, 0.0])
            maneuvers.append(
                {
                    "lng": location[0],
                    "lat": location[1],
                    "instruction": _format_instruction(step),
                    "distance": step.get("distance", 0),
                    "type": maneuver.get("type", "turn"),
                    "modifier": maneuver.get("modifier"),
                }
            )

    bbox = _compute_bbox(waypoints)
    return {
        "polyline": route.get("geometry", ""),
        "maneuvers": maneuvers,
        "bounding_box": bbox,
        "distance": route.get("distance", 0),
        "duration": route.get("duration", 0),
    }


def _format_instruction(step: dict[str, Any]) -> str:
    name = step.get("name") or "the road"
    maneuver = step.get("maneuver", {})
    mtype = maneuver.get("type", "")
    modifier = maneuver.get("modifier", "")
    if mtype == "arrive":
        return "You have arrived at your destination"
    if modifier and mtype:
        return f"Turn {modifier} onto {name}"
    return f"Continue on {name}"


def _compute_bbox(waypoints: list[tuple[float, float]]) -> dict[str, float]:
    lngs = [p[0] for p in waypoints]
    lats = [p[1] for p in waypoints]
    buffer = 0.02
    return {
        "min_lng": min(lngs) - buffer,
        "min_lat": min(lats) - buffer,
        "max_lng": max(lngs) + buffer,
        "max_lat": max(lats) + buffer,
    }


def _mock_route(waypoints: list[tuple[float, float]]) -> dict[str, Any]:
    maneuvers = []
    for i, (lng, lat) in enumerate(waypoints):
        instruction = "You have arrived" if i == len(waypoints) - 1 else f"Continue to waypoint {i + 1}"
        maneuvers.append(
            {
                "lng": lng,
                "lat": lat,
                "instruction": instruction,
                "distance": 500 if i < len(waypoints) - 1 else 0,
                "type": "turn",
                "modifier": "straight",
            }
        )
    return {
        "polyline": "",
        "maneuvers": maneuvers,
        "bounding_box": _compute_bbox(waypoints),
        "distance": 1000 * (len(waypoints) - 1),
        "duration": 120 * (len(waypoints) - 1),
    }
