# Pro Sports Events for SageTV

A friendlier view of the [Live PVR Data](https://github.com/OpenSageTV/livepvrdata-svc) events page
for the four major pro leagues. It shows any day's **NHL, NBA, NFL and MLB** games in columns with
league and team logos, start times and live game clocks. Like Live PVR Data itself it is
**spoiler-free**: no scores are shown.

- Open it from the SageTV Web Applications page (`/apps`) or at `/sage/proevents/pro_events.groovy`
- **Other Sports** page (`/sage/proevents/other_sports.groovy`, also on `/apps`): every other sport Live PVR Data
  watches (college football, men's and women's college basketball, WNBA, college baseball and softball,
  Formula 1, NASCAR, and any sport added later), with a team search box and a Live-only filter.
  College and WNBA logos are matched against ESPN's team lists, which the server downloads once a day.
- Day picker (previous / next / calendar / today)
- Live games are highlighted, show the clock and period, and sort to the top
- Auto-refresh every 60 seconds, on by default while games are live
- Light and dark mode, works on phones

## Requirements

| Plugin | Version |
|---|---|
| SageTV Web Interface (`Web`) | 4.0.0+ |
| Jetty Web Server (`jetty`) | 3.0.1+ |
| Live PVR Data Server (`livepvrdataserver`) | 2.1.1+ (earlier versions can no longer fetch ESPN data) |

Team and league logos load from ESPN's image server, so the browser needs internet access. Other Sports also
needs the SageTV server to reach ESPN (site.api.espn.com) once a day to refresh its college and WNBA team lists.

## Settings

Times are shown in US Eastern time. To use another zone, set this SageTV server property
(any Java time zone ID), for example in `Sage.properties` while SageTV is stopped:

```
proevents/timezone=America/Los_Angeles
```

## What gets installed

```
webserver/groovy/proevents/pro_events.groovy   the page (reads /livepvrdata/events.groovy)
webserver/groovy/proevents/pro_events.gsp      its template
webserver/groovy/proevents/other_sports.groovy all other sports (college, WNBA, motorsport, ...)
webserver/groovy/proevents/other_sports.gsp    its template
jetty/webapps/pro_events/                      entry on the /apps page (redirects to the page)
jetty/webapps/other_sports/                    entry on the /apps page for Other Sports
```

If a team is renamed in Live PVR Data's feed, add its nickname and ESPN logo code to the `TEAMS`
map at the top of `pro_events.groovy`; until then the team shows its initials.

## Building a release

1. Zip the contents of `src/` (so the zip root holds `webserver/` and `jetty/`) as `proevents-<version>.zip`.
2. Publish it as a GitHub release asset.
3. Put the zip's URL and MD5 in `dist/proevents-plugin.xml`, bump `<Version>`, and add a release note.
4. Submit the manifest to the [SageTV V9 plugin repository](https://github.com/OpenSageTV/sagetv-plugin-repo):
   fork it, add the XML under `plugins/`, and open a pull request.

## License

Apache License 2.0. Team and league names and logos are trademarks of their owners and are
loaded from ESPN at view time; none are included in this package.
