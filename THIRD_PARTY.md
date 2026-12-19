# Third-party notices

SpacialBridge incorporates [Spatial Relay](https://github.com/shevlfs/spatial-relay/tree/552c73791d8d8ca4e951b3c39a4e2938870f06d5), copyright (c) 2026 shevlfs, MIT. The pinned audio sources in reference/SpatialRelay are adapted at build time by spotify/prepare.sh and spotify/prepare.py. Changes redirect playback to BlackHole, leave spatialization to the downstream renderer, group Chrome processes and expose device queries to the integration. The original license is in reference/SpatialRelay/LICENSE and in the app as SpatialRelay-LICENSE.txt.

[BlackHole](https://github.com/ExistentialAudio/BlackHole) is a separate driver. VLC, Google Chrome and Spotify are separate applications. None are bundled. The [VideoLAN audio output implementation](https://github.com/videolan/vlc/tree/master/modules/audio_output/apple) was consulted as a reference. This independent project is not endorsed by Apple, Spotify, VideoLAN or Existential Audio.
