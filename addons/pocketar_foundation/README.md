# PocketAR Foundation

Copy this folder to `res://addons/pocketar_foundation/` in a Godot 4.7 project. It contains the reusable backend contract, data types, placement helper, and backend implementations. It is runtime code and does not need an `EditorPlugin` or `plugin.cfg` toggle.

## Dependency

The mobile backend uses PocketAR and expects it at `res://addons/pocketar/`. Install PocketAR separately. Keep it installed when using the complete Foundation folder because Godot scans the mobile backend script even in projects that only run the desktop backend.

For mobile exports, enable PocketAR in **Project > Project Settings > Plugins** and configure your Android/iOS export settings.

## Runtime types

- `ARBackend` — common backend contract and lifecycle signals.
- `PlaneData` — platform-neutral detected-plane data.
- `ARHit` — platform-neutral raycast result and placement pose helper.
- `PlacementManager` — optional helper for placing and clearing meshes.
- `ARPlaneColliderManager` — creates rectangular static collision proxies from backend plane poses and extents.
- `MobileARBackend` — PocketAR adapter for ARCore and ARKit.
- `DesktopARBackend` — physics-ray simulator for desktop tests.

`MobileARBackend` uses `ARPlaneColliderManager` to keep collision proxies aligned with tracked planes. Dynamic objects should use collision layer 2 and mask 1; the proxies are on layer 1. The proxies approximate plane boundaries with rectangles based on reported extents.

The sample project has UI and scene examples under `demo/`. The Foundation source license was not specified in the supplied project; choose one before public redistribution. Preserve PocketAR's separate license and third-party notices when bundling it.
