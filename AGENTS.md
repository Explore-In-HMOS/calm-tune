# CalmTune

Smart watch Pomodoro timer with ambience audio. The user picks one of seven ambiences (lofi, rain, coffee shop, fireplace, ocean waves, forest birds, white noise), each with two bundled MP3 tracks, and a 25-minute focus countdown starts with playback controls (previous, play/pause, next). At the end the app opens a 5-minute break page. Audio runs through `AVPlayer` with an `AVSession` and a background audio task. Part of the [Explore-In-HMOS sample catalog](https://github.com/Explore-In-HMOS/hmos-index).

## Project

| | |
|---|---|
| Platform | Smart wearable (HarmonyOS watch), `deviceTypes: ["wearable"]` |
| Language | ArkTS with ArkUI, Stage model, `Navigation` with a `navDestination` builder (`Home`, `AmbiencePage`, `MusicPage`, `BreakPage`) |
| SDK | HarmonyOS 5.1.0(18), compatible (`build-profile.json5`, no `targetSdkVersion`) |
| Kits | Media Kit (`AVPlayer`), AVSession Kit, Background Tasks Kit, Audio Kit, Image Kit and ArkGraphics 2D (`effectKit` blur), Localization Kit (`resourceManager`), Ability Kit, Basic Services Kit, ArkUI (`TextTimer`, `Progress`, `ArcButton`), Core File Kit (backup extension), Performance Analysis Kit |
| Permissions | `ohos.permission.KEEP_BACKGROUND_RUNNING` (its `usedScene` names `WearableAbility`; the ability is `EntryAbility`) |
| Third-party packages | None |
| Tested on | Huawei Watch 5 |

## Layout

| Path | Role |
|---|---|
| `entry/src/main/ets/pages/Index.ets` | `Navigation` host with `HomePage` as root; back is blocked on every destination (`onBackPressed` returns true) |
| `entry/src/main/ets/pages/HomePage.ets`, `AmbiencePage.ets` | Start screen; ambience list that puts the matching `DataModel` list into `AppStorage` `songList` |
| `entry/src/main/ets/pages/MusicPage.ets` | 25-minute `TextTimer` countdown (`mm:ss`) with a ring `Progress`, `PlaybackView`, exit button |
| `entry/src/main/ets/pages/BreakPage.ets` | 5-minute break countdown with a scale ring |
| `entry/src/main/ets/utils/MediaController.ets` | Singleton around `AVPlayer`: load from rawfile `fdSrc`, play, pause, seek, next, previous, release; starts and stops the background task |
| `entry/src/main/ets/utils/AVSessionController.ets` | `AVSession` (`audio` type) metadata, playback state and control callbacks; stored in `AppStorage` |
| `entry/src/main/ets/utils/BackgroundUtil.ets` | `startBackgroundRunning` with `BackgroundMode.AUDIO_PLAYBACK` and a `WantAgent` |
| `entry/src/main/ets/utils/MediaTools.ets`, `ImageBlur.ets` | Rawfile descriptor and time helpers; blurred artwork |
| `entry/src/main/ets/viewmodel/DataModel.ets`, `Ambiences.ets` | Track lists per ambience (`SongData`: title, artist, artwork, rawfile `src`); ambience names |
| `entry/src/main/ets/view/PlaybackView.ets`, `PlayPauseButton.ets` | Playback controls |
| `entry/src/main/resources/rawfile/` | 14 MP3 tracks |

## Audio and timer gotchas

- Playback state (`isPlay`, `currentTime`, `totalTime`, `progress`, `progressMax`, `selectIndex`, `songList`) is shared through `AppStorage` and bound with `@StorageLink`.
- `DataModel.COFFEE_SHOP` points to `coffee_shop1.mp3` and `coffee_shop2.mp3`, but the rawfiles are named `cofee_shop1.mp3` and `cofee_shop2.mp3`. Keep `src` values and file names identical.
- `AUDIO_PLAYBACK` continuous tasks need `"backgroundModes": ["audioPlayback"]` on the ability in `module.json5`; `EntryAbility` does not declare it.
- `TextTimer.onTimer` gives elapsed seconds for the `mm:ss` format. `MusicPage` moves on at 1500; `BreakPage` counts down 300 s but also checks for 1500, so it never returns to `AmbiencePage` on its own.
- `MusicPage.aboutToDisappear` releases the player and clears the singleton; a new `MediaController` is created on the next visit.

## Build and run

1. Open the repository root in DevEco Studio 5.1 or later; the first sync runs `ohpm install`.
2. Signing: `signingConfigs` in `build-profile.json5` is empty on purpose. Use File > Project Structure > Signing Configs > Automatically generate signature, or a manual profile with the watch UDID.
3. Build: Build > Build Hap(s), or `hvigorw assembleHap --mode module -p product=default` with the DevEco command line tools.
4. Run on a watch or the emulator; background playback needs a real device. Device setup: [Run on a Smart Wearable](https://github.com/Explore-In-HMOS/hmos-index/blob/main/docs/GETTING_STARTED.md#5-run-on-a-smart-wearable).

## Conventions

- Write "HarmonyOS", never "HarmonyOS NEXT" or "Harmony OS", in code, strings and docs.
- Bundled audio must be redistributable; note its source when adding tracks.
- The first line of `README.md` is the catalog index note; keep it first.
- Never commit signing material (`*.p12`, `*.cer`, `*.p7b`).
- License: MIT, `Copyright (c) <year> Explore-In-HMOS`.
