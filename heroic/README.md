# Heroic cast

![Dylan J, Iggy, Braeden and Dylan M](../previews/portraits/Heroic-heads.jpg)

Cast Atelier’s Heroic set uses direction C. In order, `actor0.glb` through `actor3.glb` are Dylan J, Iggy, Braeden and Dylan M. The game loads these from [game/models](../game/models). The four rookie meshes occupy slots 4–7.

## Rebuild in Blender

Run this from the repository root with Blender 4.5. Save any manual changes to the previous output first. The export writes `Cast.blend` and four new GLBs to `heroic/variants/C/`. It leaves the game files alone.

```sh
CAST_DIRECTION=C blender --background --factory-startup --python-exit-code 1 -P heroic/blender/actors.py
```

The [neutral head mesh](blender/neutral/NOTICE.md), garment prints and face maps are included. To pose the exported cast in an editable studio scene, run

```sh
blender -b heroic/variants/C/Cast.blend --python-exit-code 1 -P heroic/blender/studio.py -- heroic/blender/studio_pose.json heroic/variants/C/Studio.blend
```

## Test a new export

After reviewing the new meshes, copy them into the game and let Godot 4.5.1 extract their embedded textures. Keep the existing import metadata so resource IDs stay stable.

```sh
cp heroic/variants/C/actor[0-3].glb game/models/
godot --headless --path game --import
for suite in anatomy avatar maps motion fabric twister
do
  godot --headless --path game --fixed-fps 60 --script "../tools/${suite}_test.gd" || exit 1
done
```

To render the lineup and individual portraits using the game shaders, run

```sh
godot --path game --resolution 1920x1080 --fixed-fps 60 --audio-driver Dummy --script ../tools/cast_review.gd -- Heroic
```
