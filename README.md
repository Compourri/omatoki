# Omatoki — おまとき

Clock, calendar, weather, media, and system monitors in one Omarchy panel.

Omatoki shows the time, date, month grid, forecast, now-playing media, and CPU/RAM/disk usage together. You get a large clock, year and life progress, a full month view, current conditions with a four-day forecast, transport controls, and live system meters. It replaces the default clock and keeps everything that clock does.

![Omatoki preview](preview.png)

## Install

```sh
omarchy plugin add https://github.com/compourri/omatoki.git --enable --yes
omarchy bar put io.github.compourri.omatoki --section center
```

This swaps out the built-in clock (both are single-instance Time widgets).

Manual install:

```sh
mkdir -p ~/.config/omarchy/plugins/io.github.compourri.omatoki
cp -r BarWidget.qml Panel.qml manifest.json components models services styles \
  ~/.config/omarchy/plugins/io.github.compourri.omatoki/
quickshell ipc -p /usr/share/omarchy/shell call shell rescanPlugins
omarchy plugin enable io.github.compourri.omatoki
```

## Use

* Click the clock to open or close the panel. You can also run `omarchy-shell shell summon io.github.compourri.omatoki '{}'`.
* Right-click the clock to cycle the bar format. Omatoki writes your choice to `shell.json`.
* Middle-click the clock to open the timezone picker.
* Press `W` or click the `W` header to switch the week start between Monday and Sunday.
* Press `[` and `]` to change month. Press `{` and `}` to change year. Press `T` to return to today.
* Double-click the year bar to set your birth year and life expectancy. The life bar appears after you set a year. Double-click it to clear.
* Click the location name to search for a city. Press Enter to save, Up and Down to pick a suggestion, and the clear button to return to automatic detection.

## Configure

Edit the entry in `~/.config/omarchy/shell.json`:

```json
{
  "id": "io.github.compourri.omatoki",
  "format": "dddd HH:mm",
  "weekStartDay": "monday",
  "birthYear": 1995,
  "lifeExpectancy": 90,
  "unit": "metric",
  "refreshMinutes": 15
}
```

Omatoki stores the weather location in `~/.local/state/omarchy/settings/weather.json` and shares it with `omarchy.weather`. If you clear the location, it detects your city from your IP address through `geo.omarchy.org`; forecast data comes from Open-Meteo and is only fetched while the panel is open.

Player artwork is limited to public HTTPS hostnames resolved and pinned to a public address at connect time, or local files under the XDG cache, data, music, picture, and runtime directories plus `/tmp`. It is copied through a 1 MiB byte cap and decoded at no more than 256×256 pixels; unsupported sources show a placeholder instead.

## Remove

```sh
omarchy plugin remove io.github.compourri.omatoki
```

The built-in clock returns automatically.

## Credits

* Calendar and life progress logic from `omarchy.clock`
* Weather and geocoding logic from `omarchy.weather`
* Media selection inspired by `omarchy.media`
* Panel layout built on Omarchy's panel kit

## License

MIT — see [LICENSE](LICENSE).
