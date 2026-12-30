# Acies

A new media player for the Lock Screen, for iOS 15 and later.

<p>
  <img src="Screenshots/player.png" width="240" alt="Acies on the Lock Screen, with a background that matches the artwork">
  <img src="Screenshots/volume.png" width="240" alt="Changing the volume from the player">
  <img src="Screenshots/transparent.png" width="240" alt="Acies without its background and top bar">
</p>

## Features

- **Colours from the artwork.** The background matches what's playing. Turn it off for a see-through player.
- **Top bar.** Open the playing app, change the volume and choose where the audio plays. With AirPods that support it, you can also change the listening mode. The bar can be hidden.
- **Seeking.** Drag the progress bar, or double tap either side of the artwork to skip 10 seconds.

Acies takes the place of iOS's own player, so notifications stay below it as usual. The full-screen artwork from iOS 16 and later is hidden.

[Dodo](https://github.com/ginsudev/Dodo) has a media player of its own, which is shown instead if you use both.

Settings from version 1 are kept.

## Dependencies

- [Comet](https://github.com/ginsudev/Comet) 2.0.1 or later
- GSCore 2.0.4 or later
- PreferenceLoader

## Building

You'll need [Theos](https://theos.dev), a recent Xcode, the iOS 26.5 SDK in `$THEOS/sdks`, `ldid` and [Shook](https://github.com/ginsudev/Shook), with Comet and GSCore in `$THEOS/lib`.

```bash
make package              # Rootful
make package ROOTLESS=1   # Rootless
```

`./release.sh` builds both for release.

## License

MIT. See [LICENSE](LICENSE).
