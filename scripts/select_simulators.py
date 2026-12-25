#!/usr/bin/env python3
"""Choose iPhone simulators for the CI test matrix and print GITHUB_OUTPUT lines."""

from __future__ import annotations

import argparse
import json
import re
import subprocess
import sys
from typing import Any


def simctl(*arguments: str, check: bool = True) -> subprocess.CompletedProcess[str]:
    return subprocess.run(
        ["xcrun", "simctl", *arguments],
        check=check,
        text=True,
        capture_output=True,
    )


def simctl_json(*arguments: str) -> Any:
    result = simctl(*arguments)
    text = result.stdout.strip()
    try:
        return json.loads(text)
    except json.JSONDecodeError:
        # simctl can write a diagnostic line before the JSON document.
        starts = [index for index in (text.find("{"), text.find("[")) if index >= 0]
        if not starts:
            raise
        return json.loads(text[min(starts) :])


def unwrap(payload: Any, key: str) -> list[dict[str, Any]]:
    if isinstance(payload, list):
        return payload
    if isinstance(payload, dict):
        value = payload.get(key, [])
        if isinstance(value, list):
            return value
    return []


def version_key(version: str) -> tuple[int, ...]:
    return tuple(int(part) for part in re.findall(r"\d+", version)) or (0,)


def candidates(role: str, device_types: list[dict[str, Any]]) -> list[str]:
    names = [str(item.get("name", "")) for item in device_types]

    if role == "reference":
        preferred = [
            "iPhone 17 Pro Max",  # 1320x2868 at 3x, the new reference canvas.
            "iPhone 15 Pro Max",  # 1290x2796 at 3x, the supplied reference canvas.
            "iPhone 16 Plus",
            "iPhone 16 Pro Max",
        ]
    elif role == "small":
        preferred = [
            "iPhone SE (3rd generation)",
            "iPhone 16e",
            "iPhone 17e",
            "iPhone 13 mini",
            "iPhone 12 mini",
            "iPhone 17",
            "iPhone 16",
        ]
    else:
        preferred = [
            name
            for name in names
            if "iPhone" in name and "Pro Max" in name
        ]
        preferred.sort(key=version_key, reverse=True)
        preferred.extend(["iPhone 16 Plus", "iPhone 15 Pro Max"])

    return [name for name in preferred if name in names]


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--roles", default="reference,small,large")
    args = parser.parse_args()
    roles = [item.strip() for item in args.roles.split(",") if item.strip()]

    runtimes = unwrap(simctl_json("list", "runtimes", "-j"), "runtimes")
    available = [
        runtime
        for runtime in runtimes
        if runtime.get("isAvailable")
        and (runtime.get("platform") == "iOS" or ".iOS-" in str(runtime.get("identifier")))
    ]
    if not available:
        print("No available iOS Simulator runtime", file=sys.stderr)
        return 1
    print(
        "Available iOS runtimes: "
        + ", ".join(
            f"{item.get('name', item.get('identifier', '?'))} ({item.get('identifier', '?')})"
            for item in available
        ),
        file=sys.stderr,
    )

    # Xcode 27 ships two runtimes with the same marketing version. The
    # identifier ending in "-iPhone19-4" is the iPhone Duo-only runtime and
    # rejects every regular iPhone with "Incompatible device". Pick the
    # generic runtime, which supports the 17 Pro Max reference simulator.
    generic = [
        runtime
        for runtime in available
        if "-iPhone" not in str(runtime.get("identifier", ""))
    ]
    if not generic:
        print("No generic (non-iPhone-Duo) iOS Simulator runtime", file=sys.stderr)
        return 1
    runtime = max(generic, key=lambda item: version_key(str(item.get("version", item.get("name", "")))))
    runtime_id = str(runtime["identifier"])
    print(f"Using runtime {runtime.get('name', runtime_id)}", file=sys.stderr)

    device_types = unwrap(simctl_json("list", "devicetypes", "-j"), "devicetypes")
    type_by_name = {str(item.get("name", "")): str(item.get("identifier", "")) for item in device_types}

    def existing_devices(role: str) -> list[dict[str, Any]]:
        payload = simctl_json("list", "devices", "available", "-j")
        devices = payload.get("devices", {}) if isinstance(payload, dict) else {}
        return [
            device
            for device in devices.get(runtime_id, [])
            if device.get("isAvailable") and str(device.get("name", "")).startswith("iPhone")
        ]

    chosen: dict[str, str] = {}

    def create(name: str, device_type_name: str) -> str | None:
        type_id = type_by_name.get(device_type_name)
        if not type_id:
            return None
        try:
            result = simctl("create", name, type_id, runtime_id)
        except subprocess.CalledProcessError as error:
            print(f"Could not create {device_type_name}: {error.stderr.strip()}", file=sys.stderr)
            return None
        return result.stdout.strip()

    for role in roles:
        current = existing_devices(role)
        selected: str | None = None

        for device_name in candidates(role, device_types):
            matching_existing = next(
                (device for device in current if device.get("name") == device_name),
                None,
            )
            if matching_existing:
                selected = str(matching_existing["udid"])
                break

            selected = create(f"Phone CI {role}", device_name)
            if selected:
                break

        if selected is None:
            fallback = current[0] if current else None
            if fallback:
                selected = str(fallback["udid"])
            else:
                any_iphone = next((name for name in type_by_name if name.startswith("iPhone")), None)
                if any_iphone:
                    selected = create("Phone CI reference", any_iphone)

        if selected is None:
            print(f"Unable to choose an iPhone simulator for {role}", file=sys.stderr)
            return 1

        chosen[role] = selected
        if role == "reference":
            reference_type = type_by_name.get("iPhone 17 Pro Max")
            selected_device = next(
                (
                    device
                    for devices in simctl_json("list", "devices", "-j").get("devices", {}).values()
                    for device in devices
                    if device.get("udid") == selected
                ),
                None,
            )
            if (selected_device or {}).get("deviceTypeIdentifier") != reference_type:
                print(
                    "Reference simulator is not the iPhone 17 Pro Max device type: "
                    f"{selected_device!r}",
                    file=sys.stderr,
                )
                return 1
        print(f"{role}={selected}")
        print(f"Selected {role}: {selected}", file=sys.stderr)

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
