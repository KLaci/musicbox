# The case

![Exploded view of the case with all components](../docs/images/exploded-front.png)

| File | |
| --- | --- |
| `stl/tub.stl`, `stl/chassis.stl`, `stl/lid.stl` | One file per part, ready to print. Each fits a 180 mm bed. |
| `stl/all-parts.stl` | All three parts on one plate, needs a 256 mm bed. |
| `musicbox-case.scad` | The source. Change it if your parts have other sizes. |

Outer size: 167 x 78 x 99 mm. A card stands in the slot with about 36 mm showing.

**Known problem:** there is quite a large gap where the lid meets the tub. The lid is held by two tabs on the left and three screws, see `lid()` and `box_tab()` in the source. Improvements are welcome.

## Changing the size

1. Install [OpenSCAD](https://openscad.org) and open `musicbox-case.scad`.
2. Open the Customizer panel (Window menu). "Parts to fit" lists every size, "Decoration" has the name and the music note.
3. Set `part` to `ghosts` to see simple blocks in the size of your components, or to `assembly` to see the closed box.
4. Set `part` to `check`. It shows where a component and the case overlap. **An empty picture means everything fits.**
5. Set `part` to `tub`, `chassis` and `lid`, one after the other. For each one render (F6) and export (F7).

Or on the command line:

```sh
openscad -D 'kid_name="Emma"' -D 'part="tub"' -o tub.stl musicbox-case.scad
```

Small changes of a few millimeters usually work by changing the numbers. A very different speaker or power bank needs changes in the model itself, because the openings are placed for these parts.
