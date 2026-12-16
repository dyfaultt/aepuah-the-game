# Movement reference notes

The links below open gameplay examples. Times refer to the YouTube player. The observations are visual estimates. The numbers for Dylan J come from our own simulation. The game uses original rigs, strands, shaders and synthesized sounds.

## Rooftop swing

[Fortnite Mission · Travel 25 meters with web shooters, 1:25–1:30](https://www.youtube.com/watch?v=4kMvFwtz5dU&t=85s). I paused the video and stepped forward in small groups of frames through the Daily Bugle sequence. The overhead zipline is a separate dark line in these shots. Follow the thinner pale strand back to the sign.

| Player time | Visible movement | Decision for Dylan J |
|---|---|---|
| 1:25–1:26 | The body drops beside the rooftop sign. The camera still shows the destination building beyond it. One arm reaches and the other hangs low as the legs trail. | Allow a lateral catch at or below roof height from across a street. Keep the current falling speed and give the free arm a balance role. |
| 1:26–1:27 | The sign slips off to the side and the next building expands rapidly in view. The character is still descending. Both arms come toward the strand. | Take up slack without a powered tow. Use the actual load to bring in the second hand on hard catches. |
| 1:27–1:28 | The character passes below the attachment. The line steepens, the horizon rises in view, the torso reclines and the legs swing above hip height. | Let the feet follow through, then lead the arc. Widen the view with speed and keep turning under player control. |
| 1:28–1:30 | The character moves past the roof horizontally, rolls open and separates the knees. The reticle can pick up another surface during flight. | Keep launch direction on release. Blend from the last hip angle into free flight and show the next useful point without waiting for a ground reset. |

The footage makes it possible to compare sequence and silhouette. It does not establish an exact gravity, attachment delay or field of view.

## Ground transition and context

[Fortnite · Spider-Man Web Shooters Gameplay, 18:59–19:04](https://www.youtube.com/watch?v=F-HF2Bqk8T0&t=1139s). Sampled the slope in the storm. This section shows low, forward ground movement with the traversal item selected and a stable central mark. It is useful for the return to a close shoulder view. I excluded the buffering frames from timing comparisons.

[Fortnite Wiki · Web Shooters](https://fortnite.fandom.com/wiki/Spider-Man%27s_Web_Shooters) describes carrying movement across near-ground passes. For the shorter campus buildings, the game estimates clearance below the player and bends an unsafe dive into forward travel. The ground contact and environment still use Godot collision sweeps.

## Our baseline

[0.12 quad capture](previews/traversal/Web-swing.mp4). At 1.33 s the white ring finds the palm. Between 2.0 and 3.33 s the feet stay mostly in a stride and the camera widens rapidly. Near 4.0 s the torso is already close to upright. The original shot uses nearly all its forward motion before the next launch can recharge. We use this same palm in the pose and physics tests.

## Review against the new recordings

* [Quad before and after](previews/dylan/index.html#quad). At 2.6 s in the new run the support is still angled ahead. At 3.16 s the line has steepened, and after release Dylan continues beyond the palm. The original and the revision use the same approach and the campus evolved between recordings.
* [Side view](previews/dylan/Side-view.mp4). The arm is reaching by 0.36 s. The chest comes through under the line at 1.36–1.70 s. At 2.03 s the soles come up together as the knees lead. At 2.36 s the supporting arm has opened again. At 3.36 s he is absorbing ground contact. Compare those shapes with 1:26–1:29 of the Daily Bugle example. Dylan uses a more restrained rotation and keeps his head above his feet.
* [Ten swings from Grand](previews/dylan/Chapman-Grand.mp4). Watch the falling first catch around 1.3 s, the opposing grips at 3–5 s, the tree crossing at 8.9 s and the bank into the last street at 12.5–13.2 s. Each airborne exchange gives only about 0.13 s between release and the next shot. Carrying the legs across that gap helped keep the movement continuous.
* [Street fight](previews/dylan/Rooftop-combo.mp4). The first web leaves at about 1.5 s. Release at 2.73 s leads into a rival tap at 3.06 s. The grounded punch starts near 3.36 s, the rival rises at 3.6 s, and the stomp touches down near 4.76 s. The rising camera leaves space above the health bar.

These clips use scripted player inputs in the game. The side view uses a separate inspection camera. The other clips use the chase camera. Opponents are held passive for repeatable measurements. All are 30 fps recordings with the game simulating at 60 Hz. [This input guide](https://allthings.how/fortnite-how-to-get-spider-man-s-web-shooters-and-their-locations/) also informed the directional chaining review. Only the first public clip provided reliable frame-by-frame swing timing.
