## 1.4.1-jbo.2

**Bambuddy 1.4.1**

**What this is**

A fix release on top of 1.4.0: 14 new features, 58 fixes and four security updates. 13 community pull requests went in, and 48 people are credited.

Most of the fixes are in the queue and in the AMS. A job no longer starts before its filament is really there: after a smart-plug power-on (#4079), on a P3C before the filament is loaded (#4051), or on a printer without its SD card (#3993). A spool taken out or swapped is no longer left in its slot (#4048, #4005). Spool assignments survive an AMS that the printer stops reporting for a while (#4040). For the H3C, TPU 2.85 mm is now sliced for its TPU hotend (#3987), and setting the nozzle temperature works (#3962). On the H2C, a one-colour print uses the side that has the filament (#4074).

Also new: **copies of a plate** in the Slice dialog, **per-object rotation and placement** before slicing, **one file per plate** for Slice all plates, **stock by colour** on the Inventory page, **Czech**, DYMO and 4 x 6 inch labels, a camera snapshot tool for AI assistants, and a **Print Paused** notification.

New columns are added automatically on both SQLite and PostgreSQL. There are no breaking API changes; a few behaviours change, see **Before you update**.

If you are coming from 1.3.2 or earlier, read the 1.4.0 release notes first; their upgrade callouts apply to you as well.

**Before you update**

- **Timelapses now stay on the printer after archiving (#2842).** Bambuddy used to delete the printer's copy once the archive had it. That is now a setting, and it is off by default. To keep the old behaviour, turn on **Settings > General > Archive Settings > Delete timelapses from the printer after archiving**. Do this on P1-series printers especially, their cards fill up quickly.

- **A pause is no longer a Printer Error notification (#2986).** A pause from the slicer file or from the Pause button used to send **Printer Error**. It now sends the new **Print Paused** event, which is off by default. Turn it on per notification channel if you want these.

- **Queue API: options you leave out now take your Settings defaults (#4086).** `POST /api/v1/queue/` used to fill them with Bambuddy's built-in defaults. A script or the OrcaSlicer plugin now gets timelapse, bed levelling and the calibrations as set under **Settings > Print Queue**. Send an option to override it.

- **Default maintenance tasks can't be renamed through the API (#4052).** Changing the name or description of a built-in task now gets an error, because renaming one lost its tracking. Custom tasks can still be renamed.

- **A printer without an SD card gets no queue jobs (#3993).** A job pinned to it waits with "No SD card", and "Any model" jobs go to another printer.

- **Update the Bambu Studio sidecar image** so the H3C slices TPU 2.85 mm for its TPU hotend (#3987). An older image slices as before.

- **Update the SpoolBuddy daemon** to get the faster tag search (#4044).

---

**How to update**

**Docker**

```bash
docker compose pull
docker compose up -d
```

**Native install - recommended path**

```bash
sudo BRANCH=main /opt/bambuddy/install/update.sh
```

**Native install - manual path**

```bash
sudo systemctl stop bambuddy
cd /opt/bambuddy
sudo -u bambuddy git fetch --prune --tags --force origin
sudo -u bambuddy git checkout main
sudo -u bambuddy git reset --hard origin/main
sudo /opt/bambuddy/venv/bin/pip install -r requirements.lock
cd frontend && sudo npm i
sudo systemctl start bambuddy
```

**Windows install**

Download `bambuddy-1.4.1-windows-x64-setup.exe` from this release page (or the unversioned `bambuddy-windows-x64-setup.exe` alias). Existing Windows installs upgrade in place via the in-app Install Update flow.

---

**New**

- **Copies of a 3MF plate in the Slice dialog** (#3865, requested and contributed by @colopisalvatore in #3881) - a **Copies of the plate** count repeats every object on the plate and slices with auto-arrange. Painting, modifiers and per-object settings come with each copy. When the copies don't fit on the bed, the slice fails and says to try fewer. The API takes it as `copies` (1 to 100).
- **Per-object rotation and placement before slicing** (#3971, requested and contributed by @ttoino in #3978) - **Orientation & placement** in the Slice dialog rotates a single object or moves it by an exact offset in millimetres. It only changes that slice, never the source file.
- **"Slice all plates" can save one file per plate** (#2818, requested by @zevulos, contributed by @Keybored02 in #3542) - the new **One file per plate** option slices each plate on its own and saves it as "Project - plate 2". Empty plates are skipped. If one plate fails, the plates before it are kept. The API has it as `one_file_per_plate`.
- **Stock by colour on the Inventory page** (#3284, requested by @HarryCoff2) - **By colour** on the By Material card lists what is left per material, subtype and colour, for example "PLA Matte, Black: 1.0 kg". It works with Spoolman too.
- **Czech** (#3988, requested by @Losminek, proofread in #3996) - choose **Čeština** in **Settings > General > Language**.
- **A Print Paused notification** (#2986, requested by @apizz) - a pause from the file or the Pause button sends it, with Bambu's text and a camera snapshot. Off by default. See **Before you update**.
- **Keep timelapses on the printer after archiving** (#2842, requested by @endlessben) - see **Before you update**.
- **Spool labels for DYMO LabelWriter** (#4032, requested by @nvdmedianl) - DYMO 11352 (54 x 25 mm) and DYMO 99012 / 99013 (89 x 36 mm).
- **4 x 6 inch thermal labels as a custom sheet page** (#4069, requested by @sibrown911-lgtm) - the custom sheet form offers a **4 x 6 in** page, which prints without scaling.
- **Open a MakerWorld link in Bambuddy** (#3517, requested by @lukeman11) - a link to `/model-sources?url=<MakerWorld link>` opens the model, ready to import or print. On Android, **Share > Bambuddy** from MakerWorld does it in one step (needs HTTPS). On iPhone, an iOS Shortcut can do it; the wiki shows how.
- **SpoolBuddy shows whether it is still searching for a tag** (#4045, requested and contributed by @fk3d-eu in #4049) - the spool icon has a green ring when ready and a blue one while searching. After 4 seconds it turns orange and asks you to turn the spool slowly.
- **A camera snapshot tool for AI assistants** (#3986, requested and contributed by @tdabasinskas in #3994) - the MCP endpoint has `camera_snapshot`, which returns one camera frame. It needs **View Camera** on the API key.
- **Print log API and archive export: queue job, filament colour and who started each print** (#3342, requested by @JmanB52D and @seh-len) - the print log and archive runs now return `queue_item_id`. The archive export has three new columns: Filament Colour, Started By and Queue Item ID.
- **Check which MakerWorld models are already in the library** (#3493, requested and contributed by @iammenasco in #3527) - `POST /api/v1/makerworld/library-status` takes up to 200 model IDs and answers from the library alone, without calling MakerWorld.

**Fixes**

**Queue, printing and printers:**

- A job started by a smart-plug power-on waited as "Needs <filament>" with that filament loaded (#4079, reported by @sauer-m). Bambuddy now waits until the AMS reports its slots.
- A P3C job started before its filament was loaded, and the printer then stopped it (#4051, reported by @sibrown911-lgtm). It now waits until the filament is in.
- The queue kept sending jobs to a printer without its SD card (#3993, reported by @balin77). See **Before you update**.
- A job the printer refused during setup could stay "printing" or be sent again (#3886, reported and contributed by @pegoto in #3942). It now fails at once with the printer's reason.
- Queue API jobs ignored the defaults under **Settings > Print Queue** (#4086). See **Before you update**.
- A printer waiting for plate confirmation was switched back on for its queue (#3345, reported by @LewisSpring). It now stays off until the plate is confirmed.
- Re-queue on a job in History dropped its filament overrides, printer and options (#4018, reported by @balin77). It now copies the whole job.
- Editing a queued job moved its billing to the editor's own cost center (#4026, reported and contributed by @paulleonartcalvo in #4035).
- "Only if the previous print succeeded" hid the other printers' waits, read "Busy" for a failed printer waiting for its plate, and Start woke a failed printer (#3965, #4021, reported by @balin77).
- **Loaded filament first**: a job waiting for a short spool read only "Busy", and an empty plate changer or a busy pinned printer hid what was missing (#3964, #4020, reported by @balin77).
- **Print anyway** could print without a filament nobody was asked about, and kept an unchecked mapping on a printer that reports no trays (#3966, #4022, reported by @balin77).
- A forced colour loaded only on a printer without its SD card read as missing (#4039, reported by @balin77).
- A forced colour turned away a spool of another brand (#4036, reported by @davidc). **Print anyway** then sent no AMS mapping.
- To do list: a staged job's filament entry now follows the printer, a job whose file is in the trash says so, and Escape, double clicks, toasts and the phone sheet work as they should (#3968, reported by @balin77).
- Setting the nozzle temperature did nothing on an H3C (#3962, reported by @Simon-CR).
- The kill switch never stopped a print restarted from the printer's print history (#3957, reported by @Mounting9612).
- After a restart mid-print, Skip Objects showed nothing skipped although the printer still skipped (#3980, reported by @balin77).
- The printer card's More menu could open off the page, so an offline printer could not be edited (#4025, reported by @rbsamoht).
- The timelapse scan opened a connection per folder every 30 s, which hung the X2D's file service (#4008, reported by @sokogen).

**Slicing and previews:**

- An H3C refused TPU 2.85 mm sliced in Bambuddy (#3987, reported by @seh-len). Bambuddy now slices for the printer's hotend rack. Needs the updated Bambu Studio sidecar image.
- H2C: a one-colour slice printed from the left nozzle even when the filament was loaded on the right (#4074, reported by @paperflight).
- A slice shown as "Auto: Left" put a filament on the right nozzle (#4054, reported by @TheUltimateC0der).
- A file prepared for another printer lost its process quality, for example 0.16 mm became 0.20 mm (#4085, reported by @seh-len). The same process is now picked for the selected printer.
- Sliced files always showed a green preview (#4065, reported by @ARGACE). A one-filament plate is now drawn in its colour. An archive without a source file now says it can't be sliced, instead of failing with "empty".
- Opening a 3D preview crashed the page when the browser could not start WebGL (#3998, reported by @macwhiz). It now shows a message.

**AMS, inventory, Spoolman and SpoolBuddy:**

- Spool assignments were deleted when the printer stopped reporting an AMS for a while, as an X2D does after power-on (#4040, reported by @b4rRa).
- Taking the last spool out of the AMS left it showing in its slot (#4048, reported by @paulleonartcalvo).
- Spoolman: swapping a spool straight for an unknown RFID spool kept the old spool in the slot (#4005, reported by @BraynArts).
- A new RFID spool could be recorded as used up (#4041, reported by @madmarc2000, first fixed by @Frosbe in #3782).
- A spool's own preset was not sent again when the printer refused it after a reload (#4037, reported by @cliveflint).
- Configure AMS Slot sent a PETG-CF preset as PETG, so a job for PETG-CF waited forever (#4006, reported by @TheUltimateC0der). Every hyphenated type was affected.
- An RFID spool in an H3C's AMS 3H dryer slot was never added to the inventory (#3992, reported by @SuperDodge).
- The filament card showed GEN for a Bambu Lab spool on the external slot (#4027, reported by @paulleonartcalvo).
- Drying popover: the pointer cursor showed over the whole card, and an assigned dryer slot could not be fixed from it (#3975, contributed by @paulleonartcalvo in #3977).
- SpoolBuddy found tags slowly, and not at all after one reader error (#4044, reported and contributed by @fk3d-eu in #4050). Needs the updated daemon.

**Archives, billing and maintenance:**

- One damaged 3MF stopped the G-code fingerprint fill for every archive after it, at every start (#4083, reported and contributed by @colopisalvatore in #4090).
- An archive whose print file was not found can now be completed by uploading it, with **Attach Print File** (#4024, reported by @vfosterm).
- PostgreSQL: a print with seven or more colours got no Print Log entry (#3972, reported by @nkamenar).
- Filament that cost nothing was charged at the default filament price (#4011, reported by @doncaruana).
- Costs ran over the layer count on archive cards (#3963).
- Default maintenance tasks are now shown in your language, and renaming one through the API no longer loses its tracking (#4052, reported by @1234205a).

**Bambu Cloud presets:**

- Creating a Bambu Cloud preset failed with "HTTP 422" (#4001, reported by @dermitschi).
- Saving an edited cloud preset failed after pasting a preset file (#4001).
- New Preset lost its base preset, or the imported values, when a preset file was imported (#4001).

**Virtual printers:**

- The setup check showed all green while the slicer refused the certificate (#4030, reported by @JohnMacOB). Refused connections are now recorded and shown.
- Proxy mode: a slicer's MQTT stream could break when a read ended one byte into a packet (#4012, reported by @BurntOutHylian).

**Users, settings and interface:**

- SSO autologin: a sign-in can now outlast the tab or home-screen app (#4082, reported by @bjschafer). Turn on **Keep autologin sign-ins** on the provider. Off by default.
- The login password had no show/hide button (#4003, reported by @balin77).
- Password managers filled settings with the Bambuddy login (#3991, reported by @larsony99).
- In Safari, a closed camera view kept the camera stream running until the tab was closed (#4002, reported by @kzaoaai).
- The live view could stay blank when opened while a camera picture was being taken (#4063, reported by @bucketphobia).
- Counts showed in English in Polish, Russian and Ukrainian.
- Japanese and Portuguese translation errors (#4010, contributed by @syunyo in #4016).
- Startup took two seconds longer with the MQTT relay on.

**Security**

- **PapaParse 5.7.2 and es-toolkit 1.54.0** - a crafted CSV could freeze the File Manager's spreadsheet preview. The es-toolkit advisory is in a function Bambuddy does not use.
- **Vite 8.1.7** - affects only the development server; installs are not affected.
- **semver 6.3.2 and 7.8.6** - development tools only; nothing ships with Bambuddy.
- **parse5 8.1.1** - the frontend test environment only; nothing ships with Bambuddy.

**Merged community PRs in this release**

- #3527 by @iammenasco - check which MakerWorld models are in the library.
- #3542 by @Keybored02 - one file per plate for Slice all plates.
- #3881 by @colopisalvatore - copies of a 3MF plate.
- #3942 by @pegoto - a job refused during setup is caught.
- #3977 by @paulleonartcalvo - drying popover cursor and dryer slot.
- #3978 by @ttoino - per-object rotation and placement.
- #3994 by @tdabasinskas - camera snapshot tool for AI assistants.
- #3996 by @Losminek - Czech proofreading.
- #4016 by @syunyo - Japanese translation fixes.
- #4035 by @paulleonartcalvo - editing a job keeps its cost center.
- #4049 by @fk3d-eu - SpoolBuddy shows the tag search.
- #4050 by @fk3d-eu - faster SpoolBuddy tag search.
- #4090 by @colopisalvatore - a damaged 3MF no longer stops the fingerprint fill.

**Thanks**

To everyone who requested, reported, captured logs, or contributed: @1234205a, @apizz, @ARGACE, @b4rRa, @balin77, @bjschafer, @BraynArts, @bucketphobia, @BurntOutHylian, @cliveflint, @colopisalvatore, @davidc, @dermitschi, @doncaruana, @endlessben, @fk3d-eu, @Frosbe, @HarryCoff2, @iammenasco, @JmanB52D, @JohnMacOB, @Keybored02, @kzaoaai, @larsony99, @LewisSpring, @Losminek, @lukeman11, @macwhiz, @madmarc2000, @Mounting9612, @nkamenar, @nvdmedianl, @paperflight, @paulleonartcalvo, @pegoto, @rbsamoht, @sauer-m, @seh-len, @sibrown911-lgtm, @Simon-CR, @sokogen, @SuperDodge, @syunyo, @tdabasinskas, @TheUltimateC0der, @ttoino, @vfosterm, @zevulos.

---
**Sponsors**

Bambuddy is sustainable thanks to people who put their money where their use is. If this release saved you time or kept your farm running, the project runs on recurring contributions - there's no paid tier, no telemetry, no upsell, just sustainable maintenance.

- GitHub Sponsors (recurring, 5 tiers from $5/mo to $300/mo) - https://github.com/sponsors/maziggy
- Ko-fi (one-time or recurring) - https://ko-fi.com/maziggy

## 1.4.1-jbo.1

**Bambuddy 1.4.1**

**What this is**

A fix release on top of 1.4.0: 14 new features, 58 fixes and four security updates. 13 community pull requests went in, and 48 people are credited.

Most of the fixes are in the queue and in the AMS. A job no longer starts before its filament is really there: after a smart-plug power-on (#4079), on a P3C before the filament is loaded (#4051), or on a printer without its SD card (#3993). A spool taken out or swapped is no longer left in its slot (#4048, #4005). Spool assignments survive an AMS that the printer stops reporting for a while (#4040). For the H3C, TPU 2.85 mm is now sliced for its TPU hotend (#3987), and setting the nozzle temperature works (#3962). On the H2C, a one-colour print uses the side that has the filament (#4074).

Also new: **copies of a plate** in the Slice dialog, **per-object rotation and placement** before slicing, **one file per plate** for Slice all plates, **stock by colour** on the Inventory page, **Czech**, DYMO and 4 x 6 inch labels, a camera snapshot tool for AI assistants, and a **Print Paused** notification.

New columns are added automatically on both SQLite and PostgreSQL. There are no breaking API changes; a few behaviours change, see **Before you update**.

If you are coming from 1.3.2 or earlier, read the 1.4.0 release notes first; their upgrade callouts apply to you as well.

**Before you update**

- **Timelapses now stay on the printer after archiving (#2842).** Bambuddy used to delete the printer's copy once the archive had it. That is now a setting, and it is off by default. To keep the old behaviour, turn on **Settings > General > Archive Settings > Delete timelapses from the printer after archiving**. Do this on P1-series printers especially, their cards fill up quickly.

- **A pause is no longer a Printer Error notification (#2986).** A pause from the slicer file or from the Pause button used to send **Printer Error**. It now sends the new **Print Paused** event, which is off by default. Turn it on per notification channel if you want these.

- **Queue API: options you leave out now take your Settings defaults (#4086).** `POST /api/v1/queue/` used to fill them with Bambuddy's built-in defaults. A script or the OrcaSlicer plugin now gets timelapse, bed levelling and the calibrations as set under **Settings > Print Queue**. Send an option to override it.

- **Default maintenance tasks can't be renamed through the API (#4052).** Changing the name or description of a built-in task now gets an error, because renaming one lost its tracking. Custom tasks can still be renamed.

- **A printer without an SD card gets no queue jobs (#3993).** A job pinned to it waits with "No SD card", and "Any model" jobs go to another printer.

- **Update the Bambu Studio sidecar image** so the H3C slices TPU 2.85 mm for its TPU hotend (#3987). An older image slices as before.

- **Update the SpoolBuddy daemon** to get the faster tag search (#4044).

---

**How to update**

**Docker**

```bash
docker compose pull
docker compose up -d
```

**Native install - recommended path**

```bash
sudo BRANCH=main /opt/bambuddy/install/update.sh
```

**Native install - manual path**

```bash
sudo systemctl stop bambuddy
cd /opt/bambuddy
sudo -u bambuddy git fetch --prune --tags --force origin
sudo -u bambuddy git checkout main
sudo -u bambuddy git reset --hard origin/main
sudo /opt/bambuddy/venv/bin/pip install -r requirements.lock
cd frontend && sudo npm i
sudo systemctl start bambuddy
```

**Windows install**

Download `bambuddy-1.4.1-windows-x64-setup.exe` from this release page (or the unversioned `bambuddy-windows-x64-setup.exe` alias). Existing Windows installs upgrade in place via the in-app Install Update flow.

---

**New**

- **Copies of a 3MF plate in the Slice dialog** (#3865, requested and contributed by @colopisalvatore in #3881) - a **Copies of the plate** count repeats every object on the plate and slices with auto-arrange. Painting, modifiers and per-object settings come with each copy. When the copies don't fit on the bed, the slice fails and says to try fewer. The API takes it as `copies` (1 to 100).
- **Per-object rotation and placement before slicing** (#3971, requested and contributed by @ttoino in #3978) - **Orientation & placement** in the Slice dialog rotates a single object or moves it by an exact offset in millimetres. It only changes that slice, never the source file.
- **"Slice all plates" can save one file per plate** (#2818, requested by @zevulos, contributed by @Keybored02 in #3542) - the new **One file per plate** option slices each plate on its own and saves it as "Project - plate 2". Empty plates are skipped. If one plate fails, the plates before it are kept. The API has it as `one_file_per_plate`.
- **Stock by colour on the Inventory page** (#3284, requested by @HarryCoff2) - **By colour** on the By Material card lists what is left per material, subtype and colour, for example "PLA Matte, Black: 1.0 kg". It works with Spoolman too.
- **Czech** (#3988, requested by @Losminek, proofread in #3996) - choose **Čeština** in **Settings > General > Language**.
- **A Print Paused notification** (#2986, requested by @apizz) - a pause from the file or the Pause button sends it, with Bambu's text and a camera snapshot. Off by default. See **Before you update**.
- **Keep timelapses on the printer after archiving** (#2842, requested by @endlessben) - see **Before you update**.
- **Spool labels for DYMO LabelWriter** (#4032, requested by @nvdmedianl) - DYMO 11352 (54 x 25 mm) and DYMO 99012 / 99013 (89 x 36 mm).
- **4 x 6 inch thermal labels as a custom sheet page** (#4069, requested by @sibrown911-lgtm) - the custom sheet form offers a **4 x 6 in** page, which prints without scaling.
- **Open a MakerWorld link in Bambuddy** (#3517, requested by @lukeman11) - a link to `/model-sources?url=<MakerWorld link>` opens the model, ready to import or print. On Android, **Share > Bambuddy** from MakerWorld does it in one step (needs HTTPS). On iPhone, an iOS Shortcut can do it; the wiki shows how.
- **SpoolBuddy shows whether it is still searching for a tag** (#4045, requested and contributed by @fk3d-eu in #4049) - the spool icon has a green ring when ready and a blue one while searching. After 4 seconds it turns orange and asks you to turn the spool slowly.
- **A camera snapshot tool for AI assistants** (#3986, requested and contributed by @tdabasinskas in #3994) - the MCP endpoint has `camera_snapshot`, which returns one camera frame. It needs **View Camera** on the API key.
- **Print log API and archive export: queue job, filament colour and who started each print** (#3342, requested by @JmanB52D and @seh-len) - the print log and archive runs now return `queue_item_id`. The archive export has three new columns: Filament Colour, Started By and Queue Item ID.
- **Check which MakerWorld models are already in the library** (#3493, requested and contributed by @iammenasco in #3527) - `POST /api/v1/makerworld/library-status` takes up to 200 model IDs and answers from the library alone, without calling MakerWorld.

**Fixes**

**Queue, printing and printers:**

- A job started by a smart-plug power-on waited as "Needs <filament>" with that filament loaded (#4079, reported by @sauer-m). Bambuddy now waits until the AMS reports its slots.
- A P3C job started before its filament was loaded, and the printer then stopped it (#4051, reported by @sibrown911-lgtm). It now waits until the filament is in.
- The queue kept sending jobs to a printer without its SD card (#3993, reported by @balin77). See **Before you update**.
- A job the printer refused during setup could stay "printing" or be sent again (#3886, reported and contributed by @pegoto in #3942). It now fails at once with the printer's reason.
- Queue API jobs ignored the defaults under **Settings > Print Queue** (#4086). See **Before you update**.
- A printer waiting for plate confirmation was switched back on for its queue (#3345, reported by @LewisSpring). It now stays off until the plate is confirmed.
- Re-queue on a job in History dropped its filament overrides, printer and options (#4018, reported by @balin77). It now copies the whole job.
- Editing a queued job moved its billing to the editor's own cost center (#4026, reported and contributed by @paulleonartcalvo in #4035).
- "Only if the previous print succeeded" hid the other printers' waits, read "Busy" for a failed printer waiting for its plate, and Start woke a failed printer (#3965, #4021, reported by @balin77).
- **Loaded filament first**: a job waiting for a short spool read only "Busy", and an empty plate changer or a busy pinned printer hid what was missing (#3964, #4020, reported by @balin77).
- **Print anyway** could print without a filament nobody was asked about, and kept an unchecked mapping on a printer that reports no trays (#3966, #4022, reported by @balin77).
- A forced colour loaded only on a printer without its SD card read as missing (#4039, reported by @balin77).
- A forced colour turned away a spool of another brand (#4036, reported by @davidc). **Print anyway** then sent no AMS mapping.
- To do list: a staged job's filament entry now follows the printer, a job whose file is in the trash says so, and Escape, double clicks, toasts and the phone sheet work as they should (#3968, reported by @balin77).
- Setting the nozzle temperature did nothing on an H3C (#3962, reported by @Simon-CR).
- The kill switch never stopped a print restarted from the printer's print history (#3957, reported by @Mounting9612).
- After a restart mid-print, Skip Objects showed nothing skipped although the printer still skipped (#3980, reported by @balin77).
- The printer card's More menu could open off the page, so an offline printer could not be edited (#4025, reported by @rbsamoht).
- The timelapse scan opened a connection per folder every 30 s, which hung the X2D's file service (#4008, reported by @sokogen).

**Slicing and previews:**

- An H3C refused TPU 2.85 mm sliced in Bambuddy (#3987, reported by @seh-len). Bambuddy now slices for the printer's hotend rack. Needs the updated Bambu Studio sidecar image.
- H2C: a one-colour slice printed from the left nozzle even when the filament was loaded on the right (#4074, reported by @paperflight).
- A slice shown as "Auto: Left" put a filament on the right nozzle (#4054, reported by @TheUltimateC0der).
- A file prepared for another printer lost its process quality, for example 0.16 mm became 0.20 mm (#4085, reported by @seh-len). The same process is now picked for the selected printer.
- Sliced files always showed a green preview (#4065, reported by @ARGACE). A one-filament plate is now drawn in its colour. An archive without a source file now says it can't be sliced, instead of failing with "empty".
- Opening a 3D preview crashed the page when the browser could not start WebGL (#3998, reported by @macwhiz). It now shows a message.

**AMS, inventory, Spoolman and SpoolBuddy:**

- Spool assignments were deleted when the printer stopped reporting an AMS for a while, as an X2D does after power-on (#4040, reported by @b4rRa).
- Taking the last spool out of the AMS left it showing in its slot (#4048, reported by @paulleonartcalvo).
- Spoolman: swapping a spool straight for an unknown RFID spool kept the old spool in the slot (#4005, reported by @BraynArts).
- A new RFID spool could be recorded as used up (#4041, reported by @madmarc2000, first fixed by @Frosbe in #3782).
- A spool's own preset was not sent again when the printer refused it after a reload (#4037, reported by @cliveflint).
- Configure AMS Slot sent a PETG-CF preset as PETG, so a job for PETG-CF waited forever (#4006, reported by @TheUltimateC0der). Every hyphenated type was affected.
- An RFID spool in an H3C's AMS 3H dryer slot was never added to the inventory (#3992, reported by @SuperDodge).
- The filament card showed GEN for a Bambu Lab spool on the external slot (#4027, reported by @paulleonartcalvo).
- Drying popover: the pointer cursor showed over the whole card, and an assigned dryer slot could not be fixed from it (#3975, contributed by @paulleonartcalvo in #3977).
- SpoolBuddy found tags slowly, and not at all after one reader error (#4044, reported and contributed by @fk3d-eu in #4050). Needs the updated daemon.

**Archives, billing and maintenance:**

- One damaged 3MF stopped the G-code fingerprint fill for every archive after it, at every start (#4083, reported and contributed by @colopisalvatore in #4090).
- An archive whose print file was not found can now be completed by uploading it, with **Attach Print File** (#4024, reported by @vfosterm).
- PostgreSQL: a print with seven or more colours got no Print Log entry (#3972, reported by @nkamenar).
- Filament that cost nothing was charged at the default filament price (#4011, reported by @doncaruana).
- Costs ran over the layer count on archive cards (#3963).
- Default maintenance tasks are now shown in your language, and renaming one through the API no longer loses its tracking (#4052, reported by @1234205a).

**Bambu Cloud presets:**

- Creating a Bambu Cloud preset failed with "HTTP 422" (#4001, reported by @dermitschi).
- Saving an edited cloud preset failed after pasting a preset file (#4001).
- New Preset lost its base preset, or the imported values, when a preset file was imported (#4001).

**Virtual printers:**

- The setup check showed all green while the slicer refused the certificate (#4030, reported by @JohnMacOB). Refused connections are now recorded and shown.
- Proxy mode: a slicer's MQTT stream could break when a read ended one byte into a packet (#4012, reported by @BurntOutHylian).

**Users, settings and interface:**

- SSO autologin: a sign-in can now outlast the tab or home-screen app (#4082, reported by @bjschafer). Turn on **Keep autologin sign-ins** on the provider. Off by default.
- The login password had no show/hide button (#4003, reported by @balin77).
- Password managers filled settings with the Bambuddy login (#3991, reported by @larsony99).
- In Safari, a closed camera view kept the camera stream running until the tab was closed (#4002, reported by @kzaoaai).
- The live view could stay blank when opened while a camera picture was being taken (#4063, reported by @bucketphobia).
- Counts showed in English in Polish, Russian and Ukrainian.
- Japanese and Portuguese translation errors (#4010, contributed by @syunyo in #4016).
- Startup took two seconds longer with the MQTT relay on.

**Security**

- **PapaParse 5.7.2 and es-toolkit 1.54.0** - a crafted CSV could freeze the File Manager's spreadsheet preview. The es-toolkit advisory is in a function Bambuddy does not use.
- **Vite 8.1.7** - affects only the development server; installs are not affected.
- **semver 6.3.2 and 7.8.6** - development tools only; nothing ships with Bambuddy.
- **parse5 8.1.1** - the frontend test environment only; nothing ships with Bambuddy.

**Merged community PRs in this release**

- #3527 by @iammenasco - check which MakerWorld models are in the library.
- #3542 by @Keybored02 - one file per plate for Slice all plates.
- #3881 by @colopisalvatore - copies of a 3MF plate.
- #3942 by @pegoto - a job refused during setup is caught.
- #3977 by @paulleonartcalvo - drying popover cursor and dryer slot.
- #3978 by @ttoino - per-object rotation and placement.
- #3994 by @tdabasinskas - camera snapshot tool for AI assistants.
- #3996 by @Losminek - Czech proofreading.
- #4016 by @syunyo - Japanese translation fixes.
- #4035 by @paulleonartcalvo - editing a job keeps its cost center.
- #4049 by @fk3d-eu - SpoolBuddy shows the tag search.
- #4050 by @fk3d-eu - faster SpoolBuddy tag search.
- #4090 by @colopisalvatore - a damaged 3MF no longer stops the fingerprint fill.

**Thanks**

To everyone who requested, reported, captured logs, or contributed: @1234205a, @apizz, @ARGACE, @b4rRa, @balin77, @bjschafer, @BraynArts, @bucketphobia, @BurntOutHylian, @cliveflint, @colopisalvatore, @davidc, @dermitschi, @doncaruana, @endlessben, @fk3d-eu, @Frosbe, @HarryCoff2, @iammenasco, @JmanB52D, @JohnMacOB, @Keybored02, @kzaoaai, @larsony99, @LewisSpring, @Losminek, @lukeman11, @macwhiz, @madmarc2000, @Mounting9612, @nkamenar, @nvdmedianl, @paperflight, @paulleonartcalvo, @pegoto, @rbsamoht, @sauer-m, @seh-len, @sibrown911-lgtm, @Simon-CR, @sokogen, @SuperDodge, @syunyo, @tdabasinskas, @TheUltimateC0der, @ttoino, @vfosterm, @zevulos.

---
**Sponsors**

Bambuddy is sustainable thanks to people who put their money where their use is. If this release saved you time or kept your farm running, the project runs on recurring contributions - there's no paid tier, no telemetry, no upsell, just sustainable maintenance.

- GitHub Sponsors (recurring, 5 tiers from $5/mo to $300/mo) - https://github.com/sponsors/maziggy
- Ko-fi (one-time or recurring) - https://ko-fi.com/maziggy

## 1.4.0-jbo.7

**Bambuddy 1.4.0**

**What this is**

1.4.0 is a big release: 62 new features, 12 changes, 103 fixes and three security updates. 73 community pull requests went in, and 74 people are credited for requests, reports, logs and code.

Much of the work doesn't show on screen. Close to two full weeks of this cycle went into the code alone, with no new features: making the backend sturdier, fixing what that turned up, and testing it. The test suites grew with it, to about 19,100 backend and 6,900 frontend tests, up from about 15,900 and 5,500 in 1.3.2.

The headline is **support for the Bambu Lab P3C** and its seven-slot AMS 3P, next to a long list of work for the H3C: K profiles per rack nozzle, nozzle offset calibration, slot colours, Unload all, remaining weight on the printer and the AMS on an AMS 3H input. **Virtual printers know who sent a file**: every user gets a personal access code for the slicer, and uploads now land in the File Manager instead of the archive. Shared and unattended farms get a **To do** list of everything the queue waits on, plate changers with a plate count, files that clear their own plate, **Loaded Filament First**, job labels for order numbers and filament limits per group. Bambuddy also gets an **MCP endpoint** for AI assistants, **Home Assistant MQTT discovery**, **network Brother QL label printing**, a **charging policy** with energy and printer wear, **AMS drying with each filament's own Bambu Studio settings**, and it prints and slices **mixed-colour files from Bambu Studio**.

New tables and columns are added automatically on both SQLite and PostgreSQL. There are no breaking API changes; a few behaviours change, see **Before you update**.

If you are coming from 1.3.1 or earlier, read the 1.3.2 release notes first; their upgrade callouts apply to you as well.

**Before you update**

- **Virtual printers in Archive mode become File Manager mode.** A virtual printer used to archive every file the slicer sent before it printed. Uploads now go to the File Manager (a shared **Virtual Printer** folder by default), and the archive gets the file when it prints. Virtual printers switch over on upgrade; existing archives stay. In **Review** mode, pending uploads now wait at the top of the File Manager page, and approving needs `library:upload` as well as `queue:create`.

- **A virtual H2C of the 2026 kind (O1C2, serials starting 31B8B) gets a new serial.** Add it in the slicer again once.

- **Update the slicer sidecar images.** They keep tree supports and the prime tower with Bambu Studio (#3825), slice for a High Flow nozzle (#3136), report a multi-colour print's whole filament (#3764) and close the sidecar dependency advisories (#3530).

- **Update the SpoolBuddy daemon** to get the latest tag and weight after a reconnect (#3692) and a settled weight shown as stable (#3691).

- **Native installs need Node.js 22.12 or later.** The installer installs Node.js 22 when it finds an older one; `update.sh` and `update_macos.sh` only warn, and the build still runs, since the release ships the built frontend. Docker and Windows are not affected.

- **A job for one specific printer is refused when its file was sliced for another model (#3843).** This was only checked for "Any model" jobs. Such a job already in the queue waits with the reason until it is moved.

- **With billing on, a reprint is charged at the spools it prints with (#3580)**, not at the archive's first price. The new charging policy (#3581) leaves charges as before until you change it.

- **Existing installs get new default colours in the colour catalogue (#3850).** They are only added, never changed, and a default you delete does not come back.

- **The interface language is now chosen per browser** in the account menu (#3623). The picker under **Settings > General** is now **SpoolBuddy display language**.

- **OpenTag3D tags written as "PETG-", "PLA-C" or "TPU 9"** by SpoolBuddy's Write Tag read as the base material now; write them again to get the full material (#3754).

---

**How to update**

**Docker**

```bash
docker compose pull
docker compose up -d
```

**Native install - recommended path**

```bash
sudo BRANCH=main /opt/bambuddy/install/update.sh
```

**Native install - manual path**

```bash
sudo systemctl stop bambuddy
cd /opt/bambuddy
sudo -u bambuddy git fetch --prune --tags --force origin
sudo -u bambuddy git checkout main
sudo -u bambuddy git reset --hard origin/main
sudo /opt/bambuddy/venv/bin/pip install -r requirements.lock
cd frontend && sudo npm i
sudo systemctl start bambuddy
```

**Windows install**

Download `bambuddy-1.4.0-windows-x64-setup.exe` from this release page (or the unversioned `bambuddy-windows-x64-setup.exe` alias). Existing Windows installs upgrade in place via the in-app Install Update flow.

---

**New**

**Printers:**

- **Bambu Lab P3C support** (#3737, requested by @Arn0uDz, support package by @timdonovanuk) - model detection, camera, firmware updates, chamber temperature, door sensor, airduct mode, maintenance tasks, and the AMS 3P with its seven slots, the PrintTool rack and the seven external inputs.
- **The H3C and P3C show a spool's remaining weight from the inventory** (#3585, requested and contributed by @bobomb in #3586) - assigning a spool sends the slot its size and remaining weight, as Bambu Studio does.
- **Unload all AMS 3H slots at once on the H3C** (#3531, requested by @Korazu) - one button on the AMS 3H card, the same command as the touchscreen's.
- **A name and a link for each external spool input** (#3874, requested by @ASR-Fabs, contributed by @pegoto in #3896) - name the feeder, buffer or dryer on an input, with an **Open** link to its page.
- **BIQU Panda Breath on the printer card** (#1466, requested by @embed-3d) - over MQTT with firmware 1.0.4 or later: chamber temperature, on/off, mode and target. Not tested on a real device yet.
- **A smart plug's temperature auto-off can wait for the bed** (#3464, requested by @EmcetPL, contributed by @Keybored02 in #3539).
- **Drying settings per filament from Bambu Studio's profiles** (#3892, requested and contributed by @paulleonartcalvo in #3910) - a spool dries at its own filament's temperature and time per AMS type; a mixed AMS dries at the lowest temperature for the longest time.
- **The drying popover shows the dryer's slots and takes its settings from the drying plan** (#3892, requested and contributed by @paulleonartcalvo in #3912) - each spool's temperature and last drying, a warning when the chosen temperature is too high for a spool, a spool dried without loading it, and a status view with Stop and Change while it dries.

**Queue and printing:**

- **A To do list of what the queue waits on** (#3615, requested and contributed by @balin77 in #3622) - plates to clear, filament to load, spools too short, staged jobs and plate changers to refill, grouped by printer, with the actions right in the list.
- **Optionally run queued jobs whose filament is loaded first, with a maximum wait** (#3587, requested and contributed by @balin77 in #3627) - **Settings > Workflow > Queue & Dispatch > Loaded Filament First**, off by default.
- **A file or a print job can clear its own plate** (#3576, requested and contributed by @balin77 in #3589) - such a job starts the next one without a plate confirmation.
- **A plate changer's plates are counted per printer** (#3575, requested and contributed by @balin77 in #3588) - at 0 the queue sends the printer nothing, and **Plate Changer Empty** is notified.
- **Queue jobs can carry a label, such as an order number** (#3847, requested by @qianmao) - shown on the card, filterable, and carried into the print log.
- **Duplicate queued and printing jobs** (#3441, requested and contributed by @0xCyberFortress in #3440).
- **A job with alternatives shows its plate and colours in the queue** (#3846, requested by @qianmao).
- **Material type on queue cards** (#3742, requested by @jkalousek, contributed by @JnRDesign in #3783).
- **The queue's preheat and heat soak show on the printer card, the queue and the Cam Wall, with Start now** (#3839, requested by @pegoto).
- **The queue can read the AMS spools loaded during a print before the next job** (#3131, requested by @Thomansky) - off by default.
- **Filament override from the inventory, with a stock hint** (#3590, requested and contributed by @balin77 in #3618) - queue a job for a colour still on the shelf; it waits until the spool is loaded.
- **Print mixed-colour files from Bambu Studio** (#3901, requested and contributed by @mbillow in #3914) - P3C and H3C mixes print with Bambu Studio's mapping, and the dialogs list each plate's mixes and their recipes.
- **Print notifications can name who sent the job** (#3584, requested and contributed by @abezukor in #3601) - `{submitted_by}`, and `{submitted_by_email}` once an admin allows it.
- **Choose which notifications get the camera photo** (#2877, requested by @HappyPuppy21).
- **Pushover notifications can play a chosen sound** (#1637, requested by @brianharwell, contributed by @JnRDesign in #3867).
- **AMS Drying Complete notifications** (#3714, requested and contributed by @s0berate in #3885) - off by default; with the duration and target temperature when known. A stopped or power-interrupted cycle sends none.

**Slicing:**

- **Multi-colour slices use both nozzles on an H2D or X2D** (#3224, contributed by @drkostas in #3270).
- **Slicing and printing on an H2D or X2D with two nozzle sizes, and a nozzle choice per filament** (#3814, requested by @pegoto) - with two nozzles of the same size, a plate of one filament goes to the nozzle that has it loaded.
- **Filament settings per slot in the Slice dialog** (#3878, requested and contributed by @pegoto in #3897) - nozzle temperatures, flow ratio, retraction and max volumetric speed per slot, or the file's own.
- **Add a filament in the Slice dialog** (#3826, requested and contributed by @mbillow in #3858) - for example a PLA support interface on a PETG print.
- **Slice and tune Bambu Studio mixed-colour projects** (#3919, requested and contributed by @mbillow in #3924) - a preset per physical filament only, with each mix tunable for the slice.
- **Add a finished slice to the queue from its toast** (#3880, requested and contributed by @pegoto in #3894) - and a print dialog option to remove the sliced file from the library once it prints.

**Virtual printers:**

- **Personal access codes show who sent a file to a virtual printer** (#1430) - each user's own code, entered in the slicer instead of the virtual printer's, makes the files and queue jobs theirs.
- **A Connect slicer page for users without Settings access** (#3602, requested by @paulleonartcalvo) - their access code, the virtual printers they may use and the CA certificate.
- **A script adds the virtual printer certificate to the slicers** - for Windows (it re-adds it after every slicer update) and Linux / macOS.
- **A virtual printer can be an H3C** (#3442, requested by @mgera-git).

**Inventory, SpoolBuddy and labels:**

- **Print spool and project labels straight on a network Brother QL label printer** (#3612, requested and contributed by @balin77 in #3630) - QL-800, QL-810W and QL-820NWB.
- **Brother QL die-cut labels** (#3829, requested and contributed by @texiun in #3833) - DK-11201, 29 x 90 mm.
- **Brother QL-600 and DK-11209 labels** (#3928, requested and contributed by @MorganMLGman in #3937) - the QL-600 is USB only and needs a bridge serving it on TCP port 9100.
- **Project labels for the bag or box of finished parts** (#3655, requested and contributed by @loidolt in #3667).
- **Look up spools on 3D Filament Profiles, with store prices and a Reorder link** (#2981, requested by @apizz) - by barcode, id or link, with each user's own account.
- **Choose which spool an RFID tag belongs to** (#3658, requested and contributed by @loidolt in #3672).
- **SpoolBuddy reads OpenTag3D, OpenSpool and FilaMan tags for Quick Add** (#3657, requested and contributed by @pleasantone in #3720).
- **A SpoolBuddy device can have the spool it holds assigned to the AMS slot it is loaded into** (#3756, requested and contributed by @pleasantone in #3772, #3773 and #3774).
- **Add Spool starts with your last spool and lists the brand's colours and empty spools first** (#3619, requested and contributed by @balin77 in #3626).
- **Add Spool can order the catalog colours by colour** (#3633, requested and contributed by @balin77 in #3750).
- **Copy a spool several times at once, and the whole Quick Add row is the switch** (#3748, requested and contributed by @JnRDesign in #3757).
- **A spool's nozzle temperature range is filled in from its slicer preset** (#3769, requested and contributed by @HSGEV in #3779).
- **Assign Spool opens with the search box ready** (#3093, requested by @githubuser853, contributed by @JnRDesign in #3784) - with a mouse only, never on the kiosk.
- **The inventory CSV export contains every spool field** (#3324, requested by @tgregory86, contributed by @Keybored02 in #3549).
- **Bambu TPU 75A(2.85mm), Bambu PLA Palette and Generic TPU(2.85mm) in the spool form, and Bambu Studio's colours in the colour catalogue** (#3850, requested and contributed by @paulleonartcalvo in #3864) - 167 Bambu Lab colours added, generated from Bambu Studio's profiles.
- **An AMS backup switch on a multi-filament print is shared out between the spools** (#3650, requested and contributed by @Eifel-Joe in #3653).

**Users, billing and integrations:**

- **An MCP endpoint for AI assistants** (#3818, requested and contributed by @tdabasinskas in #3821) - off by default, at `/mcp`, signed in with an API key and limited exactly as the key is.
- **A Home Assistant notification provider can run any Home Assistant action** (#2778, from #1016 requested by @IROKILLER) - a new **Action** mode sends the Data (JSON) as the service call, for example to turn the lights off when a print finishes.
- **Home Assistant finds the printers on its own over MQTT** (#3724, requested and contributed by @MichelFR in #3732) - **Home Assistant discovery** under MQTT Publishing, off by default, read-only.
- **Limit which filaments a group may print with** (#3522, requested and contributed by @paulleonartcalvo in #3567).
- **A charging policy: print charges can include energy and printer wear** (#3581, requested and contributed by @paulleonartcalvo in #3605).
- **Every user can choose the interface language** (#3623, requested by @balin77) - see **Before you update**.
- **API keys in a header on the camera snapshot and stream routes** (#3707, requested and contributed by @Marceltov in #3719).
- **Saudi riyal (SAR) as a cost currency** (#3845, requested by @bucketphobia).

**Projects, archives, File Manager and maintenance:**

- **A project's files show what is printing, queued and failed, not only what is done** (#3745, requested and contributed by @tukutt in #3776).
- **A version group is one card in the File Manager** (#3628, requested and contributed by @balin77 in #3643).
- **Archive page controls above the results** (#3079, requested by @Arn0uDz, contributed by @JnRDesign in #3785).
- **Maintenance tasks can be due after a number of prints or grams of filament** (#3086, requested by @GennPen, grams suggested by @aidan-gibson).

**Changed**

- **The File Manager opens quickly on a large library** (#3903, contributed by @bucketphobia in #3905) - the grid and list draw 200 files at a time: 0.3 s instead of 4.2 s for 9,560 files.
- **The Windows installer is code-signed** - with the SignPath Foundation's certificate (free code signing provided by SignPath.io), so Windows no longer reports an unknown publisher. SmartScreen may still warn on the first signed releases. See the [code signing policy](https://bambuddy.cool/code-signing.html).
- **Settings > Workflow is split into four sub-tabs** - Queue & Dispatch, Printing, Filament Matching, and Slicer & Pipelines.
- **Virtual printers put uploads in the File Manager, not the archive** - see **Before you update**.
- **A queue virtual printer shows where its jobs go, and its target can be cleared** - back to **Any available [model]**.
- **Virtual printer cards start collapsed.**
- **Native installs need Node.js 22.12 or later** - see **Before you update**.
- **With billing on, a reprint is charged at the spools it prints with** (#3580, requested and contributed by @paulleonartcalvo in #3604).
- **The "job assigned" notification is sent once the job can start on its printer** (#3522, contributed by @paulleonartcalvo in #3567).
- **Weight syncs from the AMS keep a weight that already matches the printer** (#3585, contributed by @bobomb in #3586) - no more 965 g written back as 960 g.
- **Groundwork for assigning a spool to the AMS slot it is loaded into** (#3756, contributed by @pleasantone in #3772 and #3773).
- **An empty AMS 3H or AMS 3P slot shows the spool on its external input** (#3927, requested by @jfm-GH) - a spool drying in a slot without being fed in no longer reads Empty; it shows marked Ext, as in Bambu Studio.

**Fixes**

**Queue, printing and printers:**

- H3C and P3C jobs went out without nozzle offset calibration (#3886, reported by @pegoto). They now get it, as from Bambu Studio.
- A queued job the printer refused right after the print command was sent again (#3886, reported by @pegoto). It now fails at once with the printer's error.
- A file sliced for another model could be printed on one specific printer, and an A1 file drove a P1S's toolhead into the corner (#3843, reported by @sstangle73).
- An H2C refused jobs sliced for the nozzle on its fixed left hotend (#3803, reported by @mgeorgieff).
- A printer in maintenance mode still got queue jobs pinned to it, for example from a Virtual Printer in Queue mode, and an Auto On plug even switched it on (#3922, reported by @worried-networking). Such a job now waits until maintenance ends.
- A printer could stay offline after an MQTT drop until Bambuddy was restarted (#3946, reported by @bartweimer). The connection watchdog now rebuilds it, and failed reconnects are logged.
- Memory kept growing on a long-running install, by 65-95 MiB a day (#3834, reported by @doncaruana). The Docker image and native installs now limit glibc's memory arenas, and Bambuddy opts out of transparent huge pages for itself.
- A staged job switched to Schedule never started at its time (#3819, reported by @DSan86).
- A job queued with alternatives showed only on the first model's printer cards (#3815, reported by @pegoto).
- Queued jobs printed in the wrong colour: a Force color match tick was cleared without notice, and a tray of the sliced preset won in any colour (#3733, reported by @simonkreuchauff-oss).
- Auto-mapping gave a slot the first tray of its type instead of the nearest colour (#3917, reported by @mbillow).
- Enforce color held a job forever over a colour difference no eye can see (#3763, reported by @balin77).
- A forced-colour job edited onto one or several printers looked set to a spool it would not print with, or dropped the spool picked per printer (#3711, reported by @NeighborGeek).
- A job waiting for a spool that is too short can now be printed anyway (#3659, reported by @balin77).
- The Queue Job Waiting notification for a short spool said `filament_short` (#3642, reported and contributed by @balin77 in #3749).
- A queue preheat right after a cancelled one left an H3C's chamber cold (#3839, reported by @pegoto).
- Short queued jobs overlapped on the queue Timeline; it now also zooms to 2, 6 or 12 hours (#3796, reported via the in-app form).
- A printer whose file service hung was worn out by upload retries until it answered "421 too many connections" (#3790, reported by @superflyer11).
- Uploads to the printer ran in FTP ASCII mode (#3853, reported by @lumduan). No known printer was affected; the upload now asks for binary mode.
- A printer card showed Offline before its status had loaded (#3570, reported by @pike00).
- The AMS 3P card made the Printers page scroll sideways on a phone (#3899, reported by @mbillow). Its seven slots are now staggered in two rows, as on the unit.
- On a phone, the Printers page header wrapped the next-available time, and Pause/Stop did not line up with the controls (#3663, reported by @mohan456-wqs).
- Cam Wall tiles and the stream overlay went black for a moment every minute (#3837, reported by @pegoto).
- A P1S timelapse was not attached when the card could not be read at print start (#3788, reported by @sstangle73).
- The printer's timelapse was lost when an external camera recorded a layer timelapse (#3787, reported and contributed by @JnRDesign in #3793).
- A camera stream that would not stop was never logged. Found by CodeQL.

**Slicing and previews:**

- Files sliced in Bambuddy could not be opened in Bambu Studio, and sliced plates after the first lost their details (#3898, reported by @seh-len). Files already in the library and archives are read repaired too.
- Server slicing with Bambu Studio turned tree supports into normal ones and dropped the prime tower (#3825, reported and fixed by @mbillow). Needs the updated sidecar images.
- Re-slicing for a printer of the other nozzle class failed when the objects could not be arranged, for example a 240 mm part from an A1 for the X2D (#3945, reported by @johanlyngsoe). It is now retried with the original layout.
- A slice for a printer with a High Flow nozzle made the printer warn that the nozzle does not match (#3136, reported by @jinjiangz and @sudo-apt-get-rekt). The Slice dialog has a **Nozzle flow** choice; needs the updated sidecar images.
- The Slice dialog greyed out the slot an unsliced project actually prints with, and a whole job could slice as ABS (#3797, reported by @praxisV).
- A support filament picked in the Slice dialog was replaced before the slice (#3736, reported by @FKainka).
- Slicing a 3MF with its mesh in 3D/3dmodel.model took gigabytes of memory and lost its painted filaments (#3792, reported by @sstangle73).
- A multi-colour slice reported only the first filament's grams (#3764, reported by @Marceltov).
- Editing a Bambu Cloud preset broke the pipelines, AMS slots, spools and Spoolman spools that used it, because the edit saves a new copy under a new id (#3930, reported by @johanlyngsoe). They now follow the new copy, and the Slice dialog no longer applies a pipeline whose preset is gone.
- Open in Slicer handed OrcaSlicer an STL as `.stl.3mf` (#3849, reported by @bigun27).
- The 3D and G-code previews drew a 256 mm bed for most files (#3813, reported by @pegoto).
- The G-code preview mishandled relative moves, arcs and trailing comments, and shared filaments 15 and 16 (#3696, #3697, #3699, reported and contributed by @user01010111 in #3706).
- Source 3MF models showed inside out in the 3D preview (#3674, reported and contributed by @user01010111 in #3690).

**AMS, inventory and Spoolman:**

- Configure AMS Slot listed a filament's colours twice (#3915, reported and contributed by @paulleonartcalvo in #3916).
- An AMS on an H3C's AMS 3H input showed its active slot on the AMS 3H, and usage could go to the wrong spool (#3906, reported by @reapola).
- AMS 3H drying marked every spool in the unit as dried (#3891, reported by @paulleonartcalvo).
- Load, Unload and Unload all were refused on the P3C's AMS 3P (#3737, reported by @timdonovanuk).
- Assigning a spool to a configured H3C slot left the slot's old colour (#3767, reported by @guntars-rakitko).
- A clear spool assigned to an empty AMS slot showed a black swatch in its hover card (#3434).
- K profiles on an H3C are kept per rack nozzle, and the slot dialog lists the profiles of the nozzle the slot feeds (#3828, reported and contributed by @JnRDesign in #3844).
- A spool's stored K profile could be hidden, impossible to clear and re-applied at every RFID read (#3857, reported by @pleasantone).
- A Bambu spool's own slicer preset was lost every time it was loaded (#3514, reported by @pleasantone).
- Assigning a spool on an offline printer said the slot was configured, and never configured it (#3771, reported by @pleasantone).
- Assigning a spool to a printer that doesn't exist was stored (#3770, reported by @pleasantone).
- Saving a spool wiped its nozzle temperature range (#3768, reported by @HSGEV).
- A decimal scale weight broke the inventory list (#3799, reported by @Sawtaytoes).
- A used-up spool without RFID showed as full on the printer card (#3738, reported by @balin77).
- Imported filament profiles were missing from a spool's per-nozzle preset picker (#3731, reported by @theomichail).
- Add Spool could store a subtype twice, as in "PLA Basic Basic" (#3671, reported and contributed by @brandonvincitore in #3704).
- A spool that ran out mid-print was charged again on top of its backup (#3860, reported by @RafalHo).
- A failed print charged half a spool to a support filament it barely used (#3939, reported by @davidc). A filament the slicer weighs at 0.00 g is now mapped and charged nothing, and the X2D no longer stops with "Failed to get AMS mapping table".
- Filament on an AMS-HT was charged to no spool when the print was started on the printer (#3947, reported by @davidc).
- A print whose spool was empty when it started was charged twice (#3840, reported by @ojimpo).
- Filament use of an external-spool print on an A2L or H2S could go to an empty AMS slot (#3832, reported by @SaadShaya7).
- A finished print after a backup spool switch charged the backup spool too little (#3322, reported by @jimparis).
- A cancelled print after a backup spool switch was shared out differently by the two inventories (#3652, reported and contributed by @Eifel-Joe in #3654).
- Filament usage was wrong with absolute extrusion when a print stopped or was split between spools (#3693, reported and contributed by @user01010111 in #3716).
- OpenTag3D tags cut a material longer than 5 characters (#3754, reported by @pleasantone). See **Before you update**.
- A cancelled or forgotten SpoolBuddy tag write wrote the next tag (#3503, reported by @pleasantone).
- SpoolBuddy restored an old tag or weight after reconnecting (#3692, reported and contributed by @user01010111 in #3713). Needs the updated daemon.
- SpoolBuddy never showed a settled weight as stable (#3691, reported by @user01010111). Needs the updated daemon.

**Drying, smart plugs and notifications:**

- Auto-drying never dried the H3C's AMS 3H (#3892). It now dries it from its two dryer slots, with the dryer's own humidity.
- Auto-off cut the printer's power during an AMS drying cycle (#3660, reported by @worried-networking).
- A drying cycle cut off by a power loss switched the plug off again when the printer came back (#3662, reported by @worried-networking).
- The MQTT smart plug service could flood the log with an endless reconnect loop (#3747, reported and contributed by @MichelFR in #3766).
- Smart plug buttons looked usable without the permission for them (#3855, reported by @paulleonartcalvo).
- A restart sent low-filament alerts again (#3877, reported by @pegoto).

**Archives, projects, billing and backup:**

- The archive purge removed favourites (#3700, reported by @user01010111).
- A project's Activity Timeline showed nothing for a file printed again (#3673, reported and contributed by @Thomansky in #3710).
- A project card's menu was cut off at the bottom of a short card (#3739, reported by @balin77).
- Print Activity lost historical prints when a date range grew past seven days (#3695, reported and contributed by @user01010111 in #3705).
- Deposits could not partly repay a negative balance (#3684, reported and contributed by @user01010111 in #3688).
- Batch edits could not clear the project, due date and notes (#3698, reported and contributed by @user01010111 in #3717).
- A backup could damage a live SQLite database, and a backup and a restore could run into each other (#3309, reported and contributed by @Thomansky in #3372).
- Weekly local backups never ran on an install restarted within a week (#3810, reported by @pleasantone).
- Full restores left folders that were empty at backup time as they were (#3694, reported and contributed by @user01010111 in #3708).

**Virtual printers:**


- A virtual printer whose address was not up yet at startup never started (#3687, reported by @Eifel-Joe).
- A slicer whose clock was a little behind could not connect to a virtual printer.
- A virtual H2C reported the wrong model to the slicer. See **Before you update**.
- The virtual printer help texts named the old modes.

**Users, settings and interface:**

- OIDC autologin could loop after a failed sign-in, and Firefox could not finish it (#3863, reported and contributed by @Tomat0r in #3871).
- Entering a token on the Network settings saved it again every second (#3809).
- User and group management permissions looked delegable to non-admins (#3729).
- Tall dialogs could not scroll on short screens or with the phone keyboard open (#3664, reported by @gabrielalberton).
- The interface crashed when the browser translated the page (#3647, reported by @balin77).
- About 400 texts hardcoded in English and 193 texts missing from every language are translated, and the language check catches new ones (#3638, #3631, reported by @mohan456-wqs, Simplified Chinese contributed in #3637).
- German: one word for each part of the printer, "Sie" throughout, and natural progress messages (#3734, contributed by @scroom in #3746, #3775, #3791, #3798 and #3807).

**Development:**

- Frontend tests failed now and then (#3893, reported by @pegoto).
- Backend tests wrote into the checkout (#3884, reported by @pleasantone).

**Security**

- **React Router 7.18.7, and patched `minimatch`, `ws` and `cross-spawn`** - the `matchPath` ReDoS runs in the browser against the app's own routes; the rest need server rendering or are build and test tooling only.
- **DOMPurify 3.5.1** - its fixes are in a mode Bambuddy does not use; updated so the audit is clean.
- **Slicer sidecar images: dependency updates and no build tools in the image** (#3530, reported and fixed by @pleasantone) - multer, body-parser, path-to-regexp and qs, reachable through the sidecar API. Needs the updated sidecar images.

**Merged community PRs in this release**

- #3270 by @drkostas - multi-colour slices use both nozzles.
- #3372 by @Thomansky - safe SQLite backups, one backup or restore at a time.
- #3440 by @0xCyberFortress - duplicate queued and printing jobs.
- #3539 by @Keybored02 - temperature auto-off can wait for the bed.
- #3549 by @Keybored02 - the inventory CSV export contains every spool field.
- #3567 by @paulleonartcalvo - limit which filaments a group may print with.
- #3586 by @bobomb - remaining weight to the H3C and P3C.
- #3588 by @balin77 - plate changer count.
- #3589 by @balin77 - a file or job can clear its own plate.
- #3601 by @abezukor - who sent the job, in print notifications.
- #3604 by @paulleonartcalvo - reprints charged at their spools.
- #3605 by @paulleonartcalvo - charging policy.
- #3618 by @balin77 - filament override from the inventory.
- #3622 by @balin77 - the To do list.
- #3625 by @balin77 - interface language per user.
- #3626 by @balin77 - Add Spool starts with the last spool.
- #3627 by @balin77 - Loaded Filament First.
- #3630 by @balin77 - network Brother QL label printing.
- #3637 by @mohan456-wqs - missing texts, Simplified Chinese.
- #3643 by @balin77 - version groups as one card.
- #3653 by @Eifel-Joe - backup switch split on multi-filament prints.
- #3654 by @Eifel-Joe - backup switch split of a cancelled print.
- #3667 by @loidolt - project labels.
- #3672 by @loidolt - choose which spool an RFID tag belongs to.
- #3688 by @user01010111 - deposits partly repay a negative balance.
- #3690 by @user01010111 - inside-out 3MF models in the 3D preview.
- #3704 by @brandonvincitore - subtype stored once.
- #3705 by @user01010111 - Print Activity keeps historical prints.
- #3706 by @user01010111 - G-code preview moves, comments and filament switches.
- #3708 by @user01010111 - full restores clear empty folders.
- #3710 by @Thomansky - project timeline per print.
- #3713 by @user01010111 - SpoolBuddy state after reconnecting.
- #3716 by @user01010111 - usage with absolute extrusion.
- #3717 by @user01010111 - batch edits can clear fields.
- #3719 by @Marceltov - API keys in a header on the camera routes.
- #3720 by @pleasantone - SpoolBuddy reads OpenTag3D, OpenSpool and FilaMan tags.
- #3732 by @MichelFR - Home Assistant MQTT discovery.
- #3746 by @scroom - German: common strings.
- #3749 by @balin77 - Job Waiting names what is short.
- #3750 by @balin77 - catalog colours ordered by colour.
- #3757 by @JnRDesign - copy a spool several times.
- #3766 by @MichelFR - MQTT smart plug reconnect loop.
- #3772 by @pleasantone - one service for spool assignments.
- #3773 by @pleasantone - spool presence in a slot.
- #3774 by @pleasantone - SpoolBuddy pending load.
- #3775 by @scroom - German: "Sie" for pronouns.
- #3776 by @tukutt - project file status.
- #3779 by @HSGEV - nozzle temperature range from the preset.
- #3783 by @JnRDesign - material type on queue cards.
- #3784 by @JnRDesign - Assign Spool search focus.
- #3785 by @JnRDesign - archive page controls at the top.
- #3791 by @scroom - German: "Sie" for imperatives.
- #3793 by @JnRDesign - printer timelapse kept with a layer timelapse.
- #3798 by @scroom - German: status messages.
- #3807 by @scroom - German: bed, plate, slot and plate clearing.
- #3821 by @tdabasinskas - MCP endpoint.
- #3833 by @texiun - Brother DK-11201 die-cut labels.
- #3844 by @JnRDesign - H3C K profiles per nozzle.
- #3858 by @mbillow - add a filament in the Slice dialog.
- #3864 by @paulleonartcalvo - filament tables and colours from Bambu Studio.
- #3867 by @JnRDesign - Pushover sound.
- #3871 by @Tomat0r - Firefox OIDC sign-in.
- #3885 by @s0berate - AMS Drying Complete notifications.
- #3894 by @pegoto - add a finished slice to the queue from its toast.
- #3896 by @pegoto - names and links for external inputs.
- #3897 by @pegoto - filament settings per slot.
- #3905 by @bucketphobia - File Manager draws 200 files at a time.
- #3910 by @paulleonartcalvo - drying settings per filament.
- #3912 by @paulleonartcalvo - drying popover with the dryer's slots.
- #3914 by @mbillow - mixed-colour files from Bambu Studio.
- #3916 by @paulleonartcalvo - catalogue colours listed once.
- #3924 by @mbillow - slice and tune mixed-colour projects.
- #3937 by @MorganMLGman - Brother QL-600 and DK-11209 labels.

**Thanks**

To everyone who requested, reported, captured logs, or contributed: @0xCyberFortress, @abezukor, @aidan-gibson, @apizz, @Arn0uDz, @ASR-Fabs, @balin77, @bartweimer, @bigun27, @bobomb, @brandonvincitore, @brianharwell, @bucketphobia, @davidc, @doncaruana, @drkostas, @DSan86, @Eifel-Joe, @embed-3d, @EmcetPL, @FKainka, @gabrielalberton, @GennPen, @githubuser853, @guntars-rakitko, @HappyPuppy21, @HSGEV, @IROKILLER, @jfm-GH, @jimparis, @jinjiangz, @jkalousek, @JnRDesign, @johanlyngsoe, @Keybored02, @Korazu, @loidolt, @lumduan, @Marceltov, @mbillow, @mgeorgieff, @mgera-git, @MichelFR, @mohan456-wqs, @MorganMLGman, @NeighborGeek, @ojimpo, @paulleonartcalvo, @pegoto, @pike00, @pleasantone, @praxisV, @qianmao, @RafalHo, @reapola, @s0berate, @SaadShaya7, @Sawtaytoes, @scroom, @seh-len, @simonkreuchauff-oss, @sstangle73, @sudo-apt-get-rekt, @superflyer11, @tdabasinskas, @texiun, @tgregory86, @theomichail, @Thomansky, @timdonovanuk, @Tomat0r, @tukutt, @user01010111, @worried-networking.

---
**Sponsors**

Bambuddy is sustainable thanks to people who put their money where their use is. If this release saved you time or kept your farm running, the project runs on recurring contributions - there's no paid tier, no telemetry, no upsell, just sustainable maintenance.

- GitHub Sponsors (recurring, 5 tiers from $5/mo to $300/mo) - https://github.com/sponsors/maziggy
- Ko-fi (one-time or recurring) - https://ko-fi.com/maziggy

## 1.4.0-jbo.6

**Bambuddy 1.4.0**

**What this is**

1.4.0 is a big release: 62 new features, 12 changes, 103 fixes and three security updates. 73 community pull requests went in, and 74 people are credited for requests, reports, logs and code.

Much of the work doesn't show on screen. Close to two full weeks of this cycle went into the code alone, with no new features: making the backend sturdier, fixing what that turned up, and testing it. The test suites grew with it, to about 19,100 backend and 6,900 frontend tests, up from about 15,900 and 5,500 in 1.3.2.

The headline is **support for the Bambu Lab P3C** and its seven-slot AMS 3P, next to a long list of work for the H3C: K profiles per rack nozzle, nozzle offset calibration, slot colours, Unload all, remaining weight on the printer and the AMS on an AMS 3H input. **Virtual printers know who sent a file**: every user gets a personal access code for the slicer, and uploads now land in the File Manager instead of the archive. Shared and unattended farms get a **To do** list of everything the queue waits on, plate changers with a plate count, files that clear their own plate, **Loaded Filament First**, job labels for order numbers and filament limits per group. Bambuddy also gets an **MCP endpoint** for AI assistants, **Home Assistant MQTT discovery**, **network Brother QL label printing**, a **charging policy** with energy and printer wear, **AMS drying with each filament's own Bambu Studio settings**, and it prints and slices **mixed-colour files from Bambu Studio**.

New tables and columns are added automatically on both SQLite and PostgreSQL. There are no breaking API changes; a few behaviours change, see **Before you update**.

If you are coming from 1.3.1 or earlier, read the 1.3.2 release notes first; their upgrade callouts apply to you as well.

**Before you update**

- **Virtual printers in Archive mode become File Manager mode.** A virtual printer used to archive every file the slicer sent before it printed. Uploads now go to the File Manager (a shared **Virtual Printer** folder by default), and the archive gets the file when it prints. Virtual printers switch over on upgrade; existing archives stay. In **Review** mode, pending uploads now wait at the top of the File Manager page, and approving needs `library:upload` as well as `queue:create`.

- **A virtual H2C of the 2026 kind (O1C2, serials starting 31B8B) gets a new serial.** Add it in the slicer again once.

- **Update the slicer sidecar images.** They keep tree supports and the prime tower with Bambu Studio (#3825), slice for a High Flow nozzle (#3136), report a multi-colour print's whole filament (#3764) and close the sidecar dependency advisories (#3530).

- **Update the SpoolBuddy daemon** to get the latest tag and weight after a reconnect (#3692) and a settled weight shown as stable (#3691).

- **Native installs need Node.js 22.12 or later.** The installer installs Node.js 22 when it finds an older one; `update.sh` and `update_macos.sh` only warn, and the build still runs, since the release ships the built frontend. Docker and Windows are not affected.

- **A job for one specific printer is refused when its file was sliced for another model (#3843).** This was only checked for "Any model" jobs. Such a job already in the queue waits with the reason until it is moved.

- **With billing on, a reprint is charged at the spools it prints with (#3580)**, not at the archive's first price. The new charging policy (#3581) leaves charges as before until you change it.

- **Existing installs get new default colours in the colour catalogue (#3850).** They are only added, never changed, and a default you delete does not come back.

- **The interface language is now chosen per browser** in the account menu (#3623). The picker under **Settings > General** is now **SpoolBuddy display language**.

- **OpenTag3D tags written as "PETG-", "PLA-C" or "TPU 9"** by SpoolBuddy's Write Tag read as the base material now; write them again to get the full material (#3754).

---

**How to update**

**Docker**

```bash
docker compose pull
docker compose up -d
```

**Native install - recommended path**

```bash
sudo BRANCH=main /opt/bambuddy/install/update.sh
```

**Native install - manual path**

```bash
sudo systemctl stop bambuddy
cd /opt/bambuddy
sudo -u bambuddy git fetch --prune --tags --force origin
sudo -u bambuddy git checkout main
sudo -u bambuddy git reset --hard origin/main
sudo /opt/bambuddy/venv/bin/pip install -r requirements.lock
cd frontend && sudo npm i
sudo systemctl start bambuddy
```

**Windows install**

Download `bambuddy-1.4.0-windows-x64-setup.exe` from this release page (or the unversioned `bambuddy-windows-x64-setup.exe` alias). Existing Windows installs upgrade in place via the in-app Install Update flow.

---

**New**

**Printers:**

- **Bambu Lab P3C support** (#3737, requested by @Arn0uDz, support package by @timdonovanuk) - model detection, camera, firmware updates, chamber temperature, door sensor, airduct mode, maintenance tasks, and the AMS 3P with its seven slots, the PrintTool rack and the seven external inputs.
- **The H3C and P3C show a spool's remaining weight from the inventory** (#3585, requested and contributed by @bobomb in #3586) - assigning a spool sends the slot its size and remaining weight, as Bambu Studio does.
- **Unload all AMS 3H slots at once on the H3C** (#3531, requested by @Korazu) - one button on the AMS 3H card, the same command as the touchscreen's.
- **A name and a link for each external spool input** (#3874, requested by @ASR-Fabs, contributed by @pegoto in #3896) - name the feeder, buffer or dryer on an input, with an **Open** link to its page.
- **BIQU Panda Breath on the printer card** (#1466, requested by @embed-3d) - over MQTT with firmware 1.0.4 or later: chamber temperature, on/off, mode and target. Not tested on a real device yet.
- **A smart plug's temperature auto-off can wait for the bed** (#3464, requested by @EmcetPL, contributed by @Keybored02 in #3539).
- **Drying settings per filament from Bambu Studio's profiles** (#3892, requested and contributed by @paulleonartcalvo in #3910) - a spool dries at its own filament's temperature and time per AMS type; a mixed AMS dries at the lowest temperature for the longest time.
- **The drying popover shows the dryer's slots and takes its settings from the drying plan** (#3892, requested and contributed by @paulleonartcalvo in #3912) - each spool's temperature and last drying, a warning when the chosen temperature is too high for a spool, a spool dried without loading it, and a status view with Stop and Change while it dries.

**Queue and printing:**

- **A To do list of what the queue waits on** (#3615, requested and contributed by @balin77 in #3622) - plates to clear, filament to load, spools too short, staged jobs and plate changers to refill, grouped by printer, with the actions right in the list.
- **Optionally run queued jobs whose filament is loaded first, with a maximum wait** (#3587, requested and contributed by @balin77 in #3627) - **Settings > Workflow > Queue & Dispatch > Loaded Filament First**, off by default.
- **A file or a print job can clear its own plate** (#3576, requested and contributed by @balin77 in #3589) - such a job starts the next one without a plate confirmation.
- **A plate changer's plates are counted per printer** (#3575, requested and contributed by @balin77 in #3588) - at 0 the queue sends the printer nothing, and **Plate Changer Empty** is notified.
- **Queue jobs can carry a label, such as an order number** (#3847, requested by @qianmao) - shown on the card, filterable, and carried into the print log.
- **Duplicate queued and printing jobs** (#3441, requested and contributed by @0xCyberFortress in #3440).
- **A job with alternatives shows its plate and colours in the queue** (#3846, requested by @qianmao).
- **Material type on queue cards** (#3742, requested by @jkalousek, contributed by @JnRDesign in #3783).
- **The queue's preheat and heat soak show on the printer card, the queue and the Cam Wall, with Start now** (#3839, requested by @pegoto).
- **The queue can read the AMS spools loaded during a print before the next job** (#3131, requested by @Thomansky) - off by default.
- **Filament override from the inventory, with a stock hint** (#3590, requested and contributed by @balin77 in #3618) - queue a job for a colour still on the shelf; it waits until the spool is loaded.
- **Print mixed-colour files from Bambu Studio** (#3901, requested and contributed by @mbillow in #3914) - P3C and H3C mixes print with Bambu Studio's mapping, and the dialogs list each plate's mixes and their recipes.
- **Print notifications can name who sent the job** (#3584, requested and contributed by @abezukor in #3601) - `{submitted_by}`, and `{submitted_by_email}` once an admin allows it.
- **Choose which notifications get the camera photo** (#2877, requested by @HappyPuppy21).
- **Pushover notifications can play a chosen sound** (#1637, requested by @brianharwell, contributed by @JnRDesign in #3867).
- **AMS Drying Complete notifications** (#3714, requested and contributed by @s0berate in #3885) - off by default; with the duration and target temperature when known. A stopped or power-interrupted cycle sends none.

**Slicing:**

- **Multi-colour slices use both nozzles on an H2D or X2D** (#3224, contributed by @drkostas in #3270).
- **Slicing and printing on an H2D or X2D with two nozzle sizes, and a nozzle choice per filament** (#3814, requested by @pegoto) - with two nozzles of the same size, a plate of one filament goes to the nozzle that has it loaded.
- **Filament settings per slot in the Slice dialog** (#3878, requested and contributed by @pegoto in #3897) - nozzle temperatures, flow ratio, retraction and max volumetric speed per slot, or the file's own.
- **Add a filament in the Slice dialog** (#3826, requested and contributed by @mbillow in #3858) - for example a PLA support interface on a PETG print.
- **Slice and tune Bambu Studio mixed-colour projects** (#3919, requested and contributed by @mbillow in #3924) - a preset per physical filament only, with each mix tunable for the slice.
- **Add a finished slice to the queue from its toast** (#3880, requested and contributed by @pegoto in #3894) - and a print dialog option to remove the sliced file from the library once it prints.

**Virtual printers:**

- **Personal access codes show who sent a file to a virtual printer** (#1430) - each user's own code, entered in the slicer instead of the virtual printer's, makes the files and queue jobs theirs.
- **A Connect slicer page for users without Settings access** (#3602, requested by @paulleonartcalvo) - their access code, the virtual printers they may use and the CA certificate.
- **A script adds the virtual printer certificate to the slicers** - for Windows (it re-adds it after every slicer update) and Linux / macOS.
- **A virtual printer can be an H3C** (#3442, requested by @mgera-git).

**Inventory, SpoolBuddy and labels:**

- **Print spool and project labels straight on a network Brother QL label printer** (#3612, requested and contributed by @balin77 in #3630) - QL-800, QL-810W and QL-820NWB.
- **Brother QL die-cut labels** (#3829, requested and contributed by @texiun in #3833) - DK-11201, 29 x 90 mm.
- **Brother QL-600 and DK-11209 labels** (#3928, requested and contributed by @MorganMLGman in #3937) - the QL-600 is USB only and needs a bridge serving it on TCP port 9100.
- **Project labels for the bag or box of finished parts** (#3655, requested and contributed by @loidolt in #3667).
- **Look up spools on 3D Filament Profiles, with store prices and a Reorder link** (#2981, requested by @apizz) - by barcode, id or link, with each user's own account.
- **Choose which spool an RFID tag belongs to** (#3658, requested and contributed by @loidolt in #3672).
- **SpoolBuddy reads OpenTag3D, OpenSpool and FilaMan tags for Quick Add** (#3657, requested and contributed by @pleasantone in #3720).
- **A SpoolBuddy device can have the spool it holds assigned to the AMS slot it is loaded into** (#3756, requested and contributed by @pleasantone in #3772, #3773 and #3774).
- **Add Spool starts with your last spool and lists the brand's colours and empty spools first** (#3619, requested and contributed by @balin77 in #3626).
- **Add Spool can order the catalog colours by colour** (#3633, requested and contributed by @balin77 in #3750).
- **Copy a spool several times at once, and the whole Quick Add row is the switch** (#3748, requested and contributed by @JnRDesign in #3757).
- **A spool's nozzle temperature range is filled in from its slicer preset** (#3769, requested and contributed by @HSGEV in #3779).
- **Assign Spool opens with the search box ready** (#3093, requested by @githubuser853, contributed by @JnRDesign in #3784) - with a mouse only, never on the kiosk.
- **The inventory CSV export contains every spool field** (#3324, requested by @tgregory86, contributed by @Keybored02 in #3549).
- **Bambu TPU 75A(2.85mm), Bambu PLA Palette and Generic TPU(2.85mm) in the spool form, and Bambu Studio's colours in the colour catalogue** (#3850, requested and contributed by @paulleonartcalvo in #3864) - 167 Bambu Lab colours added, generated from Bambu Studio's profiles.
- **An AMS backup switch on a multi-filament print is shared out between the spools** (#3650, requested and contributed by @Eifel-Joe in #3653).

**Users, billing and integrations:**

- **An MCP endpoint for AI assistants** (#3818, requested and contributed by @tdabasinskas in #3821) - off by default, at `/mcp`, signed in with an API key and limited exactly as the key is.
- **A Home Assistant notification provider can run any Home Assistant action** (#2778, from #1016 requested by @IROKILLER) - a new **Action** mode sends the Data (JSON) as the service call, for example to turn the lights off when a print finishes.
- **Home Assistant finds the printers on its own over MQTT** (#3724, requested and contributed by @MichelFR in #3732) - **Home Assistant discovery** under MQTT Publishing, off by default, read-only.
- **Limit which filaments a group may print with** (#3522, requested and contributed by @paulleonartcalvo in #3567).
- **A charging policy: print charges can include energy and printer wear** (#3581, requested and contributed by @paulleonartcalvo in #3605).
- **Every user can choose the interface language** (#3623, requested by @balin77) - see **Before you update**.
- **API keys in a header on the camera snapshot and stream routes** (#3707, requested and contributed by @Marceltov in #3719).
- **Saudi riyal (SAR) as a cost currency** (#3845, requested by @bucketphobia).

**Projects, archives, File Manager and maintenance:**

- **A project's files show what is printing, queued and failed, not only what is done** (#3745, requested and contributed by @tukutt in #3776).
- **A version group is one card in the File Manager** (#3628, requested and contributed by @balin77 in #3643).
- **Archive page controls above the results** (#3079, requested by @Arn0uDz, contributed by @JnRDesign in #3785).
- **Maintenance tasks can be due after a number of prints or grams of filament** (#3086, requested by @GennPen, grams suggested by @aidan-gibson).

**Changed**

- **The File Manager opens quickly on a large library** (#3903, contributed by @bucketphobia in #3905) - the grid and list draw 200 files at a time: 0.3 s instead of 4.2 s for 9,560 files.
- **The Windows installer is code-signed** - with the SignPath Foundation's certificate (free code signing provided by SignPath.io), so Windows no longer reports an unknown publisher. SmartScreen may still warn on the first signed releases. See the [code signing policy](https://bambuddy.cool/code-signing.html).
- **Settings > Workflow is split into four sub-tabs** - Queue & Dispatch, Printing, Filament Matching, and Slicer & Pipelines.
- **Virtual printers put uploads in the File Manager, not the archive** - see **Before you update**.
- **A queue virtual printer shows where its jobs go, and its target can be cleared** - back to **Any available [model]**.
- **Virtual printer cards start collapsed.**
- **Native installs need Node.js 22.12 or later** - see **Before you update**.
- **With billing on, a reprint is charged at the spools it prints with** (#3580, requested and contributed by @paulleonartcalvo in #3604).
- **The "job assigned" notification is sent once the job can start on its printer** (#3522, contributed by @paulleonartcalvo in #3567).
- **Weight syncs from the AMS keep a weight that already matches the printer** (#3585, contributed by @bobomb in #3586) - no more 965 g written back as 960 g.
- **Groundwork for assigning a spool to the AMS slot it is loaded into** (#3756, contributed by @pleasantone in #3772 and #3773).
- **An empty AMS 3H or AMS 3P slot shows the spool on its external input** (#3927, requested by @jfm-GH) - a spool drying in a slot without being fed in no longer reads Empty; it shows marked Ext, as in Bambu Studio.

**Fixes**

**Queue, printing and printers:**

- H3C and P3C jobs went out without nozzle offset calibration (#3886, reported by @pegoto). They now get it, as from Bambu Studio.
- A queued job the printer refused right after the print command was sent again (#3886, reported by @pegoto). It now fails at once with the printer's error.
- A file sliced for another model could be printed on one specific printer, and an A1 file drove a P1S's toolhead into the corner (#3843, reported by @sstangle73).
- An H2C refused jobs sliced for the nozzle on its fixed left hotend (#3803, reported by @mgeorgieff).
- A printer in maintenance mode still got queue jobs pinned to it, for example from a Virtual Printer in Queue mode, and an Auto On plug even switched it on (#3922, reported by @worried-networking). Such a job now waits until maintenance ends.
- A printer could stay offline after an MQTT drop until Bambuddy was restarted (#3946, reported by @bartweimer). The connection watchdog now rebuilds it, and failed reconnects are logged.
- Memory kept growing on a long-running install, by 65-95 MiB a day (#3834, reported by @doncaruana). The Docker image and native installs now limit glibc's memory arenas, and Bambuddy opts out of transparent huge pages for itself.
- A staged job switched to Schedule never started at its time (#3819, reported by @DSan86).
- A job queued with alternatives showed only on the first model's printer cards (#3815, reported by @pegoto).
- Queued jobs printed in the wrong colour: a Force color match tick was cleared without notice, and a tray of the sliced preset won in any colour (#3733, reported by @simonkreuchauff-oss).
- Auto-mapping gave a slot the first tray of its type instead of the nearest colour (#3917, reported by @mbillow).
- Enforce color held a job forever over a colour difference no eye can see (#3763, reported by @balin77).
- A forced-colour job edited onto one or several printers looked set to a spool it would not print with, or dropped the spool picked per printer (#3711, reported by @NeighborGeek).
- A job waiting for a spool that is too short can now be printed anyway (#3659, reported by @balin77).
- The Queue Job Waiting notification for a short spool said `filament_short` (#3642, reported and contributed by @balin77 in #3749).
- A queue preheat right after a cancelled one left an H3C's chamber cold (#3839, reported by @pegoto).
- Short queued jobs overlapped on the queue Timeline; it now also zooms to 2, 6 or 12 hours (#3796, reported via the in-app form).
- A printer whose file service hung was worn out by upload retries until it answered "421 too many connections" (#3790, reported by @superflyer11).
- Uploads to the printer ran in FTP ASCII mode (#3853, reported by @lumduan). No known printer was affected; the upload now asks for binary mode.
- A printer card showed Offline before its status had loaded (#3570, reported by @pike00).
- The AMS 3P card made the Printers page scroll sideways on a phone (#3899, reported by @mbillow). Its seven slots are now staggered in two rows, as on the unit.
- On a phone, the Printers page header wrapped the next-available time, and Pause/Stop did not line up with the controls (#3663, reported by @mohan456-wqs).
- Cam Wall tiles and the stream overlay went black for a moment every minute (#3837, reported by @pegoto).
- A P1S timelapse was not attached when the card could not be read at print start (#3788, reported by @sstangle73).
- The printer's timelapse was lost when an external camera recorded a layer timelapse (#3787, reported and contributed by @JnRDesign in #3793).
- A camera stream that would not stop was never logged. Found by CodeQL.

**Slicing and previews:**

- Files sliced in Bambuddy could not be opened in Bambu Studio, and sliced plates after the first lost their details (#3898, reported by @seh-len). Files already in the library and archives are read repaired too.
- Server slicing with Bambu Studio turned tree supports into normal ones and dropped the prime tower (#3825, reported and fixed by @mbillow). Needs the updated sidecar images.
- Re-slicing for a printer of the other nozzle class failed when the objects could not be arranged, for example a 240 mm part from an A1 for the X2D (#3945, reported by @johanlyngsoe). It is now retried with the original layout.
- A slice for a printer with a High Flow nozzle made the printer warn that the nozzle does not match (#3136, reported by @jinjiangz and @sudo-apt-get-rekt). The Slice dialog has a **Nozzle flow** choice; needs the updated sidecar images.
- The Slice dialog greyed out the slot an unsliced project actually prints with, and a whole job could slice as ABS (#3797, reported by @praxisV).
- A support filament picked in the Slice dialog was replaced before the slice (#3736, reported by @FKainka).
- Slicing a 3MF with its mesh in 3D/3dmodel.model took gigabytes of memory and lost its painted filaments (#3792, reported by @sstangle73).
- A multi-colour slice reported only the first filament's grams (#3764, reported by @Marceltov).
- Editing a Bambu Cloud preset broke the pipelines, AMS slots, spools and Spoolman spools that used it, because the edit saves a new copy under a new id (#3930, reported by @johanlyngsoe). They now follow the new copy, and the Slice dialog no longer applies a pipeline whose preset is gone.
- Open in Slicer handed OrcaSlicer an STL as `.stl.3mf` (#3849, reported by @bigun27).
- The 3D and G-code previews drew a 256 mm bed for most files (#3813, reported by @pegoto).
- The G-code preview mishandled relative moves, arcs and trailing comments, and shared filaments 15 and 16 (#3696, #3697, #3699, reported and contributed by @user01010111 in #3706).
- Source 3MF models showed inside out in the 3D preview (#3674, reported and contributed by @user01010111 in #3690).

**AMS, inventory and Spoolman:**

- Configure AMS Slot listed a filament's colours twice (#3915, reported and contributed by @paulleonartcalvo in #3916).
- An AMS on an H3C's AMS 3H input showed its active slot on the AMS 3H, and usage could go to the wrong spool (#3906, reported by @reapola).
- AMS 3H drying marked every spool in the unit as dried (#3891, reported by @paulleonartcalvo).
- Load, Unload and Unload all were refused on the P3C's AMS 3P (#3737, reported by @timdonovanuk).
- Assigning a spool to a configured H3C slot left the slot's old colour (#3767, reported by @guntars-rakitko).
- A clear spool assigned to an empty AMS slot showed a black swatch in its hover card (#3434).
- K profiles on an H3C are kept per rack nozzle, and the slot dialog lists the profiles of the nozzle the slot feeds (#3828, reported and contributed by @JnRDesign in #3844).
- A spool's stored K profile could be hidden, impossible to clear and re-applied at every RFID read (#3857, reported by @pleasantone).
- A Bambu spool's own slicer preset was lost every time it was loaded (#3514, reported by @pleasantone).
- Assigning a spool on an offline printer said the slot was configured, and never configured it (#3771, reported by @pleasantone).
- Assigning a spool to a printer that doesn't exist was stored (#3770, reported by @pleasantone).
- Saving a spool wiped its nozzle temperature range (#3768, reported by @HSGEV).
- A decimal scale weight broke the inventory list (#3799, reported by @Sawtaytoes).
- A used-up spool without RFID showed as full on the printer card (#3738, reported by @balin77).
- Imported filament profiles were missing from a spool's per-nozzle preset picker (#3731, reported by @theomichail).
- Add Spool could store a subtype twice, as in "PLA Basic Basic" (#3671, reported and contributed by @brandonvincitore in #3704).
- A spool that ran out mid-print was charged again on top of its backup (#3860, reported by @RafalHo).
- A failed print charged half a spool to a support filament it barely used (#3939, reported by @davidc). A filament the slicer weighs at 0.00 g is now mapped and charged nothing, and the X2D no longer stops with "Failed to get AMS mapping table".
- Filament on an AMS-HT was charged to no spool when the print was started on the printer (#3947, reported by @davidc).
- A print whose spool was empty when it started was charged twice (#3840, reported by @ojimpo).
- Filament use of an external-spool print on an A2L or H2S could go to an empty AMS slot (#3832, reported by @SaadShaya7).
- A finished print after a backup spool switch charged the backup spool too little (#3322, reported by @jimparis).
- A cancelled print after a backup spool switch was shared out differently by the two inventories (#3652, reported and contributed by @Eifel-Joe in #3654).
- Filament usage was wrong with absolute extrusion when a print stopped or was split between spools (#3693, reported and contributed by @user01010111 in #3716).
- OpenTag3D tags cut a material longer than 5 characters (#3754, reported by @pleasantone). See **Before you update**.
- A cancelled or forgotten SpoolBuddy tag write wrote the next tag (#3503, reported by @pleasantone).
- SpoolBuddy restored an old tag or weight after reconnecting (#3692, reported and contributed by @user01010111 in #3713). Needs the updated daemon.
- SpoolBuddy never showed a settled weight as stable (#3691, reported by @user01010111). Needs the updated daemon.

**Drying, smart plugs and notifications:**

- Auto-drying never dried the H3C's AMS 3H (#3892). It now dries it from its two dryer slots, with the dryer's own humidity.
- Auto-off cut the printer's power during an AMS drying cycle (#3660, reported by @worried-networking).
- A drying cycle cut off by a power loss switched the plug off again when the printer came back (#3662, reported by @worried-networking).
- The MQTT smart plug service could flood the log with an endless reconnect loop (#3747, reported and contributed by @MichelFR in #3766).
- Smart plug buttons looked usable without the permission for them (#3855, reported by @paulleonartcalvo).
- A restart sent low-filament alerts again (#3877, reported by @pegoto).

**Archives, projects, billing and backup:**

- The archive purge removed favourites (#3700, reported by @user01010111).
- A project's Activity Timeline showed nothing for a file printed again (#3673, reported and contributed by @Thomansky in #3710).
- A project card's menu was cut off at the bottom of a short card (#3739, reported by @balin77).
- Print Activity lost historical prints when a date range grew past seven days (#3695, reported and contributed by @user01010111 in #3705).
- Deposits could not partly repay a negative balance (#3684, reported and contributed by @user01010111 in #3688).
- Batch edits could not clear the project, due date and notes (#3698, reported and contributed by @user01010111 in #3717).
- A backup could damage a live SQLite database, and a backup and a restore could run into each other (#3309, reported and contributed by @Thomansky in #3372).
- Weekly local backups never ran on an install restarted within a week (#3810, reported by @pleasantone).
- Full restores left folders that were empty at backup time as they were (#3694, reported and contributed by @user01010111 in #3708).

**Virtual printers:**


- A virtual printer whose address was not up yet at startup never started (#3687, reported by @Eifel-Joe).
- A slicer whose clock was a little behind could not connect to a virtual printer.
- A virtual H2C reported the wrong model to the slicer. See **Before you update**.
- The virtual printer help texts named the old modes.

**Users, settings and interface:**

- OIDC autologin could loop after a failed sign-in, and Firefox could not finish it (#3863, reported and contributed by @Tomat0r in #3871).
- Entering a token on the Network settings saved it again every second (#3809).
- User and group management permissions looked delegable to non-admins (#3729).
- Tall dialogs could not scroll on short screens or with the phone keyboard open (#3664, reported by @gabrielalberton).
- The interface crashed when the browser translated the page (#3647, reported by @balin77).
- About 400 texts hardcoded in English and 193 texts missing from every language are translated, and the language check catches new ones (#3638, #3631, reported by @mohan456-wqs, Simplified Chinese contributed in #3637).
- German: one word for each part of the printer, "Sie" throughout, and natural progress messages (#3734, contributed by @scroom in #3746, #3775, #3791, #3798 and #3807).

**Development:**

- Frontend tests failed now and then (#3893, reported by @pegoto).
- Backend tests wrote into the checkout (#3884, reported by @pleasantone).

**Security**

- **React Router 7.18.7, and patched `minimatch`, `ws` and `cross-spawn`** - the `matchPath` ReDoS runs in the browser against the app's own routes; the rest need server rendering or are build and test tooling only.
- **DOMPurify 3.5.1** - its fixes are in a mode Bambuddy does not use; updated so the audit is clean.
- **Slicer sidecar images: dependency updates and no build tools in the image** (#3530, reported and fixed by @pleasantone) - multer, body-parser, path-to-regexp and qs, reachable through the sidecar API. Needs the updated sidecar images.

**Merged community PRs in this release**

- #3270 by @drkostas - multi-colour slices use both nozzles.
- #3372 by @Thomansky - safe SQLite backups, one backup or restore at a time.
- #3440 by @0xCyberFortress - duplicate queued and printing jobs.
- #3539 by @Keybored02 - temperature auto-off can wait for the bed.
- #3549 by @Keybored02 - the inventory CSV export contains every spool field.
- #3567 by @paulleonartcalvo - limit which filaments a group may print with.
- #3586 by @bobomb - remaining weight to the H3C and P3C.
- #3588 by @balin77 - plate changer count.
- #3589 by @balin77 - a file or job can clear its own plate.
- #3601 by @abezukor - who sent the job, in print notifications.
- #3604 by @paulleonartcalvo - reprints charged at their spools.
- #3605 by @paulleonartcalvo - charging policy.
- #3618 by @balin77 - filament override from the inventory.
- #3622 by @balin77 - the To do list.
- #3625 by @balin77 - interface language per user.
- #3626 by @balin77 - Add Spool starts with the last spool.
- #3627 by @balin77 - Loaded Filament First.
- #3630 by @balin77 - network Brother QL label printing.
- #3637 by @mohan456-wqs - missing texts, Simplified Chinese.
- #3643 by @balin77 - version groups as one card.
- #3653 by @Eifel-Joe - backup switch split on multi-filament prints.
- #3654 by @Eifel-Joe - backup switch split of a cancelled print.
- #3667 by @loidolt - project labels.
- #3672 by @loidolt - choose which spool an RFID tag belongs to.
- #3688 by @user01010111 - deposits partly repay a negative balance.
- #3690 by @user01010111 - inside-out 3MF models in the 3D preview.
- #3704 by @brandonvincitore - subtype stored once.
- #3705 by @user01010111 - Print Activity keeps historical prints.
- #3706 by @user01010111 - G-code preview moves, comments and filament switches.
- #3708 by @user01010111 - full restores clear empty folders.
- #3710 by @Thomansky - project timeline per print.
- #3713 by @user01010111 - SpoolBuddy state after reconnecting.
- #3716 by @user01010111 - usage with absolute extrusion.
- #3717 by @user01010111 - batch edits can clear fields.
- #3719 by @Marceltov - API keys in a header on the camera routes.
- #3720 by @pleasantone - SpoolBuddy reads OpenTag3D, OpenSpool and FilaMan tags.
- #3732 by @MichelFR - Home Assistant MQTT discovery.
- #3746 by @scroom - German: common strings.
- #3749 by @balin77 - Job Waiting names what is short.
- #3750 by @balin77 - catalog colours ordered by colour.
- #3757 by @JnRDesign - copy a spool several times.
- #3766 by @MichelFR - MQTT smart plug reconnect loop.
- #3772 by @pleasantone - one service for spool assignments.
- #3773 by @pleasantone - spool presence in a slot.
- #3774 by @pleasantone - SpoolBuddy pending load.
- #3775 by @scroom - German: "Sie" for pronouns.
- #3776 by @tukutt - project file status.
- #3779 by @HSGEV - nozzle temperature range from the preset.
- #3783 by @JnRDesign - material type on queue cards.
- #3784 by @JnRDesign - Assign Spool search focus.
- #3785 by @JnRDesign - archive page controls at the top.
- #3791 by @scroom - German: "Sie" for imperatives.
- #3793 by @JnRDesign - printer timelapse kept with a layer timelapse.
- #3798 by @scroom - German: status messages.
- #3807 by @scroom - German: bed, plate, slot and plate clearing.
- #3821 by @tdabasinskas - MCP endpoint.
- #3833 by @texiun - Brother DK-11201 die-cut labels.
- #3844 by @JnRDesign - H3C K profiles per nozzle.
- #3858 by @mbillow - add a filament in the Slice dialog.
- #3864 by @paulleonartcalvo - filament tables and colours from Bambu Studio.
- #3867 by @JnRDesign - Pushover sound.
- #3871 by @Tomat0r - Firefox OIDC sign-in.
- #3885 by @s0berate - AMS Drying Complete notifications.
- #3894 by @pegoto - add a finished slice to the queue from its toast.
- #3896 by @pegoto - names and links for external inputs.
- #3897 by @pegoto - filament settings per slot.
- #3905 by @bucketphobia - File Manager draws 200 files at a time.
- #3910 by @paulleonartcalvo - drying settings per filament.
- #3912 by @paulleonartcalvo - drying popover with the dryer's slots.
- #3914 by @mbillow - mixed-colour files from Bambu Studio.
- #3916 by @paulleonartcalvo - catalogue colours listed once.
- #3924 by @mbillow - slice and tune mixed-colour projects.
- #3937 by @MorganMLGman - Brother QL-600 and DK-11209 labels.

**Thanks**

To everyone who requested, reported, captured logs, or contributed: @0xCyberFortress, @abezukor, @aidan-gibson, @apizz, @Arn0uDz, @ASR-Fabs, @balin77, @bartweimer, @bigun27, @bobomb, @brandonvincitore, @brianharwell, @bucketphobia, @davidc, @doncaruana, @drkostas, @DSan86, @Eifel-Joe, @embed-3d, @EmcetPL, @FKainka, @gabrielalberton, @GennPen, @githubuser853, @guntars-rakitko, @HappyPuppy21, @HSGEV, @IROKILLER, @jfm-GH, @jimparis, @jinjiangz, @jkalousek, @JnRDesign, @johanlyngsoe, @Keybored02, @Korazu, @loidolt, @lumduan, @Marceltov, @mbillow, @mgeorgieff, @mgera-git, @MichelFR, @mohan456-wqs, @MorganMLGman, @NeighborGeek, @ojimpo, @paulleonartcalvo, @pegoto, @pike00, @pleasantone, @praxisV, @qianmao, @RafalHo, @reapola, @s0berate, @SaadShaya7, @Sawtaytoes, @scroom, @seh-len, @simonkreuchauff-oss, @sstangle73, @sudo-apt-get-rekt, @superflyer11, @tdabasinskas, @texiun, @tgregory86, @theomichail, @Thomansky, @timdonovanuk, @Tomat0r, @tukutt, @user01010111, @worried-networking.

---
**Sponsors**

Bambuddy is sustainable thanks to people who put their money where their use is. If this release saved you time or kept your farm running, the project runs on recurring contributions - there's no paid tier, no telemetry, no upsell, just sustainable maintenance.

- GitHub Sponsors (recurring, 5 tiers from $5/mo to $300/mo) - https://github.com/sponsors/maziggy
- Ko-fi (one-time or recurring) - https://ko-fi.com/maziggy

## 1.4.0-jbo.5

**Bambuddy 1.4.0**

**What this is**

1.4.0 is a big release: 62 new features, 12 changes, 103 fixes and three security updates. 73 community pull requests went in, and 74 people are credited for requests, reports, logs and code.

Much of the work doesn't show on screen. Close to two full weeks of this cycle went into the code alone, with no new features: making the backend sturdier, fixing what that turned up, and testing it. The test suites grew with it, to about 19,100 backend and 6,900 frontend tests, up from about 15,900 and 5,500 in 1.3.2.

The headline is **support for the Bambu Lab P3C** and its seven-slot AMS 3P, next to a long list of work for the H3C: K profiles per rack nozzle, nozzle offset calibration, slot colours, Unload all, remaining weight on the printer and the AMS on an AMS 3H input. **Virtual printers know who sent a file**: every user gets a personal access code for the slicer, and uploads now land in the File Manager instead of the archive. Shared and unattended farms get a **To do** list of everything the queue waits on, plate changers with a plate count, files that clear their own plate, **Loaded Filament First**, job labels for order numbers and filament limits per group. Bambuddy also gets an **MCP endpoint** for AI assistants, **Home Assistant MQTT discovery**, **network Brother QL label printing**, a **charging policy** with energy and printer wear, **AMS drying with each filament's own Bambu Studio settings**, and it prints and slices **mixed-colour files from Bambu Studio**.

New tables and columns are added automatically on both SQLite and PostgreSQL. There are no breaking API changes; a few behaviours change, see **Before you update**.

If you are coming from 1.3.1 or earlier, read the 1.3.2 release notes first; their upgrade callouts apply to you as well.

**Before you update**

- **Virtual printers in Archive mode become File Manager mode.** A virtual printer used to archive every file the slicer sent before it printed. Uploads now go to the File Manager (a shared **Virtual Printer** folder by default), and the archive gets the file when it prints. Virtual printers switch over on upgrade; existing archives stay. In **Review** mode, pending uploads now wait at the top of the File Manager page, and approving needs `library:upload` as well as `queue:create`.

- **A virtual H2C of the 2026 kind (O1C2, serials starting 31B8B) gets a new serial.** Add it in the slicer again once.

- **Update the slicer sidecar images.** They keep tree supports and the prime tower with Bambu Studio (#3825), slice for a High Flow nozzle (#3136), report a multi-colour print's whole filament (#3764) and close the sidecar dependency advisories (#3530).

- **Update the SpoolBuddy daemon** to get the latest tag and weight after a reconnect (#3692) and a settled weight shown as stable (#3691).

- **Native installs need Node.js 22.12 or later.** The installer installs Node.js 22 when it finds an older one; `update.sh` and `update_macos.sh` only warn, and the build still runs, since the release ships the built frontend. Docker and Windows are not affected.

- **A job for one specific printer is refused when its file was sliced for another model (#3843).** This was only checked for "Any model" jobs. Such a job already in the queue waits with the reason until it is moved.

- **With billing on, a reprint is charged at the spools it prints with (#3580)**, not at the archive's first price. The new charging policy (#3581) leaves charges as before until you change it.

- **Existing installs get new default colours in the colour catalogue (#3850).** They are only added, never changed, and a default you delete does not come back.

- **The interface language is now chosen per browser** in the account menu (#3623). The picker under **Settings > General** is now **SpoolBuddy display language**.

- **OpenTag3D tags written as "PETG-", "PLA-C" or "TPU 9"** by SpoolBuddy's Write Tag read as the base material now; write them again to get the full material (#3754).

---

**How to update**

**Docker**

```bash
docker compose pull
docker compose up -d
```

**Native install - recommended path**

```bash
sudo BRANCH=main /opt/bambuddy/install/update.sh
```

**Native install - manual path**

```bash
sudo systemctl stop bambuddy
cd /opt/bambuddy
sudo -u bambuddy git fetch --prune --tags --force origin
sudo -u bambuddy git checkout main
sudo -u bambuddy git reset --hard origin/main
sudo /opt/bambuddy/venv/bin/pip install -r requirements.lock
cd frontend && sudo npm i
sudo systemctl start bambuddy
```

**Windows install**

Download `bambuddy-1.4.0-windows-x64-setup.exe` from this release page (or the unversioned `bambuddy-windows-x64-setup.exe` alias). Existing Windows installs upgrade in place via the in-app Install Update flow.

---

**New**

**Printers:**

- **Bambu Lab P3C support** (#3737, requested by @Arn0uDz, support package by @timdonovanuk) - model detection, camera, firmware updates, chamber temperature, door sensor, airduct mode, maintenance tasks, and the AMS 3P with its seven slots, the PrintTool rack and the seven external inputs.
- **The H3C and P3C show a spool's remaining weight from the inventory** (#3585, requested and contributed by @bobomb in #3586) - assigning a spool sends the slot its size and remaining weight, as Bambu Studio does.
- **Unload all AMS 3H slots at once on the H3C** (#3531, requested by @Korazu) - one button on the AMS 3H card, the same command as the touchscreen's.
- **A name and a link for each external spool input** (#3874, requested by @ASR-Fabs, contributed by @pegoto in #3896) - name the feeder, buffer or dryer on an input, with an **Open** link to its page.
- **BIQU Panda Breath on the printer card** (#1466, requested by @embed-3d) - over MQTT with firmware 1.0.4 or later: chamber temperature, on/off, mode and target. Not tested on a real device yet.
- **A smart plug's temperature auto-off can wait for the bed** (#3464, requested by @EmcetPL, contributed by @Keybored02 in #3539).
- **Drying settings per filament from Bambu Studio's profiles** (#3892, requested and contributed by @paulleonartcalvo in #3910) - a spool dries at its own filament's temperature and time per AMS type; a mixed AMS dries at the lowest temperature for the longest time.
- **The drying popover shows the dryer's slots and takes its settings from the drying plan** (#3892, requested and contributed by @paulleonartcalvo in #3912) - each spool's temperature and last drying, a warning when the chosen temperature is too high for a spool, a spool dried without loading it, and a status view with Stop and Change while it dries.

**Queue and printing:**

- **A To do list of what the queue waits on** (#3615, requested and contributed by @balin77 in #3622) - plates to clear, filament to load, spools too short, staged jobs and plate changers to refill, grouped by printer, with the actions right in the list.
- **Optionally run queued jobs whose filament is loaded first, with a maximum wait** (#3587, requested and contributed by @balin77 in #3627) - **Settings > Workflow > Queue & Dispatch > Loaded Filament First**, off by default.
- **A file or a print job can clear its own plate** (#3576, requested and contributed by @balin77 in #3589) - such a job starts the next one without a plate confirmation.
- **A plate changer's plates are counted per printer** (#3575, requested and contributed by @balin77 in #3588) - at 0 the queue sends the printer nothing, and **Plate Changer Empty** is notified.
- **Queue jobs can carry a label, such as an order number** (#3847, requested by @qianmao) - shown on the card, filterable, and carried into the print log.
- **Duplicate queued and printing jobs** (#3441, requested and contributed by @0xCyberFortress in #3440).
- **A job with alternatives shows its plate and colours in the queue** (#3846, requested by @qianmao).
- **Material type on queue cards** (#3742, requested by @jkalousek, contributed by @JnRDesign in #3783).
- **The queue's preheat and heat soak show on the printer card, the queue and the Cam Wall, with Start now** (#3839, requested by @pegoto).
- **The queue can read the AMS spools loaded during a print before the next job** (#3131, requested by @Thomansky) - off by default.
- **Filament override from the inventory, with a stock hint** (#3590, requested and contributed by @balin77 in #3618) - queue a job for a colour still on the shelf; it waits until the spool is loaded.
- **Print mixed-colour files from Bambu Studio** (#3901, requested and contributed by @mbillow in #3914) - P3C and H3C mixes print with Bambu Studio's mapping, and the dialogs list each plate's mixes and their recipes.
- **Print notifications can name who sent the job** (#3584, requested and contributed by @abezukor in #3601) - `{submitted_by}`, and `{submitted_by_email}` once an admin allows it.
- **Choose which notifications get the camera photo** (#2877, requested by @HappyPuppy21).
- **Pushover notifications can play a chosen sound** (#1637, requested by @brianharwell, contributed by @JnRDesign in #3867).
- **AMS Drying Complete notifications** (#3714, requested and contributed by @s0berate in #3885) - off by default; with the duration and target temperature when known. A stopped or power-interrupted cycle sends none.

**Slicing:**

- **Multi-colour slices use both nozzles on an H2D or X2D** (#3224, contributed by @drkostas in #3270).
- **Slicing and printing on an H2D or X2D with two nozzle sizes, and a nozzle choice per filament** (#3814, requested by @pegoto) - with two nozzles of the same size, a plate of one filament goes to the nozzle that has it loaded.
- **Filament settings per slot in the Slice dialog** (#3878, requested and contributed by @pegoto in #3897) - nozzle temperatures, flow ratio, retraction and max volumetric speed per slot, or the file's own.
- **Add a filament in the Slice dialog** (#3826, requested and contributed by @mbillow in #3858) - for example a PLA support interface on a PETG print.
- **Slice and tune Bambu Studio mixed-colour projects** (#3919, requested and contributed by @mbillow in #3924) - a preset per physical filament only, with each mix tunable for the slice.
- **Add a finished slice to the queue from its toast** (#3880, requested and contributed by @pegoto in #3894) - and a print dialog option to remove the sliced file from the library once it prints.

**Virtual printers:**

- **Personal access codes show who sent a file to a virtual printer** (#1430) - each user's own code, entered in the slicer instead of the virtual printer's, makes the files and queue jobs theirs.
- **A Connect slicer page for users without Settings access** (#3602, requested by @paulleonartcalvo) - their access code, the virtual printers they may use and the CA certificate.
- **A script adds the virtual printer certificate to the slicers** - for Windows (it re-adds it after every slicer update) and Linux / macOS.
- **A virtual printer can be an H3C** (#3442, requested by @mgera-git).

**Inventory, SpoolBuddy and labels:**

- **Print spool and project labels straight on a network Brother QL label printer** (#3612, requested and contributed by @balin77 in #3630) - QL-800, QL-810W and QL-820NWB.
- **Brother QL die-cut labels** (#3829, requested and contributed by @texiun in #3833) - DK-11201, 29 x 90 mm.
- **Brother QL-600 and DK-11209 labels** (#3928, requested and contributed by @MorganMLGman in #3937) - the QL-600 is USB only and needs a bridge serving it on TCP port 9100.
- **Project labels for the bag or box of finished parts** (#3655, requested and contributed by @loidolt in #3667).
- **Look up spools on 3D Filament Profiles, with store prices and a Reorder link** (#2981, requested by @apizz) - by barcode, id or link, with each user's own account.
- **Choose which spool an RFID tag belongs to** (#3658, requested and contributed by @loidolt in #3672).
- **SpoolBuddy reads OpenTag3D, OpenSpool and FilaMan tags for Quick Add** (#3657, requested and contributed by @pleasantone in #3720).
- **A SpoolBuddy device can have the spool it holds assigned to the AMS slot it is loaded into** (#3756, requested and contributed by @pleasantone in #3772, #3773 and #3774).
- **Add Spool starts with your last spool and lists the brand's colours and empty spools first** (#3619, requested and contributed by @balin77 in #3626).
- **Add Spool can order the catalog colours by colour** (#3633, requested and contributed by @balin77 in #3750).
- **Copy a spool several times at once, and the whole Quick Add row is the switch** (#3748, requested and contributed by @JnRDesign in #3757).
- **A spool's nozzle temperature range is filled in from its slicer preset** (#3769, requested and contributed by @HSGEV in #3779).
- **Assign Spool opens with the search box ready** (#3093, requested by @githubuser853, contributed by @JnRDesign in #3784) - with a mouse only, never on the kiosk.
- **The inventory CSV export contains every spool field** (#3324, requested by @tgregory86, contributed by @Keybored02 in #3549).
- **Bambu TPU 75A(2.85mm), Bambu PLA Palette and Generic TPU(2.85mm) in the spool form, and Bambu Studio's colours in the colour catalogue** (#3850, requested and contributed by @paulleonartcalvo in #3864) - 167 Bambu Lab colours added, generated from Bambu Studio's profiles.
- **An AMS backup switch on a multi-filament print is shared out between the spools** (#3650, requested and contributed by @Eifel-Joe in #3653).

**Users, billing and integrations:**

- **An MCP endpoint for AI assistants** (#3818, requested and contributed by @tdabasinskas in #3821) - off by default, at `/mcp`, signed in with an API key and limited exactly as the key is.
- **A Home Assistant notification provider can run any Home Assistant action** (#2778, from #1016 requested by @IROKILLER) - a new **Action** mode sends the Data (JSON) as the service call, for example to turn the lights off when a print finishes.
- **Home Assistant finds the printers on its own over MQTT** (#3724, requested and contributed by @MichelFR in #3732) - **Home Assistant discovery** under MQTT Publishing, off by default, read-only.
- **Limit which filaments a group may print with** (#3522, requested and contributed by @paulleonartcalvo in #3567).
- **A charging policy: print charges can include energy and printer wear** (#3581, requested and contributed by @paulleonartcalvo in #3605).
- **Every user can choose the interface language** (#3623, requested by @balin77) - see **Before you update**.
- **API keys in a header on the camera snapshot and stream routes** (#3707, requested and contributed by @Marceltov in #3719).
- **Saudi riyal (SAR) as a cost currency** (#3845, requested by @bucketphobia).

**Projects, archives, File Manager and maintenance:**

- **A project's files show what is printing, queued and failed, not only what is done** (#3745, requested and contributed by @tukutt in #3776).
- **A version group is one card in the File Manager** (#3628, requested and contributed by @balin77 in #3643).
- **Archive page controls above the results** (#3079, requested by @Arn0uDz, contributed by @JnRDesign in #3785).
- **Maintenance tasks can be due after a number of prints or grams of filament** (#3086, requested by @GennPen, grams suggested by @aidan-gibson).

**Changed**

- **The File Manager opens quickly on a large library** (#3903, contributed by @bucketphobia in #3905) - the grid and list draw 200 files at a time: 0.3 s instead of 4.2 s for 9,560 files.
- **The Windows installer is code-signed** - with the SignPath Foundation's certificate (free code signing provided by SignPath.io), so Windows no longer reports an unknown publisher. SmartScreen may still warn on the first signed releases. See the [code signing policy](https://bambuddy.cool/code-signing.html).
- **Settings > Workflow is split into four sub-tabs** - Queue & Dispatch, Printing, Filament Matching, and Slicer & Pipelines.
- **Virtual printers put uploads in the File Manager, not the archive** - see **Before you update**.
- **A queue virtual printer shows where its jobs go, and its target can be cleared** - back to **Any available [model]**.
- **Virtual printer cards start collapsed.**
- **Native installs need Node.js 22.12 or later** - see **Before you update**.
- **With billing on, a reprint is charged at the spools it prints with** (#3580, requested and contributed by @paulleonartcalvo in #3604).
- **The "job assigned" notification is sent once the job can start on its printer** (#3522, contributed by @paulleonartcalvo in #3567).
- **Weight syncs from the AMS keep a weight that already matches the printer** (#3585, contributed by @bobomb in #3586) - no more 965 g written back as 960 g.
- **Groundwork for assigning a spool to the AMS slot it is loaded into** (#3756, contributed by @pleasantone in #3772 and #3773).
- **An empty AMS 3H or AMS 3P slot shows the spool on its external input** (#3927, requested by @jfm-GH) - a spool drying in a slot without being fed in no longer reads Empty; it shows marked Ext, as in Bambu Studio.

**Fixes**

**Queue, printing and printers:**

- H3C and P3C jobs went out without nozzle offset calibration (#3886, reported by @pegoto). They now get it, as from Bambu Studio.
- A queued job the printer refused right after the print command was sent again (#3886, reported by @pegoto). It now fails at once with the printer's error.
- A file sliced for another model could be printed on one specific printer, and an A1 file drove a P1S's toolhead into the corner (#3843, reported by @sstangle73).
- An H2C refused jobs sliced for the nozzle on its fixed left hotend (#3803, reported by @mgeorgieff).
- A printer in maintenance mode still got queue jobs pinned to it, for example from a Virtual Printer in Queue mode, and an Auto On plug even switched it on (#3922, reported by @worried-networking). Such a job now waits until maintenance ends.
- A printer could stay offline after an MQTT drop until Bambuddy was restarted (#3946, reported by @bartweimer). The connection watchdog now rebuilds it, and failed reconnects are logged.
- Memory kept growing on a long-running install, by 65-95 MiB a day (#3834, reported by @doncaruana). The Docker image and native installs now limit glibc's memory arenas, and Bambuddy opts out of transparent huge pages for itself.
- A staged job switched to Schedule never started at its time (#3819, reported by @DSan86).
- A job queued with alternatives showed only on the first model's printer cards (#3815, reported by @pegoto).
- Queued jobs printed in the wrong colour: a Force color match tick was cleared without notice, and a tray of the sliced preset won in any colour (#3733, reported by @simonkreuchauff-oss).
- Auto-mapping gave a slot the first tray of its type instead of the nearest colour (#3917, reported by @mbillow).
- Enforce color held a job forever over a colour difference no eye can see (#3763, reported by @balin77).
- A forced-colour job edited onto one or several printers looked set to a spool it would not print with, or dropped the spool picked per printer (#3711, reported by @NeighborGeek).
- A job waiting for a spool that is too short can now be printed anyway (#3659, reported by @balin77).
- The Queue Job Waiting notification for a short spool said `filament_short` (#3642, reported and contributed by @balin77 in #3749).
- A queue preheat right after a cancelled one left an H3C's chamber cold (#3839, reported by @pegoto).
- Short queued jobs overlapped on the queue Timeline; it now also zooms to 2, 6 or 12 hours (#3796, reported via the in-app form).
- A printer whose file service hung was worn out by upload retries until it answered "421 too many connections" (#3790, reported by @superflyer11).
- Uploads to the printer ran in FTP ASCII mode (#3853, reported by @lumduan). No known printer was affected; the upload now asks for binary mode.
- A printer card showed Offline before its status had loaded (#3570, reported by @pike00).
- The AMS 3P card made the Printers page scroll sideways on a phone (#3899, reported by @mbillow). Its seven slots are now staggered in two rows, as on the unit.
- On a phone, the Printers page header wrapped the next-available time, and Pause/Stop did not line up with the controls (#3663, reported by @mohan456-wqs).
- Cam Wall tiles and the stream overlay went black for a moment every minute (#3837, reported by @pegoto).
- A P1S timelapse was not attached when the card could not be read at print start (#3788, reported by @sstangle73).
- The printer's timelapse was lost when an external camera recorded a layer timelapse (#3787, reported and contributed by @JnRDesign in #3793).
- A camera stream that would not stop was never logged. Found by CodeQL.

**Slicing and previews:**

- Files sliced in Bambuddy could not be opened in Bambu Studio, and sliced plates after the first lost their details (#3898, reported by @seh-len). Files already in the library and archives are read repaired too.
- Server slicing with Bambu Studio turned tree supports into normal ones and dropped the prime tower (#3825, reported and fixed by @mbillow). Needs the updated sidecar images.
- Re-slicing for a printer of the other nozzle class failed when the objects could not be arranged, for example a 240 mm part from an A1 for the X2D (#3945, reported by @johanlyngsoe). It is now retried with the original layout.
- A slice for a printer with a High Flow nozzle made the printer warn that the nozzle does not match (#3136, reported by @jinjiangz and @sudo-apt-get-rekt). The Slice dialog has a **Nozzle flow** choice; needs the updated sidecar images.
- The Slice dialog greyed out the slot an unsliced project actually prints with, and a whole job could slice as ABS (#3797, reported by @praxisV).
- A support filament picked in the Slice dialog was replaced before the slice (#3736, reported by @FKainka).
- Slicing a 3MF with its mesh in 3D/3dmodel.model took gigabytes of memory and lost its painted filaments (#3792, reported by @sstangle73).
- A multi-colour slice reported only the first filament's grams (#3764, reported by @Marceltov).
- Editing a Bambu Cloud preset broke the pipelines, AMS slots, spools and Spoolman spools that used it, because the edit saves a new copy under a new id (#3930, reported by @johanlyngsoe). They now follow the new copy, and the Slice dialog no longer applies a pipeline whose preset is gone.
- Open in Slicer handed OrcaSlicer an STL as `.stl.3mf` (#3849, reported by @bigun27).
- The 3D and G-code previews drew a 256 mm bed for most files (#3813, reported by @pegoto).
- The G-code preview mishandled relative moves, arcs and trailing comments, and shared filaments 15 and 16 (#3696, #3697, #3699, reported and contributed by @user01010111 in #3706).
- Source 3MF models showed inside out in the 3D preview (#3674, reported and contributed by @user01010111 in #3690).

**AMS, inventory and Spoolman:**

- Configure AMS Slot listed a filament's colours twice (#3915, reported and contributed by @paulleonartcalvo in #3916).
- An AMS on an H3C's AMS 3H input showed its active slot on the AMS 3H, and usage could go to the wrong spool (#3906, reported by @reapola).
- AMS 3H drying marked every spool in the unit as dried (#3891, reported by @paulleonartcalvo).
- Load, Unload and Unload all were refused on the P3C's AMS 3P (#3737, reported by @timdonovanuk).
- Assigning a spool to a configured H3C slot left the slot's old colour (#3767, reported by @guntars-rakitko).
- A clear spool assigned to an empty AMS slot showed a black swatch in its hover card (#3434).
- K profiles on an H3C are kept per rack nozzle, and the slot dialog lists the profiles of the nozzle the slot feeds (#3828, reported and contributed by @JnRDesign in #3844).
- A spool's stored K profile could be hidden, impossible to clear and re-applied at every RFID read (#3857, reported by @pleasantone).
- A Bambu spool's own slicer preset was lost every time it was loaded (#3514, reported by @pleasantone).
- Assigning a spool on an offline printer said the slot was configured, and never configured it (#3771, reported by @pleasantone).
- Assigning a spool to a printer that doesn't exist was stored (#3770, reported by @pleasantone).
- Saving a spool wiped its nozzle temperature range (#3768, reported by @HSGEV).
- A decimal scale weight broke the inventory list (#3799, reported by @Sawtaytoes).
- A used-up spool without RFID showed as full on the printer card (#3738, reported by @balin77).
- Imported filament profiles were missing from a spool's per-nozzle preset picker (#3731, reported by @theomichail).
- Add Spool could store a subtype twice, as in "PLA Basic Basic" (#3671, reported and contributed by @brandonvincitore in #3704).
- A spool that ran out mid-print was charged again on top of its backup (#3860, reported by @RafalHo).
- A failed print charged half a spool to a support filament it barely used (#3939, reported by @davidc). A filament the slicer weighs at 0.00 g is now mapped and charged nothing, and the X2D no longer stops with "Failed to get AMS mapping table".
- Filament on an AMS-HT was charged to no spool when the print was started on the printer (#3947, reported by @davidc).
- A print whose spool was empty when it started was charged twice (#3840, reported by @ojimpo).
- Filament use of an external-spool print on an A2L or H2S could go to an empty AMS slot (#3832, reported by @SaadShaya7).
- A finished print after a backup spool switch charged the backup spool too little (#3322, reported by @jimparis).
- A cancelled print after a backup spool switch was shared out differently by the two inventories (#3652, reported and contributed by @Eifel-Joe in #3654).
- Filament usage was wrong with absolute extrusion when a print stopped or was split between spools (#3693, reported and contributed by @user01010111 in #3716).
- OpenTag3D tags cut a material longer than 5 characters (#3754, reported by @pleasantone). See **Before you update**.
- A cancelled or forgotten SpoolBuddy tag write wrote the next tag (#3503, reported by @pleasantone).
- SpoolBuddy restored an old tag or weight after reconnecting (#3692, reported and contributed by @user01010111 in #3713). Needs the updated daemon.
- SpoolBuddy never showed a settled weight as stable (#3691, reported by @user01010111). Needs the updated daemon.

**Drying, smart plugs and notifications:**

- Auto-drying never dried the H3C's AMS 3H (#3892). It now dries it from its two dryer slots, with the dryer's own humidity.
- Auto-off cut the printer's power during an AMS drying cycle (#3660, reported by @worried-networking).
- A drying cycle cut off by a power loss switched the plug off again when the printer came back (#3662, reported by @worried-networking).
- The MQTT smart plug service could flood the log with an endless reconnect loop (#3747, reported and contributed by @MichelFR in #3766).
- Smart plug buttons looked usable without the permission for them (#3855, reported by @paulleonartcalvo).
- A restart sent low-filament alerts again (#3877, reported by @pegoto).

**Archives, projects, billing and backup:**

- The archive purge removed favourites (#3700, reported by @user01010111).
- A project's Activity Timeline showed nothing for a file printed again (#3673, reported and contributed by @Thomansky in #3710).
- A project card's menu was cut off at the bottom of a short card (#3739, reported by @balin77).
- Print Activity lost historical prints when a date range grew past seven days (#3695, reported and contributed by @user01010111 in #3705).
- Deposits could not partly repay a negative balance (#3684, reported and contributed by @user01010111 in #3688).
- Batch edits could not clear the project, due date and notes (#3698, reported and contributed by @user01010111 in #3717).
- A backup could damage a live SQLite database, and a backup and a restore could run into each other (#3309, reported and contributed by @Thomansky in #3372).
- Weekly local backups never ran on an install restarted within a week (#3810, reported by @pleasantone).
- Full restores left folders that were empty at backup time as they were (#3694, reported and contributed by @user01010111 in #3708).

**Virtual printers:**


- A virtual printer whose address was not up yet at startup never started (#3687, reported by @Eifel-Joe).
- A slicer whose clock was a little behind could not connect to a virtual printer.
- A virtual H2C reported the wrong model to the slicer. See **Before you update**.
- The virtual printer help texts named the old modes.

**Users, settings and interface:**

- OIDC autologin could loop after a failed sign-in, and Firefox could not finish it (#3863, reported and contributed by @Tomat0r in #3871).
- Entering a token on the Network settings saved it again every second (#3809).
- User and group management permissions looked delegable to non-admins (#3729).
- Tall dialogs could not scroll on short screens or with the phone keyboard open (#3664, reported by @gabrielalberton).
- The interface crashed when the browser translated the page (#3647, reported by @balin77).
- About 400 texts hardcoded in English and 193 texts missing from every language are translated, and the language check catches new ones (#3638, #3631, reported by @mohan456-wqs, Simplified Chinese contributed in #3637).
- German: one word for each part of the printer, "Sie" throughout, and natural progress messages (#3734, contributed by @scroom in #3746, #3775, #3791, #3798 and #3807).

**Development:**

- Frontend tests failed now and then (#3893, reported by @pegoto).
- Backend tests wrote into the checkout (#3884, reported by @pleasantone).

**Security**

- **React Router 7.18.7, and patched `minimatch`, `ws` and `cross-spawn`** - the `matchPath` ReDoS runs in the browser against the app's own routes; the rest need server rendering or are build and test tooling only.
- **DOMPurify 3.5.1** - its fixes are in a mode Bambuddy does not use; updated so the audit is clean.
- **Slicer sidecar images: dependency updates and no build tools in the image** (#3530, reported and fixed by @pleasantone) - multer, body-parser, path-to-regexp and qs, reachable through the sidecar API. Needs the updated sidecar images.

**Merged community PRs in this release**

- #3270 by @drkostas - multi-colour slices use both nozzles.
- #3372 by @Thomansky - safe SQLite backups, one backup or restore at a time.
- #3440 by @0xCyberFortress - duplicate queued and printing jobs.
- #3539 by @Keybored02 - temperature auto-off can wait for the bed.
- #3549 by @Keybored02 - the inventory CSV export contains every spool field.
- #3567 by @paulleonartcalvo - limit which filaments a group may print with.
- #3586 by @bobomb - remaining weight to the H3C and P3C.
- #3588 by @balin77 - plate changer count.
- #3589 by @balin77 - a file or job can clear its own plate.
- #3601 by @abezukor - who sent the job, in print notifications.
- #3604 by @paulleonartcalvo - reprints charged at their spools.
- #3605 by @paulleonartcalvo - charging policy.
- #3618 by @balin77 - filament override from the inventory.
- #3622 by @balin77 - the To do list.
- #3625 by @balin77 - interface language per user.
- #3626 by @balin77 - Add Spool starts with the last spool.
- #3627 by @balin77 - Loaded Filament First.
- #3630 by @balin77 - network Brother QL label printing.
- #3637 by @mohan456-wqs - missing texts, Simplified Chinese.
- #3643 by @balin77 - version groups as one card.
- #3653 by @Eifel-Joe - backup switch split on multi-filament prints.
- #3654 by @Eifel-Joe - backup switch split of a cancelled print.
- #3667 by @loidolt - project labels.
- #3672 by @loidolt - choose which spool an RFID tag belongs to.
- #3688 by @user01010111 - deposits partly repay a negative balance.
- #3690 by @user01010111 - inside-out 3MF models in the 3D preview.
- #3704 by @brandonvincitore - subtype stored once.
- #3705 by @user01010111 - Print Activity keeps historical prints.
- #3706 by @user01010111 - G-code preview moves, comments and filament switches.
- #3708 by @user01010111 - full restores clear empty folders.
- #3710 by @Thomansky - project timeline per print.
- #3713 by @user01010111 - SpoolBuddy state after reconnecting.
- #3716 by @user01010111 - usage with absolute extrusion.
- #3717 by @user01010111 - batch edits can clear fields.
- #3719 by @Marceltov - API keys in a header on the camera routes.
- #3720 by @pleasantone - SpoolBuddy reads OpenTag3D, OpenSpool and FilaMan tags.
- #3732 by @MichelFR - Home Assistant MQTT discovery.
- #3746 by @scroom - German: common strings.
- #3749 by @balin77 - Job Waiting names what is short.
- #3750 by @balin77 - catalog colours ordered by colour.
- #3757 by @JnRDesign - copy a spool several times.
- #3766 by @MichelFR - MQTT smart plug reconnect loop.
- #3772 by @pleasantone - one service for spool assignments.
- #3773 by @pleasantone - spool presence in a slot.
- #3774 by @pleasantone - SpoolBuddy pending load.
- #3775 by @scroom - German: "Sie" for pronouns.
- #3776 by @tukutt - project file status.
- #3779 by @HSGEV - nozzle temperature range from the preset.
- #3783 by @JnRDesign - material type on queue cards.
- #3784 by @JnRDesign - Assign Spool search focus.
- #3785 by @JnRDesign - archive page controls at the top.
- #3791 by @scroom - German: "Sie" for imperatives.
- #3793 by @JnRDesign - printer timelapse kept with a layer timelapse.
- #3798 by @scroom - German: status messages.
- #3807 by @scroom - German: bed, plate, slot and plate clearing.
- #3821 by @tdabasinskas - MCP endpoint.
- #3833 by @texiun - Brother DK-11201 die-cut labels.
- #3844 by @JnRDesign - H3C K profiles per nozzle.
- #3858 by @mbillow - add a filament in the Slice dialog.
- #3864 by @paulleonartcalvo - filament tables and colours from Bambu Studio.
- #3867 by @JnRDesign - Pushover sound.
- #3871 by @Tomat0r - Firefox OIDC sign-in.
- #3885 by @s0berate - AMS Drying Complete notifications.
- #3894 by @pegoto - add a finished slice to the queue from its toast.
- #3896 by @pegoto - names and links for external inputs.
- #3897 by @pegoto - filament settings per slot.
- #3905 by @bucketphobia - File Manager draws 200 files at a time.
- #3910 by @paulleonartcalvo - drying settings per filament.
- #3912 by @paulleonartcalvo - drying popover with the dryer's slots.
- #3914 by @mbillow - mixed-colour files from Bambu Studio.
- #3916 by @paulleonartcalvo - catalogue colours listed once.
- #3924 by @mbillow - slice and tune mixed-colour projects.
- #3937 by @MorganMLGman - Brother QL-600 and DK-11209 labels.

**Thanks**

To everyone who requested, reported, captured logs, or contributed: @0xCyberFortress, @abezukor, @aidan-gibson, @apizz, @Arn0uDz, @ASR-Fabs, @balin77, @bartweimer, @bigun27, @bobomb, @brandonvincitore, @brianharwell, @bucketphobia, @davidc, @doncaruana, @drkostas, @DSan86, @Eifel-Joe, @embed-3d, @EmcetPL, @FKainka, @gabrielalberton, @GennPen, @githubuser853, @guntars-rakitko, @HappyPuppy21, @HSGEV, @IROKILLER, @jfm-GH, @jimparis, @jinjiangz, @jkalousek, @JnRDesign, @johanlyngsoe, @Keybored02, @Korazu, @loidolt, @lumduan, @Marceltov, @mbillow, @mgeorgieff, @mgera-git, @MichelFR, @mohan456-wqs, @MorganMLGman, @NeighborGeek, @ojimpo, @paulleonartcalvo, @pegoto, @pike00, @pleasantone, @praxisV, @qianmao, @RafalHo, @reapola, @s0berate, @SaadShaya7, @Sawtaytoes, @scroom, @seh-len, @simonkreuchauff-oss, @sstangle73, @sudo-apt-get-rekt, @superflyer11, @tdabasinskas, @texiun, @tgregory86, @theomichail, @Thomansky, @timdonovanuk, @Tomat0r, @tukutt, @user01010111, @worried-networking.

---
**Sponsors**

Bambuddy is sustainable thanks to people who put their money where their use is. If this release saved you time or kept your farm running, the project runs on recurring contributions - there's no paid tier, no telemetry, no upsell, just sustainable maintenance.

- GitHub Sponsors (recurring, 5 tiers from $5/mo to $300/mo) - https://github.com/sponsors/maziggy
- Ko-fi (one-time or recurring) - https://ko-fi.com/maziggy

## 1.4.0-jbo.4

**Bambuddy 1.4.0**

**What this is**

1.4.0 is a big release: 62 new features, 12 changes, 103 fixes and three security updates. 73 community pull requests went in, and 74 people are credited for requests, reports, logs and code.

Much of the work doesn't show on screen. Close to two full weeks of this cycle went into the code alone, with no new features: making the backend sturdier, fixing what that turned up, and testing it. The test suites grew with it, to about 19,100 backend and 6,900 frontend tests, up from about 15,900 and 5,500 in 1.3.2.

The headline is **support for the Bambu Lab P3C** and its seven-slot AMS 3P, next to a long list of work for the H3C: K profiles per rack nozzle, nozzle offset calibration, slot colours, Unload all, remaining weight on the printer and the AMS on an AMS 3H input. **Virtual printers know who sent a file**: every user gets a personal access code for the slicer, and uploads now land in the File Manager instead of the archive. Shared and unattended farms get a **To do** list of everything the queue waits on, plate changers with a plate count, files that clear their own plate, **Loaded Filament First**, job labels for order numbers and filament limits per group. Bambuddy also gets an **MCP endpoint** for AI assistants, **Home Assistant MQTT discovery**, **network Brother QL label printing**, a **charging policy** with energy and printer wear, **AMS drying with each filament's own Bambu Studio settings**, and it prints and slices **mixed-colour files from Bambu Studio**.

New tables and columns are added automatically on both SQLite and PostgreSQL. There are no breaking API changes; a few behaviours change, see **Before you update**.

If you are coming from 1.3.1 or earlier, read the 1.3.2 release notes first; their upgrade callouts apply to you as well.

**Before you update**

- **Virtual printers in Archive mode become File Manager mode.** A virtual printer used to archive every file the slicer sent before it printed. Uploads now go to the File Manager (a shared **Virtual Printer** folder by default), and the archive gets the file when it prints. Virtual printers switch over on upgrade; existing archives stay. In **Review** mode, pending uploads now wait at the top of the File Manager page, and approving needs `library:upload` as well as `queue:create`.

- **A virtual H2C of the 2026 kind (O1C2, serials starting 31B8B) gets a new serial.** Add it in the slicer again once.

- **Update the slicer sidecar images.** They keep tree supports and the prime tower with Bambu Studio (#3825), slice for a High Flow nozzle (#3136), report a multi-colour print's whole filament (#3764) and close the sidecar dependency advisories (#3530).

- **Update the SpoolBuddy daemon** to get the latest tag and weight after a reconnect (#3692) and a settled weight shown as stable (#3691).

- **Native installs need Node.js 22.12 or later.** The installer installs Node.js 22 when it finds an older one; `update.sh` and `update_macos.sh` only warn, and the build still runs, since the release ships the built frontend. Docker and Windows are not affected.

- **A job for one specific printer is refused when its file was sliced for another model (#3843).** This was only checked for "Any model" jobs. Such a job already in the queue waits with the reason until it is moved.

- **With billing on, a reprint is charged at the spools it prints with (#3580)**, not at the archive's first price. The new charging policy (#3581) leaves charges as before until you change it.

- **Existing installs get new default colours in the colour catalogue (#3850).** They are only added, never changed, and a default you delete does not come back.

- **The interface language is now chosen per browser** in the account menu (#3623). The picker under **Settings > General** is now **SpoolBuddy display language**.

- **OpenTag3D tags written as "PETG-", "PLA-C" or "TPU 9"** by SpoolBuddy's Write Tag read as the base material now; write them again to get the full material (#3754).

---

**How to update**

**Docker**

```bash
docker compose pull
docker compose up -d
```

**Native install - recommended path**

```bash
sudo BRANCH=main /opt/bambuddy/install/update.sh
```

**Native install - manual path**

```bash
sudo systemctl stop bambuddy
cd /opt/bambuddy
sudo -u bambuddy git fetch --prune --tags --force origin
sudo -u bambuddy git checkout main
sudo -u bambuddy git reset --hard origin/main
sudo /opt/bambuddy/venv/bin/pip install -r requirements.lock
cd frontend && sudo npm i
sudo systemctl start bambuddy
```

**Windows install**

Download `bambuddy-1.4.0-windows-x64-setup.exe` from this release page (or the unversioned `bambuddy-windows-x64-setup.exe` alias). Existing Windows installs upgrade in place via the in-app Install Update flow.

---

**New**

**Printers:**

- **Bambu Lab P3C support** (#3737, requested by @Arn0uDz, support package by @timdonovanuk) - model detection, camera, firmware updates, chamber temperature, door sensor, airduct mode, maintenance tasks, and the AMS 3P with its seven slots, the PrintTool rack and the seven external inputs.
- **The H3C and P3C show a spool's remaining weight from the inventory** (#3585, requested and contributed by @bobomb in #3586) - assigning a spool sends the slot its size and remaining weight, as Bambu Studio does.
- **Unload all AMS 3H slots at once on the H3C** (#3531, requested by @Korazu) - one button on the AMS 3H card, the same command as the touchscreen's.
- **A name and a link for each external spool input** (#3874, requested by @ASR-Fabs, contributed by @pegoto in #3896) - name the feeder, buffer or dryer on an input, with an **Open** link to its page.
- **BIQU Panda Breath on the printer card** (#1466, requested by @embed-3d) - over MQTT with firmware 1.0.4 or later: chamber temperature, on/off, mode and target. Not tested on a real device yet.
- **A smart plug's temperature auto-off can wait for the bed** (#3464, requested by @EmcetPL, contributed by @Keybored02 in #3539).
- **Drying settings per filament from Bambu Studio's profiles** (#3892, requested and contributed by @paulleonartcalvo in #3910) - a spool dries at its own filament's temperature and time per AMS type; a mixed AMS dries at the lowest temperature for the longest time.
- **The drying popover shows the dryer's slots and takes its settings from the drying plan** (#3892, requested and contributed by @paulleonartcalvo in #3912) - each spool's temperature and last drying, a warning when the chosen temperature is too high for a spool, a spool dried without loading it, and a status view with Stop and Change while it dries.

**Queue and printing:**

- **A To do list of what the queue waits on** (#3615, requested and contributed by @balin77 in #3622) - plates to clear, filament to load, spools too short, staged jobs and plate changers to refill, grouped by printer, with the actions right in the list.
- **Optionally run queued jobs whose filament is loaded first, with a maximum wait** (#3587, requested and contributed by @balin77 in #3627) - **Settings > Workflow > Queue & Dispatch > Loaded Filament First**, off by default.
- **A file or a print job can clear its own plate** (#3576, requested and contributed by @balin77 in #3589) - such a job starts the next one without a plate confirmation.
- **A plate changer's plates are counted per printer** (#3575, requested and contributed by @balin77 in #3588) - at 0 the queue sends the printer nothing, and **Plate Changer Empty** is notified.
- **Queue jobs can carry a label, such as an order number** (#3847, requested by @qianmao) - shown on the card, filterable, and carried into the print log.
- **Duplicate queued and printing jobs** (#3441, requested and contributed by @0xCyberFortress in #3440).
- **A job with alternatives shows its plate and colours in the queue** (#3846, requested by @qianmao).
- **Material type on queue cards** (#3742, requested by @jkalousek, contributed by @JnRDesign in #3783).
- **The queue's preheat and heat soak show on the printer card, the queue and the Cam Wall, with Start now** (#3839, requested by @pegoto).
- **The queue can read the AMS spools loaded during a print before the next job** (#3131, requested by @Thomansky) - off by default.
- **Filament override from the inventory, with a stock hint** (#3590, requested and contributed by @balin77 in #3618) - queue a job for a colour still on the shelf; it waits until the spool is loaded.
- **Print mixed-colour files from Bambu Studio** (#3901, requested and contributed by @mbillow in #3914) - P3C and H3C mixes print with Bambu Studio's mapping, and the dialogs list each plate's mixes and their recipes.
- **Print notifications can name who sent the job** (#3584, requested and contributed by @abezukor in #3601) - `{submitted_by}`, and `{submitted_by_email}` once an admin allows it.
- **Choose which notifications get the camera photo** (#2877, requested by @HappyPuppy21).
- **Pushover notifications can play a chosen sound** (#1637, requested by @brianharwell, contributed by @JnRDesign in #3867).
- **AMS Drying Complete notifications** (#3714, requested and contributed by @s0berate in #3885) - off by default; with the duration and target temperature when known. A stopped or power-interrupted cycle sends none.

**Slicing:**

- **Multi-colour slices use both nozzles on an H2D or X2D** (#3224, contributed by @drkostas in #3270).
- **Slicing and printing on an H2D or X2D with two nozzle sizes, and a nozzle choice per filament** (#3814, requested by @pegoto) - with two nozzles of the same size, a plate of one filament goes to the nozzle that has it loaded.
- **Filament settings per slot in the Slice dialog** (#3878, requested and contributed by @pegoto in #3897) - nozzle temperatures, flow ratio, retraction and max volumetric speed per slot, or the file's own.
- **Add a filament in the Slice dialog** (#3826, requested and contributed by @mbillow in #3858) - for example a PLA support interface on a PETG print.
- **Slice and tune Bambu Studio mixed-colour projects** (#3919, requested and contributed by @mbillow in #3924) - a preset per physical filament only, with each mix tunable for the slice.
- **Add a finished slice to the queue from its toast** (#3880, requested and contributed by @pegoto in #3894) - and a print dialog option to remove the sliced file from the library once it prints.

**Virtual printers:**

- **Personal access codes show who sent a file to a virtual printer** (#1430) - each user's own code, entered in the slicer instead of the virtual printer's, makes the files and queue jobs theirs.
- **A Connect slicer page for users without Settings access** (#3602, requested by @paulleonartcalvo) - their access code, the virtual printers they may use and the CA certificate.
- **A script adds the virtual printer certificate to the slicers** - for Windows (it re-adds it after every slicer update) and Linux / macOS.
- **A virtual printer can be an H3C** (#3442, requested by @mgera-git).

**Inventory, SpoolBuddy and labels:**

- **Print spool and project labels straight on a network Brother QL label printer** (#3612, requested and contributed by @balin77 in #3630) - QL-800, QL-810W and QL-820NWB.
- **Brother QL die-cut labels** (#3829, requested and contributed by @texiun in #3833) - DK-11201, 29 x 90 mm.
- **Brother QL-600 and DK-11209 labels** (#3928, requested and contributed by @MorganMLGman in #3937) - the QL-600 is USB only and needs a bridge serving it on TCP port 9100.
- **Project labels for the bag or box of finished parts** (#3655, requested and contributed by @loidolt in #3667).
- **Look up spools on 3D Filament Profiles, with store prices and a Reorder link** (#2981, requested by @apizz) - by barcode, id or link, with each user's own account.
- **Choose which spool an RFID tag belongs to** (#3658, requested and contributed by @loidolt in #3672).
- **SpoolBuddy reads OpenTag3D, OpenSpool and FilaMan tags for Quick Add** (#3657, requested and contributed by @pleasantone in #3720).
- **A SpoolBuddy device can have the spool it holds assigned to the AMS slot it is loaded into** (#3756, requested and contributed by @pleasantone in #3772, #3773 and #3774).
- **Add Spool starts with your last spool and lists the brand's colours and empty spools first** (#3619, requested and contributed by @balin77 in #3626).
- **Add Spool can order the catalog colours by colour** (#3633, requested and contributed by @balin77 in #3750).
- **Copy a spool several times at once, and the whole Quick Add row is the switch** (#3748, requested and contributed by @JnRDesign in #3757).
- **A spool's nozzle temperature range is filled in from its slicer preset** (#3769, requested and contributed by @HSGEV in #3779).
- **Assign Spool opens with the search box ready** (#3093, requested by @githubuser853, contributed by @JnRDesign in #3784) - with a mouse only, never on the kiosk.
- **The inventory CSV export contains every spool field** (#3324, requested by @tgregory86, contributed by @Keybored02 in #3549).
- **Bambu TPU 75A(2.85mm), Bambu PLA Palette and Generic TPU(2.85mm) in the spool form, and Bambu Studio's colours in the colour catalogue** (#3850, requested and contributed by @paulleonartcalvo in #3864) - 167 Bambu Lab colours added, generated from Bambu Studio's profiles.
- **An AMS backup switch on a multi-filament print is shared out between the spools** (#3650, requested and contributed by @Eifel-Joe in #3653).

**Users, billing and integrations:**

- **An MCP endpoint for AI assistants** (#3818, requested and contributed by @tdabasinskas in #3821) - off by default, at `/mcp`, signed in with an API key and limited exactly as the key is.
- **A Home Assistant notification provider can run any Home Assistant action** (#2778, from #1016 requested by @IROKILLER) - a new **Action** mode sends the Data (JSON) as the service call, for example to turn the lights off when a print finishes.
- **Home Assistant finds the printers on its own over MQTT** (#3724, requested and contributed by @MichelFR in #3732) - **Home Assistant discovery** under MQTT Publishing, off by default, read-only.
- **Limit which filaments a group may print with** (#3522, requested and contributed by @paulleonartcalvo in #3567).
- **A charging policy: print charges can include energy and printer wear** (#3581, requested and contributed by @paulleonartcalvo in #3605).
- **Every user can choose the interface language** (#3623, requested by @balin77) - see **Before you update**.
- **API keys in a header on the camera snapshot and stream routes** (#3707, requested and contributed by @Marceltov in #3719).
- **Saudi riyal (SAR) as a cost currency** (#3845, requested by @bucketphobia).

**Projects, archives, File Manager and maintenance:**

- **A project's files show what is printing, queued and failed, not only what is done** (#3745, requested and contributed by @tukutt in #3776).
- **A version group is one card in the File Manager** (#3628, requested and contributed by @balin77 in #3643).
- **Archive page controls above the results** (#3079, requested by @Arn0uDz, contributed by @JnRDesign in #3785).
- **Maintenance tasks can be due after a number of prints or grams of filament** (#3086, requested by @GennPen, grams suggested by @aidan-gibson).

**Changed**

- **The File Manager opens quickly on a large library** (#3903, contributed by @bucketphobia in #3905) - the grid and list draw 200 files at a time: 0.3 s instead of 4.2 s for 9,560 files.
- **The Windows installer is code-signed** - with the SignPath Foundation's certificate (free code signing provided by SignPath.io), so Windows no longer reports an unknown publisher. SmartScreen may still warn on the first signed releases. See the [code signing policy](https://bambuddy.cool/code-signing.html).
- **Settings > Workflow is split into four sub-tabs** - Queue & Dispatch, Printing, Filament Matching, and Slicer & Pipelines.
- **Virtual printers put uploads in the File Manager, not the archive** - see **Before you update**.
- **A queue virtual printer shows where its jobs go, and its target can be cleared** - back to **Any available [model]**.
- **Virtual printer cards start collapsed.**
- **Native installs need Node.js 22.12 or later** - see **Before you update**.
- **With billing on, a reprint is charged at the spools it prints with** (#3580, requested and contributed by @paulleonartcalvo in #3604).
- **The "job assigned" notification is sent once the job can start on its printer** (#3522, contributed by @paulleonartcalvo in #3567).
- **Weight syncs from the AMS keep a weight that already matches the printer** (#3585, contributed by @bobomb in #3586) - no more 965 g written back as 960 g.
- **Groundwork for assigning a spool to the AMS slot it is loaded into** (#3756, contributed by @pleasantone in #3772 and #3773).
- **An empty AMS 3H or AMS 3P slot shows the spool on its external input** (#3927, requested by @jfm-GH) - a spool drying in a slot without being fed in no longer reads Empty; it shows marked Ext, as in Bambu Studio.

**Fixes**

**Queue, printing and printers:**

- H3C and P3C jobs went out without nozzle offset calibration (#3886, reported by @pegoto). They now get it, as from Bambu Studio.
- A queued job the printer refused right after the print command was sent again (#3886, reported by @pegoto). It now fails at once with the printer's error.
- A file sliced for another model could be printed on one specific printer, and an A1 file drove a P1S's toolhead into the corner (#3843, reported by @sstangle73).
- An H2C refused jobs sliced for the nozzle on its fixed left hotend (#3803, reported by @mgeorgieff).
- A printer in maintenance mode still got queue jobs pinned to it, for example from a Virtual Printer in Queue mode, and an Auto On plug even switched it on (#3922, reported by @worried-networking). Such a job now waits until maintenance ends.
- A printer could stay offline after an MQTT drop until Bambuddy was restarted (#3946, reported by @bartweimer). The connection watchdog now rebuilds it, and failed reconnects are logged.
- Memory kept growing on a long-running install, by 65-95 MiB a day (#3834, reported by @doncaruana). The Docker image and native installs now limit glibc's memory arenas, and Bambuddy opts out of transparent huge pages for itself.
- A staged job switched to Schedule never started at its time (#3819, reported by @DSan86).
- A job queued with alternatives showed only on the first model's printer cards (#3815, reported by @pegoto).
- Queued jobs printed in the wrong colour: a Force color match tick was cleared without notice, and a tray of the sliced preset won in any colour (#3733, reported by @simonkreuchauff-oss).
- Auto-mapping gave a slot the first tray of its type instead of the nearest colour (#3917, reported by @mbillow).
- Enforce color held a job forever over a colour difference no eye can see (#3763, reported by @balin77).
- A forced-colour job edited onto one or several printers looked set to a spool it would not print with, or dropped the spool picked per printer (#3711, reported by @NeighborGeek).
- A job waiting for a spool that is too short can now be printed anyway (#3659, reported by @balin77).
- The Queue Job Waiting notification for a short spool said `filament_short` (#3642, reported and contributed by @balin77 in #3749).
- A queue preheat right after a cancelled one left an H3C's chamber cold (#3839, reported by @pegoto).
- Short queued jobs overlapped on the queue Timeline; it now also zooms to 2, 6 or 12 hours (#3796, reported via the in-app form).
- A printer whose file service hung was worn out by upload retries until it answered "421 too many connections" (#3790, reported by @superflyer11).
- Uploads to the printer ran in FTP ASCII mode (#3853, reported by @lumduan). No known printer was affected; the upload now asks for binary mode.
- A printer card showed Offline before its status had loaded (#3570, reported by @pike00).
- The AMS 3P card made the Printers page scroll sideways on a phone (#3899, reported by @mbillow). Its seven slots are now staggered in two rows, as on the unit.
- On a phone, the Printers page header wrapped the next-available time, and Pause/Stop did not line up with the controls (#3663, reported by @mohan456-wqs).
- Cam Wall tiles and the stream overlay went black for a moment every minute (#3837, reported by @pegoto).
- A P1S timelapse was not attached when the card could not be read at print start (#3788, reported by @sstangle73).
- The printer's timelapse was lost when an external camera recorded a layer timelapse (#3787, reported and contributed by @JnRDesign in #3793).
- A camera stream that would not stop was never logged. Found by CodeQL.

**Slicing and previews:**

- Files sliced in Bambuddy could not be opened in Bambu Studio, and sliced plates after the first lost their details (#3898, reported by @seh-len). Files already in the library and archives are read repaired too.
- Server slicing with Bambu Studio turned tree supports into normal ones and dropped the prime tower (#3825, reported and fixed by @mbillow). Needs the updated sidecar images.
- Re-slicing for a printer of the other nozzle class failed when the objects could not be arranged, for example a 240 mm part from an A1 for the X2D (#3945, reported by @johanlyngsoe). It is now retried with the original layout.
- A slice for a printer with a High Flow nozzle made the printer warn that the nozzle does not match (#3136, reported by @jinjiangz and @sudo-apt-get-rekt). The Slice dialog has a **Nozzle flow** choice; needs the updated sidecar images.
- The Slice dialog greyed out the slot an unsliced project actually prints with, and a whole job could slice as ABS (#3797, reported by @praxisV).
- A support filament picked in the Slice dialog was replaced before the slice (#3736, reported by @FKainka).
- Slicing a 3MF with its mesh in 3D/3dmodel.model took gigabytes of memory and lost its painted filaments (#3792, reported by @sstangle73).
- A multi-colour slice reported only the first filament's grams (#3764, reported by @Marceltov).
- Editing a Bambu Cloud preset broke the pipelines, AMS slots, spools and Spoolman spools that used it, because the edit saves a new copy under a new id (#3930, reported by @johanlyngsoe). They now follow the new copy, and the Slice dialog no longer applies a pipeline whose preset is gone.
- Open in Slicer handed OrcaSlicer an STL as `.stl.3mf` (#3849, reported by @bigun27).
- The 3D and G-code previews drew a 256 mm bed for most files (#3813, reported by @pegoto).
- The G-code preview mishandled relative moves, arcs and trailing comments, and shared filaments 15 and 16 (#3696, #3697, #3699, reported and contributed by @user01010111 in #3706).
- Source 3MF models showed inside out in the 3D preview (#3674, reported and contributed by @user01010111 in #3690).

**AMS, inventory and Spoolman:**

- Configure AMS Slot listed a filament's colours twice (#3915, reported and contributed by @paulleonartcalvo in #3916).
- An AMS on an H3C's AMS 3H input showed its active slot on the AMS 3H, and usage could go to the wrong spool (#3906, reported by @reapola).
- AMS 3H drying marked every spool in the unit as dried (#3891, reported by @paulleonartcalvo).
- Load, Unload and Unload all were refused on the P3C's AMS 3P (#3737, reported by @timdonovanuk).
- Assigning a spool to a configured H3C slot left the slot's old colour (#3767, reported by @guntars-rakitko).
- A clear spool assigned to an empty AMS slot showed a black swatch in its hover card (#3434).
- K profiles on an H3C are kept per rack nozzle, and the slot dialog lists the profiles of the nozzle the slot feeds (#3828, reported and contributed by @JnRDesign in #3844).
- A spool's stored K profile could be hidden, impossible to clear and re-applied at every RFID read (#3857, reported by @pleasantone).
- A Bambu spool's own slicer preset was lost every time it was loaded (#3514, reported by @pleasantone).
- Assigning a spool on an offline printer said the slot was configured, and never configured it (#3771, reported by @pleasantone).
- Assigning a spool to a printer that doesn't exist was stored (#3770, reported by @pleasantone).
- Saving a spool wiped its nozzle temperature range (#3768, reported by @HSGEV).
- A decimal scale weight broke the inventory list (#3799, reported by @Sawtaytoes).
- A used-up spool without RFID showed as full on the printer card (#3738, reported by @balin77).
- Imported filament profiles were missing from a spool's per-nozzle preset picker (#3731, reported by @theomichail).
- Add Spool could store a subtype twice, as in "PLA Basic Basic" (#3671, reported and contributed by @brandonvincitore in #3704).
- A spool that ran out mid-print was charged again on top of its backup (#3860, reported by @RafalHo).
- A failed print charged half a spool to a support filament it barely used (#3939, reported by @davidc). A filament the slicer weighs at 0.00 g is now mapped and charged nothing, and the X2D no longer stops with "Failed to get AMS mapping table".
- Filament on an AMS-HT was charged to no spool when the print was started on the printer (#3947, reported by @davidc).
- A print whose spool was empty when it started was charged twice (#3840, reported by @ojimpo).
- Filament use of an external-spool print on an A2L or H2S could go to an empty AMS slot (#3832, reported by @SaadShaya7).
- A finished print after a backup spool switch charged the backup spool too little (#3322, reported by @jimparis).
- A cancelled print after a backup spool switch was shared out differently by the two inventories (#3652, reported and contributed by @Eifel-Joe in #3654).
- Filament usage was wrong with absolute extrusion when a print stopped or was split between spools (#3693, reported and contributed by @user01010111 in #3716).
- OpenTag3D tags cut a material longer than 5 characters (#3754, reported by @pleasantone). See **Before you update**.
- A cancelled or forgotten SpoolBuddy tag write wrote the next tag (#3503, reported by @pleasantone).
- SpoolBuddy restored an old tag or weight after reconnecting (#3692, reported and contributed by @user01010111 in #3713). Needs the updated daemon.
- SpoolBuddy never showed a settled weight as stable (#3691, reported by @user01010111). Needs the updated daemon.

**Drying, smart plugs and notifications:**

- Auto-drying never dried the H3C's AMS 3H (#3892). It now dries it from its two dryer slots, with the dryer's own humidity.
- Auto-off cut the printer's power during an AMS drying cycle (#3660, reported by @worried-networking).
- A drying cycle cut off by a power loss switched the plug off again when the printer came back (#3662, reported by @worried-networking).
- The MQTT smart plug service could flood the log with an endless reconnect loop (#3747, reported and contributed by @MichelFR in #3766).
- Smart plug buttons looked usable without the permission for them (#3855, reported by @paulleonartcalvo).
- A restart sent low-filament alerts again (#3877, reported by @pegoto).

**Archives, projects, billing and backup:**

- The archive purge removed favourites (#3700, reported by @user01010111).
- A project's Activity Timeline showed nothing for a file printed again (#3673, reported and contributed by @Thomansky in #3710).
- A project card's menu was cut off at the bottom of a short card (#3739, reported by @balin77).
- Print Activity lost historical prints when a date range grew past seven days (#3695, reported and contributed by @user01010111 in #3705).
- Deposits could not partly repay a negative balance (#3684, reported and contributed by @user01010111 in #3688).
- Batch edits could not clear the project, due date and notes (#3698, reported and contributed by @user01010111 in #3717).
- A backup could damage a live SQLite database, and a backup and a restore could run into each other (#3309, reported and contributed by @Thomansky in #3372).
- Weekly local backups never ran on an install restarted within a week (#3810, reported by @pleasantone).
- Full restores left folders that were empty at backup time as they were (#3694, reported and contributed by @user01010111 in #3708).

**Virtual printers:**


- A virtual printer whose address was not up yet at startup never started (#3687, reported by @Eifel-Joe).
- A slicer whose clock was a little behind could not connect to a virtual printer.
- A virtual H2C reported the wrong model to the slicer. See **Before you update**.
- The virtual printer help texts named the old modes.

**Users, settings and interface:**

- OIDC autologin could loop after a failed sign-in, and Firefox could not finish it (#3863, reported and contributed by @Tomat0r in #3871).
- Entering a token on the Network settings saved it again every second (#3809).
- User and group management permissions looked delegable to non-admins (#3729).
- Tall dialogs could not scroll on short screens or with the phone keyboard open (#3664, reported by @gabrielalberton).
- The interface crashed when the browser translated the page (#3647, reported by @balin77).
- About 400 texts hardcoded in English and 193 texts missing from every language are translated, and the language check catches new ones (#3638, #3631, reported by @mohan456-wqs, Simplified Chinese contributed in #3637).
- German: one word for each part of the printer, "Sie" throughout, and natural progress messages (#3734, contributed by @scroom in #3746, #3775, #3791, #3798 and #3807).

**Development:**

- Frontend tests failed now and then (#3893, reported by @pegoto).
- Backend tests wrote into the checkout (#3884, reported by @pleasantone).

**Security**

- **React Router 7.18.7, and patched `minimatch`, `ws` and `cross-spawn`** - the `matchPath` ReDoS runs in the browser against the app's own routes; the rest need server rendering or are build and test tooling only.
- **DOMPurify 3.5.1** - its fixes are in a mode Bambuddy does not use; updated so the audit is clean.
- **Slicer sidecar images: dependency updates and no build tools in the image** (#3530, reported and fixed by @pleasantone) - multer, body-parser, path-to-regexp and qs, reachable through the sidecar API. Needs the updated sidecar images.

**Merged community PRs in this release**

- #3270 by @drkostas - multi-colour slices use both nozzles.
- #3372 by @Thomansky - safe SQLite backups, one backup or restore at a time.
- #3440 by @0xCyberFortress - duplicate queued and printing jobs.
- #3539 by @Keybored02 - temperature auto-off can wait for the bed.
- #3549 by @Keybored02 - the inventory CSV export contains every spool field.
- #3567 by @paulleonartcalvo - limit which filaments a group may print with.
- #3586 by @bobomb - remaining weight to the H3C and P3C.
- #3588 by @balin77 - plate changer count.
- #3589 by @balin77 - a file or job can clear its own plate.
- #3601 by @abezukor - who sent the job, in print notifications.
- #3604 by @paulleonartcalvo - reprints charged at their spools.
- #3605 by @paulleonartcalvo - charging policy.
- #3618 by @balin77 - filament override from the inventory.
- #3622 by @balin77 - the To do list.
- #3625 by @balin77 - interface language per user.
- #3626 by @balin77 - Add Spool starts with the last spool.
- #3627 by @balin77 - Loaded Filament First.
- #3630 by @balin77 - network Brother QL label printing.
- #3637 by @mohan456-wqs - missing texts, Simplified Chinese.
- #3643 by @balin77 - version groups as one card.
- #3653 by @Eifel-Joe - backup switch split on multi-filament prints.
- #3654 by @Eifel-Joe - backup switch split of a cancelled print.
- #3667 by @loidolt - project labels.
- #3672 by @loidolt - choose which spool an RFID tag belongs to.
- #3688 by @user01010111 - deposits partly repay a negative balance.
- #3690 by @user01010111 - inside-out 3MF models in the 3D preview.
- #3704 by @brandonvincitore - subtype stored once.
- #3705 by @user01010111 - Print Activity keeps historical prints.
- #3706 by @user01010111 - G-code preview moves, comments and filament switches.
- #3708 by @user01010111 - full restores clear empty folders.
- #3710 by @Thomansky - project timeline per print.
- #3713 by @user01010111 - SpoolBuddy state after reconnecting.
- #3716 by @user01010111 - usage with absolute extrusion.
- #3717 by @user01010111 - batch edits can clear fields.
- #3719 by @Marceltov - API keys in a header on the camera routes.
- #3720 by @pleasantone - SpoolBuddy reads OpenTag3D, OpenSpool and FilaMan tags.
- #3732 by @MichelFR - Home Assistant MQTT discovery.
- #3746 by @scroom - German: common strings.
- #3749 by @balin77 - Job Waiting names what is short.
- #3750 by @balin77 - catalog colours ordered by colour.
- #3757 by @JnRDesign - copy a spool several times.
- #3766 by @MichelFR - MQTT smart plug reconnect loop.
- #3772 by @pleasantone - one service for spool assignments.
- #3773 by @pleasantone - spool presence in a slot.
- #3774 by @pleasantone - SpoolBuddy pending load.
- #3775 by @scroom - German: "Sie" for pronouns.
- #3776 by @tukutt - project file status.
- #3779 by @HSGEV - nozzle temperature range from the preset.
- #3783 by @JnRDesign - material type on queue cards.
- #3784 by @JnRDesign - Assign Spool search focus.
- #3785 by @JnRDesign - archive page controls at the top.
- #3791 by @scroom - German: "Sie" for imperatives.
- #3793 by @JnRDesign - printer timelapse kept with a layer timelapse.
- #3798 by @scroom - German: status messages.
- #3807 by @scroom - German: bed, plate, slot and plate clearing.
- #3821 by @tdabasinskas - MCP endpoint.
- #3833 by @texiun - Brother DK-11201 die-cut labels.
- #3844 by @JnRDesign - H3C K profiles per nozzle.
- #3858 by @mbillow - add a filament in the Slice dialog.
- #3864 by @paulleonartcalvo - filament tables and colours from Bambu Studio.
- #3867 by @JnRDesign - Pushover sound.
- #3871 by @Tomat0r - Firefox OIDC sign-in.
- #3885 by @s0berate - AMS Drying Complete notifications.
- #3894 by @pegoto - add a finished slice to the queue from its toast.
- #3896 by @pegoto - names and links for external inputs.
- #3897 by @pegoto - filament settings per slot.
- #3905 by @bucketphobia - File Manager draws 200 files at a time.
- #3910 by @paulleonartcalvo - drying settings per filament.
- #3912 by @paulleonartcalvo - drying popover with the dryer's slots.
- #3914 by @mbillow - mixed-colour files from Bambu Studio.
- #3916 by @paulleonartcalvo - catalogue colours listed once.
- #3924 by @mbillow - slice and tune mixed-colour projects.
- #3937 by @MorganMLGman - Brother QL-600 and DK-11209 labels.

**Thanks**

To everyone who requested, reported, captured logs, or contributed: @0xCyberFortress, @abezukor, @aidan-gibson, @apizz, @Arn0uDz, @ASR-Fabs, @balin77, @bartweimer, @bigun27, @bobomb, @brandonvincitore, @brianharwell, @bucketphobia, @davidc, @doncaruana, @drkostas, @DSan86, @Eifel-Joe, @embed-3d, @EmcetPL, @FKainka, @gabrielalberton, @GennPen, @githubuser853, @guntars-rakitko, @HappyPuppy21, @HSGEV, @IROKILLER, @jfm-GH, @jimparis, @jinjiangz, @jkalousek, @JnRDesign, @johanlyngsoe, @Keybored02, @Korazu, @loidolt, @lumduan, @Marceltov, @mbillow, @mgeorgieff, @mgera-git, @MichelFR, @mohan456-wqs, @MorganMLGman, @NeighborGeek, @ojimpo, @paulleonartcalvo, @pegoto, @pike00, @pleasantone, @praxisV, @qianmao, @RafalHo, @reapola, @s0berate, @SaadShaya7, @Sawtaytoes, @scroom, @seh-len, @simonkreuchauff-oss, @sstangle73, @sudo-apt-get-rekt, @superflyer11, @tdabasinskas, @texiun, @tgregory86, @theomichail, @Thomansky, @timdonovanuk, @Tomat0r, @tukutt, @user01010111, @worried-networking.

---
**Sponsors**

Bambuddy is sustainable thanks to people who put their money where their use is. If this release saved you time or kept your farm running, the project runs on recurring contributions - there's no paid tier, no telemetry, no upsell, just sustainable maintenance.

- GitHub Sponsors (recurring, 5 tiers from $5/mo to $300/mo) - https://github.com/sponsors/maziggy
- Ko-fi (one-time or recurring) - https://ko-fi.com/maziggy

## 1.4.0-jbo.3

**Bambuddy 1.4.0**

**What this is**

1.4.0 is a big release: 62 new features, 12 changes, 103 fixes and three security updates. 73 community pull requests went in, and 74 people are credited for requests, reports, logs and code.

Much of the work doesn't show on screen. Close to two full weeks of this cycle went into the code alone, with no new features: making the backend sturdier, fixing what that turned up, and testing it. The test suites grew with it, to about 19,100 backend and 6,900 frontend tests, up from about 15,900 and 5,500 in 1.3.2.

The headline is **support for the Bambu Lab P3C** and its seven-slot AMS 3P, next to a long list of work for the H3C: K profiles per rack nozzle, nozzle offset calibration, slot colours, Unload all, remaining weight on the printer and the AMS on an AMS 3H input. **Virtual printers know who sent a file**: every user gets a personal access code for the slicer, and uploads now land in the File Manager instead of the archive. Shared and unattended farms get a **To do** list of everything the queue waits on, plate changers with a plate count, files that clear their own plate, **Loaded Filament First**, job labels for order numbers and filament limits per group. Bambuddy also gets an **MCP endpoint** for AI assistants, **Home Assistant MQTT discovery**, **network Brother QL label printing**, a **charging policy** with energy and printer wear, **AMS drying with each filament's own Bambu Studio settings**, and it prints and slices **mixed-colour files from Bambu Studio**.

New tables and columns are added automatically on both SQLite and PostgreSQL. There are no breaking API changes; a few behaviours change, see **Before you update**.

If you are coming from 1.3.1 or earlier, read the 1.3.2 release notes first; their upgrade callouts apply to you as well.

**Before you update**

- **Virtual printers in Archive mode become File Manager mode.** A virtual printer used to archive every file the slicer sent before it printed. Uploads now go to the File Manager (a shared **Virtual Printer** folder by default), and the archive gets the file when it prints. Virtual printers switch over on upgrade; existing archives stay. In **Review** mode, pending uploads now wait at the top of the File Manager page, and approving needs `library:upload` as well as `queue:create`.

- **A virtual H2C of the 2026 kind (O1C2, serials starting 31B8B) gets a new serial.** Add it in the slicer again once.

- **Update the slicer sidecar images.** They keep tree supports and the prime tower with Bambu Studio (#3825), slice for a High Flow nozzle (#3136), report a multi-colour print's whole filament (#3764) and close the sidecar dependency advisories (#3530).

- **Update the SpoolBuddy daemon** to get the latest tag and weight after a reconnect (#3692) and a settled weight shown as stable (#3691).

- **Native installs need Node.js 22.12 or later.** The installer installs Node.js 22 when it finds an older one; `update.sh` and `update_macos.sh` only warn, and the build still runs, since the release ships the built frontend. Docker and Windows are not affected.

- **A job for one specific printer is refused when its file was sliced for another model (#3843).** This was only checked for "Any model" jobs. Such a job already in the queue waits with the reason until it is moved.

- **With billing on, a reprint is charged at the spools it prints with (#3580)**, not at the archive's first price. The new charging policy (#3581) leaves charges as before until you change it.

- **Existing installs get new default colours in the colour catalogue (#3850).** They are only added, never changed, and a default you delete does not come back.

- **The interface language is now chosen per browser** in the account menu (#3623). The picker under **Settings > General** is now **SpoolBuddy display language**.

- **OpenTag3D tags written as "PETG-", "PLA-C" or "TPU 9"** by SpoolBuddy's Write Tag read as the base material now; write them again to get the full material (#3754).

---

**How to update**

**Docker**

```bash
docker compose pull
docker compose up -d
```

**Native install - recommended path**

```bash
sudo BRANCH=main /opt/bambuddy/install/update.sh
```

**Native install - manual path**

```bash
sudo systemctl stop bambuddy
cd /opt/bambuddy
sudo -u bambuddy git fetch --prune --tags --force origin
sudo -u bambuddy git checkout main
sudo -u bambuddy git reset --hard origin/main
sudo /opt/bambuddy/venv/bin/pip install -r requirements.lock
cd frontend && sudo npm i
sudo systemctl start bambuddy
```

**Windows install**

Download `bambuddy-1.4.0-windows-x64-setup.exe` from this release page (or the unversioned `bambuddy-windows-x64-setup.exe` alias). Existing Windows installs upgrade in place via the in-app Install Update flow.

---

**New**

**Printers:**

- **Bambu Lab P3C support** (#3737, requested by @Arn0uDz, support package by @timdonovanuk) - model detection, camera, firmware updates, chamber temperature, door sensor, airduct mode, maintenance tasks, and the AMS 3P with its seven slots, the PrintTool rack and the seven external inputs.
- **The H3C and P3C show a spool's remaining weight from the inventory** (#3585, requested and contributed by @bobomb in #3586) - assigning a spool sends the slot its size and remaining weight, as Bambu Studio does.
- **Unload all AMS 3H slots at once on the H3C** (#3531, requested by @Korazu) - one button on the AMS 3H card, the same command as the touchscreen's.
- **A name and a link for each external spool input** (#3874, requested by @ASR-Fabs, contributed by @pegoto in #3896) - name the feeder, buffer or dryer on an input, with an **Open** link to its page.
- **BIQU Panda Breath on the printer card** (#1466, requested by @embed-3d) - over MQTT with firmware 1.0.4 or later: chamber temperature, on/off, mode and target. Not tested on a real device yet.
- **A smart plug's temperature auto-off can wait for the bed** (#3464, requested by @EmcetPL, contributed by @Keybored02 in #3539).
- **Drying settings per filament from Bambu Studio's profiles** (#3892, requested and contributed by @paulleonartcalvo in #3910) - a spool dries at its own filament's temperature and time per AMS type; a mixed AMS dries at the lowest temperature for the longest time.
- **The drying popover shows the dryer's slots and takes its settings from the drying plan** (#3892, requested and contributed by @paulleonartcalvo in #3912) - each spool's temperature and last drying, a warning when the chosen temperature is too high for a spool, a spool dried without loading it, and a status view with Stop and Change while it dries.

**Queue and printing:**

- **A To do list of what the queue waits on** (#3615, requested and contributed by @balin77 in #3622) - plates to clear, filament to load, spools too short, staged jobs and plate changers to refill, grouped by printer, with the actions right in the list.
- **Optionally run queued jobs whose filament is loaded first, with a maximum wait** (#3587, requested and contributed by @balin77 in #3627) - **Settings > Workflow > Queue & Dispatch > Loaded Filament First**, off by default.
- **A file or a print job can clear its own plate** (#3576, requested and contributed by @balin77 in #3589) - such a job starts the next one without a plate confirmation.
- **A plate changer's plates are counted per printer** (#3575, requested and contributed by @balin77 in #3588) - at 0 the queue sends the printer nothing, and **Plate Changer Empty** is notified.
- **Queue jobs can carry a label, such as an order number** (#3847, requested by @qianmao) - shown on the card, filterable, and carried into the print log.
- **Duplicate queued and printing jobs** (#3441, requested and contributed by @0xCyberFortress in #3440).
- **A job with alternatives shows its plate and colours in the queue** (#3846, requested by @qianmao).
- **Material type on queue cards** (#3742, requested by @jkalousek, contributed by @JnRDesign in #3783).
- **The queue's preheat and heat soak show on the printer card, the queue and the Cam Wall, with Start now** (#3839, requested by @pegoto).
- **The queue can read the AMS spools loaded during a print before the next job** (#3131, requested by @Thomansky) - off by default.
- **Filament override from the inventory, with a stock hint** (#3590, requested and contributed by @balin77 in #3618) - queue a job for a colour still on the shelf; it waits until the spool is loaded.
- **Print mixed-colour files from Bambu Studio** (#3901, requested and contributed by @mbillow in #3914) - P3C and H3C mixes print with Bambu Studio's mapping, and the dialogs list each plate's mixes and their recipes.
- **Print notifications can name who sent the job** (#3584, requested and contributed by @abezukor in #3601) - `{submitted_by}`, and `{submitted_by_email}` once an admin allows it.
- **Choose which notifications get the camera photo** (#2877, requested by @HappyPuppy21).
- **Pushover notifications can play a chosen sound** (#1637, requested by @brianharwell, contributed by @JnRDesign in #3867).
- **AMS Drying Complete notifications** (#3714, requested and contributed by @s0berate in #3885) - off by default; with the duration and target temperature when known. A stopped or power-interrupted cycle sends none.

**Slicing:**

- **Multi-colour slices use both nozzles on an H2D or X2D** (#3224, contributed by @drkostas in #3270).
- **Slicing and printing on an H2D or X2D with two nozzle sizes, and a nozzle choice per filament** (#3814, requested by @pegoto) - with two nozzles of the same size, a plate of one filament goes to the nozzle that has it loaded.
- **Filament settings per slot in the Slice dialog** (#3878, requested and contributed by @pegoto in #3897) - nozzle temperatures, flow ratio, retraction and max volumetric speed per slot, or the file's own.
- **Add a filament in the Slice dialog** (#3826, requested and contributed by @mbillow in #3858) - for example a PLA support interface on a PETG print.
- **Slice and tune Bambu Studio mixed-colour projects** (#3919, requested and contributed by @mbillow in #3924) - a preset per physical filament only, with each mix tunable for the slice.
- **Add a finished slice to the queue from its toast** (#3880, requested and contributed by @pegoto in #3894) - and a print dialog option to remove the sliced file from the library once it prints.

**Virtual printers:**

- **Personal access codes show who sent a file to a virtual printer** (#1430) - each user's own code, entered in the slicer instead of the virtual printer's, makes the files and queue jobs theirs.
- **A Connect slicer page for users without Settings access** (#3602, requested by @paulleonartcalvo) - their access code, the virtual printers they may use and the CA certificate.
- **A script adds the virtual printer certificate to the slicers** - for Windows (it re-adds it after every slicer update) and Linux / macOS.
- **A virtual printer can be an H3C** (#3442, requested by @mgera-git).

**Inventory, SpoolBuddy and labels:**

- **Print spool and project labels straight on a network Brother QL label printer** (#3612, requested and contributed by @balin77 in #3630) - QL-800, QL-810W and QL-820NWB.
- **Brother QL die-cut labels** (#3829, requested and contributed by @texiun in #3833) - DK-11201, 29 x 90 mm.
- **Brother QL-600 and DK-11209 labels** (#3928, requested and contributed by @MorganMLGman in #3937) - the QL-600 is USB only and needs a bridge serving it on TCP port 9100.
- **Project labels for the bag or box of finished parts** (#3655, requested and contributed by @loidolt in #3667).
- **Look up spools on 3D Filament Profiles, with store prices and a Reorder link** (#2981, requested by @apizz) - by barcode, id or link, with each user's own account.
- **Choose which spool an RFID tag belongs to** (#3658, requested and contributed by @loidolt in #3672).
- **SpoolBuddy reads OpenTag3D, OpenSpool and FilaMan tags for Quick Add** (#3657, requested and contributed by @pleasantone in #3720).
- **A SpoolBuddy device can have the spool it holds assigned to the AMS slot it is loaded into** (#3756, requested and contributed by @pleasantone in #3772, #3773 and #3774).
- **Add Spool starts with your last spool and lists the brand's colours and empty spools first** (#3619, requested and contributed by @balin77 in #3626).
- **Add Spool can order the catalog colours by colour** (#3633, requested and contributed by @balin77 in #3750).
- **Copy a spool several times at once, and the whole Quick Add row is the switch** (#3748, requested and contributed by @JnRDesign in #3757).
- **A spool's nozzle temperature range is filled in from its slicer preset** (#3769, requested and contributed by @HSGEV in #3779).
- **Assign Spool opens with the search box ready** (#3093, requested by @githubuser853, contributed by @JnRDesign in #3784) - with a mouse only, never on the kiosk.
- **The inventory CSV export contains every spool field** (#3324, requested by @tgregory86, contributed by @Keybored02 in #3549).
- **Bambu TPU 75A(2.85mm), Bambu PLA Palette and Generic TPU(2.85mm) in the spool form, and Bambu Studio's colours in the colour catalogue** (#3850, requested and contributed by @paulleonartcalvo in #3864) - 167 Bambu Lab colours added, generated from Bambu Studio's profiles.
- **An AMS backup switch on a multi-filament print is shared out between the spools** (#3650, requested and contributed by @Eifel-Joe in #3653).

**Users, billing and integrations:**

- **An MCP endpoint for AI assistants** (#3818, requested and contributed by @tdabasinskas in #3821) - off by default, at `/mcp`, signed in with an API key and limited exactly as the key is.
- **A Home Assistant notification provider can run any Home Assistant action** (#2778, from #1016 requested by @IROKILLER) - a new **Action** mode sends the Data (JSON) as the service call, for example to turn the lights off when a print finishes.
- **Home Assistant finds the printers on its own over MQTT** (#3724, requested and contributed by @MichelFR in #3732) - **Home Assistant discovery** under MQTT Publishing, off by default, read-only.
- **Limit which filaments a group may print with** (#3522, requested and contributed by @paulleonartcalvo in #3567).
- **A charging policy: print charges can include energy and printer wear** (#3581, requested and contributed by @paulleonartcalvo in #3605).
- **Every user can choose the interface language** (#3623, requested by @balin77) - see **Before you update**.
- **API keys in a header on the camera snapshot and stream routes** (#3707, requested and contributed by @Marceltov in #3719).
- **Saudi riyal (SAR) as a cost currency** (#3845, requested by @bucketphobia).

**Projects, archives, File Manager and maintenance:**

- **A project's files show what is printing, queued and failed, not only what is done** (#3745, requested and contributed by @tukutt in #3776).
- **A version group is one card in the File Manager** (#3628, requested and contributed by @balin77 in #3643).
- **Archive page controls above the results** (#3079, requested by @Arn0uDz, contributed by @JnRDesign in #3785).
- **Maintenance tasks can be due after a number of prints or grams of filament** (#3086, requested by @GennPen, grams suggested by @aidan-gibson).

**Changed**

- **The File Manager opens quickly on a large library** (#3903, contributed by @bucketphobia in #3905) - the grid and list draw 200 files at a time: 0.3 s instead of 4.2 s for 9,560 files.
- **The Windows installer is code-signed** - with the SignPath Foundation's certificate (free code signing provided by SignPath.io), so Windows no longer reports an unknown publisher. SmartScreen may still warn on the first signed releases. See the [code signing policy](https://bambuddy.cool/code-signing.html).
- **Settings > Workflow is split into four sub-tabs** - Queue & Dispatch, Printing, Filament Matching, and Slicer & Pipelines.
- **Virtual printers put uploads in the File Manager, not the archive** - see **Before you update**.
- **A queue virtual printer shows where its jobs go, and its target can be cleared** - back to **Any available [model]**.
- **Virtual printer cards start collapsed.**
- **Native installs need Node.js 22.12 or later** - see **Before you update**.
- **With billing on, a reprint is charged at the spools it prints with** (#3580, requested and contributed by @paulleonartcalvo in #3604).
- **The "job assigned" notification is sent once the job can start on its printer** (#3522, contributed by @paulleonartcalvo in #3567).
- **Weight syncs from the AMS keep a weight that already matches the printer** (#3585, contributed by @bobomb in #3586) - no more 965 g written back as 960 g.
- **Groundwork for assigning a spool to the AMS slot it is loaded into** (#3756, contributed by @pleasantone in #3772 and #3773).
- **An empty AMS 3H or AMS 3P slot shows the spool on its external input** (#3927, requested by @jfm-GH) - a spool drying in a slot without being fed in no longer reads Empty; it shows marked Ext, as in Bambu Studio.

**Fixes**

**Queue, printing and printers:**

- H3C and P3C jobs went out without nozzle offset calibration (#3886, reported by @pegoto). They now get it, as from Bambu Studio.
- A queued job the printer refused right after the print command was sent again (#3886, reported by @pegoto). It now fails at once with the printer's error.
- A file sliced for another model could be printed on one specific printer, and an A1 file drove a P1S's toolhead into the corner (#3843, reported by @sstangle73).
- An H2C refused jobs sliced for the nozzle on its fixed left hotend (#3803, reported by @mgeorgieff).
- A printer in maintenance mode still got queue jobs pinned to it, for example from a Virtual Printer in Queue mode, and an Auto On plug even switched it on (#3922, reported by @worried-networking). Such a job now waits until maintenance ends.
- A printer could stay offline after an MQTT drop until Bambuddy was restarted (#3946, reported by @bartweimer). The connection watchdog now rebuilds it, and failed reconnects are logged.
- Memory kept growing on a long-running install, by 65-95 MiB a day (#3834, reported by @doncaruana). The Docker image and native installs now limit glibc's memory arenas, and Bambuddy opts out of transparent huge pages for itself.
- A staged job switched to Schedule never started at its time (#3819, reported by @DSan86).
- A job queued with alternatives showed only on the first model's printer cards (#3815, reported by @pegoto).
- Queued jobs printed in the wrong colour: a Force color match tick was cleared without notice, and a tray of the sliced preset won in any colour (#3733, reported by @simonkreuchauff-oss).
- Auto-mapping gave a slot the first tray of its type instead of the nearest colour (#3917, reported by @mbillow).
- Enforce color held a job forever over a colour difference no eye can see (#3763, reported by @balin77).
- A forced-colour job edited onto one or several printers looked set to a spool it would not print with, or dropped the spool picked per printer (#3711, reported by @NeighborGeek).
- A job waiting for a spool that is too short can now be printed anyway (#3659, reported by @balin77).
- The Queue Job Waiting notification for a short spool said `filament_short` (#3642, reported and contributed by @balin77 in #3749).
- A queue preheat right after a cancelled one left an H3C's chamber cold (#3839, reported by @pegoto).
- Short queued jobs overlapped on the queue Timeline; it now also zooms to 2, 6 or 12 hours (#3796, reported via the in-app form).
- A printer whose file service hung was worn out by upload retries until it answered "421 too many connections" (#3790, reported by @superflyer11).
- Uploads to the printer ran in FTP ASCII mode (#3853, reported by @lumduan). No known printer was affected; the upload now asks for binary mode.
- A printer card showed Offline before its status had loaded (#3570, reported by @pike00).
- The AMS 3P card made the Printers page scroll sideways on a phone (#3899, reported by @mbillow). Its seven slots are now staggered in two rows, as on the unit.
- On a phone, the Printers page header wrapped the next-available time, and Pause/Stop did not line up with the controls (#3663, reported by @mohan456-wqs).
- Cam Wall tiles and the stream overlay went black for a moment every minute (#3837, reported by @pegoto).
- A P1S timelapse was not attached when the card could not be read at print start (#3788, reported by @sstangle73).
- The printer's timelapse was lost when an external camera recorded a layer timelapse (#3787, reported and contributed by @JnRDesign in #3793).
- A camera stream that would not stop was never logged. Found by CodeQL.

**Slicing and previews:**

- Files sliced in Bambuddy could not be opened in Bambu Studio, and sliced plates after the first lost their details (#3898, reported by @seh-len). Files already in the library and archives are read repaired too.
- Server slicing with Bambu Studio turned tree supports into normal ones and dropped the prime tower (#3825, reported and fixed by @mbillow). Needs the updated sidecar images.
- Re-slicing for a printer of the other nozzle class failed when the objects could not be arranged, for example a 240 mm part from an A1 for the X2D (#3945, reported by @johanlyngsoe). It is now retried with the original layout.
- A slice for a printer with a High Flow nozzle made the printer warn that the nozzle does not match (#3136, reported by @jinjiangz and @sudo-apt-get-rekt). The Slice dialog has a **Nozzle flow** choice; needs the updated sidecar images.
- The Slice dialog greyed out the slot an unsliced project actually prints with, and a whole job could slice as ABS (#3797, reported by @praxisV).
- A support filament picked in the Slice dialog was replaced before the slice (#3736, reported by @FKainka).
- Slicing a 3MF with its mesh in 3D/3dmodel.model took gigabytes of memory and lost its painted filaments (#3792, reported by @sstangle73).
- A multi-colour slice reported only the first filament's grams (#3764, reported by @Marceltov).
- Editing a Bambu Cloud preset broke the pipelines, AMS slots, spools and Spoolman spools that used it, because the edit saves a new copy under a new id (#3930, reported by @johanlyngsoe). They now follow the new copy, and the Slice dialog no longer applies a pipeline whose preset is gone.
- Open in Slicer handed OrcaSlicer an STL as `.stl.3mf` (#3849, reported by @bigun27).
- The 3D and G-code previews drew a 256 mm bed for most files (#3813, reported by @pegoto).
- The G-code preview mishandled relative moves, arcs and trailing comments, and shared filaments 15 and 16 (#3696, #3697, #3699, reported and contributed by @user01010111 in #3706).
- Source 3MF models showed inside out in the 3D preview (#3674, reported and contributed by @user01010111 in #3690).

**AMS, inventory and Spoolman:**

- Configure AMS Slot listed a filament's colours twice (#3915, reported and contributed by @paulleonartcalvo in #3916).
- An AMS on an H3C's AMS 3H input showed its active slot on the AMS 3H, and usage could go to the wrong spool (#3906, reported by @reapola).
- AMS 3H drying marked every spool in the unit as dried (#3891, reported by @paulleonartcalvo).
- Load, Unload and Unload all were refused on the P3C's AMS 3P (#3737, reported by @timdonovanuk).
- Assigning a spool to a configured H3C slot left the slot's old colour (#3767, reported by @guntars-rakitko).
- A clear spool assigned to an empty AMS slot showed a black swatch in its hover card (#3434).
- K profiles on an H3C are kept per rack nozzle, and the slot dialog lists the profiles of the nozzle the slot feeds (#3828, reported and contributed by @JnRDesign in #3844).
- A spool's stored K profile could be hidden, impossible to clear and re-applied at every RFID read (#3857, reported by @pleasantone).
- A Bambu spool's own slicer preset was lost every time it was loaded (#3514, reported by @pleasantone).
- Assigning a spool on an offline printer said the slot was configured, and never configured it (#3771, reported by @pleasantone).
- Assigning a spool to a printer that doesn't exist was stored (#3770, reported by @pleasantone).
- Saving a spool wiped its nozzle temperature range (#3768, reported by @HSGEV).
- A decimal scale weight broke the inventory list (#3799, reported by @Sawtaytoes).
- A used-up spool without RFID showed as full on the printer card (#3738, reported by @balin77).
- Imported filament profiles were missing from a spool's per-nozzle preset picker (#3731, reported by @theomichail).
- Add Spool could store a subtype twice, as in "PLA Basic Basic" (#3671, reported and contributed by @brandonvincitore in #3704).
- A spool that ran out mid-print was charged again on top of its backup (#3860, reported by @RafalHo).
- A failed print charged half a spool to a support filament it barely used (#3939, reported by @davidc). A filament the slicer weighs at 0.00 g is now mapped and charged nothing, and the X2D no longer stops with "Failed to get AMS mapping table".
- Filament on an AMS-HT was charged to no spool when the print was started on the printer (#3947, reported by @davidc).
- A print whose spool was empty when it started was charged twice (#3840, reported by @ojimpo).
- Filament use of an external-spool print on an A2L or H2S could go to an empty AMS slot (#3832, reported by @SaadShaya7).
- A finished print after a backup spool switch charged the backup spool too little (#3322, reported by @jimparis).
- A cancelled print after a backup spool switch was shared out differently by the two inventories (#3652, reported and contributed by @Eifel-Joe in #3654).
- Filament usage was wrong with absolute extrusion when a print stopped or was split between spools (#3693, reported and contributed by @user01010111 in #3716).
- OpenTag3D tags cut a material longer than 5 characters (#3754, reported by @pleasantone). See **Before you update**.
- A cancelled or forgotten SpoolBuddy tag write wrote the next tag (#3503, reported by @pleasantone).
- SpoolBuddy restored an old tag or weight after reconnecting (#3692, reported and contributed by @user01010111 in #3713). Needs the updated daemon.
- SpoolBuddy never showed a settled weight as stable (#3691, reported by @user01010111). Needs the updated daemon.

**Drying, smart plugs and notifications:**

- Auto-drying never dried the H3C's AMS 3H (#3892). It now dries it from its two dryer slots, with the dryer's own humidity.
- Auto-off cut the printer's power during an AMS drying cycle (#3660, reported by @worried-networking).
- A drying cycle cut off by a power loss switched the plug off again when the printer came back (#3662, reported by @worried-networking).
- The MQTT smart plug service could flood the log with an endless reconnect loop (#3747, reported and contributed by @MichelFR in #3766).
- Smart plug buttons looked usable without the permission for them (#3855, reported by @paulleonartcalvo).
- A restart sent low-filament alerts again (#3877, reported by @pegoto).

**Archives, projects, billing and backup:**

- The archive purge removed favourites (#3700, reported by @user01010111).
- A project's Activity Timeline showed nothing for a file printed again (#3673, reported and contributed by @Thomansky in #3710).
- A project card's menu was cut off at the bottom of a short card (#3739, reported by @balin77).
- Print Activity lost historical prints when a date range grew past seven days (#3695, reported and contributed by @user01010111 in #3705).
- Deposits could not partly repay a negative balance (#3684, reported and contributed by @user01010111 in #3688).
- Batch edits could not clear the project, due date and notes (#3698, reported and contributed by @user01010111 in #3717).
- A backup could damage a live SQLite database, and a backup and a restore could run into each other (#3309, reported and contributed by @Thomansky in #3372).
- Weekly local backups never ran on an install restarted within a week (#3810, reported by @pleasantone).
- Full restores left folders that were empty at backup time as they were (#3694, reported and contributed by @user01010111 in #3708).

**Virtual printers:**


- A virtual printer whose address was not up yet at startup never started (#3687, reported by @Eifel-Joe).
- A slicer whose clock was a little behind could not connect to a virtual printer.
- A virtual H2C reported the wrong model to the slicer. See **Before you update**.
- The virtual printer help texts named the old modes.

**Users, settings and interface:**

- OIDC autologin could loop after a failed sign-in, and Firefox could not finish it (#3863, reported and contributed by @Tomat0r in #3871).
- Entering a token on the Network settings saved it again every second (#3809).
- User and group management permissions looked delegable to non-admins (#3729).
- Tall dialogs could not scroll on short screens or with the phone keyboard open (#3664, reported by @gabrielalberton).
- The interface crashed when the browser translated the page (#3647, reported by @balin77).
- About 400 texts hardcoded in English and 193 texts missing from every language are translated, and the language check catches new ones (#3638, #3631, reported by @mohan456-wqs, Simplified Chinese contributed in #3637).
- German: one word for each part of the printer, "Sie" throughout, and natural progress messages (#3734, contributed by @scroom in #3746, #3775, #3791, #3798 and #3807).

**Development:**

- Frontend tests failed now and then (#3893, reported by @pegoto).
- Backend tests wrote into the checkout (#3884, reported by @pleasantone).

**Security**

- **React Router 7.18.7, and patched `minimatch`, `ws` and `cross-spawn`** - the `matchPath` ReDoS runs in the browser against the app's own routes; the rest need server rendering or are build and test tooling only.
- **DOMPurify 3.5.1** - its fixes are in a mode Bambuddy does not use; updated so the audit is clean.
- **Slicer sidecar images: dependency updates and no build tools in the image** (#3530, reported and fixed by @pleasantone) - multer, body-parser, path-to-regexp and qs, reachable through the sidecar API. Needs the updated sidecar images.

**Merged community PRs in this release**

- #3270 by @drkostas - multi-colour slices use both nozzles.
- #3372 by @Thomansky - safe SQLite backups, one backup or restore at a time.
- #3440 by @0xCyberFortress - duplicate queued and printing jobs.
- #3539 by @Keybored02 - temperature auto-off can wait for the bed.
- #3549 by @Keybored02 - the inventory CSV export contains every spool field.
- #3567 by @paulleonartcalvo - limit which filaments a group may print with.
- #3586 by @bobomb - remaining weight to the H3C and P3C.
- #3588 by @balin77 - plate changer count.
- #3589 by @balin77 - a file or job can clear its own plate.
- #3601 by @abezukor - who sent the job, in print notifications.
- #3604 by @paulleonartcalvo - reprints charged at their spools.
- #3605 by @paulleonartcalvo - charging policy.
- #3618 by @balin77 - filament override from the inventory.
- #3622 by @balin77 - the To do list.
- #3625 by @balin77 - interface language per user.
- #3626 by @balin77 - Add Spool starts with the last spool.
- #3627 by @balin77 - Loaded Filament First.
- #3630 by @balin77 - network Brother QL label printing.
- #3637 by @mohan456-wqs - missing texts, Simplified Chinese.
- #3643 by @balin77 - version groups as one card.
- #3653 by @Eifel-Joe - backup switch split on multi-filament prints.
- #3654 by @Eifel-Joe - backup switch split of a cancelled print.
- #3667 by @loidolt - project labels.
- #3672 by @loidolt - choose which spool an RFID tag belongs to.
- #3688 by @user01010111 - deposits partly repay a negative balance.
- #3690 by @user01010111 - inside-out 3MF models in the 3D preview.
- #3704 by @brandonvincitore - subtype stored once.
- #3705 by @user01010111 - Print Activity keeps historical prints.
- #3706 by @user01010111 - G-code preview moves, comments and filament switches.
- #3708 by @user01010111 - full restores clear empty folders.
- #3710 by @Thomansky - project timeline per print.
- #3713 by @user01010111 - SpoolBuddy state after reconnecting.
- #3716 by @user01010111 - usage with absolute extrusion.
- #3717 by @user01010111 - batch edits can clear fields.
- #3719 by @Marceltov - API keys in a header on the camera routes.
- #3720 by @pleasantone - SpoolBuddy reads OpenTag3D, OpenSpool and FilaMan tags.
- #3732 by @MichelFR - Home Assistant MQTT discovery.
- #3746 by @scroom - German: common strings.
- #3749 by @balin77 - Job Waiting names what is short.
- #3750 by @balin77 - catalog colours ordered by colour.
- #3757 by @JnRDesign - copy a spool several times.
- #3766 by @MichelFR - MQTT smart plug reconnect loop.
- #3772 by @pleasantone - one service for spool assignments.
- #3773 by @pleasantone - spool presence in a slot.
- #3774 by @pleasantone - SpoolBuddy pending load.
- #3775 by @scroom - German: "Sie" for pronouns.
- #3776 by @tukutt - project file status.
- #3779 by @HSGEV - nozzle temperature range from the preset.
- #3783 by @JnRDesign - material type on queue cards.
- #3784 by @JnRDesign - Assign Spool search focus.
- #3785 by @JnRDesign - archive page controls at the top.
- #3791 by @scroom - German: "Sie" for imperatives.
- #3793 by @JnRDesign - printer timelapse kept with a layer timelapse.
- #3798 by @scroom - German: status messages.
- #3807 by @scroom - German: bed, plate, slot and plate clearing.
- #3821 by @tdabasinskas - MCP endpoint.
- #3833 by @texiun - Brother DK-11201 die-cut labels.
- #3844 by @JnRDesign - H3C K profiles per nozzle.
- #3858 by @mbillow - add a filament in the Slice dialog.
- #3864 by @paulleonartcalvo - filament tables and colours from Bambu Studio.
- #3867 by @JnRDesign - Pushover sound.
- #3871 by @Tomat0r - Firefox OIDC sign-in.
- #3885 by @s0berate - AMS Drying Complete notifications.
- #3894 by @pegoto - add a finished slice to the queue from its toast.
- #3896 by @pegoto - names and links for external inputs.
- #3897 by @pegoto - filament settings per slot.
- #3905 by @bucketphobia - File Manager draws 200 files at a time.
- #3910 by @paulleonartcalvo - drying settings per filament.
- #3912 by @paulleonartcalvo - drying popover with the dryer's slots.
- #3914 by @mbillow - mixed-colour files from Bambu Studio.
- #3916 by @paulleonartcalvo - catalogue colours listed once.
- #3924 by @mbillow - slice and tune mixed-colour projects.
- #3937 by @MorganMLGman - Brother QL-600 and DK-11209 labels.

**Thanks**

To everyone who requested, reported, captured logs, or contributed: @0xCyberFortress, @abezukor, @aidan-gibson, @apizz, @Arn0uDz, @ASR-Fabs, @balin77, @bartweimer, @bigun27, @bobomb, @brandonvincitore, @brianharwell, @bucketphobia, @davidc, @doncaruana, @drkostas, @DSan86, @Eifel-Joe, @embed-3d, @EmcetPL, @FKainka, @gabrielalberton, @GennPen, @githubuser853, @guntars-rakitko, @HappyPuppy21, @HSGEV, @IROKILLER, @jfm-GH, @jimparis, @jinjiangz, @jkalousek, @JnRDesign, @johanlyngsoe, @Keybored02, @Korazu, @loidolt, @lumduan, @Marceltov, @mbillow, @mgeorgieff, @mgera-git, @MichelFR, @mohan456-wqs, @MorganMLGman, @NeighborGeek, @ojimpo, @paulleonartcalvo, @pegoto, @pike00, @pleasantone, @praxisV, @qianmao, @RafalHo, @reapola, @s0berate, @SaadShaya7, @Sawtaytoes, @scroom, @seh-len, @simonkreuchauff-oss, @sstangle73, @sudo-apt-get-rekt, @superflyer11, @tdabasinskas, @texiun, @tgregory86, @theomichail, @Thomansky, @timdonovanuk, @Tomat0r, @tukutt, @user01010111, @worried-networking.

---
**Sponsors**

Bambuddy is sustainable thanks to people who put their money where their use is. If this release saved you time or kept your farm running, the project runs on recurring contributions - there's no paid tier, no telemetry, no upsell, just sustainable maintenance.

- GitHub Sponsors (recurring, 5 tiers from $5/mo to $300/mo) - https://github.com/sponsors/maziggy
- Ko-fi (one-time or recurring) - https://ko-fi.com/maziggy

## 1.4.0-jbo.2

**Bambuddy 1.4.0**

**What this is**

1.4.0 is a big release: 62 new features, 12 changes, 103 fixes and three security updates. 73 community pull requests went in, and 74 people are credited for requests, reports, logs and code.

Much of the work doesn't show on screen. Close to two full weeks of this cycle went into the code alone, with no new features: making the backend sturdier, fixing what that turned up, and testing it. The test suites grew with it, to about 19,100 backend and 6,900 frontend tests, up from about 15,900 and 5,500 in 1.3.2.

The headline is **support for the Bambu Lab P3C** and its seven-slot AMS 3P, next to a long list of work for the H3C: K profiles per rack nozzle, nozzle offset calibration, slot colours, Unload all, remaining weight on the printer and the AMS on an AMS 3H input. **Virtual printers know who sent a file**: every user gets a personal access code for the slicer, and uploads now land in the File Manager instead of the archive. Shared and unattended farms get a **To do** list of everything the queue waits on, plate changers with a plate count, files that clear their own plate, **Loaded Filament First**, job labels for order numbers and filament limits per group. Bambuddy also gets an **MCP endpoint** for AI assistants, **Home Assistant MQTT discovery**, **network Brother QL label printing**, a **charging policy** with energy and printer wear, **AMS drying with each filament's own Bambu Studio settings**, and it prints and slices **mixed-colour files from Bambu Studio**.

New tables and columns are added automatically on both SQLite and PostgreSQL. There are no breaking API changes; a few behaviours change, see **Before you update**.

If you are coming from 1.3.1 or earlier, read the 1.3.2 release notes first; their upgrade callouts apply to you as well.

**Before you update**

- **Virtual printers in Archive mode become File Manager mode.** A virtual printer used to archive every file the slicer sent before it printed. Uploads now go to the File Manager (a shared **Virtual Printer** folder by default), and the archive gets the file when it prints. Virtual printers switch over on upgrade; existing archives stay. In **Review** mode, pending uploads now wait at the top of the File Manager page, and approving needs `library:upload` as well as `queue:create`.

- **A virtual H2C of the 2026 kind (O1C2, serials starting 31B8B) gets a new serial.** Add it in the slicer again once.

- **Update the slicer sidecar images.** They keep tree supports and the prime tower with Bambu Studio (#3825), slice for a High Flow nozzle (#3136), report a multi-colour print's whole filament (#3764) and close the sidecar dependency advisories (#3530).

- **Update the SpoolBuddy daemon** to get the latest tag and weight after a reconnect (#3692) and a settled weight shown as stable (#3691).

- **Native installs need Node.js 22.12 or later.** The installer installs Node.js 22 when it finds an older one; `update.sh` and `update_macos.sh` only warn, and the build still runs, since the release ships the built frontend. Docker and Windows are not affected.

- **A job for one specific printer is refused when its file was sliced for another model (#3843).** This was only checked for "Any model" jobs. Such a job already in the queue waits with the reason until it is moved.

- **With billing on, a reprint is charged at the spools it prints with (#3580)**, not at the archive's first price. The new charging policy (#3581) leaves charges as before until you change it.

- **Existing installs get new default colours in the colour catalogue (#3850).** They are only added, never changed, and a default you delete does not come back.

- **The interface language is now chosen per browser** in the account menu (#3623). The picker under **Settings > General** is now **SpoolBuddy display language**.

- **OpenTag3D tags written as "PETG-", "PLA-C" or "TPU 9"** by SpoolBuddy's Write Tag read as the base material now; write them again to get the full material (#3754).

---

**How to update**

**Docker**

```bash
docker compose pull
docker compose up -d
```

**Native install - recommended path**

```bash
sudo BRANCH=main /opt/bambuddy/install/update.sh
```

**Native install - manual path**

```bash
sudo systemctl stop bambuddy
cd /opt/bambuddy
sudo -u bambuddy git fetch --prune --tags --force origin
sudo -u bambuddy git checkout main
sudo -u bambuddy git reset --hard origin/main
sudo /opt/bambuddy/venv/bin/pip install -r requirements.lock
cd frontend && sudo npm i
sudo systemctl start bambuddy
```

**Windows install**

Download `bambuddy-1.4.0-windows-x64-setup.exe` from this release page (or the unversioned `bambuddy-windows-x64-setup.exe` alias). Existing Windows installs upgrade in place via the in-app Install Update flow.

---

**New**

**Printers:**

- **Bambu Lab P3C support** (#3737, requested by @Arn0uDz, support package by @timdonovanuk) - model detection, camera, firmware updates, chamber temperature, door sensor, airduct mode, maintenance tasks, and the AMS 3P with its seven slots, the PrintTool rack and the seven external inputs.
- **The H3C and P3C show a spool's remaining weight from the inventory** (#3585, requested and contributed by @bobomb in #3586) - assigning a spool sends the slot its size and remaining weight, as Bambu Studio does.
- **Unload all AMS 3H slots at once on the H3C** (#3531, requested by @Korazu) - one button on the AMS 3H card, the same command as the touchscreen's.
- **A name and a link for each external spool input** (#3874, requested by @ASR-Fabs, contributed by @pegoto in #3896) - name the feeder, buffer or dryer on an input, with an **Open** link to its page.
- **BIQU Panda Breath on the printer card** (#1466, requested by @embed-3d) - over MQTT with firmware 1.0.4 or later: chamber temperature, on/off, mode and target. Not tested on a real device yet.
- **A smart plug's temperature auto-off can wait for the bed** (#3464, requested by @EmcetPL, contributed by @Keybored02 in #3539).
- **Drying settings per filament from Bambu Studio's profiles** (#3892, requested and contributed by @paulleonartcalvo in #3910) - a spool dries at its own filament's temperature and time per AMS type; a mixed AMS dries at the lowest temperature for the longest time.
- **The drying popover shows the dryer's slots and takes its settings from the drying plan** (#3892, requested and contributed by @paulleonartcalvo in #3912) - each spool's temperature and last drying, a warning when the chosen temperature is too high for a spool, a spool dried without loading it, and a status view with Stop and Change while it dries.

**Queue and printing:**

- **A To do list of what the queue waits on** (#3615, requested and contributed by @balin77 in #3622) - plates to clear, filament to load, spools too short, staged jobs and plate changers to refill, grouped by printer, with the actions right in the list.
- **Optionally run queued jobs whose filament is loaded first, with a maximum wait** (#3587, requested and contributed by @balin77 in #3627) - **Settings > Workflow > Queue & Dispatch > Loaded Filament First**, off by default.
- **A file or a print job can clear its own plate** (#3576, requested and contributed by @balin77 in #3589) - such a job starts the next one without a plate confirmation.
- **A plate changer's plates are counted per printer** (#3575, requested and contributed by @balin77 in #3588) - at 0 the queue sends the printer nothing, and **Plate Changer Empty** is notified.
- **Queue jobs can carry a label, such as an order number** (#3847, requested by @qianmao) - shown on the card, filterable, and carried into the print log.
- **Duplicate queued and printing jobs** (#3441, requested and contributed by @0xCyberFortress in #3440).
- **A job with alternatives shows its plate and colours in the queue** (#3846, requested by @qianmao).
- **Material type on queue cards** (#3742, requested by @jkalousek, contributed by @JnRDesign in #3783).
- **The queue's preheat and heat soak show on the printer card, the queue and the Cam Wall, with Start now** (#3839, requested by @pegoto).
- **The queue can read the AMS spools loaded during a print before the next job** (#3131, requested by @Thomansky) - off by default.
- **Filament override from the inventory, with a stock hint** (#3590, requested and contributed by @balin77 in #3618) - queue a job for a colour still on the shelf; it waits until the spool is loaded.
- **Print mixed-colour files from Bambu Studio** (#3901, requested and contributed by @mbillow in #3914) - P3C and H3C mixes print with Bambu Studio's mapping, and the dialogs list each plate's mixes and their recipes.
- **Print notifications can name who sent the job** (#3584, requested and contributed by @abezukor in #3601) - `{submitted_by}`, and `{submitted_by_email}` once an admin allows it.
- **Choose which notifications get the camera photo** (#2877, requested by @HappyPuppy21).
- **Pushover notifications can play a chosen sound** (#1637, requested by @brianharwell, contributed by @JnRDesign in #3867).
- **AMS Drying Complete notifications** (#3714, requested and contributed by @s0berate in #3885) - off by default; with the duration and target temperature when known. A stopped or power-interrupted cycle sends none.

**Slicing:**

- **Multi-colour slices use both nozzles on an H2D or X2D** (#3224, contributed by @drkostas in #3270).
- **Slicing and printing on an H2D or X2D with two nozzle sizes, and a nozzle choice per filament** (#3814, requested by @pegoto) - with two nozzles of the same size, a plate of one filament goes to the nozzle that has it loaded.
- **Filament settings per slot in the Slice dialog** (#3878, requested and contributed by @pegoto in #3897) - nozzle temperatures, flow ratio, retraction and max volumetric speed per slot, or the file's own.
- **Add a filament in the Slice dialog** (#3826, requested and contributed by @mbillow in #3858) - for example a PLA support interface on a PETG print.
- **Slice and tune Bambu Studio mixed-colour projects** (#3919, requested and contributed by @mbillow in #3924) - a preset per physical filament only, with each mix tunable for the slice.
- **Add a finished slice to the queue from its toast** (#3880, requested and contributed by @pegoto in #3894) - and a print dialog option to remove the sliced file from the library once it prints.

**Virtual printers:**

- **Personal access codes show who sent a file to a virtual printer** (#1430) - each user's own code, entered in the slicer instead of the virtual printer's, makes the files and queue jobs theirs.
- **A Connect slicer page for users without Settings access** (#3602, requested by @paulleonartcalvo) - their access code, the virtual printers they may use and the CA certificate.
- **A script adds the virtual printer certificate to the slicers** - for Windows (it re-adds it after every slicer update) and Linux / macOS.
- **A virtual printer can be an H3C** (#3442, requested by @mgera-git).

**Inventory, SpoolBuddy and labels:**

- **Print spool and project labels straight on a network Brother QL label printer** (#3612, requested and contributed by @balin77 in #3630) - QL-800, QL-810W and QL-820NWB.
- **Brother QL die-cut labels** (#3829, requested and contributed by @texiun in #3833) - DK-11201, 29 x 90 mm.
- **Brother QL-600 and DK-11209 labels** (#3928, requested and contributed by @MorganMLGman in #3937) - the QL-600 is USB only and needs a bridge serving it on TCP port 9100.
- **Project labels for the bag or box of finished parts** (#3655, requested and contributed by @loidolt in #3667).
- **Look up spools on 3D Filament Profiles, with store prices and a Reorder link** (#2981, requested by @apizz) - by barcode, id or link, with each user's own account.
- **Choose which spool an RFID tag belongs to** (#3658, requested and contributed by @loidolt in #3672).
- **SpoolBuddy reads OpenTag3D, OpenSpool and FilaMan tags for Quick Add** (#3657, requested and contributed by @pleasantone in #3720).
- **A SpoolBuddy device can have the spool it holds assigned to the AMS slot it is loaded into** (#3756, requested and contributed by @pleasantone in #3772, #3773 and #3774).
- **Add Spool starts with your last spool and lists the brand's colours and empty spools first** (#3619, requested and contributed by @balin77 in #3626).
- **Add Spool can order the catalog colours by colour** (#3633, requested and contributed by @balin77 in #3750).
- **Copy a spool several times at once, and the whole Quick Add row is the switch** (#3748, requested and contributed by @JnRDesign in #3757).
- **A spool's nozzle temperature range is filled in from its slicer preset** (#3769, requested and contributed by @HSGEV in #3779).
- **Assign Spool opens with the search box ready** (#3093, requested by @githubuser853, contributed by @JnRDesign in #3784) - with a mouse only, never on the kiosk.
- **The inventory CSV export contains every spool field** (#3324, requested by @tgregory86, contributed by @Keybored02 in #3549).
- **Bambu TPU 75A(2.85mm), Bambu PLA Palette and Generic TPU(2.85mm) in the spool form, and Bambu Studio's colours in the colour catalogue** (#3850, requested and contributed by @paulleonartcalvo in #3864) - 167 Bambu Lab colours added, generated from Bambu Studio's profiles.
- **An AMS backup switch on a multi-filament print is shared out between the spools** (#3650, requested and contributed by @Eifel-Joe in #3653).

**Users, billing and integrations:**

- **An MCP endpoint for AI assistants** (#3818, requested and contributed by @tdabasinskas in #3821) - off by default, at `/mcp`, signed in with an API key and limited exactly as the key is.
- **A Home Assistant notification provider can run any Home Assistant action** (#2778, from #1016 requested by @IROKILLER) - a new **Action** mode sends the Data (JSON) as the service call, for example to turn the lights off when a print finishes.
- **Home Assistant finds the printers on its own over MQTT** (#3724, requested and contributed by @MichelFR in #3732) - **Home Assistant discovery** under MQTT Publishing, off by default, read-only.
- **Limit which filaments a group may print with** (#3522, requested and contributed by @paulleonartcalvo in #3567).
- **A charging policy: print charges can include energy and printer wear** (#3581, requested and contributed by @paulleonartcalvo in #3605).
- **Every user can choose the interface language** (#3623, requested by @balin77) - see **Before you update**.
- **API keys in a header on the camera snapshot and stream routes** (#3707, requested and contributed by @Marceltov in #3719).
- **Saudi riyal (SAR) as a cost currency** (#3845, requested by @bucketphobia).

**Projects, archives, File Manager and maintenance:**

- **A project's files show what is printing, queued and failed, not only what is done** (#3745, requested and contributed by @tukutt in #3776).
- **A version group is one card in the File Manager** (#3628, requested and contributed by @balin77 in #3643).
- **Archive page controls above the results** (#3079, requested by @Arn0uDz, contributed by @JnRDesign in #3785).
- **Maintenance tasks can be due after a number of prints or grams of filament** (#3086, requested by @GennPen, grams suggested by @aidan-gibson).

**Changed**

- **The File Manager opens quickly on a large library** (#3903, contributed by @bucketphobia in #3905) - the grid and list draw 200 files at a time: 0.3 s instead of 4.2 s for 9,560 files.
- **The Windows installer is code-signed** - with the SignPath Foundation's certificate (free code signing provided by SignPath.io), so Windows no longer reports an unknown publisher. SmartScreen may still warn on the first signed releases. See the [code signing policy](https://bambuddy.cool/code-signing.html).
- **Settings > Workflow is split into four sub-tabs** - Queue & Dispatch, Printing, Filament Matching, and Slicer & Pipelines.
- **Virtual printers put uploads in the File Manager, not the archive** - see **Before you update**.
- **A queue virtual printer shows where its jobs go, and its target can be cleared** - back to **Any available [model]**.
- **Virtual printer cards start collapsed.**
- **Native installs need Node.js 22.12 or later** - see **Before you update**.
- **With billing on, a reprint is charged at the spools it prints with** (#3580, requested and contributed by @paulleonartcalvo in #3604).
- **The "job assigned" notification is sent once the job can start on its printer** (#3522, contributed by @paulleonartcalvo in #3567).
- **Weight syncs from the AMS keep a weight that already matches the printer** (#3585, contributed by @bobomb in #3586) - no more 965 g written back as 960 g.
- **Groundwork for assigning a spool to the AMS slot it is loaded into** (#3756, contributed by @pleasantone in #3772 and #3773).
- **An empty AMS 3H or AMS 3P slot shows the spool on its external input** (#3927, requested by @jfm-GH) - a spool drying in a slot without being fed in no longer reads Empty; it shows marked Ext, as in Bambu Studio.

**Fixes**

**Queue, printing and printers:**

- H3C and P3C jobs went out without nozzle offset calibration (#3886, reported by @pegoto). They now get it, as from Bambu Studio.
- A queued job the printer refused right after the print command was sent again (#3886, reported by @pegoto). It now fails at once with the printer's error.
- A file sliced for another model could be printed on one specific printer, and an A1 file drove a P1S's toolhead into the corner (#3843, reported by @sstangle73).
- An H2C refused jobs sliced for the nozzle on its fixed left hotend (#3803, reported by @mgeorgieff).
- A printer in maintenance mode still got queue jobs pinned to it, for example from a Virtual Printer in Queue mode, and an Auto On plug even switched it on (#3922, reported by @worried-networking). Such a job now waits until maintenance ends.
- A printer could stay offline after an MQTT drop until Bambuddy was restarted (#3946, reported by @bartweimer). The connection watchdog now rebuilds it, and failed reconnects are logged.
- Memory kept growing on a long-running install, by 65-95 MiB a day (#3834, reported by @doncaruana). The Docker image and native installs now limit glibc's memory arenas, and Bambuddy opts out of transparent huge pages for itself.
- A staged job switched to Schedule never started at its time (#3819, reported by @DSan86).
- A job queued with alternatives showed only on the first model's printer cards (#3815, reported by @pegoto).
- Queued jobs printed in the wrong colour: a Force color match tick was cleared without notice, and a tray of the sliced preset won in any colour (#3733, reported by @simonkreuchauff-oss).
- Auto-mapping gave a slot the first tray of its type instead of the nearest colour (#3917, reported by @mbillow).
- Enforce color held a job forever over a colour difference no eye can see (#3763, reported by @balin77).
- A forced-colour job edited onto one or several printers looked set to a spool it would not print with, or dropped the spool picked per printer (#3711, reported by @NeighborGeek).
- A job waiting for a spool that is too short can now be printed anyway (#3659, reported by @balin77).
- The Queue Job Waiting notification for a short spool said `filament_short` (#3642, reported and contributed by @balin77 in #3749).
- A queue preheat right after a cancelled one left an H3C's chamber cold (#3839, reported by @pegoto).
- Short queued jobs overlapped on the queue Timeline; it now also zooms to 2, 6 or 12 hours (#3796, reported via the in-app form).
- A printer whose file service hung was worn out by upload retries until it answered "421 too many connections" (#3790, reported by @superflyer11).
- Uploads to the printer ran in FTP ASCII mode (#3853, reported by @lumduan). No known printer was affected; the upload now asks for binary mode.
- A printer card showed Offline before its status had loaded (#3570, reported by @pike00).
- The AMS 3P card made the Printers page scroll sideways on a phone (#3899, reported by @mbillow). Its seven slots are now staggered in two rows, as on the unit.
- On a phone, the Printers page header wrapped the next-available time, and Pause/Stop did not line up with the controls (#3663, reported by @mohan456-wqs).
- Cam Wall tiles and the stream overlay went black for a moment every minute (#3837, reported by @pegoto).
- A P1S timelapse was not attached when the card could not be read at print start (#3788, reported by @sstangle73).
- The printer's timelapse was lost when an external camera recorded a layer timelapse (#3787, reported and contributed by @JnRDesign in #3793).
- A camera stream that would not stop was never logged. Found by CodeQL.

**Slicing and previews:**

- Files sliced in Bambuddy could not be opened in Bambu Studio, and sliced plates after the first lost their details (#3898, reported by @seh-len). Files already in the library and archives are read repaired too.
- Server slicing with Bambu Studio turned tree supports into normal ones and dropped the prime tower (#3825, reported and fixed by @mbillow). Needs the updated sidecar images.
- Re-slicing for a printer of the other nozzle class failed when the objects could not be arranged, for example a 240 mm part from an A1 for the X2D (#3945, reported by @johanlyngsoe). It is now retried with the original layout.
- A slice for a printer with a High Flow nozzle made the printer warn that the nozzle does not match (#3136, reported by @jinjiangz and @sudo-apt-get-rekt). The Slice dialog has a **Nozzle flow** choice; needs the updated sidecar images.
- The Slice dialog greyed out the slot an unsliced project actually prints with, and a whole job could slice as ABS (#3797, reported by @praxisV).
- A support filament picked in the Slice dialog was replaced before the slice (#3736, reported by @FKainka).
- Slicing a 3MF with its mesh in 3D/3dmodel.model took gigabytes of memory and lost its painted filaments (#3792, reported by @sstangle73).
- A multi-colour slice reported only the first filament's grams (#3764, reported by @Marceltov).
- Editing a Bambu Cloud preset broke the pipelines, AMS slots, spools and Spoolman spools that used it, because the edit saves a new copy under a new id (#3930, reported by @johanlyngsoe). They now follow the new copy, and the Slice dialog no longer applies a pipeline whose preset is gone.
- Open in Slicer handed OrcaSlicer an STL as `.stl.3mf` (#3849, reported by @bigun27).
- The 3D and G-code previews drew a 256 mm bed for most files (#3813, reported by @pegoto).
- The G-code preview mishandled relative moves, arcs and trailing comments, and shared filaments 15 and 16 (#3696, #3697, #3699, reported and contributed by @user01010111 in #3706).
- Source 3MF models showed inside out in the 3D preview (#3674, reported and contributed by @user01010111 in #3690).

**AMS, inventory and Spoolman:**

- Configure AMS Slot listed a filament's colours twice (#3915, reported and contributed by @paulleonartcalvo in #3916).
- An AMS on an H3C's AMS 3H input showed its active slot on the AMS 3H, and usage could go to the wrong spool (#3906, reported by @reapola).
- AMS 3H drying marked every spool in the unit as dried (#3891, reported by @paulleonartcalvo).
- Load, Unload and Unload all were refused on the P3C's AMS 3P (#3737, reported by @timdonovanuk).
- Assigning a spool to a configured H3C slot left the slot's old colour (#3767, reported by @guntars-rakitko).
- A clear spool assigned to an empty AMS slot showed a black swatch in its hover card (#3434).
- K profiles on an H3C are kept per rack nozzle, and the slot dialog lists the profiles of the nozzle the slot feeds (#3828, reported and contributed by @JnRDesign in #3844).
- A spool's stored K profile could be hidden, impossible to clear and re-applied at every RFID read (#3857, reported by @pleasantone).
- A Bambu spool's own slicer preset was lost every time it was loaded (#3514, reported by @pleasantone).
- Assigning a spool on an offline printer said the slot was configured, and never configured it (#3771, reported by @pleasantone).
- Assigning a spool to a printer that doesn't exist was stored (#3770, reported by @pleasantone).
- Saving a spool wiped its nozzle temperature range (#3768, reported by @HSGEV).
- A decimal scale weight broke the inventory list (#3799, reported by @Sawtaytoes).
- A used-up spool without RFID showed as full on the printer card (#3738, reported by @balin77).
- Imported filament profiles were missing from a spool's per-nozzle preset picker (#3731, reported by @theomichail).
- Add Spool could store a subtype twice, as in "PLA Basic Basic" (#3671, reported and contributed by @brandonvincitore in #3704).
- A spool that ran out mid-print was charged again on top of its backup (#3860, reported by @RafalHo).
- A failed print charged half a spool to a support filament it barely used (#3939, reported by @davidc). A filament the slicer weighs at 0.00 g is now mapped and charged nothing, and the X2D no longer stops with "Failed to get AMS mapping table".
- Filament on an AMS-HT was charged to no spool when the print was started on the printer (#3947, reported by @davidc).
- A print whose spool was empty when it started was charged twice (#3840, reported by @ojimpo).
- Filament use of an external-spool print on an A2L or H2S could go to an empty AMS slot (#3832, reported by @SaadShaya7).
- A finished print after a backup spool switch charged the backup spool too little (#3322, reported by @jimparis).
- A cancelled print after a backup spool switch was shared out differently by the two inventories (#3652, reported and contributed by @Eifel-Joe in #3654).
- Filament usage was wrong with absolute extrusion when a print stopped or was split between spools (#3693, reported and contributed by @user01010111 in #3716).
- OpenTag3D tags cut a material longer than 5 characters (#3754, reported by @pleasantone). See **Before you update**.
- A cancelled or forgotten SpoolBuddy tag write wrote the next tag (#3503, reported by @pleasantone).
- SpoolBuddy restored an old tag or weight after reconnecting (#3692, reported and contributed by @user01010111 in #3713). Needs the updated daemon.
- SpoolBuddy never showed a settled weight as stable (#3691, reported by @user01010111). Needs the updated daemon.

**Drying, smart plugs and notifications:**

- Auto-drying never dried the H3C's AMS 3H (#3892). It now dries it from its two dryer slots, with the dryer's own humidity.
- Auto-off cut the printer's power during an AMS drying cycle (#3660, reported by @worried-networking).
- A drying cycle cut off by a power loss switched the plug off again when the printer came back (#3662, reported by @worried-networking).
- The MQTT smart plug service could flood the log with an endless reconnect loop (#3747, reported and contributed by @MichelFR in #3766).
- Smart plug buttons looked usable without the permission for them (#3855, reported by @paulleonartcalvo).
- A restart sent low-filament alerts again (#3877, reported by @pegoto).

**Archives, projects, billing and backup:**

- The archive purge removed favourites (#3700, reported by @user01010111).
- A project's Activity Timeline showed nothing for a file printed again (#3673, reported and contributed by @Thomansky in #3710).
- A project card's menu was cut off at the bottom of a short card (#3739, reported by @balin77).
- Print Activity lost historical prints when a date range grew past seven days (#3695, reported and contributed by @user01010111 in #3705).
- Deposits could not partly repay a negative balance (#3684, reported and contributed by @user01010111 in #3688).
- Batch edits could not clear the project, due date and notes (#3698, reported and contributed by @user01010111 in #3717).
- A backup could damage a live SQLite database, and a backup and a restore could run into each other (#3309, reported and contributed by @Thomansky in #3372).
- Weekly local backups never ran on an install restarted within a week (#3810, reported by @pleasantone).
- Full restores left folders that were empty at backup time as they were (#3694, reported and contributed by @user01010111 in #3708).

**Virtual printers:**


- A virtual printer whose address was not up yet at startup never started (#3687, reported by @Eifel-Joe).
- A slicer whose clock was a little behind could not connect to a virtual printer.
- A virtual H2C reported the wrong model to the slicer. See **Before you update**.
- The virtual printer help texts named the old modes.

**Users, settings and interface:**

- OIDC autologin could loop after a failed sign-in, and Firefox could not finish it (#3863, reported and contributed by @Tomat0r in #3871).
- Entering a token on the Network settings saved it again every second (#3809).
- User and group management permissions looked delegable to non-admins (#3729).
- Tall dialogs could not scroll on short screens or with the phone keyboard open (#3664, reported by @gabrielalberton).
- The interface crashed when the browser translated the page (#3647, reported by @balin77).
- About 400 texts hardcoded in English and 193 texts missing from every language are translated, and the language check catches new ones (#3638, #3631, reported by @mohan456-wqs, Simplified Chinese contributed in #3637).
- German: one word for each part of the printer, "Sie" throughout, and natural progress messages (#3734, contributed by @scroom in #3746, #3775, #3791, #3798 and #3807).

**Development:**

- Frontend tests failed now and then (#3893, reported by @pegoto).
- Backend tests wrote into the checkout (#3884, reported by @pleasantone).

**Security**

- **React Router 7.18.7, and patched `minimatch`, `ws` and `cross-spawn`** - the `matchPath` ReDoS runs in the browser against the app's own routes; the rest need server rendering or are build and test tooling only.
- **DOMPurify 3.5.1** - its fixes are in a mode Bambuddy does not use; updated so the audit is clean.
- **Slicer sidecar images: dependency updates and no build tools in the image** (#3530, reported and fixed by @pleasantone) - multer, body-parser, path-to-regexp and qs, reachable through the sidecar API. Needs the updated sidecar images.

**Merged community PRs in this release**

- #3270 by @drkostas - multi-colour slices use both nozzles.
- #3372 by @Thomansky - safe SQLite backups, one backup or restore at a time.
- #3440 by @0xCyberFortress - duplicate queued and printing jobs.
- #3539 by @Keybored02 - temperature auto-off can wait for the bed.
- #3549 by @Keybored02 - the inventory CSV export contains every spool field.
- #3567 by @paulleonartcalvo - limit which filaments a group may print with.
- #3586 by @bobomb - remaining weight to the H3C and P3C.
- #3588 by @balin77 - plate changer count.
- #3589 by @balin77 - a file or job can clear its own plate.
- #3601 by @abezukor - who sent the job, in print notifications.
- #3604 by @paulleonartcalvo - reprints charged at their spools.
- #3605 by @paulleonartcalvo - charging policy.
- #3618 by @balin77 - filament override from the inventory.
- #3622 by @balin77 - the To do list.
- #3625 by @balin77 - interface language per user.
- #3626 by @balin77 - Add Spool starts with the last spool.
- #3627 by @balin77 - Loaded Filament First.
- #3630 by @balin77 - network Brother QL label printing.
- #3637 by @mohan456-wqs - missing texts, Simplified Chinese.
- #3643 by @balin77 - version groups as one card.
- #3653 by @Eifel-Joe - backup switch split on multi-filament prints.
- #3654 by @Eifel-Joe - backup switch split of a cancelled print.
- #3667 by @loidolt - project labels.
- #3672 by @loidolt - choose which spool an RFID tag belongs to.
- #3688 by @user01010111 - deposits partly repay a negative balance.
- #3690 by @user01010111 - inside-out 3MF models in the 3D preview.
- #3704 by @brandonvincitore - subtype stored once.
- #3705 by @user01010111 - Print Activity keeps historical prints.
- #3706 by @user01010111 - G-code preview moves, comments and filament switches.
- #3708 by @user01010111 - full restores clear empty folders.
- #3710 by @Thomansky - project timeline per print.
- #3713 by @user01010111 - SpoolBuddy state after reconnecting.
- #3716 by @user01010111 - usage with absolute extrusion.
- #3717 by @user01010111 - batch edits can clear fields.
- #3719 by @Marceltov - API keys in a header on the camera routes.
- #3720 by @pleasantone - SpoolBuddy reads OpenTag3D, OpenSpool and FilaMan tags.
- #3732 by @MichelFR - Home Assistant MQTT discovery.
- #3746 by @scroom - German: common strings.
- #3749 by @balin77 - Job Waiting names what is short.
- #3750 by @balin77 - catalog colours ordered by colour.
- #3757 by @JnRDesign - copy a spool several times.
- #3766 by @MichelFR - MQTT smart plug reconnect loop.
- #3772 by @pleasantone - one service for spool assignments.
- #3773 by @pleasantone - spool presence in a slot.
- #3774 by @pleasantone - SpoolBuddy pending load.
- #3775 by @scroom - German: "Sie" for pronouns.
- #3776 by @tukutt - project file status.
- #3779 by @HSGEV - nozzle temperature range from the preset.
- #3783 by @JnRDesign - material type on queue cards.
- #3784 by @JnRDesign - Assign Spool search focus.
- #3785 by @JnRDesign - archive page controls at the top.
- #3791 by @scroom - German: "Sie" for imperatives.
- #3793 by @JnRDesign - printer timelapse kept with a layer timelapse.
- #3798 by @scroom - German: status messages.
- #3807 by @scroom - German: bed, plate, slot and plate clearing.
- #3821 by @tdabasinskas - MCP endpoint.
- #3833 by @texiun - Brother DK-11201 die-cut labels.
- #3844 by @JnRDesign - H3C K profiles per nozzle.
- #3858 by @mbillow - add a filament in the Slice dialog.
- #3864 by @paulleonartcalvo - filament tables and colours from Bambu Studio.
- #3867 by @JnRDesign - Pushover sound.
- #3871 by @Tomat0r - Firefox OIDC sign-in.
- #3885 by @s0berate - AMS Drying Complete notifications.
- #3894 by @pegoto - add a finished slice to the queue from its toast.
- #3896 by @pegoto - names and links for external inputs.
- #3897 by @pegoto - filament settings per slot.
- #3905 by @bucketphobia - File Manager draws 200 files at a time.
- #3910 by @paulleonartcalvo - drying settings per filament.
- #3912 by @paulleonartcalvo - drying popover with the dryer's slots.
- #3914 by @mbillow - mixed-colour files from Bambu Studio.
- #3916 by @paulleonartcalvo - catalogue colours listed once.
- #3924 by @mbillow - slice and tune mixed-colour projects.
- #3937 by @MorganMLGman - Brother QL-600 and DK-11209 labels.

**Thanks**

To everyone who requested, reported, captured logs, or contributed: @0xCyberFortress, @abezukor, @aidan-gibson, @apizz, @Arn0uDz, @ASR-Fabs, @balin77, @bartweimer, @bigun27, @bobomb, @brandonvincitore, @brianharwell, @bucketphobia, @davidc, @doncaruana, @drkostas, @DSan86, @Eifel-Joe, @embed-3d, @EmcetPL, @FKainka, @gabrielalberton, @GennPen, @githubuser853, @guntars-rakitko, @HappyPuppy21, @HSGEV, @IROKILLER, @jfm-GH, @jimparis, @jinjiangz, @jkalousek, @JnRDesign, @johanlyngsoe, @Keybored02, @Korazu, @loidolt, @lumduan, @Marceltov, @mbillow, @mgeorgieff, @mgera-git, @MichelFR, @mohan456-wqs, @MorganMLGman, @NeighborGeek, @ojimpo, @paulleonartcalvo, @pegoto, @pike00, @pleasantone, @praxisV, @qianmao, @RafalHo, @reapola, @s0berate, @SaadShaya7, @Sawtaytoes, @scroom, @seh-len, @simonkreuchauff-oss, @sstangle73, @sudo-apt-get-rekt, @superflyer11, @tdabasinskas, @texiun, @tgregory86, @theomichail, @Thomansky, @timdonovanuk, @Tomat0r, @tukutt, @user01010111, @worried-networking.

---
**Sponsors**

Bambuddy is sustainable thanks to people who put their money where their use is. If this release saved you time or kept your farm running, the project runs on recurring contributions - there's no paid tier, no telemetry, no upsell, just sustainable maintenance.

- GitHub Sponsors (recurring, 5 tiers from $5/mo to $300/mo) - https://github.com/sponsors/maziggy
- Ko-fi (one-time or recurring) - https://ko-fi.com/maziggy

## 1.4.0-jbo.1

**Bambuddy 1.4.0**

**What this is**

1.4.0 is a big release: 62 new features, 12 changes, 103 fixes and three security updates. 73 community pull requests went in, and 74 people are credited for requests, reports, logs and code.

Much of the work doesn't show on screen. Close to two full weeks of this cycle went into the code alone, with no new features: making the backend sturdier, fixing what that turned up, and testing it. The test suites grew with it, to about 19,100 backend and 6,900 frontend tests, up from about 15,900 and 5,500 in 1.3.2.

The headline is **support for the Bambu Lab P3C** and its seven-slot AMS 3P, next to a long list of work for the H3C: K profiles per rack nozzle, nozzle offset calibration, slot colours, Unload all, remaining weight on the printer and the AMS on an AMS 3H input. **Virtual printers know who sent a file**: every user gets a personal access code for the slicer, and uploads now land in the File Manager instead of the archive. Shared and unattended farms get a **To do** list of everything the queue waits on, plate changers with a plate count, files that clear their own plate, **Loaded Filament First**, job labels for order numbers and filament limits per group. Bambuddy also gets an **MCP endpoint** for AI assistants, **Home Assistant MQTT discovery**, **network Brother QL label printing**, a **charging policy** with energy and printer wear, **AMS drying with each filament's own Bambu Studio settings**, and it prints and slices **mixed-colour files from Bambu Studio**.

New tables and columns are added automatically on both SQLite and PostgreSQL. There are no breaking API changes; a few behaviours change, see **Before you update**.

If you are coming from 1.3.1 or earlier, read the 1.3.2 release notes first; their upgrade callouts apply to you as well.

**Before you update**

- **Virtual printers in Archive mode become File Manager mode.** A virtual printer used to archive every file the slicer sent before it printed. Uploads now go to the File Manager (a shared **Virtual Printer** folder by default), and the archive gets the file when it prints. Virtual printers switch over on upgrade; existing archives stay. In **Review** mode, pending uploads now wait at the top of the File Manager page, and approving needs `library:upload` as well as `queue:create`.

- **A virtual H2C of the 2026 kind (O1C2, serials starting 31B8B) gets a new serial.** Add it in the slicer again once.

- **Update the slicer sidecar images.** They keep tree supports and the prime tower with Bambu Studio (#3825), slice for a High Flow nozzle (#3136), report a multi-colour print's whole filament (#3764) and close the sidecar dependency advisories (#3530).

- **Update the SpoolBuddy daemon** to get the latest tag and weight after a reconnect (#3692) and a settled weight shown as stable (#3691).

- **Native installs need Node.js 22.12 or later.** The installer installs Node.js 22 when it finds an older one; `update.sh` and `update_macos.sh` only warn, and the build still runs, since the release ships the built frontend. Docker and Windows are not affected.

- **A job for one specific printer is refused when its file was sliced for another model (#3843).** This was only checked for "Any model" jobs. Such a job already in the queue waits with the reason until it is moved.

- **With billing on, a reprint is charged at the spools it prints with (#3580)**, not at the archive's first price. The new charging policy (#3581) leaves charges as before until you change it.

- **Existing installs get new default colours in the colour catalogue (#3850).** They are only added, never changed, and a default you delete does not come back.

- **The interface language is now chosen per browser** in the account menu (#3623). The picker under **Settings > General** is now **SpoolBuddy display language**.

- **OpenTag3D tags written as "PETG-", "PLA-C" or "TPU 9"** by SpoolBuddy's Write Tag read as the base material now; write them again to get the full material (#3754).

---

**How to update**

**Docker**

```bash
docker compose pull
docker compose up -d
```

**Native install - recommended path**

```bash
sudo BRANCH=main /opt/bambuddy/install/update.sh
```

**Native install - manual path**

```bash
sudo systemctl stop bambuddy
cd /opt/bambuddy
sudo -u bambuddy git fetch --prune --tags --force origin
sudo -u bambuddy git checkout main
sudo -u bambuddy git reset --hard origin/main
sudo /opt/bambuddy/venv/bin/pip install -r requirements.lock
cd frontend && sudo npm i
sudo systemctl start bambuddy
```

**Windows install**

Download `bambuddy-1.4.0-windows-x64-setup.exe` from this release page (or the unversioned `bambuddy-windows-x64-setup.exe` alias). Existing Windows installs upgrade in place via the in-app Install Update flow.

---

**New**

**Printers:**

- **Bambu Lab P3C support** (#3737, requested by @Arn0uDz, support package by @timdonovanuk) - model detection, camera, firmware updates, chamber temperature, door sensor, airduct mode, maintenance tasks, and the AMS 3P with its seven slots, the PrintTool rack and the seven external inputs.
- **The H3C and P3C show a spool's remaining weight from the inventory** (#3585, requested and contributed by @bobomb in #3586) - assigning a spool sends the slot its size and remaining weight, as Bambu Studio does.
- **Unload all AMS 3H slots at once on the H3C** (#3531, requested by @Korazu) - one button on the AMS 3H card, the same command as the touchscreen's.
- **A name and a link for each external spool input** (#3874, requested by @ASR-Fabs, contributed by @pegoto in #3896) - name the feeder, buffer or dryer on an input, with an **Open** link to its page.
- **BIQU Panda Breath on the printer card** (#1466, requested by @embed-3d) - over MQTT with firmware 1.0.4 or later: chamber temperature, on/off, mode and target. Not tested on a real device yet.
- **A smart plug's temperature auto-off can wait for the bed** (#3464, requested by @EmcetPL, contributed by @Keybored02 in #3539).
- **Drying settings per filament from Bambu Studio's profiles** (#3892, requested and contributed by @paulleonartcalvo in #3910) - a spool dries at its own filament's temperature and time per AMS type; a mixed AMS dries at the lowest temperature for the longest time.
- **The drying popover shows the dryer's slots and takes its settings from the drying plan** (#3892, requested and contributed by @paulleonartcalvo in #3912) - each spool's temperature and last drying, a warning when the chosen temperature is too high for a spool, a spool dried without loading it, and a status view with Stop and Change while it dries.

**Queue and printing:**

- **A To do list of what the queue waits on** (#3615, requested and contributed by @balin77 in #3622) - plates to clear, filament to load, spools too short, staged jobs and plate changers to refill, grouped by printer, with the actions right in the list.
- **Optionally run queued jobs whose filament is loaded first, with a maximum wait** (#3587, requested and contributed by @balin77 in #3627) - **Settings > Workflow > Queue & Dispatch > Loaded Filament First**, off by default.
- **A file or a print job can clear its own plate** (#3576, requested and contributed by @balin77 in #3589) - such a job starts the next one without a plate confirmation.
- **A plate changer's plates are counted per printer** (#3575, requested and contributed by @balin77 in #3588) - at 0 the queue sends the printer nothing, and **Plate Changer Empty** is notified.
- **Queue jobs can carry a label, such as an order number** (#3847, requested by @qianmao) - shown on the card, filterable, and carried into the print log.
- **Duplicate queued and printing jobs** (#3441, requested and contributed by @0xCyberFortress in #3440).
- **A job with alternatives shows its plate and colours in the queue** (#3846, requested by @qianmao).
- **Material type on queue cards** (#3742, requested by @jkalousek, contributed by @JnRDesign in #3783).
- **The queue's preheat and heat soak show on the printer card, the queue and the Cam Wall, with Start now** (#3839, requested by @pegoto).
- **The queue can read the AMS spools loaded during a print before the next job** (#3131, requested by @Thomansky) - off by default.
- **Filament override from the inventory, with a stock hint** (#3590, requested and contributed by @balin77 in #3618) - queue a job for a colour still on the shelf; it waits until the spool is loaded.
- **Print mixed-colour files from Bambu Studio** (#3901, requested and contributed by @mbillow in #3914) - P3C and H3C mixes print with Bambu Studio's mapping, and the dialogs list each plate's mixes and their recipes.
- **Print notifications can name who sent the job** (#3584, requested and contributed by @abezukor in #3601) - `{submitted_by}`, and `{submitted_by_email}` once an admin allows it.
- **Choose which notifications get the camera photo** (#2877, requested by @HappyPuppy21).
- **Pushover notifications can play a chosen sound** (#1637, requested by @brianharwell, contributed by @JnRDesign in #3867).
- **AMS Drying Complete notifications** (#3714, requested and contributed by @s0berate in #3885) - off by default; with the duration and target temperature when known. A stopped or power-interrupted cycle sends none.

**Slicing:**

- **Multi-colour slices use both nozzles on an H2D or X2D** (#3224, contributed by @drkostas in #3270).
- **Slicing and printing on an H2D or X2D with two nozzle sizes, and a nozzle choice per filament** (#3814, requested by @pegoto) - with two nozzles of the same size, a plate of one filament goes to the nozzle that has it loaded.
- **Filament settings per slot in the Slice dialog** (#3878, requested and contributed by @pegoto in #3897) - nozzle temperatures, flow ratio, retraction and max volumetric speed per slot, or the file's own.
- **Add a filament in the Slice dialog** (#3826, requested and contributed by @mbillow in #3858) - for example a PLA support interface on a PETG print.
- **Slice and tune Bambu Studio mixed-colour projects** (#3919, requested and contributed by @mbillow in #3924) - a preset per physical filament only, with each mix tunable for the slice.
- **Add a finished slice to the queue from its toast** (#3880, requested and contributed by @pegoto in #3894) - and a print dialog option to remove the sliced file from the library once it prints.

**Virtual printers:**

- **Personal access codes show who sent a file to a virtual printer** (#1430) - each user's own code, entered in the slicer instead of the virtual printer's, makes the files and queue jobs theirs.
- **A Connect slicer page for users without Settings access** (#3602, requested by @paulleonartcalvo) - their access code, the virtual printers they may use and the CA certificate.
- **A script adds the virtual printer certificate to the slicers** - for Windows (it re-adds it after every slicer update) and Linux / macOS.
- **A virtual printer can be an H3C** (#3442, requested by @mgera-git).

**Inventory, SpoolBuddy and labels:**

- **Print spool and project labels straight on a network Brother QL label printer** (#3612, requested and contributed by @balin77 in #3630) - QL-800, QL-810W and QL-820NWB.
- **Brother QL die-cut labels** (#3829, requested and contributed by @texiun in #3833) - DK-11201, 29 x 90 mm.
- **Brother QL-600 and DK-11209 labels** (#3928, requested and contributed by @MorganMLGman in #3937) - the QL-600 is USB only and needs a bridge serving it on TCP port 9100.
- **Project labels for the bag or box of finished parts** (#3655, requested and contributed by @loidolt in #3667).
- **Look up spools on 3D Filament Profiles, with store prices and a Reorder link** (#2981, requested by @apizz) - by barcode, id or link, with each user's own account.
- **Choose which spool an RFID tag belongs to** (#3658, requested and contributed by @loidolt in #3672).
- **SpoolBuddy reads OpenTag3D, OpenSpool and FilaMan tags for Quick Add** (#3657, requested and contributed by @pleasantone in #3720).
- **A SpoolBuddy device can have the spool it holds assigned to the AMS slot it is loaded into** (#3756, requested and contributed by @pleasantone in #3772, #3773 and #3774).
- **Add Spool starts with your last spool and lists the brand's colours and empty spools first** (#3619, requested and contributed by @balin77 in #3626).
- **Add Spool can order the catalog colours by colour** (#3633, requested and contributed by @balin77 in #3750).
- **Copy a spool several times at once, and the whole Quick Add row is the switch** (#3748, requested and contributed by @JnRDesign in #3757).
- **A spool's nozzle temperature range is filled in from its slicer preset** (#3769, requested and contributed by @HSGEV in #3779).
- **Assign Spool opens with the search box ready** (#3093, requested by @githubuser853, contributed by @JnRDesign in #3784) - with a mouse only, never on the kiosk.
- **The inventory CSV export contains every spool field** (#3324, requested by @tgregory86, contributed by @Keybored02 in #3549).
- **Bambu TPU 75A(2.85mm), Bambu PLA Palette and Generic TPU(2.85mm) in the spool form, and Bambu Studio's colours in the colour catalogue** (#3850, requested and contributed by @paulleonartcalvo in #3864) - 167 Bambu Lab colours added, generated from Bambu Studio's profiles.
- **An AMS backup switch on a multi-filament print is shared out between the spools** (#3650, requested and contributed by @Eifel-Joe in #3653).

**Users, billing and integrations:**

- **An MCP endpoint for AI assistants** (#3818, requested and contributed by @tdabasinskas in #3821) - off by default, at `/mcp`, signed in with an API key and limited exactly as the key is.
- **A Home Assistant notification provider can run any Home Assistant action** (#2778, from #1016 requested by @IROKILLER) - a new **Action** mode sends the Data (JSON) as the service call, for example to turn the lights off when a print finishes.
- **Home Assistant finds the printers on its own over MQTT** (#3724, requested and contributed by @MichelFR in #3732) - **Home Assistant discovery** under MQTT Publishing, off by default, read-only.
- **Limit which filaments a group may print with** (#3522, requested and contributed by @paulleonartcalvo in #3567).
- **A charging policy: print charges can include energy and printer wear** (#3581, requested and contributed by @paulleonartcalvo in #3605).
- **Every user can choose the interface language** (#3623, requested by @balin77) - see **Before you update**.
- **API keys in a header on the camera snapshot and stream routes** (#3707, requested and contributed by @Marceltov in #3719).
- **Saudi riyal (SAR) as a cost currency** (#3845, requested by @bucketphobia).

**Projects, archives, File Manager and maintenance:**

- **A project's files show what is printing, queued and failed, not only what is done** (#3745, requested and contributed by @tukutt in #3776).
- **A version group is one card in the File Manager** (#3628, requested and contributed by @balin77 in #3643).
- **Archive page controls above the results** (#3079, requested by @Arn0uDz, contributed by @JnRDesign in #3785).
- **Maintenance tasks can be due after a number of prints or grams of filament** (#3086, requested by @GennPen, grams suggested by @aidan-gibson).

**Changed**

- **The File Manager opens quickly on a large library** (#3903, contributed by @bucketphobia in #3905) - the grid and list draw 200 files at a time: 0.3 s instead of 4.2 s for 9,560 files.
- **The Windows installer is code-signed** - with the SignPath Foundation's certificate (free code signing provided by SignPath.io), so Windows no longer reports an unknown publisher. SmartScreen may still warn on the first signed releases. See the [code signing policy](https://bambuddy.cool/code-signing.html).
- **Settings > Workflow is split into four sub-tabs** - Queue & Dispatch, Printing, Filament Matching, and Slicer & Pipelines.
- **Virtual printers put uploads in the File Manager, not the archive** - see **Before you update**.
- **A queue virtual printer shows where its jobs go, and its target can be cleared** - back to **Any available [model]**.
- **Virtual printer cards start collapsed.**
- **Native installs need Node.js 22.12 or later** - see **Before you update**.
- **With billing on, a reprint is charged at the spools it prints with** (#3580, requested and contributed by @paulleonartcalvo in #3604).
- **The "job assigned" notification is sent once the job can start on its printer** (#3522, contributed by @paulleonartcalvo in #3567).
- **Weight syncs from the AMS keep a weight that already matches the printer** (#3585, contributed by @bobomb in #3586) - no more 965 g written back as 960 g.
- **Groundwork for assigning a spool to the AMS slot it is loaded into** (#3756, contributed by @pleasantone in #3772 and #3773).
- **An empty AMS 3H or AMS 3P slot shows the spool on its external input** (#3927, requested by @jfm-GH) - a spool drying in a slot without being fed in no longer reads Empty; it shows marked Ext, as in Bambu Studio.

**Fixes**

**Queue, printing and printers:**

- H3C and P3C jobs went out without nozzle offset calibration (#3886, reported by @pegoto). They now get it, as from Bambu Studio.
- A queued job the printer refused right after the print command was sent again (#3886, reported by @pegoto). It now fails at once with the printer's error.
- A file sliced for another model could be printed on one specific printer, and an A1 file drove a P1S's toolhead into the corner (#3843, reported by @sstangle73).
- An H2C refused jobs sliced for the nozzle on its fixed left hotend (#3803, reported by @mgeorgieff).
- A printer in maintenance mode still got queue jobs pinned to it, for example from a Virtual Printer in Queue mode, and an Auto On plug even switched it on (#3922, reported by @worried-networking). Such a job now waits until maintenance ends.
- A printer could stay offline after an MQTT drop until Bambuddy was restarted (#3946, reported by @bartweimer). The connection watchdog now rebuilds it, and failed reconnects are logged.
- Memory kept growing on a long-running install, by 65-95 MiB a day (#3834, reported by @doncaruana). The Docker image and native installs now limit glibc's memory arenas, and Bambuddy opts out of transparent huge pages for itself.
- A staged job switched to Schedule never started at its time (#3819, reported by @DSan86).
- A job queued with alternatives showed only on the first model's printer cards (#3815, reported by @pegoto).
- Queued jobs printed in the wrong colour: a Force color match tick was cleared without notice, and a tray of the sliced preset won in any colour (#3733, reported by @simonkreuchauff-oss).
- Auto-mapping gave a slot the first tray of its type instead of the nearest colour (#3917, reported by @mbillow).
- Enforce color held a job forever over a colour difference no eye can see (#3763, reported by @balin77).
- A forced-colour job edited onto one or several printers looked set to a spool it would not print with, or dropped the spool picked per printer (#3711, reported by @NeighborGeek).
- A job waiting for a spool that is too short can now be printed anyway (#3659, reported by @balin77).
- The Queue Job Waiting notification for a short spool said `filament_short` (#3642, reported and contributed by @balin77 in #3749).
- A queue preheat right after a cancelled one left an H3C's chamber cold (#3839, reported by @pegoto).
- Short queued jobs overlapped on the queue Timeline; it now also zooms to 2, 6 or 12 hours (#3796, reported via the in-app form).
- A printer whose file service hung was worn out by upload retries until it answered "421 too many connections" (#3790, reported by @superflyer11).
- Uploads to the printer ran in FTP ASCII mode (#3853, reported by @lumduan). No known printer was affected; the upload now asks for binary mode.
- A printer card showed Offline before its status had loaded (#3570, reported by @pike00).
- The AMS 3P card made the Printers page scroll sideways on a phone (#3899, reported by @mbillow). Its seven slots are now staggered in two rows, as on the unit.
- On a phone, the Printers page header wrapped the next-available time, and Pause/Stop did not line up with the controls (#3663, reported by @mohan456-wqs).
- Cam Wall tiles and the stream overlay went black for a moment every minute (#3837, reported by @pegoto).
- A P1S timelapse was not attached when the card could not be read at print start (#3788, reported by @sstangle73).
- The printer's timelapse was lost when an external camera recorded a layer timelapse (#3787, reported and contributed by @JnRDesign in #3793).
- A camera stream that would not stop was never logged. Found by CodeQL.

**Slicing and previews:**

- Files sliced in Bambuddy could not be opened in Bambu Studio, and sliced plates after the first lost their details (#3898, reported by @seh-len). Files already in the library and archives are read repaired too.
- Server slicing with Bambu Studio turned tree supports into normal ones and dropped the prime tower (#3825, reported and fixed by @mbillow). Needs the updated sidecar images.
- Re-slicing for a printer of the other nozzle class failed when the objects could not be arranged, for example a 240 mm part from an A1 for the X2D (#3945, reported by @johanlyngsoe). It is now retried with the original layout.
- A slice for a printer with a High Flow nozzle made the printer warn that the nozzle does not match (#3136, reported by @jinjiangz and @sudo-apt-get-rekt). The Slice dialog has a **Nozzle flow** choice; needs the updated sidecar images.
- The Slice dialog greyed out the slot an unsliced project actually prints with, and a whole job could slice as ABS (#3797, reported by @praxisV).
- A support filament picked in the Slice dialog was replaced before the slice (#3736, reported by @FKainka).
- Slicing a 3MF with its mesh in 3D/3dmodel.model took gigabytes of memory and lost its painted filaments (#3792, reported by @sstangle73).
- A multi-colour slice reported only the first filament's grams (#3764, reported by @Marceltov).
- Editing a Bambu Cloud preset broke the pipelines, AMS slots, spools and Spoolman spools that used it, because the edit saves a new copy under a new id (#3930, reported by @johanlyngsoe). They now follow the new copy, and the Slice dialog no longer applies a pipeline whose preset is gone.
- Open in Slicer handed OrcaSlicer an STL as `.stl.3mf` (#3849, reported by @bigun27).
- The 3D and G-code previews drew a 256 mm bed for most files (#3813, reported by @pegoto).
- The G-code preview mishandled relative moves, arcs and trailing comments, and shared filaments 15 and 16 (#3696, #3697, #3699, reported and contributed by @user01010111 in #3706).
- Source 3MF models showed inside out in the 3D preview (#3674, reported and contributed by @user01010111 in #3690).

**AMS, inventory and Spoolman:**

- Configure AMS Slot listed a filament's colours twice (#3915, reported and contributed by @paulleonartcalvo in #3916).
- An AMS on an H3C's AMS 3H input showed its active slot on the AMS 3H, and usage could go to the wrong spool (#3906, reported by @reapola).
- AMS 3H drying marked every spool in the unit as dried (#3891, reported by @paulleonartcalvo).
- Load, Unload and Unload all were refused on the P3C's AMS 3P (#3737, reported by @timdonovanuk).
- Assigning a spool to a configured H3C slot left the slot's old colour (#3767, reported by @guntars-rakitko).
- A clear spool assigned to an empty AMS slot showed a black swatch in its hover card (#3434).
- K profiles on an H3C are kept per rack nozzle, and the slot dialog lists the profiles of the nozzle the slot feeds (#3828, reported and contributed by @JnRDesign in #3844).
- A spool's stored K profile could be hidden, impossible to clear and re-applied at every RFID read (#3857, reported by @pleasantone).
- A Bambu spool's own slicer preset was lost every time it was loaded (#3514, reported by @pleasantone).
- Assigning a spool on an offline printer said the slot was configured, and never configured it (#3771, reported by @pleasantone).
- Assigning a spool to a printer that doesn't exist was stored (#3770, reported by @pleasantone).
- Saving a spool wiped its nozzle temperature range (#3768, reported by @HSGEV).
- A decimal scale weight broke the inventory list (#3799, reported by @Sawtaytoes).
- A used-up spool without RFID showed as full on the printer card (#3738, reported by @balin77).
- Imported filament profiles were missing from a spool's per-nozzle preset picker (#3731, reported by @theomichail).
- Add Spool could store a subtype twice, as in "PLA Basic Basic" (#3671, reported and contributed by @brandonvincitore in #3704).
- A spool that ran out mid-print was charged again on top of its backup (#3860, reported by @RafalHo).
- A failed print charged half a spool to a support filament it barely used (#3939, reported by @davidc). A filament the slicer weighs at 0.00 g is now mapped and charged nothing, and the X2D no longer stops with "Failed to get AMS mapping table".
- Filament on an AMS-HT was charged to no spool when the print was started on the printer (#3947, reported by @davidc).
- A print whose spool was empty when it started was charged twice (#3840, reported by @ojimpo).
- Filament use of an external-spool print on an A2L or H2S could go to an empty AMS slot (#3832, reported by @SaadShaya7).
- A finished print after a backup spool switch charged the backup spool too little (#3322, reported by @jimparis).
- A cancelled print after a backup spool switch was shared out differently by the two inventories (#3652, reported and contributed by @Eifel-Joe in #3654).
- Filament usage was wrong with absolute extrusion when a print stopped or was split between spools (#3693, reported and contributed by @user01010111 in #3716).
- OpenTag3D tags cut a material longer than 5 characters (#3754, reported by @pleasantone). See **Before you update**.
- A cancelled or forgotten SpoolBuddy tag write wrote the next tag (#3503, reported by @pleasantone).
- SpoolBuddy restored an old tag or weight after reconnecting (#3692, reported and contributed by @user01010111 in #3713). Needs the updated daemon.
- SpoolBuddy never showed a settled weight as stable (#3691, reported by @user01010111). Needs the updated daemon.

**Drying, smart plugs and notifications:**

- Auto-drying never dried the H3C's AMS 3H (#3892). It now dries it from its two dryer slots, with the dryer's own humidity.
- Auto-off cut the printer's power during an AMS drying cycle (#3660, reported by @worried-networking).
- A drying cycle cut off by a power loss switched the plug off again when the printer came back (#3662, reported by @worried-networking).
- The MQTT smart plug service could flood the log with an endless reconnect loop (#3747, reported and contributed by @MichelFR in #3766).
- Smart plug buttons looked usable without the permission for them (#3855, reported by @paulleonartcalvo).
- A restart sent low-filament alerts again (#3877, reported by @pegoto).

**Archives, projects, billing and backup:**

- The archive purge removed favourites (#3700, reported by @user01010111).
- A project's Activity Timeline showed nothing for a file printed again (#3673, reported and contributed by @Thomansky in #3710).
- A project card's menu was cut off at the bottom of a short card (#3739, reported by @balin77).
- Print Activity lost historical prints when a date range grew past seven days (#3695, reported and contributed by @user01010111 in #3705).
- Deposits could not partly repay a negative balance (#3684, reported and contributed by @user01010111 in #3688).
- Batch edits could not clear the project, due date and notes (#3698, reported and contributed by @user01010111 in #3717).
- A backup could damage a live SQLite database, and a backup and a restore could run into each other (#3309, reported and contributed by @Thomansky in #3372).
- Weekly local backups never ran on an install restarted within a week (#3810, reported by @pleasantone).
- Full restores left folders that were empty at backup time as they were (#3694, reported and contributed by @user01010111 in #3708).

**Virtual printers:**


- A virtual printer whose address was not up yet at startup never started (#3687, reported by @Eifel-Joe).
- A slicer whose clock was a little behind could not connect to a virtual printer.
- A virtual H2C reported the wrong model to the slicer. See **Before you update**.
- The virtual printer help texts named the old modes.

**Users, settings and interface:**

- OIDC autologin could loop after a failed sign-in, and Firefox could not finish it (#3863, reported and contributed by @Tomat0r in #3871).
- Entering a token on the Network settings saved it again every second (#3809).
- User and group management permissions looked delegable to non-admins (#3729).
- Tall dialogs could not scroll on short screens or with the phone keyboard open (#3664, reported by @gabrielalberton).
- The interface crashed when the browser translated the page (#3647, reported by @balin77).
- About 400 texts hardcoded in English and 193 texts missing from every language are translated, and the language check catches new ones (#3638, #3631, reported by @mohan456-wqs, Simplified Chinese contributed in #3637).
- German: one word for each part of the printer, "Sie" throughout, and natural progress messages (#3734, contributed by @scroom in #3746, #3775, #3791, #3798 and #3807).

**Development:**

- Frontend tests failed now and then (#3893, reported by @pegoto).
- Backend tests wrote into the checkout (#3884, reported by @pleasantone).

**Security**

- **React Router 7.18.7, and patched `minimatch`, `ws` and `cross-spawn`** - the `matchPath` ReDoS runs in the browser against the app's own routes; the rest need server rendering or are build and test tooling only.
- **DOMPurify 3.5.1** - its fixes are in a mode Bambuddy does not use; updated so the audit is clean.
- **Slicer sidecar images: dependency updates and no build tools in the image** (#3530, reported and fixed by @pleasantone) - multer, body-parser, path-to-regexp and qs, reachable through the sidecar API. Needs the updated sidecar images.

**Merged community PRs in this release**

- #3270 by @drkostas - multi-colour slices use both nozzles.
- #3372 by @Thomansky - safe SQLite backups, one backup or restore at a time.
- #3440 by @0xCyberFortress - duplicate queued and printing jobs.
- #3539 by @Keybored02 - temperature auto-off can wait for the bed.
- #3549 by @Keybored02 - the inventory CSV export contains every spool field.
- #3567 by @paulleonartcalvo - limit which filaments a group may print with.
- #3586 by @bobomb - remaining weight to the H3C and P3C.
- #3588 by @balin77 - plate changer count.
- #3589 by @balin77 - a file or job can clear its own plate.
- #3601 by @abezukor - who sent the job, in print notifications.
- #3604 by @paulleonartcalvo - reprints charged at their spools.
- #3605 by @paulleonartcalvo - charging policy.
- #3618 by @balin77 - filament override from the inventory.
- #3622 by @balin77 - the To do list.
- #3625 by @balin77 - interface language per user.
- #3626 by @balin77 - Add Spool starts with the last spool.
- #3627 by @balin77 - Loaded Filament First.
- #3630 by @balin77 - network Brother QL label printing.
- #3637 by @mohan456-wqs - missing texts, Simplified Chinese.
- #3643 by @balin77 - version groups as one card.
- #3653 by @Eifel-Joe - backup switch split on multi-filament prints.
- #3654 by @Eifel-Joe - backup switch split of a cancelled print.
- #3667 by @loidolt - project labels.
- #3672 by @loidolt - choose which spool an RFID tag belongs to.
- #3688 by @user01010111 - deposits partly repay a negative balance.
- #3690 by @user01010111 - inside-out 3MF models in the 3D preview.
- #3704 by @brandonvincitore - subtype stored once.
- #3705 by @user01010111 - Print Activity keeps historical prints.
- #3706 by @user01010111 - G-code preview moves, comments and filament switches.
- #3708 by @user01010111 - full restores clear empty folders.
- #3710 by @Thomansky - project timeline per print.
- #3713 by @user01010111 - SpoolBuddy state after reconnecting.
- #3716 by @user01010111 - usage with absolute extrusion.
- #3717 by @user01010111 - batch edits can clear fields.
- #3719 by @Marceltov - API keys in a header on the camera routes.
- #3720 by @pleasantone - SpoolBuddy reads OpenTag3D, OpenSpool and FilaMan tags.
- #3732 by @MichelFR - Home Assistant MQTT discovery.
- #3746 by @scroom - German: common strings.
- #3749 by @balin77 - Job Waiting names what is short.
- #3750 by @balin77 - catalog colours ordered by colour.
- #3757 by @JnRDesign - copy a spool several times.
- #3766 by @MichelFR - MQTT smart plug reconnect loop.
- #3772 by @pleasantone - one service for spool assignments.
- #3773 by @pleasantone - spool presence in a slot.
- #3774 by @pleasantone - SpoolBuddy pending load.
- #3775 by @scroom - German: "Sie" for pronouns.
- #3776 by @tukutt - project file status.
- #3779 by @HSGEV - nozzle temperature range from the preset.
- #3783 by @JnRDesign - material type on queue cards.
- #3784 by @JnRDesign - Assign Spool search focus.
- #3785 by @JnRDesign - archive page controls at the top.
- #3791 by @scroom - German: "Sie" for imperatives.
- #3793 by @JnRDesign - printer timelapse kept with a layer timelapse.
- #3798 by @scroom - German: status messages.
- #3807 by @scroom - German: bed, plate, slot and plate clearing.
- #3821 by @tdabasinskas - MCP endpoint.
- #3833 by @texiun - Brother DK-11201 die-cut labels.
- #3844 by @JnRDesign - H3C K profiles per nozzle.
- #3858 by @mbillow - add a filament in the Slice dialog.
- #3864 by @paulleonartcalvo - filament tables and colours from Bambu Studio.
- #3867 by @JnRDesign - Pushover sound.
- #3871 by @Tomat0r - Firefox OIDC sign-in.
- #3885 by @s0berate - AMS Drying Complete notifications.
- #3894 by @pegoto - add a finished slice to the queue from its toast.
- #3896 by @pegoto - names and links for external inputs.
- #3897 by @pegoto - filament settings per slot.
- #3905 by @bucketphobia - File Manager draws 200 files at a time.
- #3910 by @paulleonartcalvo - drying settings per filament.
- #3912 by @paulleonartcalvo - drying popover with the dryer's slots.
- #3914 by @mbillow - mixed-colour files from Bambu Studio.
- #3916 by @paulleonartcalvo - catalogue colours listed once.
- #3924 by @mbillow - slice and tune mixed-colour projects.
- #3937 by @MorganMLGman - Brother QL-600 and DK-11209 labels.

**Thanks**

To everyone who requested, reported, captured logs, or contributed: @0xCyberFortress, @abezukor, @aidan-gibson, @apizz, @Arn0uDz, @ASR-Fabs, @balin77, @bartweimer, @bigun27, @bobomb, @brandonvincitore, @brianharwell, @bucketphobia, @davidc, @doncaruana, @drkostas, @DSan86, @Eifel-Joe, @embed-3d, @EmcetPL, @FKainka, @gabrielalberton, @GennPen, @githubuser853, @guntars-rakitko, @HappyPuppy21, @HSGEV, @IROKILLER, @jfm-GH, @jimparis, @jinjiangz, @jkalousek, @JnRDesign, @johanlyngsoe, @Keybored02, @Korazu, @loidolt, @lumduan, @Marceltov, @mbillow, @mgeorgieff, @mgera-git, @MichelFR, @mohan456-wqs, @MorganMLGman, @NeighborGeek, @ojimpo, @paulleonartcalvo, @pegoto, @pike00, @pleasantone, @praxisV, @qianmao, @RafalHo, @reapola, @s0berate, @SaadShaya7, @Sawtaytoes, @scroom, @seh-len, @simonkreuchauff-oss, @sstangle73, @sudo-apt-get-rekt, @superflyer11, @tdabasinskas, @texiun, @tgregory86, @theomichail, @Thomansky, @timdonovanuk, @Tomat0r, @tukutt, @user01010111, @worried-networking.

---
**Sponsors**

Bambuddy is sustainable thanks to people who put their money where their use is. If this release saved you time or kept your farm running, the project runs on recurring contributions - there's no paid tier, no telemetry, no upsell, just sustainable maintenance.

- GitHub Sponsors (recurring, 5 tiers from $5/mo to $300/mo) - https://github.com/sponsors/maziggy
- Ko-fi (one-time or recurring) - https://ko-fi.com/maziggy

## 1.3.2-jbo.4

**Bambuddy 1.3.2**

**What this is**

A fix release on top of 1.3.1: four new features, three changes and 29 fixes. Eight community PRs went in, and 26 people are credited.

The headline is a fix for everyone signed in to **Bambu Cloud** on the **Profiles** page: the Profiles page's cloud list failed to load, and the Slice dialog showed "Failed to load presets" and offered no presets at all, local ones included (#3593). Bambu Cloud answers with an empty value instead of an empty list for a preset type the account has none of, and Bambuddy did not handle that. Such a type now reads as empty, the cloud presets the account has are listed, and slicing works again.

Also new: a maintenance log with a comment on every reset, a choice of which printer an "Any model" job takes, more printer status in the MQTT relay for Home Assistant, and slicer-specific material types in the profile editor. A slice sent again from the slicer now adds a print to its archive instead of a new archive.

New tables and columns are added automatically on both SQLite and PostgreSQL. There are no breaking API changes.

If you are coming from 1.3.0 or earlier, read the 1.3.1 release notes first; their upgrade callouts apply to you as well.

**Before you update**

- **Update the slicer sidecar images** if your sidecars run as a non-root user, for example in Kubernetes with `runAsNonRoot` (#3524). Since 1.3.1 they failed with `bambu-studio: Permission denied`. The sidecar compose file also has a new optional `SIDECAR_BIND` setting in `slicer-api/.env`, to publish the slicer ports on one address only.

- **Users who are not in Administrators lose the old admin role (#3533).** On the first start after the update, the groups decide who is an admin. A user with the old admin role outside Administrators, such as a setup account moved to Operators, is no longer an admin. If they are the only admins, they are added to Administrators instead.

- **MQTT smart plugs with a daily energy counter** (Tasmota's `ENERGY.Today`) lost a print's energy across midnight (#3582). Set the new **Energy JSON Path (lifetime)** on the plug (Tasmota: `ENERGY.Total`) to fix it. Without it, nothing changes.

- **AMS slots set to a support filament before this release** keep PLA (or PA) as their type until they are configured again (#3559).

- **On an iPhone**, remove Bambuddy from the Home Screen and add it again to get the new icon (#3607).

---

**How to update**

**Docker**

```bash
docker compose pull
docker compose up -d
```

**Native install - recommended path**

```bash
sudo BRANCH=main /opt/bambuddy/install/update.sh
```

**Native install - manual path**

```bash
sudo systemctl stop bambuddy
cd /opt/bambuddy
sudo -u bambuddy git fetch --prune --tags --force origin
sudo -u bambuddy git checkout main
sudo -u bambuddy git reset --hard origin/main
sudo /opt/bambuddy/venv/bin/pip install -r requirements.lock
cd frontend && sudo npm i
sudo systemctl start bambuddy
```

**Windows install**

Download `bambuddy-1.3.2-windows-x64-setup.exe` from this release page (or the unversioned `bambuddy-windows-x64-setup.exe` alias). Existing Windows installs upgrade in place via the in-app Install Update flow.

---

**New**

- **A maintenance log for each printer, with a comment on every reset** (#3557, requested and contributed by @Alphakilo in #3569) - resetting a maintenance task asks first and takes an optional comment. Every reset is logged with the task, who did it, when and the print hours at the time. The **Log** button on each printer of the Maintenance page lists its resets, and **Export CSV** downloads them; **Export log** downloads every printer's log, deleted printers included. Earlier resets are copied into the log once, on upgrade.
- **The MQTT relay's printer status has the door, extruder, filament and HMS errors, and the broker gets a Last Will** (#3401, requested by @Tomat0r; #1850, requested by @DingoPD, contributed by @Keybored02 in #3541) - `bambuddy/printers/{serial}/status` now carries `door_open`, `active_extruder`, `tray_now`, `ams`, `vt_tray` and `hms_errors`, so Home Assistant no longer has to poll REST for them. A crash or a killed container now publishes `{"status": "offline"}` on `bambuddy/status`.
- **The profile editor offers the material types of the preferred slicer** (#2928, requested by @doncaruana, contributed by @Keybored02 in #3544) - the **Filament Type** dropdown lists Bambu Studio's or OrcaSlicer's types, whichever is chosen under Settings > Slicer. Existing profiles keep their type.
- **The slicer sidecars can be published on one address only** (suggested by @pleasantone) - see **Before you update**.

**Changed**

- **Choose which printer an "Any model" job takes** (#2915, requested by @bryanmahin, contributed by @Keybored02 in #3547) - **Settings > Workflow > Printer Order for Any-Model Jobs**: the fewest print hours (the default, as before), the most, the printer idle the longest, or the printers' own priority, set in **Edit Printer**.
- **A slice sent again from the slicer adds a print to its archive** (#1634, requested by @d3nn3s08, contributed by @Keybored02 in #3508) - a print sent from Bambu Studio or OrcaSlicer, or started on the printer, always got a new archive. A print whose G-code matches an archive now adds a run to it, which keeps its photos, timelapses, notes and tags. Existing archives are read once in the background after the update.
- **The debug log shows what a command the printer reports back contains** (#3531) - so a support package captures exactly what a touchscreen action sends.

**Fixes**

**Slicing and Bambu Cloud:**

- With a Bambu Cloud sign-in, the Slice dialog showed "Failed to load presets" and offered no presets at all, local ones included, and the Profiles page's cloud list failed the same way (#3593, reported by @KevinMidboe). A preset type the account has none of now reads as empty.
- A failed slice for another printer came back as completed, with G-code for the printer the file was made for (#3535, reported by @Jesse-Cachai). The slice now fails with the slicer's error.
- The slicer sidecars failed to slice when run as a non-root user (#3524, reported by @cubic3d). Needs the updated sidecar images.

**Queue and printers:**

- "Any model" queue jobs went to the first free printer without looking at its nozzle, and then failed the nozzle check (#3536, reported and fixed by @Eifel-Joe in #3554). A printer whose nozzle doesn't fit is now passed over, and if none fits the job waits instead of failing.
- Long uploads to an A1 could end in a failed or unreadable print (#3538, reported by @SaadShaya7). Bambuddy now waits for the complete file before the print command, and silence during an upload no longer counts as a dead connection.
- A printer that reconnected still waited out its upload backoff, up to an hour (#3563, reported by @Costyv95). It is now tried again on the next pass.
- Spool assignments were lost when a printer reconnected mid-print and briefly reported a blank slot (#3526, reported by @SaadShaya7). The support package also no longer contains a virtual printer's serial number.
- When the connection check in Add or Edit Printer failed, correcting the IP address, serial number or access code left only **Save anyway** (#3624, reported by @balin77). A corrected value now clears the warning, **Back** is now **Check again**, and the access code can be shown.
- The H2 series' and the H3C's exhaust fan was labelled "Chamber Fan" (#3521, reported by @Spegeli).

**Inventory, AMS and labels:**

- A slot set to a support filament was written as plain PLA or PETG, so it was offered to every PLA part and to nothing that needed support (#3559). It now gets Bambu's type, PLA-S or PA-S. See **Before you update**.
- A spool with a custom cloud preset got Generic PLA when assigned from a SpoolBuddy client or another API key (#3519, reported by @pleasantone).
- Spoolman mode read a filament named after its product, like "Matte Scarlet Red", as a subtype with no colour (#3561, reported by @ARGACE), and renamed the Spoolman filament on every save.
- A spool's slicer preset could not be removed, and clicking into the field could lose the preset's name (#3596, reported by @dertbv).
- Spools got new ids when the inventory moved to another instance by CSV, so printed labels found the wrong spool (#3520, reported by @hurr1k4ne). The export now writes the ids and the import keeps them.
- The spool CSV import read nothing from files saved by Excel with European regional settings (#3523, reported and fixed by @jayhemnani9910 in #3529).
- A group of weighed spools always showed a weight mismatch.
- Spool labels printed empty boxes for Polish, Czech, Cyrillic and Greek letters (#3553, reported by @wsciekly83) and for Chinese, Japanese and Korean (#3560, reported by @mohan456-wqs).
- A long colour or filament name was cut off on a label line even with room below it (#3621, reported by @mohan456-wqs). It now continues on up to three lines.
- **Take photo** could not read the QR code of a small spool label (#3616, reported by @balin77).

**Archives, energy and backup:**

- An archive printed more than once showed the first print's energy next to all plates' filament and cost (#3609, reported by @RafalHo). It now shows the totals of all its prints, as Statistics does.
- An MQTT plug with a daily energy counter lost a print's energy across midnight (#3582, reported by @paulleonartcalvo). See **Before you update**.
- Monitor-only MQTT plugs were switched by automation, which could hold a queue job with "the smart plug could not power it on" (#3583, reported by @paulleonartcalvo). Automation now leaves them alone.
- Making or restoring a backup froze Bambuddy for as long as the files took to copy, half a minute or more with a large archive, and a restore logged a long list of thread stack traces although it succeeded.
- A first Git backup to an empty GitHub repository failed with "Failed to get branch ref" (#3565, reported by @pike00).

**Users and app:**

- A user moved out of Administrators stayed an admin (#3533). See **Before you update**.
- On a phone, a tap on a button could select its label instead of pressing it, and an AMS slot's card opened only on hover (#3577, reported by @balin77). A tap anywhere on a slot now opens its card.
- iOS and Android clipped the home screen icon (#3607, contributed by @pietbrauer in #3617).

**Install:**

- The arm64 Docker image built its frontend under emulation, where the build ran for hours or hung. It is now built natively. Nothing changes for running installs.

**Merged community PRs in this release**

- #3508 by @Keybored02 - a slice sent again from the slicer adds a print to its archive.
- #3529 by @jayhemnani9910 - the spool CSV import reads European Excel files.
- #3541 by @Keybored02 - door, extruder, filament and HMS errors in the MQTT relay, and a Last Will.
- #3544 by @Keybored02 - material types of the preferred slicer.
- #3547 by @Keybored02 - choose which printer an "Any model" job takes.
- #3554 by @Eifel-Joe - "Any model" jobs only go to a printer whose nozzle fits.
- #3569 by @Alphakilo - a maintenance log for each printer.
- #3617 by @pietbrauer - home screen icon padding.

**Thanks**

To everyone who requested, reported, captured logs, or contributed: @Alphakilo, @ARGACE, @balin77, @bryanmahin, @Costyv95, @cubic3d, @d3nn3s08, @dertbv, @DingoPD, @doncaruana, @Eifel-Joe, @hurr1k4ne, @jayhemnani9910, @Jesse-Cachai, @KevinMidboe, @Keybored02, @mohan456-wqs, @paulleonartcalvo, @pietbrauer, @pike00, @pleasantone, @RafalHo, @SaadShaya7, @Spegeli, @Tomat0r, @wsciekly83.

---
**Sponsors**

Bambuddy is sustainable thanks to people who put their money where their use is. If this release saved you time or kept your farm running, the project runs on recurring contributions - there's no paid tier, no telemetry, no upsell, just sustainable maintenance.

- GitHub Sponsors (recurring, 5 tiers from $5/mo to $300/mo) - https://github.com/sponsors/maziggy
- Ko-fi (one-time or recurring) - https://ko-fi.com/maziggy

## 1.3.2-jbo.3

**Bambuddy 1.3.2**

**What this is**

A fix release on top of 1.3.1: four new features, three changes and 29 fixes. Eight community PRs went in, and 26 people are credited.

The headline is a fix for everyone signed in to **Bambu Cloud** on the **Profiles** page: the Profiles page's cloud list failed to load, and the Slice dialog showed "Failed to load presets" and offered no presets at all, local ones included (#3593). Bambu Cloud answers with an empty value instead of an empty list for a preset type the account has none of, and Bambuddy did not handle that. Such a type now reads as empty, the cloud presets the account has are listed, and slicing works again.

Also new: a maintenance log with a comment on every reset, a choice of which printer an "Any model" job takes, more printer status in the MQTT relay for Home Assistant, and slicer-specific material types in the profile editor. A slice sent again from the slicer now adds a print to its archive instead of a new archive.

New tables and columns are added automatically on both SQLite and PostgreSQL. There are no breaking API changes.

If you are coming from 1.3.0 or earlier, read the 1.3.1 release notes first; their upgrade callouts apply to you as well.

**Before you update**

- **Update the slicer sidecar images** if your sidecars run as a non-root user, for example in Kubernetes with `runAsNonRoot` (#3524). Since 1.3.1 they failed with `bambu-studio: Permission denied`. The sidecar compose file also has a new optional `SIDECAR_BIND` setting in `slicer-api/.env`, to publish the slicer ports on one address only.

- **Users who are not in Administrators lose the old admin role (#3533).** On the first start after the update, the groups decide who is an admin. A user with the old admin role outside Administrators, such as a setup account moved to Operators, is no longer an admin. If they are the only admins, they are added to Administrators instead.

- **MQTT smart plugs with a daily energy counter** (Tasmota's `ENERGY.Today`) lost a print's energy across midnight (#3582). Set the new **Energy JSON Path (lifetime)** on the plug (Tasmota: `ENERGY.Total`) to fix it. Without it, nothing changes.

- **AMS slots set to a support filament before this release** keep PLA (or PA) as their type until they are configured again (#3559).

- **On an iPhone**, remove Bambuddy from the Home Screen and add it again to get the new icon (#3607).

---

**How to update**

**Docker**

```bash
docker compose pull
docker compose up -d
```

**Native install - recommended path**

```bash
sudo BRANCH=main /opt/bambuddy/install/update.sh
```

**Native install - manual path**

```bash
sudo systemctl stop bambuddy
cd /opt/bambuddy
sudo -u bambuddy git fetch --prune --tags --force origin
sudo -u bambuddy git checkout main
sudo -u bambuddy git reset --hard origin/main
sudo /opt/bambuddy/venv/bin/pip install -r requirements.lock
cd frontend && sudo npm i
sudo systemctl start bambuddy
```

**Windows install**

Download `bambuddy-1.3.2-windows-x64-setup.exe` from this release page (or the unversioned `bambuddy-windows-x64-setup.exe` alias). Existing Windows installs upgrade in place via the in-app Install Update flow.

---

**New**

- **A maintenance log for each printer, with a comment on every reset** (#3557, requested and contributed by @Alphakilo in #3569) - resetting a maintenance task asks first and takes an optional comment. Every reset is logged with the task, who did it, when and the print hours at the time. The **Log** button on each printer of the Maintenance page lists its resets, and **Export CSV** downloads them; **Export log** downloads every printer's log, deleted printers included. Earlier resets are copied into the log once, on upgrade.
- **The MQTT relay's printer status has the door, extruder, filament and HMS errors, and the broker gets a Last Will** (#3401, requested by @Tomat0r; #1850, requested by @DingoPD, contributed by @Keybored02 in #3541) - `bambuddy/printers/{serial}/status` now carries `door_open`, `active_extruder`, `tray_now`, `ams`, `vt_tray` and `hms_errors`, so Home Assistant no longer has to poll REST for them. A crash or a killed container now publishes `{"status": "offline"}` on `bambuddy/status`.
- **The profile editor offers the material types of the preferred slicer** (#2928, requested by @doncaruana, contributed by @Keybored02 in #3544) - the **Filament Type** dropdown lists Bambu Studio's or OrcaSlicer's types, whichever is chosen under Settings > Slicer. Existing profiles keep their type.
- **The slicer sidecars can be published on one address only** (suggested by @pleasantone) - see **Before you update**.

**Changed**

- **Choose which printer an "Any model" job takes** (#2915, requested by @bryanmahin, contributed by @Keybored02 in #3547) - **Settings > Workflow > Printer Order for Any-Model Jobs**: the fewest print hours (the default, as before), the most, the printer idle the longest, or the printers' own priority, set in **Edit Printer**.
- **A slice sent again from the slicer adds a print to its archive** (#1634, requested by @d3nn3s08, contributed by @Keybored02 in #3508) - a print sent from Bambu Studio or OrcaSlicer, or started on the printer, always got a new archive. A print whose G-code matches an archive now adds a run to it, which keeps its photos, timelapses, notes and tags. Existing archives are read once in the background after the update.
- **The debug log shows what a command the printer reports back contains** (#3531) - so a support package captures exactly what a touchscreen action sends.

**Fixes**

**Slicing and Bambu Cloud:**

- With a Bambu Cloud sign-in, the Slice dialog showed "Failed to load presets" and offered no presets at all, local ones included, and the Profiles page's cloud list failed the same way (#3593, reported by @KevinMidboe). A preset type the account has none of now reads as empty.
- A failed slice for another printer came back as completed, with G-code for the printer the file was made for (#3535, reported by @Jesse-Cachai). The slice now fails with the slicer's error.
- The slicer sidecars failed to slice when run as a non-root user (#3524, reported by @cubic3d). Needs the updated sidecar images.

**Queue and printers:**

- "Any model" queue jobs went to the first free printer without looking at its nozzle, and then failed the nozzle check (#3536, reported and fixed by @Eifel-Joe in #3554). A printer whose nozzle doesn't fit is now passed over, and if none fits the job waits instead of failing.
- Long uploads to an A1 could end in a failed or unreadable print (#3538, reported by @SaadShaya7). Bambuddy now waits for the complete file before the print command, and silence during an upload no longer counts as a dead connection.
- A printer that reconnected still waited out its upload backoff, up to an hour (#3563, reported by @Costyv95). It is now tried again on the next pass.
- Spool assignments were lost when a printer reconnected mid-print and briefly reported a blank slot (#3526, reported by @SaadShaya7). The support package also no longer contains a virtual printer's serial number.
- When the connection check in Add or Edit Printer failed, correcting the IP address, serial number or access code left only **Save anyway** (#3624, reported by @balin77). A corrected value now clears the warning, **Back** is now **Check again**, and the access code can be shown.
- The H2 series' and the H3C's exhaust fan was labelled "Chamber Fan" (#3521, reported by @Spegeli).

**Inventory, AMS and labels:**

- A slot set to a support filament was written as plain PLA or PETG, so it was offered to every PLA part and to nothing that needed support (#3559). It now gets Bambu's type, PLA-S or PA-S. See **Before you update**.
- A spool with a custom cloud preset got Generic PLA when assigned from a SpoolBuddy client or another API key (#3519, reported by @pleasantone).
- Spoolman mode read a filament named after its product, like "Matte Scarlet Red", as a subtype with no colour (#3561, reported by @ARGACE), and renamed the Spoolman filament on every save.
- A spool's slicer preset could not be removed, and clicking into the field could lose the preset's name (#3596, reported by @dertbv).
- Spools got new ids when the inventory moved to another instance by CSV, so printed labels found the wrong spool (#3520, reported by @hurr1k4ne). The export now writes the ids and the import keeps them.
- The spool CSV import read nothing from files saved by Excel with European regional settings (#3523, reported and fixed by @jayhemnani9910 in #3529).
- A group of weighed spools always showed a weight mismatch.
- Spool labels printed empty boxes for Polish, Czech, Cyrillic and Greek letters (#3553, reported by @wsciekly83) and for Chinese, Japanese and Korean (#3560, reported by @mohan456-wqs).
- A long colour or filament name was cut off on a label line even with room below it (#3621, reported by @mohan456-wqs). It now continues on up to three lines.
- **Take photo** could not read the QR code of a small spool label (#3616, reported by @balin77).

**Archives, energy and backup:**

- An archive printed more than once showed the first print's energy next to all plates' filament and cost (#3609, reported by @RafalHo). It now shows the totals of all its prints, as Statistics does.
- An MQTT plug with a daily energy counter lost a print's energy across midnight (#3582, reported by @paulleonartcalvo). See **Before you update**.
- Monitor-only MQTT plugs were switched by automation, which could hold a queue job with "the smart plug could not power it on" (#3583, reported by @paulleonartcalvo). Automation now leaves them alone.
- Making or restoring a backup froze Bambuddy for as long as the files took to copy, half a minute or more with a large archive, and a restore logged a long list of thread stack traces although it succeeded.
- A first Git backup to an empty GitHub repository failed with "Failed to get branch ref" (#3565, reported by @pike00).

**Users and app:**

- A user moved out of Administrators stayed an admin (#3533). See **Before you update**.
- On a phone, a tap on a button could select its label instead of pressing it, and an AMS slot's card opened only on hover (#3577, reported by @balin77). A tap anywhere on a slot now opens its card.
- iOS and Android clipped the home screen icon (#3607, contributed by @pietbrauer in #3617).

**Install:**

- The arm64 Docker image built its frontend under emulation, where the build ran for hours or hung. It is now built natively. Nothing changes for running installs.

**Merged community PRs in this release**

- #3508 by @Keybored02 - a slice sent again from the slicer adds a print to its archive.
- #3529 by @jayhemnani9910 - the spool CSV import reads European Excel files.
- #3541 by @Keybored02 - door, extruder, filament and HMS errors in the MQTT relay, and a Last Will.
- #3544 by @Keybored02 - material types of the preferred slicer.
- #3547 by @Keybored02 - choose which printer an "Any model" job takes.
- #3554 by @Eifel-Joe - "Any model" jobs only go to a printer whose nozzle fits.
- #3569 by @Alphakilo - a maintenance log for each printer.
- #3617 by @pietbrauer - home screen icon padding.

**Thanks**

To everyone who requested, reported, captured logs, or contributed: @Alphakilo, @ARGACE, @balin77, @bryanmahin, @Costyv95, @cubic3d, @d3nn3s08, @dertbv, @DingoPD, @doncaruana, @Eifel-Joe, @hurr1k4ne, @jayhemnani9910, @Jesse-Cachai, @KevinMidboe, @Keybored02, @mohan456-wqs, @paulleonartcalvo, @pietbrauer, @pike00, @pleasantone, @RafalHo, @SaadShaya7, @Spegeli, @Tomat0r, @wsciekly83.

---
**Sponsors**

Bambuddy is sustainable thanks to people who put their money where their use is. If this release saved you time or kept your farm running, the project runs on recurring contributions - there's no paid tier, no telemetry, no upsell, just sustainable maintenance.

- GitHub Sponsors (recurring, 5 tiers from $5/mo to $300/mo) - https://github.com/sponsors/maziggy
- Ko-fi (one-time or recurring) - https://ko-fi.com/maziggy

## 1.3.2-jbo.2

**Bambuddy 1.3.2**

**What this is**

A fix release on top of 1.3.1: four new features, three changes and 29 fixes. Eight community PRs went in, and 26 people are credited.

The headline is a fix for everyone signed in to **Bambu Cloud** on the **Profiles** page: the Profiles page's cloud list failed to load, and the Slice dialog showed "Failed to load presets" and offered no presets at all, local ones included (#3593). Bambu Cloud answers with an empty value instead of an empty list for a preset type the account has none of, and Bambuddy did not handle that. Such a type now reads as empty, the cloud presets the account has are listed, and slicing works again.

Also new: a maintenance log with a comment on every reset, a choice of which printer an "Any model" job takes, more printer status in the MQTT relay for Home Assistant, and slicer-specific material types in the profile editor. A slice sent again from the slicer now adds a print to its archive instead of a new archive.

New tables and columns are added automatically on both SQLite and PostgreSQL. There are no breaking API changes.

If you are coming from 1.3.0 or earlier, read the 1.3.1 release notes first; their upgrade callouts apply to you as well.

**Before you update**

- **Update the slicer sidecar images** if your sidecars run as a non-root user, for example in Kubernetes with `runAsNonRoot` (#3524). Since 1.3.1 they failed with `bambu-studio: Permission denied`. The sidecar compose file also has a new optional `SIDECAR_BIND` setting in `slicer-api/.env`, to publish the slicer ports on one address only.

- **Users who are not in Administrators lose the old admin role (#3533).** On the first start after the update, the groups decide who is an admin. A user with the old admin role outside Administrators, such as a setup account moved to Operators, is no longer an admin. If they are the only admins, they are added to Administrators instead.

- **MQTT smart plugs with a daily energy counter** (Tasmota's `ENERGY.Today`) lost a print's energy across midnight (#3582). Set the new **Energy JSON Path (lifetime)** on the plug (Tasmota: `ENERGY.Total`) to fix it. Without it, nothing changes.

- **AMS slots set to a support filament before this release** keep PLA (or PA) as their type until they are configured again (#3559).

- **On an iPhone**, remove Bambuddy from the Home Screen and add it again to get the new icon (#3607).

---

**How to update**

**Docker**

```bash
docker compose pull
docker compose up -d
```

**Native install - recommended path**

```bash
sudo BRANCH=main /opt/bambuddy/install/update.sh
```

**Native install - manual path**

```bash
sudo systemctl stop bambuddy
cd /opt/bambuddy
sudo -u bambuddy git fetch --prune --tags --force origin
sudo -u bambuddy git checkout main
sudo -u bambuddy git reset --hard origin/main
sudo /opt/bambuddy/venv/bin/pip install -r requirements.lock
cd frontend && sudo npm i
sudo systemctl start bambuddy
```

**Windows install**

Download `bambuddy-1.3.2-windows-x64-setup.exe` from this release page (or the unversioned `bambuddy-windows-x64-setup.exe` alias). Existing Windows installs upgrade in place via the in-app Install Update flow.

---

**New**

- **A maintenance log for each printer, with a comment on every reset** (#3557, requested and contributed by @Alphakilo in #3569) - resetting a maintenance task asks first and takes an optional comment. Every reset is logged with the task, who did it, when and the print hours at the time. The **Log** button on each printer of the Maintenance page lists its resets, and **Export CSV** downloads them; **Export log** downloads every printer's log, deleted printers included. Earlier resets are copied into the log once, on upgrade.
- **The MQTT relay's printer status has the door, extruder, filament and HMS errors, and the broker gets a Last Will** (#3401, requested by @Tomat0r; #1850, requested by @DingoPD, contributed by @Keybored02 in #3541) - `bambuddy/printers/{serial}/status` now carries `door_open`, `active_extruder`, `tray_now`, `ams`, `vt_tray` and `hms_errors`, so Home Assistant no longer has to poll REST for them. A crash or a killed container now publishes `{"status": "offline"}` on `bambuddy/status`.
- **The profile editor offers the material types of the preferred slicer** (#2928, requested by @doncaruana, contributed by @Keybored02 in #3544) - the **Filament Type** dropdown lists Bambu Studio's or OrcaSlicer's types, whichever is chosen under Settings > Slicer. Existing profiles keep their type.
- **The slicer sidecars can be published on one address only** (suggested by @pleasantone) - see **Before you update**.

**Changed**

- **Choose which printer an "Any model" job takes** (#2915, requested by @bryanmahin, contributed by @Keybored02 in #3547) - **Settings > Workflow > Printer Order for Any-Model Jobs**: the fewest print hours (the default, as before), the most, the printer idle the longest, or the printers' own priority, set in **Edit Printer**.
- **A slice sent again from the slicer adds a print to its archive** (#1634, requested by @d3nn3s08, contributed by @Keybored02 in #3508) - a print sent from Bambu Studio or OrcaSlicer, or started on the printer, always got a new archive. A print whose G-code matches an archive now adds a run to it, which keeps its photos, timelapses, notes and tags. Existing archives are read once in the background after the update.
- **The debug log shows what a command the printer reports back contains** (#3531) - so a support package captures exactly what a touchscreen action sends.

**Fixes**

**Slicing and Bambu Cloud:**

- With a Bambu Cloud sign-in, the Slice dialog showed "Failed to load presets" and offered no presets at all, local ones included, and the Profiles page's cloud list failed the same way (#3593, reported by @KevinMidboe). A preset type the account has none of now reads as empty.
- A failed slice for another printer came back as completed, with G-code for the printer the file was made for (#3535, reported by @Jesse-Cachai). The slice now fails with the slicer's error.
- The slicer sidecars failed to slice when run as a non-root user (#3524, reported by @cubic3d). Needs the updated sidecar images.

**Queue and printers:**

- "Any model" queue jobs went to the first free printer without looking at its nozzle, and then failed the nozzle check (#3536, reported and fixed by @Eifel-Joe in #3554). A printer whose nozzle doesn't fit is now passed over, and if none fits the job waits instead of failing.
- Long uploads to an A1 could end in a failed or unreadable print (#3538, reported by @SaadShaya7). Bambuddy now waits for the complete file before the print command, and silence during an upload no longer counts as a dead connection.
- A printer that reconnected still waited out its upload backoff, up to an hour (#3563, reported by @Costyv95). It is now tried again on the next pass.
- Spool assignments were lost when a printer reconnected mid-print and briefly reported a blank slot (#3526, reported by @SaadShaya7). The support package also no longer contains a virtual printer's serial number.
- When the connection check in Add or Edit Printer failed, correcting the IP address, serial number or access code left only **Save anyway** (#3624, reported by @balin77). A corrected value now clears the warning, **Back** is now **Check again**, and the access code can be shown.
- The H2 series' and the H3C's exhaust fan was labelled "Chamber Fan" (#3521, reported by @Spegeli).

**Inventory, AMS and labels:**

- A slot set to a support filament was written as plain PLA or PETG, so it was offered to every PLA part and to nothing that needed support (#3559). It now gets Bambu's type, PLA-S or PA-S. See **Before you update**.
- A spool with a custom cloud preset got Generic PLA when assigned from a SpoolBuddy client or another API key (#3519, reported by @pleasantone).
- Spoolman mode read a filament named after its product, like "Matte Scarlet Red", as a subtype with no colour (#3561, reported by @ARGACE), and renamed the Spoolman filament on every save.
- A spool's slicer preset could not be removed, and clicking into the field could lose the preset's name (#3596, reported by @dertbv).
- Spools got new ids when the inventory moved to another instance by CSV, so printed labels found the wrong spool (#3520, reported by @hurr1k4ne). The export now writes the ids and the import keeps them.
- The spool CSV import read nothing from files saved by Excel with European regional settings (#3523, reported and fixed by @jayhemnani9910 in #3529).
- A group of weighed spools always showed a weight mismatch.
- Spool labels printed empty boxes for Polish, Czech, Cyrillic and Greek letters (#3553, reported by @wsciekly83) and for Chinese, Japanese and Korean (#3560, reported by @mohan456-wqs).
- A long colour or filament name was cut off on a label line even with room below it (#3621, reported by @mohan456-wqs). It now continues on up to three lines.
- **Take photo** could not read the QR code of a small spool label (#3616, reported by @balin77).

**Archives, energy and backup:**

- An archive printed more than once showed the first print's energy next to all plates' filament and cost (#3609, reported by @RafalHo). It now shows the totals of all its prints, as Statistics does.
- An MQTT plug with a daily energy counter lost a print's energy across midnight (#3582, reported by @paulleonartcalvo). See **Before you update**.
- Monitor-only MQTT plugs were switched by automation, which could hold a queue job with "the smart plug could not power it on" (#3583, reported by @paulleonartcalvo). Automation now leaves them alone.
- Making or restoring a backup froze Bambuddy for as long as the files took to copy, half a minute or more with a large archive, and a restore logged a long list of thread stack traces although it succeeded.
- A first Git backup to an empty GitHub repository failed with "Failed to get branch ref" (#3565, reported by @pike00).

**Users and app:**

- A user moved out of Administrators stayed an admin (#3533). See **Before you update**.
- On a phone, a tap on a button could select its label instead of pressing it, and an AMS slot's card opened only on hover (#3577, reported by @balin77). A tap anywhere on a slot now opens its card.
- iOS and Android clipped the home screen icon (#3607, contributed by @pietbrauer in #3617).

**Install:**

- The arm64 Docker image built its frontend under emulation, where the build ran for hours or hung. It is now built natively. Nothing changes for running installs.

**Merged community PRs in this release**

- #3508 by @Keybored02 - a slice sent again from the slicer adds a print to its archive.
- #3529 by @jayhemnani9910 - the spool CSV import reads European Excel files.
- #3541 by @Keybored02 - door, extruder, filament and HMS errors in the MQTT relay, and a Last Will.
- #3544 by @Keybored02 - material types of the preferred slicer.
- #3547 by @Keybored02 - choose which printer an "Any model" job takes.
- #3554 by @Eifel-Joe - "Any model" jobs only go to a printer whose nozzle fits.
- #3569 by @Alphakilo - a maintenance log for each printer.
- #3617 by @pietbrauer - home screen icon padding.

**Thanks**

To everyone who requested, reported, captured logs, or contributed: @Alphakilo, @ARGACE, @balin77, @bryanmahin, @Costyv95, @cubic3d, @d3nn3s08, @dertbv, @DingoPD, @doncaruana, @Eifel-Joe, @hurr1k4ne, @jayhemnani9910, @Jesse-Cachai, @KevinMidboe, @Keybored02, @mohan456-wqs, @paulleonartcalvo, @pietbrauer, @pike00, @pleasantone, @RafalHo, @SaadShaya7, @Spegeli, @Tomat0r, @wsciekly83.

---
**Sponsors**

Bambuddy is sustainable thanks to people who put their money where their use is. If this release saved you time or kept your farm running, the project runs on recurring contributions - there's no paid tier, no telemetry, no upsell, just sustainable maintenance.

- GitHub Sponsors (recurring, 5 tiers from $5/mo to $300/mo) - https://github.com/sponsors/maziggy
- Ko-fi (one-time or recurring) - https://ko-fi.com/maziggy

## 1.3.2-jbo.1

**Bambuddy 1.3.2**

**What this is**

A fix release on top of 1.3.1: four new features, three changes and 29 fixes. Eight community PRs went in, and 26 people are credited.

The headline is a fix for everyone signed in to **Bambu Cloud** on the **Profiles** page: the Profiles page's cloud list failed to load, and the Slice dialog showed "Failed to load presets" and offered no presets at all, local ones included (#3593). Bambu Cloud answers with an empty value instead of an empty list for a preset type the account has none of, and Bambuddy did not handle that. Such a type now reads as empty, the cloud presets the account has are listed, and slicing works again.

Also new: a maintenance log with a comment on every reset, a choice of which printer an "Any model" job takes, more printer status in the MQTT relay for Home Assistant, and slicer-specific material types in the profile editor. A slice sent again from the slicer now adds a print to its archive instead of a new archive.

New tables and columns are added automatically on both SQLite and PostgreSQL. There are no breaking API changes.

If you are coming from 1.3.0 or earlier, read the 1.3.1 release notes first; their upgrade callouts apply to you as well.

**Before you update**

- **Update the slicer sidecar images** if your sidecars run as a non-root user, for example in Kubernetes with `runAsNonRoot` (#3524). Since 1.3.1 they failed with `bambu-studio: Permission denied`. The sidecar compose file also has a new optional `SIDECAR_BIND` setting in `slicer-api/.env`, to publish the slicer ports on one address only.

- **Users who are not in Administrators lose the old admin role (#3533).** On the first start after the update, the groups decide who is an admin. A user with the old admin role outside Administrators, such as a setup account moved to Operators, is no longer an admin. If they are the only admins, they are added to Administrators instead.

- **MQTT smart plugs with a daily energy counter** (Tasmota's `ENERGY.Today`) lost a print's energy across midnight (#3582). Set the new **Energy JSON Path (lifetime)** on the plug (Tasmota: `ENERGY.Total`) to fix it. Without it, nothing changes.

- **AMS slots set to a support filament before this release** keep PLA (or PA) as their type until they are configured again (#3559).

- **On an iPhone**, remove Bambuddy from the Home Screen and add it again to get the new icon (#3607).

---

**How to update**

**Docker**

```bash
docker compose pull
docker compose up -d
```

**Native install - recommended path**

```bash
sudo BRANCH=main /opt/bambuddy/install/update.sh
```

**Native install - manual path**

```bash
sudo systemctl stop bambuddy
cd /opt/bambuddy
sudo -u bambuddy git fetch --prune --tags --force origin
sudo -u bambuddy git checkout main
sudo -u bambuddy git reset --hard origin/main
sudo /opt/bambuddy/venv/bin/pip install -r requirements.lock
cd frontend && sudo npm i
sudo systemctl start bambuddy
```

**Windows install**

Download `bambuddy-1.3.2-windows-x64-setup.exe` from this release page (or the unversioned `bambuddy-windows-x64-setup.exe` alias). Existing Windows installs upgrade in place via the in-app Install Update flow.

---

**New**

- **A maintenance log for each printer, with a comment on every reset** (#3557, requested and contributed by @Alphakilo in #3569) - resetting a maintenance task asks first and takes an optional comment. Every reset is logged with the task, who did it, when and the print hours at the time. The **Log** button on each printer of the Maintenance page lists its resets, and **Export CSV** downloads them; **Export log** downloads every printer's log, deleted printers included. Earlier resets are copied into the log once, on upgrade.
- **The MQTT relay's printer status has the door, extruder, filament and HMS errors, and the broker gets a Last Will** (#3401, requested by @Tomat0r; #1850, requested by @DingoPD, contributed by @Keybored02 in #3541) - `bambuddy/printers/{serial}/status` now carries `door_open`, `active_extruder`, `tray_now`, `ams`, `vt_tray` and `hms_errors`, so Home Assistant no longer has to poll REST for them. A crash or a killed container now publishes `{"status": "offline"}` on `bambuddy/status`.
- **The profile editor offers the material types of the preferred slicer** (#2928, requested by @doncaruana, contributed by @Keybored02 in #3544) - the **Filament Type** dropdown lists Bambu Studio's or OrcaSlicer's types, whichever is chosen under Settings > Slicer. Existing profiles keep their type.
- **The slicer sidecars can be published on one address only** (suggested by @pleasantone) - see **Before you update**.

**Changed**

- **Choose which printer an "Any model" job takes** (#2915, requested by @bryanmahin, contributed by @Keybored02 in #3547) - **Settings > Workflow > Printer Order for Any-Model Jobs**: the fewest print hours (the default, as before), the most, the printer idle the longest, or the printers' own priority, set in **Edit Printer**.
- **A slice sent again from the slicer adds a print to its archive** (#1634, requested by @d3nn3s08, contributed by @Keybored02 in #3508) - a print sent from Bambu Studio or OrcaSlicer, or started on the printer, always got a new archive. A print whose G-code matches an archive now adds a run to it, which keeps its photos, timelapses, notes and tags. Existing archives are read once in the background after the update.
- **The debug log shows what a command the printer reports back contains** (#3531) - so a support package captures exactly what a touchscreen action sends.

**Fixes**

**Slicing and Bambu Cloud:**

- With a Bambu Cloud sign-in, the Slice dialog showed "Failed to load presets" and offered no presets at all, local ones included, and the Profiles page's cloud list failed the same way (#3593, reported by @KevinMidboe). A preset type the account has none of now reads as empty.
- A failed slice for another printer came back as completed, with G-code for the printer the file was made for (#3535, reported by @Jesse-Cachai). The slice now fails with the slicer's error.
- The slicer sidecars failed to slice when run as a non-root user (#3524, reported by @cubic3d). Needs the updated sidecar images.

**Queue and printers:**

- "Any model" queue jobs went to the first free printer without looking at its nozzle, and then failed the nozzle check (#3536, reported and fixed by @Eifel-Joe in #3554). A printer whose nozzle doesn't fit is now passed over, and if none fits the job waits instead of failing.
- Long uploads to an A1 could end in a failed or unreadable print (#3538, reported by @SaadShaya7). Bambuddy now waits for the complete file before the print command, and silence during an upload no longer counts as a dead connection.
- A printer that reconnected still waited out its upload backoff, up to an hour (#3563, reported by @Costyv95). It is now tried again on the next pass.
- Spool assignments were lost when a printer reconnected mid-print and briefly reported a blank slot (#3526, reported by @SaadShaya7). The support package also no longer contains a virtual printer's serial number.
- When the connection check in Add or Edit Printer failed, correcting the IP address, serial number or access code left only **Save anyway** (#3624, reported by @balin77). A corrected value now clears the warning, **Back** is now **Check again**, and the access code can be shown.
- The H2 series' and the H3C's exhaust fan was labelled "Chamber Fan" (#3521, reported by @Spegeli).

**Inventory, AMS and labels:**

- A slot set to a support filament was written as plain PLA or PETG, so it was offered to every PLA part and to nothing that needed support (#3559). It now gets Bambu's type, PLA-S or PA-S. See **Before you update**.
- A spool with a custom cloud preset got Generic PLA when assigned from a SpoolBuddy client or another API key (#3519, reported by @pleasantone).
- Spoolman mode read a filament named after its product, like "Matte Scarlet Red", as a subtype with no colour (#3561, reported by @ARGACE), and renamed the Spoolman filament on every save.
- A spool's slicer preset could not be removed, and clicking into the field could lose the preset's name (#3596, reported by @dertbv).
- Spools got new ids when the inventory moved to another instance by CSV, so printed labels found the wrong spool (#3520, reported by @hurr1k4ne). The export now writes the ids and the import keeps them.
- The spool CSV import read nothing from files saved by Excel with European regional settings (#3523, reported and fixed by @jayhemnani9910 in #3529).
- A group of weighed spools always showed a weight mismatch.
- Spool labels printed empty boxes for Polish, Czech, Cyrillic and Greek letters (#3553, reported by @wsciekly83) and for Chinese, Japanese and Korean (#3560, reported by @mohan456-wqs).
- A long colour or filament name was cut off on a label line even with room below it (#3621, reported by @mohan456-wqs). It now continues on up to three lines.
- **Take photo** could not read the QR code of a small spool label (#3616, reported by @balin77).

**Archives, energy and backup:**

- An archive printed more than once showed the first print's energy next to all plates' filament and cost (#3609, reported by @RafalHo). It now shows the totals of all its prints, as Statistics does.
- An MQTT plug with a daily energy counter lost a print's energy across midnight (#3582, reported by @paulleonartcalvo). See **Before you update**.
- Monitor-only MQTT plugs were switched by automation, which could hold a queue job with "the smart plug could not power it on" (#3583, reported by @paulleonartcalvo). Automation now leaves them alone.
- Making or restoring a backup froze Bambuddy for as long as the files took to copy, half a minute or more with a large archive, and a restore logged a long list of thread stack traces although it succeeded.
- A first Git backup to an empty GitHub repository failed with "Failed to get branch ref" (#3565, reported by @pike00).

**Users and app:**

- A user moved out of Administrators stayed an admin (#3533). See **Before you update**.
- On a phone, a tap on a button could select its label instead of pressing it, and an AMS slot's card opened only on hover (#3577, reported by @balin77). A tap anywhere on a slot now opens its card.
- iOS and Android clipped the home screen icon (#3607, contributed by @pietbrauer in #3617).

**Install:**

- The arm64 Docker image built its frontend under emulation, where the build ran for hours or hung. It is now built natively. Nothing changes for running installs.

**Merged community PRs in this release**

- #3508 by @Keybored02 - a slice sent again from the slicer adds a print to its archive.
- #3529 by @jayhemnani9910 - the spool CSV import reads European Excel files.
- #3541 by @Keybored02 - door, extruder, filament and HMS errors in the MQTT relay, and a Last Will.
- #3544 by @Keybored02 - material types of the preferred slicer.
- #3547 by @Keybored02 - choose which printer an "Any model" job takes.
- #3554 by @Eifel-Joe - "Any model" jobs only go to a printer whose nozzle fits.
- #3569 by @Alphakilo - a maintenance log for each printer.
- #3617 by @pietbrauer - home screen icon padding.

**Thanks**

To everyone who requested, reported, captured logs, or contributed: @Alphakilo, @ARGACE, @balin77, @bryanmahin, @Costyv95, @cubic3d, @d3nn3s08, @dertbv, @DingoPD, @doncaruana, @Eifel-Joe, @hurr1k4ne, @jayhemnani9910, @Jesse-Cachai, @KevinMidboe, @Keybored02, @mohan456-wqs, @paulleonartcalvo, @pietbrauer, @pike00, @pleasantone, @RafalHo, @SaadShaya7, @Spegeli, @Tomat0r, @wsciekly83.

---
**Sponsors**

Bambuddy is sustainable thanks to people who put their money where their use is. If this release saved you time or kept your farm running, the project runs on recurring contributions - there's no paid tier, no telemetry, no upsell, just sustainable maintenance.

- GitHub Sponsors (recurring, 5 tiers from $5/mo to $300/mo) - https://github.com/sponsors/maziggy
- Ko-fi (one-time or recurring) - https://ko-fi.com/maziggy

## 1.3.1-jbo.2

**Bambuddy 1.3.1**

**What this is**

A feature and fix release on top of 1.3.0: five new features, four changes and 22 fixes. Four community PRs went in, and 17 people are credited.

The headline is **Bambu Lab H3C support**: its nine-slot **AMS 3H** with the dryer zone, the nine-PrintTool **SwapTek** rack and the per-PrintTool external inputs, with load, unload, drying, queue dispatch and maintenance. The other headline is a fix for SQLite installs: closing a camera view could leave **a CPU core at 100%** and make pages such as Projects and Spool Inventory very slow until a restart. This came from a bug in aiosqlite, which Bambuddy now works around for every database connection.

Also new: WLED lights that show each printer's status, several File Manager files queued as separate jobs in one go, temperatures and controls on Cam Wall tiles, and each H2C nozzle's print time. "Any model" jobs now go to the printer with the fewest print hours.

New tables and columns are added automatically on both SQLite and PostgreSQL. There are no API changes.

If you are coming from 1.2.5.7 or earlier, read the 1.3.0 release notes first; all of their upgrade callouts apply to you as well.

**Before you update**

- **Update the slicer sidecar image** for the H3C presets: the Bambu Studio sidecar now ships Bambu Studio 02.09.01.70 with the H3C printer presets, and the OrcaSlicer sidecar ships OrcaSlicer 2.5.0. Older sidecar images keep working.

- **Update the SpoolBuddy daemon** on the kiosk (**Settings > Updates**) for the tag write fixes (#3076, #3500, #3504, #3505). Tags written with an earlier version can't be read by phones or other OpenTag3D readers (Bambuddy reads them fine); write them again to fix that.

- **"Any model" jobs go to the printer with the fewest print hours (#3480).** The queue used to pick the first free printer of the model in its list; it now picks the one with the fewest print hours on its Maintenance counter. On a farm, jobs will land on different printers than before.

- **Printer error notifications have new titles (#3486).** USB, network and file errors now read "System Error" instead of "Nozzle/Extruder Error", camera faults "Camera Error", and an A1 mini's AMS Lite runouts "AMS Lite Error". Filters or automations that match on the old titles need updating.

- **A Windows backup restored on Linux or macOS before this release** still shows no thumbnails and can't reprint (#3501). Restore the backup again after updating.

---

**How to update**

**Docker**

```bash
docker compose pull
docker compose up -d
```

**Native install - recommended path**

```bash
sudo BRANCH=main /opt/bambuddy/install/update.sh
```

**Native install - manual path**

```bash
sudo systemctl stop bambuddy
cd /opt/bambuddy
sudo -u bambuddy git fetch --prune --tags --force origin
sudo -u bambuddy git checkout main
sudo -u bambuddy git reset --hard origin/main
sudo /opt/bambuddy/venv/bin/pip install -r requirements.lock
cd frontend && sudo npm i
sudo systemctl start bambuddy
```

**Windows install**

Download `bambuddy-1.3.1-windows-x64-setup.exe` from this release page (or the unversioned `bambuddy-windows-x64-setup.exe` alias). Existing Windows installs upgrade in place via the in-app Install Update flow.

---

**New**

**Printers and AMS:**

- **Bambu Lab H3C support** (#3442, requested by @Mx772, contributed by @daltonclift in #3490) - the H3C's nine-slot AMS 3H, laid out like the unit with a dryer box around its drying zone, the nine-position PrintTool rack and the per-PrintTool external inputs (**Ext-n**). Load and unload work from Bambuddy; an unload ends with pulling the filament back by hand, since the AMS 3H can't rewind, and the card says so. Drying targets the AMS 3H's drying zone, chamber heating switches the airduct to heating mode first, and queued prints are sent with the slot numbering Bambu Studio uses. The H3C gets its own firmware check, its 14 maintenance tasks with links to Bambu's guides, and its fault texts. Tested on an H3C with firmware 01.01.03.00.
- **The H2C shows how long each nozzle has printed** (#1908, contributed by @Keybored02 in #3507) - hovering over a nozzle on the printer card, in the nozzle rack or on the left and right hotend shows its **Print time** next to **Wear**, on firmware that reports it.

**Queue and File Manager:**

- **Queue several selected files as separate jobs** (#3462, requested and contributed by @Eifel-Joe in #3471) - the print dialog for several selected files offers **Alternatives** (one job, printed by the first free printer that fits) or **Separate jobs** (one queue item per file, in the order of the list). Two files sliced for the same printer model start on Separate jobs.

**Camera and lights:**

- **Cam Wall tiles show temperatures and finish time, and can pause, stop and switch the light** (#3479, sponsor vote Q4 2026) - with the **Full** status overlay, each tile shows nozzle, bed and chamber temperatures and a printing tile its finish time. Hovering shows **Pause/Resume**, **Stop** and a chamber light switch, for users with the `printers:control` permission.
- **WLED lights show the printer's status** (#1528, requested and contributed by @d3nn3s08 in #3124) - under **Settings > WLED**, assign a WLED preset to each printer state: Idle, Preparing, Printing, Paused, Finished, Failed / Error, Awaiting plate clear, Filament problem, HMS error and Offline. Bambuddy only switches presets; colours, effects and segments stay in WLED.

**Changed**

- **"Any model" jobs go to the printer with the fewest print hours** (#3480, sponsor vote Q4 2026) - so jobs and wear spread across a farm. Preferred colours still come first. See **Before you update**.
- **Profile defaults is compact and has Apply all** - **Settings > Filament > Profile defaults** shows one line per default, sorted by product, with a search box. **Apply all** applies every default to the spools in stock, filling in only what a spool doesn't have yet.
- **Slicer sidecars on Bambu Studio 02.09.01.70 and OrcaSlicer 2.5.0** (#3442) - the Bambu Studio sidecar ships the H3C printer presets. OrcaSlicer has no H3C presets yet.
- **SpoolBuddy writes OpenTag3D 2.004 on NTAG215 and NTAG216 tags** (#3500, suggested by @pleasantone) - with material, brand, colour name, up to four colours, print temperatures, net weight and empty spool weight. NTAG213 tags are too small and keep the first version.

**Fixes**

**H3C:**

- After a tool swap, the H3C's printer card could show the temperature of the hotend that just went back to the rack instead of the one printing (#3442, reported by @hurr1k4ne, cause found by @daltonclift). The card now shows the hotend on the toolhead, as Bambu Studio does, and names it by its rack position (**Nozzle 5**).
- A nozzle's hover card showed a hotend without RFID in the rack as **Mounted** and the one on the toolhead as **Docked** (#3442, frame from @daltonclift). It now says **Mounted** for the nozzles on the toolhead.
- A printer named "H3C" turned every "H3C" in the support package into [PRINTER], the model included (#3442, reported by @daltonclift). A name that is only a model name now stays.

**Database and camera:**

- Closing a camera view could leave a CPU core at 100% on SQLite, and other pages became very slow until a restart (#3515, reported by @BrainDeLook). Bambuddy now works around the aiosqlite bug behind it (omnilib/aiosqlite#403) for every database connection. PostgreSQL was not affected.
- The floating camera window opened about twenty camera streams when it was open while the page loaded, and they filled the browser's connections to the server (#3431, reported by @buffdriver). Camera views now open one stream.

**Printers, AMS and drying:**

- On an A1 or A1 mini, the external spool showed as empty after a colour or preset change in Configure Slot, until the printer's next full update, and the preset check reported it as not confirmed (#3513, reported by @SaadShaya7).
- An A2L with an AMS 2 Pro and an AMS Lite attached at the same time showed only the external spool (#3499, reported by @auberonkai). Both units now show. The connection diagnostic no longer fails an A2L on "Store sent files on external storage", which the A2L doesn't offer.
- A printer prompt answered on the printer, such as the A1 mini's "is the filament extruded?", stayed in the HMS list until **Clear errors** was clicked (#3487).
- A printer whose file service hung during a print was asked for its timelapse folder again and again, until an H2S refused every upload with "421 There are too many connections" (#3474, reported by @F9mm). The checks now back off and stop, and a printer answering 421 gets its own message in the queue.
- Auto-drying never dried an AMS HT again after it accepted a drying command without heating, while the humidity alarms kept firing (#3478, reported by @superflyer11). Such a stuck timer now counts as not drying; after two in a row, auto-drying stops on that unit and sends **Auto-Drying Suspended**, saying the timer stood still (new template **Auto-Drying Not Heating**).

**Queue, archives and usage:**

- A queue job whose print the printer resumed, for example after a power cut or a Bambuddy restart, stayed "printing" and blocked the printer's queue (#3485, reported by @SaadShaya7). A print found paused when Bambuddy starts now carries on as the same print instead of a second archive.
- A print that failed or was cancelled before its first layer could charge a whole spool, when the AMS read 0% for a moment while unloading (#3511). Such a print now charges nothing.
- Failed and cancelled prints didn't get their timelapse (#3481). It is now fetched and attached like any other.
- The log didn't say which auto-archive switch skipped a print (#3477, reported by @Fuzzylog2x). It now names the global switch or the printer, and the switch's description says what off means.

**Notifications and HMS:**

- Every restart sent printer errors again that the printer keeps in its list long after they happened, and several kinds of fault had the wrong title (#3486, reported by @SaadShaya7). Notified faults are now stored. See **Before you update** for the new titles.
- The fix above logged "no such table: hms_notified_faults" and still sent the errors again, because the table was never created (#3502, reported by @pleasantone). It is created on the next start.

**SpoolBuddy:**

- The kiosk's **Write** page sent the write to the first registered device, which could be another kiosk or an old reader long offline, and every kiosk showed every reader's weight and tags (#3504, reported by @pleasantone). The kiosk now works with its own device.
- With Bambuddy's own inventory, a tag written to a new spool stayed on the old spool too (#3505, reported by @pleasantone). It now moves.
- **Write Tag** reported success for every write (#3076, reported by @jinjiangz, gaps found by @pleasantone). SpoolBuddy now reads the data back, refuses a tag too small or not NDEF-formatted, and no longer runs a write twice.
- Tags written by SpoolBuddy showed as empty on phones and other OpenTag3D readers (#3500, reported by @pleasantone). The data now starts with the spool record. Tags written before need writing again.

**Slicing and backup:**

- A 3MF sliced in Bambuddy with a system process preset opened in Bambu Studio with the preset's own values, and a re-slice there lost the settings changed on top of it (#3497, reported by @mdbook).
- A backup from Windows restored on Linux or macOS showed no thumbnails and refused 3D preview and reprint (#3501, reported by @Tech0verlord). The restore now converts the stored paths.

**Merged community PRs in this release**

- #3124 by @d3nn3s08 - WLED lights show the printer's status.
- #3471 by @Eifel-Joe - queue several selected files as separate jobs.
- #3490 by @daltonclift - Bambu Lab H3C support.
- #3507 by @Keybored02 - each H2C nozzle's print time.

**Thanks**

To everyone who requested, reported, captured logs, or contributed: @auberonkai, @BrainDeLook, @buffdriver, @d3nn3s08, @daltonclift, @Eifel-Joe, @F9mm, @Fuzzylog2x, @hurr1k4ne, @jinjiangz, @Keybored02, @mdbook, @Mx772, @pleasantone, @SaadShaya7, @superflyer11, @Tech0verlord.

---
**Sponsors**

Bambuddy is sustainable thanks to people who put their money where their use is. If this release saved you time or kept your farm running, the project runs on recurring contributions - there's no paid tier, no telemetry, no upsell, just sustainable maintenance.

- GitHub Sponsors (recurring, 5 tiers from $5/mo to $300/mo) - https://github.com/sponsors/maziggy
- Ko-fi (one-time or recurring) - https://ko-fi.com/maziggy

## 1.3.1-jbo.1

**Bambuddy 1.3.1**

**What this is**

A feature and fix release on top of 1.3.0: five new features, four changes and 22 fixes. Four community PRs went in, and 17 people are credited.

The headline is **Bambu Lab H3C support**: its nine-slot **AMS 3H** with the dryer zone, the nine-PrintTool **SwapTek** rack and the per-PrintTool external inputs, with load, unload, drying, queue dispatch and maintenance. The other headline is a fix for SQLite installs: closing a camera view could leave **a CPU core at 100%** and make pages such as Projects and Spool Inventory very slow until a restart. This came from a bug in aiosqlite, which Bambuddy now works around for every database connection.

Also new: WLED lights that show each printer's status, several File Manager files queued as separate jobs in one go, temperatures and controls on Cam Wall tiles, and each H2C nozzle's print time. "Any model" jobs now go to the printer with the fewest print hours.

New tables and columns are added automatically on both SQLite and PostgreSQL. There are no API changes.

If you are coming from 1.2.5.7 or earlier, read the 1.3.0 release notes first; all of their upgrade callouts apply to you as well.

**Before you update**

- **Update the slicer sidecar image** for the H3C presets: the Bambu Studio sidecar now ships Bambu Studio 02.09.01.70 with the H3C printer presets, and the OrcaSlicer sidecar ships OrcaSlicer 2.5.0. Older sidecar images keep working.

- **Update the SpoolBuddy daemon** on the kiosk (**Settings > Updates**) for the tag write fixes (#3076, #3500, #3504, #3505). Tags written with an earlier version can't be read by phones or other OpenTag3D readers (Bambuddy reads them fine); write them again to fix that.

- **"Any model" jobs go to the printer with the fewest print hours (#3480).** The queue used to pick the first free printer of the model in its list; it now picks the one with the fewest print hours on its Maintenance counter. On a farm, jobs will land on different printers than before.

- **Printer error notifications have new titles (#3486).** USB, network and file errors now read "System Error" instead of "Nozzle/Extruder Error", camera faults "Camera Error", and an A1 mini's AMS Lite runouts "AMS Lite Error". Filters or automations that match on the old titles need updating.

- **A Windows backup restored on Linux or macOS before this release** still shows no thumbnails and can't reprint (#3501). Restore the backup again after updating.

---

**How to update**

**Docker**

```bash
docker compose pull
docker compose up -d
```

**Native install - recommended path**

```bash
sudo BRANCH=main /opt/bambuddy/install/update.sh
```

**Native install - manual path**

```bash
sudo systemctl stop bambuddy
cd /opt/bambuddy
sudo -u bambuddy git fetch --prune --tags --force origin
sudo -u bambuddy git checkout main
sudo -u bambuddy git reset --hard origin/main
sudo /opt/bambuddy/venv/bin/pip install -r requirements.lock
cd frontend && sudo npm i
sudo systemctl start bambuddy
```

**Windows install**

Download `bambuddy-1.3.1-windows-x64-setup.exe` from this release page (or the unversioned `bambuddy-windows-x64-setup.exe` alias). Existing Windows installs upgrade in place via the in-app Install Update flow.

---

**New**

**Printers and AMS:**

- **Bambu Lab H3C support** (#3442, requested by @Mx772, contributed by @daltonclift in #3490) - the H3C's nine-slot AMS 3H, laid out like the unit with a dryer box around its drying zone, the nine-position PrintTool rack and the per-PrintTool external inputs (**Ext-n**). Load and unload work from Bambuddy; an unload ends with pulling the filament back by hand, since the AMS 3H can't rewind, and the card says so. Drying targets the AMS 3H's drying zone, chamber heating switches the airduct to heating mode first, and queued prints are sent with the slot numbering Bambu Studio uses. The H3C gets its own firmware check, its 14 maintenance tasks with links to Bambu's guides, and its fault texts. Tested on an H3C with firmware 01.01.03.00.
- **The H2C shows how long each nozzle has printed** (#1908, contributed by @Keybored02 in #3507) - hovering over a nozzle on the printer card, in the nozzle rack or on the left and right hotend shows its **Print time** next to **Wear**, on firmware that reports it.

**Queue and File Manager:**

- **Queue several selected files as separate jobs** (#3462, requested and contributed by @Eifel-Joe in #3471) - the print dialog for several selected files offers **Alternatives** (one job, printed by the first free printer that fits) or **Separate jobs** (one queue item per file, in the order of the list). Two files sliced for the same printer model start on Separate jobs.

**Camera and lights:**

- **Cam Wall tiles show temperatures and finish time, and can pause, stop and switch the light** (#3479, sponsor vote Q4 2026) - with the **Full** status overlay, each tile shows nozzle, bed and chamber temperatures and a printing tile its finish time. Hovering shows **Pause/Resume**, **Stop** and a chamber light switch, for users with the `printers:control` permission.
- **WLED lights show the printer's status** (#1528, requested and contributed by @d3nn3s08 in #3124) - under **Settings > WLED**, assign a WLED preset to each printer state: Idle, Preparing, Printing, Paused, Finished, Failed / Error, Awaiting plate clear, Filament problem, HMS error and Offline. Bambuddy only switches presets; colours, effects and segments stay in WLED.

**Changed**

- **"Any model" jobs go to the printer with the fewest print hours** (#3480, sponsor vote Q4 2026) - so jobs and wear spread across a farm. Preferred colours still come first. See **Before you update**.
- **Profile defaults is compact and has Apply all** - **Settings > Filament > Profile defaults** shows one line per default, sorted by product, with a search box. **Apply all** applies every default to the spools in stock, filling in only what a spool doesn't have yet.
- **Slicer sidecars on Bambu Studio 02.09.01.70 and OrcaSlicer 2.5.0** (#3442) - the Bambu Studio sidecar ships the H3C printer presets. OrcaSlicer has no H3C presets yet.
- **SpoolBuddy writes OpenTag3D 2.004 on NTAG215 and NTAG216 tags** (#3500, suggested by @pleasantone) - with material, brand, colour name, up to four colours, print temperatures, net weight and empty spool weight. NTAG213 tags are too small and keep the first version.

**Fixes**

**H3C:**

- After a tool swap, the H3C's printer card could show the temperature of the hotend that just went back to the rack instead of the one printing (#3442, reported by @hurr1k4ne, cause found by @daltonclift). The card now shows the hotend on the toolhead, as Bambu Studio does, and names it by its rack position (**Nozzle 5**).
- A nozzle's hover card showed a hotend without RFID in the rack as **Mounted** and the one on the toolhead as **Docked** (#3442, frame from @daltonclift). It now says **Mounted** for the nozzles on the toolhead.
- A printer named "H3C" turned every "H3C" in the support package into [PRINTER], the model included (#3442, reported by @daltonclift). A name that is only a model name now stays.

**Database and camera:**

- Closing a camera view could leave a CPU core at 100% on SQLite, and other pages became very slow until a restart (#3515, reported by @BrainDeLook). Bambuddy now works around the aiosqlite bug behind it (omnilib/aiosqlite#403) for every database connection. PostgreSQL was not affected.
- The floating camera window opened about twenty camera streams when it was open while the page loaded, and they filled the browser's connections to the server (#3431, reported by @buffdriver). Camera views now open one stream.

**Printers, AMS and drying:**

- On an A1 or A1 mini, the external spool showed as empty after a colour or preset change in Configure Slot, until the printer's next full update, and the preset check reported it as not confirmed (#3513, reported by @SaadShaya7).
- An A2L with an AMS 2 Pro and an AMS Lite attached at the same time showed only the external spool (#3499, reported by @auberonkai). Both units now show. The connection diagnostic no longer fails an A2L on "Store sent files on external storage", which the A2L doesn't offer.
- A printer prompt answered on the printer, such as the A1 mini's "is the filament extruded?", stayed in the HMS list until **Clear errors** was clicked (#3487).
- A printer whose file service hung during a print was asked for its timelapse folder again and again, until an H2S refused every upload with "421 There are too many connections" (#3474, reported by @F9mm). The checks now back off and stop, and a printer answering 421 gets its own message in the queue.
- Auto-drying never dried an AMS HT again after it accepted a drying command without heating, while the humidity alarms kept firing (#3478, reported by @superflyer11). Such a stuck timer now counts as not drying; after two in a row, auto-drying stops on that unit and sends **Auto-Drying Suspended**, saying the timer stood still (new template **Auto-Drying Not Heating**).

**Queue, archives and usage:**

- A queue job whose print the printer resumed, for example after a power cut or a Bambuddy restart, stayed "printing" and blocked the printer's queue (#3485, reported by @SaadShaya7). A print found paused when Bambuddy starts now carries on as the same print instead of a second archive.
- A print that failed or was cancelled before its first layer could charge a whole spool, when the AMS read 0% for a moment while unloading (#3511). Such a print now charges nothing.
- Failed and cancelled prints didn't get their timelapse (#3481). It is now fetched and attached like any other.
- The log didn't say which auto-archive switch skipped a print (#3477, reported by @Fuzzylog2x). It now names the global switch or the printer, and the switch's description says what off means.

**Notifications and HMS:**

- Every restart sent printer errors again that the printer keeps in its list long after they happened, and several kinds of fault had the wrong title (#3486, reported by @SaadShaya7). Notified faults are now stored. See **Before you update** for the new titles.
- The fix above logged "no such table: hms_notified_faults" and still sent the errors again, because the table was never created (#3502, reported by @pleasantone). It is created on the next start.

**SpoolBuddy:**

- The kiosk's **Write** page sent the write to the first registered device, which could be another kiosk or an old reader long offline, and every kiosk showed every reader's weight and tags (#3504, reported by @pleasantone). The kiosk now works with its own device.
- With Bambuddy's own inventory, a tag written to a new spool stayed on the old spool too (#3505, reported by @pleasantone). It now moves.
- **Write Tag** reported success for every write (#3076, reported by @jinjiangz, gaps found by @pleasantone). SpoolBuddy now reads the data back, refuses a tag too small or not NDEF-formatted, and no longer runs a write twice.
- Tags written by SpoolBuddy showed as empty on phones and other OpenTag3D readers (#3500, reported by @pleasantone). The data now starts with the spool record. Tags written before need writing again.

**Slicing and backup:**

- A 3MF sliced in Bambuddy with a system process preset opened in Bambu Studio with the preset's own values, and a re-slice there lost the settings changed on top of it (#3497, reported by @mdbook).
- A backup from Windows restored on Linux or macOS showed no thumbnails and refused 3D preview and reprint (#3501, reported by @Tech0verlord). The restore now converts the stored paths.

**Merged community PRs in this release**

- #3124 by @d3nn3s08 - WLED lights show the printer's status.
- #3471 by @Eifel-Joe - queue several selected files as separate jobs.
- #3490 by @daltonclift - Bambu Lab H3C support.
- #3507 by @Keybored02 - each H2C nozzle's print time.

**Thanks**

To everyone who requested, reported, captured logs, or contributed: @auberonkai, @BrainDeLook, @buffdriver, @d3nn3s08, @daltonclift, @Eifel-Joe, @F9mm, @Fuzzylog2x, @hurr1k4ne, @jinjiangz, @Keybored02, @mdbook, @Mx772, @pleasantone, @SaadShaya7, @superflyer11, @Tech0verlord.

---
**Sponsors**

Bambuddy is sustainable thanks to people who put their money where their use is. If this release saved you time or kept your farm running, the project runs on recurring contributions - there's no paid tier, no telemetry, no upsell, just sustainable maintenance.

- GitHub Sponsors (recurring, 5 tiers from $5/mo to $300/mo) - https://github.com/sponsors/maziggy
- Ko-fi (one-time or recurring) - https://ko-fi.com/maziggy
