# PocketAR Foundation sample project

This project demonstrates `PocketAR Foundation`, a small reusable Godot AR backend add-on built around PocketAR. The add-on provides shared backend types and mobile/desktop backend implementations. The `demo/` folder contains sample scenes, UI, controls, and a platform bootstrap; those files are examples, not part of the add-on.

## Open and run

1. Open this folder in Godot 4.7.
2. Wait for the editor to scan/import the project.
3. Run the project. The bootstrap selects the mobile AR scene on Android/iOS and the room simulator on other platforms.

For a mobile export, enable PocketAR in **Project > Project Settings > Plugins** and configure the target project's Android/iOS export settings. Test on a supported physical device.

## Add Foundation to another project

Copy `addons/pocketar_foundation/` into the other project's `res://addons/` directory. The mobile backend depends on PocketAR at `res://addons/pocketar/`; install that separately and enable its editor plug-in for mobile exports. Godot will scan the Foundation `class_name` types after opening the project.

The Foundation add-on is runtime code and does not need an editor plug-in toggle. To see usage examples, refer to `demo/scripts/` and `demo/scenes/` in this sample project.

## Add-on contents

- `core/` — backend contract, plane and hit data, and optional placement helper.
- `backends/mobile/` — adapter around PocketAR's ARView.
- `backends/desktop/` — physics-based desktop simulation backend for testing the same contract.

The demo's shared gameplay logic is in `demo/scripts/shared/game_controller.gd`; both platform controllers pass screen positions to it. Set the `object_to_place` property on the `GameController` node in each demo scene to use a custom `Node3D` scene. The desktop sample detects known room colliders. It does not analyze a camera image. PocketAR's license and notices are in `addons/pocketar/`; preserve them if bundling PocketAR. The Foundation code's license was not specified in the supplied project, so add one before redistributing it publicly.

![Project screenshot](ARPoster.png)
