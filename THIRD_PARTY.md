# Third-party notices

SpacialBridge incorporates [Spatial Relay](https://github.com/shevlfs/spatial-relay/tree/552c73791d8d8ca4e951b3c39a4e2938870f06d5), copyright (c) 2026 shevlfs, under the MIT License. See [the original license](reference/SpatialRelay/LICENSE), also included as SpatialRelay-LICENSE.txt in the app.

The build runs prepare.py on temporary copies of the Swift sources. It adapts process selection, routing, buffering, renderer startup and sample processing for Direct and BlackHole. Changes to the integration are covered by the project [license](LICENSE).

[BlackHole](https://github.com/ExistentialAudio/BlackHole) is a separate driver. VLC, Google Chrome, Firefox and Spotify are separate applications. None are bundled. The [VideoLAN audio output implementation](https://github.com/videolan/vlc/tree/master/modules/audio_output/apple) was consulted as a reference. SpacialBridge is an independent project.
