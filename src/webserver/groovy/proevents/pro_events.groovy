/*
 * Pro Sports Events for SageTV - webserver/groovy/proevents/pro_events.groovy
 * Copyright 2026 wayner9. Licensed under the Apache License, Version 2.0.
 *
 * Pro sports view of the Live PVR Data events page.
 * Reads /livepvrdata/events.groovy (plain text, same data SRE uses), keeps NHL, NBA, NFL and MLB,
 * and renders them in columns with league and team logos (ESPN's logo CDN). Spoiler-free like the
 * original: it shows game status and clock, never scores. Rendered by pro_events.gsp.
 * Written for the Groovy 2.0.5 runtime bundled with SageTV.
 */
import org.apache.commons.lang.StringEscapeUtils
import java.text.SimpleDateFormat

def esc = { s -> StringEscapeUtils.escapeHtml(s == null ? '' : s.toString()) }
// Live PVR Data reports start times in US Eastern time. Times are shown in the zone set by the
// SageTV server property proevents/timezone (any Java zone ID, e.g. America/Los_Angeles); default Eastern.
TimeZone ET = TimeZone.getTimeZone('America/New_York')
String tzId = sagex.api.Configuration.GetServerProperty('proevents/timezone', 'America/New_York') ?: 'America/New_York'
TimeZone tz = TimeZone.getTimeZone(tzId.trim())
if (tz.getID() == 'GMT' && !tzId.trim().equalsIgnoreCase('GMT')) tz = ET      // unknown zone ID -> Eastern

// ---- leagues, in display order; section titles as they appear in the events page ----
def LEAGUES = [
    [id: 'nhl', name: 'NHL', section: 'NHL HOCKEY'],
    [id: 'nba', name: 'NBA', section: 'NBA BASKETBALL'],
    [id: 'nfl', name: 'NFL', section: 'NFL FOOTBALL'],
    [id: 'mlb', name: 'MLB', section: 'MLB BASEBALL']
]
// Team nickname (as livepvrdata prints it) -> ESPN logo code
def TEAMS = [
    nhl: ['Ducks': 'ana', 'Mammoth': 'utah', 'Bruins': 'bos', 'Sabres': 'buf', 'Flames': 'cgy', 'Hurricanes': 'car', 'Blackhawks': 'chi', 'Avalanche': 'col', 'Blue Jackets': 'cbj', 'Stars': 'dal', 'Red Wings': 'det', 'Oilers': 'edm', 'Panthers': 'fla', 'Kings': 'la', 'Wild': 'min', 'Canadiens': 'mtl', 'Predators': 'nsh', 'Devils': 'nj', 'Islanders': 'nyi', 'Rangers': 'nyr', 'Senators': 'ott', 'Flyers': 'phi', 'Penguins': 'pit', 'Sharks': 'sj', 'Kraken': 'sea', 'Blues': 'stl', 'Lightning': 'tb', 'Maple Leafs': 'tor', 'Canucks': 'van', 'Golden Knights': 'vgk', 'Capitals': 'wsh', 'Jets': 'wpg'],
    nba: ['76ers': 'phi', 'Bucks': 'mil', 'Bulls': 'chi', 'Cavaliers': 'cle', 'Celtics': 'bos', 'Clippers': 'lac', 'Grizzlies': 'mem', 'Hawks': 'atl', 'Heat': 'mia', 'Hornets': 'cha', 'Jazz': 'utah', 'Kings': 'sac', 'Knicks': 'ny', 'Lakers': 'lal', 'Magic': 'orl', 'Mavericks': 'dal', 'Nets': 'bkn', 'Nuggets': 'den', 'Pacers': 'ind', 'Pelicans': 'no', 'Pistons': 'det', 'Raptors': 'tor', 'Rockets': 'hou', 'Spurs': 'sa', 'Suns': 'phx', 'Thunder': 'okc', 'Timberwolves': 'min', 'Trail Blazers': 'por', 'Warriors': 'gs', 'Wizards': 'wsh'],
    nfl: ['49ers': 'sf', 'Bears': 'chi', 'Bengals': 'cin', 'Bills': 'buf', 'Broncos': 'den', 'Browns': 'cle', 'Buccaneers': 'tb', 'Cardinals': 'ari', 'Chargers': 'lac', 'Chiefs': 'kc', 'Colts': 'ind', 'Commanders': 'wsh', 'Cowboys': 'dal', 'Dolphins': 'mia', 'Eagles': 'phi', 'Falcons': 'atl', 'Giants': 'nyg', 'Jaguars': 'jax', 'Jets': 'nyj', 'Lions': 'det', 'Packers': 'gb', 'Panthers': 'car', 'Patriots': 'ne', 'Raiders': 'lv', 'Rams': 'lar', 'Ravens': 'bal', 'Saints': 'no', 'Seahawks': 'sea', 'Steelers': 'pit', 'Texans': 'hou', 'Titans': 'ten', 'Vikings': 'min'],
    mlb: ['Angels': 'laa', 'Astros': 'hou', 'Athletics': 'ath', 'Blue Jays': 'tor', 'Braves': 'atl', 'Brewers': 'mil', 'Cardinals': 'stl', 'Cubs': 'chc', 'Diamondbacks': 'ari', 'Dodgers': 'lad', 'Giants': 'sf', 'Guardians': 'cle', 'Mariners': 'sea', 'Marlins': 'mia', 'Mets': 'nym', 'Nationals': 'wsh', 'Orioles': 'bal', 'Padres': 'sd', 'Phillies': 'phi', 'Pirates': 'pit', 'Rangers': 'tex', 'Rays': 'tb', 'Red Sox': 'bos', 'Reds': 'cin', 'Rockies': 'col', 'Royals': 'kc', 'Tigers': 'det', 'Twins': 'min', 'White Sox': 'chw', 'Yankees': 'nyy'],
]
def logo = { String lg, String code -> "https://a.espncdn.com/i/teamlogos/${lg}/500/${code}.png" }

// ---- which day ----
def isoFmt = new SimpleDateFormat('yyyy-MM-dd'), feedFmt = new SimpleDateFormat('yyyyMMdd'), longFmt = new SimpleDateFormat('EEEE, MMMM d, yyyy')
[isoFmt, feedFmt, longFmt].each { it.setTimeZone(tz); it.setLenient(false) }
Date today = isoFmt.parse(isoFmt.format(new Date()))
Date day = today
try { if (params.date) day = isoFmt.parse(params.date.toString()) } catch (Exception e) { }
def shift = { Date d, int n -> Calendar c = Calendar.getInstance(tz); c.setTime(d); c.add(Calendar.DAY_OF_MONTH, n); c.getTime() }
String dayIso = isoFmt.format(day)

// ---- fetch the events page (same server, no login on /livepvrdata) ----
String raw = null, fetchError = null
try {
    def conn = new URL('http://127.0.0.1:' + request.localPort + '/livepvrdata/events.groovy?date=' + feedFmt.format(day)).openConnection()
    conn.setConnectTimeout(5000); conn.setReadTimeout(45000)
    if (conn.responseCode == 200) raw = conn.inputStream.getText('UTF-8')
    else fetchError = 'Live PVR Data returned HTTP ' + conn.responseCode
} catch (SocketTimeoutException e) { fetchError = 'Live PVR Data timed out' }
  catch (Exception e) { fetchError = 'Could not reach Live PVR Data (' + e.class.simpleName + ')' }

// ---- parse: sections are a title line, a line of =====, then "Away vs. Home <tab> status" lines ----
def sections = [:]
if (raw) {
    String cur = null
    raw.readLines().each { String line ->
        String t = line.trim()
        if (!t || t ==~ /=+/ || t.startsWith('No games')) return
        if (t =~ / vs\. /) { if (cur) sections[cur] << line }
        else { cur = t; sections[cur] = [] }        // a section heading, e.g. "NHL HOCKEY"
    }
}

def timeFmt = new SimpleDateFormat('h:mm a'); timeFmt.setTimeZone(tz)
def schedFmt = new SimpleDateFormat('yyyy MMM d HH:mm', Locale.US); schedFmt.setTimeZone(ET)
int year = Calendar.getInstance(tz).with { setTime(day); get(Calendar.YEAR) }
def team = { String lg, String nick ->
    String n = nick.trim()
    String code = TEAMS[lg][n]
    [name: esc(n), logo: code ? logo(lg, code) : null, initials: esc(n.tokenize(' ').collect { it[0] }.join('').take(3).toUpperCase())]
}

def leagues = LEAGUES.collect { L ->
    def lines = sections[L.section]
    def games = (lines ?: []).collect { String line ->
        def parts = line.trim().split(/\t/, 2)
        String matchup = parts[0].trim(), status = parts.size() > 1 ? parts[1].trim() : ''
        def tm = matchup.split(/ vs\. /, 2)
        def away = team(L.id, tm[0]), home = team(L.id, tm.size() > 1 ? tm[1] : '')
        String state, label, sortKey
        def sm = (status =~ /^([A-Z][a-z]{2}) (\d{1,2}) (\d{1,2}):(\d{2}) ET$/)
        if (sm) {
            Date start = null
            try {
                start = schedFmt.parse("${year} ${sm[0][1]} ${sm[0][2]} ${sm[0][3]}:${sm[0][4]}")
                long diff = start.time - day.time                 // the feed has no year: pick the one nearest the chosen day
                if (diff > 180L * 86400000L) start = schedFmt.parse("${year - 1} ${sm[0][1]} ${sm[0][2]} ${sm[0][3]}:${sm[0][4]}")
                else if (diff < -180L * 86400000L) start = schedFmt.parse("${year + 1} ${sm[0][1]} ${sm[0][2]} ${sm[0][3]}:${sm[0][4]}")
            } catch (Exception e) { }
            state = 'sched'
            label = start ? timeFmt.format(start) : status
            if (start && isoFmt.format(start) != dayIso) label = new SimpleDateFormat('EEE ').with { setTimeZone(tz); format(start) } + label
            sortKey = '1' + (start ? String.format('%015d', start.time) : status)
        } else if (status =~ /(?i)final/) {
            state = 'final'; label = status; sortKey = '2'
        } else if (status =~ /(?i)cancel|postpon|suspend|delay|forfeit/) {
            state = 'off'; label = status; sortKey = '3'
        } else {
            state = 'live'; label = status ?: 'In progress'; sortKey = '0'
        }
        [away: away, home: home, state: state, label: esc(label), sortKey: sortKey]
    }
    games = games.sort { a, b -> a.sortKey <=> b.sortKey }
    [id: L.id, name: L.name, logo: logo('leagues', L.id), games: games, missing: lines == null && raw != null,
     live: games.count { it.state == 'live' }]
}

request.setAttribute('leagues', leagues)
request.setAttribute('dayLabel', longFmt.format(day))
request.setAttribute('dayIso', dayIso)
request.setAttribute('isToday', dayIso == isoFmt.format(today))
request.setAttribute('prev', isoFmt.format(shift(day, -1)))
request.setAttribute('next', isoFmt.format(shift(day, 1)))
request.setAttribute('feedDate', feedFmt.format(day))
request.setAttribute('fetchError', esc(fetchError))
request.setAttribute('anyLive', leagues.any { it.live > 0 })
request.setAttribute('asOf', timeFmt.format(new Date()))
request.setAttribute('tzLabel', tz.getID() == ET.getID() ? 'ET' : tz.getDisplayName(tz.inDaylightTime(day), TimeZone.SHORT, Locale.US))
request.getRequestDispatcher('pro_events.gsp').forward(request, response)
