# WFASH motion

## Direction

Keep motion soft and brief. It should explain navigation, selection or
feedback while preserving the premium glass interface. The mascot remains on
splash, login, registration and profile. Catalog motion uses product photos.

## Implementation

Shared helpers live in `lib/core/motion/wfash_motion.dart`.

| Technique | WFASH use |
|---|---|
| Stagger | Greeting and the first four product cards enter in a capped sequence. |
| Easing | Ease-out for entrances and ease-in for outgoing content. |
| Spring | Style cards respond gently to press and release. |
| Fade and slide | Tab changes and shopping routes enter and exit softly. |
| Scale | Selected collection content crossfades with a small scale change. |
| Shared element | Product photos move from catalog cards into product detail using Flutter Hero. |
| Morph | Selected style cards animate their corners and border. |
| Layout | Filter chips expand and collapse with AnimatedSize. |
| Exit | Shopping routes reverse their transition when closing. |
| Rolling numbers | Cart badge and result count slide to the actual updated value. |
| Skeleton | A quiet placeholder appears while a local image decodes. Image errors show a fallback. |
| Parallax | The collection banner photo shifts slightly with scrolling. |
| Micro-interaction | Style cards retain native tap feedback alongside the spring. |
| Reduce Motion | Custom transitions, parallax and shared images are disabled or immediate when the platform disables animations. |

The standard durations are 160 ms for quick feedback, 280 ms for normal
transitions and 420 ms for entrances. The capped stagger lasts 620 ms.
The existing splash plays once and can be skipped.

Use actual state for counts. Local images normally decode quickly, so the
skeleton may only be visible briefly. Add loading motion to remote data
only when a real asynchronous state exists. Avoid permanent decorative loops.

## Verification

Run `flutter analyze` and `flutter test` from `mobile`. Check navigation,
product detail, selection and the system Reduce Motion setting when reviewing
changes on a device.
