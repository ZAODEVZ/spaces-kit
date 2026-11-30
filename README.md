# Spaces Kit

Play music into an X Space with clean sound, for free. Your mic and your PC music go out as one feed, you hear yourself like on radio, and the music drops when you talk.

Windows only. Made by IMan Afrikah for the ZAO and Community of Communities.

## What you need
- Windows 10 or 11.
- **Voicemeeter Standard**, free from VB-Audio: https://vb-audio.com/Voicemeeter/. Install it, then restart the PC.
- Any mic and any headphones.

## First time
1. Download this folder.
2. Double-click **Setup.bat**.
3. Type the number of your mic, then the number of your headphones.

## Every Space
1. Double-click **Start Space.bat**. A small panel stays on top:
   - **MIC ON / MIC OFF**: one click mutes you.
   - **DUCKING ON / OFF**: when on, the music drops while you talk.
   - **Slider**: how loud the music stays while you talk.
   - **Mic level**: green is good, red is too loud.
2. Open the Space in Chrome or Edge. If it asks for a mic, pick **Voicemeeter Out B1**.
3. Play music from any app (Audius, YouTube, a player). The Space hears it.

## If something is off
- **The Space hears nothing:** in the Space, set the mic to "Voicemeeter Out B1".
- **You hear nothing:** run Setup.bat again and pick your headphones.
- **You changed your mic:** run `Setup.bat -Again`.
- **Too loud or clipping:** move back from the mic a little, or lower your mic gain.

## Files
- `Setup.bat` / `setup.ps1`: picks your devices and sets the routing.
- `Start Space.bat` / `panel.ps1`: the on-top panel.
- `kit-config.ps1`: shared helpers. Your choices are saved in `kit.json`.
