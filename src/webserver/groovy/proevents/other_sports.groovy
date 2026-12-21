/*
 * Pro Sports Events for SageTV - webserver/groovy/proevents/other_sports.groovy
 * Copyright 2026 wayner9. Licensed under the Apache License, Version 2.0.
 *
 * Companion to pro_events.groovy: every Live PVR Data sport EXCEPT the NHL, NBA, NFL and MLB
 * (college sports, WNBA, motorsport, ...), in columns with league and team logos.
 * Team logos come from ESPN's public team lists, fetched by the server and cached for a day.
 * Spoiler-free: shows status and clock, never scores. Rendered by other_sports.gsp.
 * Written for the Groovy 2.0.5 runtime bundled with SageTV.
 */
import groovy.json.JsonSlurper
import org.apache.commons.lang.StringEscapeUtils
import java.text.SimpleDateFormat

def esc = { s -> StringEscapeUtils.escapeHtml(s == null ? '' : s.toString()) }
TimeZone ET = TimeZone.getTimeZone('America/New_York')
String tzId = sagex.api.Configuration.GetServerProperty('proevents/timezone', 'America/New_York') ?: 'America/New_York'
TimeZone tz = TimeZone.getTimeZone(tzId.trim())
if (tz.getID() == 'GMT' && !tzId.trim().equalsIgnoreCase('GMT')) tz = ET

String ICON = 'https://a.espncdn.com/redesign/assets/img/icons/'
String LG = 'https://a.espncdn.com/i/teamlogos/leagues/500/'
// Sports shown on pro_events.groovy, left out here
def PRO = ['NHL HOCKEY', 'NBA BASKETBALL', 'NFL FOOTBALL', 'MLB BASEBALL']
// Known sections, in display order. teams = which ESPN team list to match names against.
def SPORTS = [
    [section: 'COLLEGE FOOTBALL', name: 'College Football', short: 'NCAAF', id: 'cfb', logo: ICON + 'NCAASports_Football.png', teams: 'ncaa'],
    [section: 'COLLEGE BASKETBALL', name: "Men's College Basketball", short: 'NCAAM', id: 'mcb', logo: ICON + 'NCAASports_MensBasketball.png', teams: 'ncaa'],
    [section: "WOMEN'S COLLEGE BASKETBALL", name: "Women's College Basketball", short: 'NCAAW', id: 'wcb', logo: ICON + 'NCAASports_WomensBasketball.png', teams: 'ncaa'],
    [section: 'WNBA BASKETBALL', name: 'WNBA', short: 'WNBA', id: 'wnba', logo: LG + 'wnba.png', teams: 'wnba'],
    [section: 'COLLEGE BASEBALL', name: 'College Baseball', short: 'NCAA', id: 'cbb', logo: null, teams: 'ncaa'],
    [section: 'COLLEGE SOFTBALL', name: 'College Softball', short: 'NCAA', id: 'csb', logo: null, teams: 'ncaa'],
    [section: 'FORMULA ONE RACING', name: 'Formula 1', short: 'F1', id: 'f1', logo: LG + 'f1.png', teams: null],
    [section: 'NASCAR RACING', name: 'NASCAR', short: 'NASCAR', id: 'nascar', logo: ICON + 'ESPN-icon-NASCAR.png', teams: null],
    [section: 'CFL FOOTBALL', name: 'CFL', short: 'CFL', id: 'cfl', logo: null, teams: 'cfl']
]
def titleCase = { String s -> s.toLowerCase().split(' ').collect { it ? it[0].toUpperCase() + it.substring(1) : it }.join(' ') }

// ---- ESPN team lists -> normalized name -> logo URL, cached in the servlet context for 24 hours ----
def norm = { String s -> (s ?: '').toLowerCase().replaceAll(/[^a-z0-9&]/, '') }
def LISTS = [ncaa: ['basketball/mens-college-basketball', 'basketball/womens-college-basketball', 'football/college-football', 'baseball/college-baseball'],
             wnba: ['basketball/wnba'], cfl: ['football/cfl']]
def sctx = request.getServletContext()
def cache = sctx.getAttribute('proevents.teamlogos')
long now = System.currentTimeMillis()
def loadLists = {
    def result = [:]
    LISTS.each { key, sports ->
        def m = [:]
        sports.each { sp ->
            try {
                def c = new URL("https://site.api.espn.com/apis/site/v2/sports/${sp}/teams?limit=1000").openConnection()
                c.setRequestProperty('User-Agent', 'Mozilla/5.0 (SageTV Pro Sports Events)'); c.setConnectTimeout(8000); c.setReadTimeout(20000)
                def j = new JsonSlurper().parseText(c.inputStream.getText('UTF-8'))
                j.sports[0].leagues[0].teams.each { w ->
                    def t = w.team
                    String url = (t.logos && t.logos[0]?.href) ? t.logos[0].href : (key == 'ncaa' ? "https://a.espncdn.com/i/teamlogos/ncaa/500/${t.id}.png" : null)
                    if (url) [t.shortDisplayName, t.location, t.displayName, t.abbreviation, t.nickname, t.name].findAll { it }.each { n ->
                        String k = norm(n); if (k && !m.containsKey(k)) m[k] = url
                    }
                }
            } catch (Exception e) { System.err.println('other_sports: ESPN team list ' + sp + ' failed: ' + e) }
        }
        result[key] = m
    }
    result
}
if (cache == null) {                                   // first use: wait for it (a few seconds, once a day)
    cache = [time: now, lists: loadLists()]
    sctx.setAttribute('proevents.teamlogos', cache)
} else if (now - cache.time > 86400000L && !sctx.getAttribute('proevents.teamlogosRunning')) {
    sctx.setAttribute('proevents.teamlogosRunning', Boolean.TRUE)
    Thread.start { try { sctx.setAttribute('proevents.teamlogos', [time: System.currentTimeMillis(), lists: loadLists()]) } finally { sctx.removeAttribute('proevents.teamlogosRunning') } }
}
def logos = cache.lists

// ---- which day ----
def isoFmt = new SimpleDateFormat('yyyy-MM-dd'), feedFmt = new SimpleDateFormat('yyyyMMdd'), longFmt = new SimpleDateFormat('EEEE, MMMM d, yyyy')
[isoFmt, feedFmt, longFmt].each { it.setTimeZone(tz); it.setLenient(false) }
Date today = isoFmt.parse(isoFmt.format(new Date()))
Date day = today
try { if (params.date) day = isoFmt.parse(params.date.toString()) } catch (Exception e) { }
def shift = { Date d, int n -> Calendar c = Calendar.getInstance(tz); c.setTime(d); c.add(Calendar.DAY_OF_MONTH, n); c.getTime() }
String dayIso = isoFmt.format(day)

// ---- fetch the Live PVR Data events page (same server, no login on /livepvrdata) ----
String raw = null, fetchError = null
try {
    def conn = new URL('http://127.0.0.1:' + request.localPort + '/livepvrdata/events.groovy?date=' + feedFmt.format(day)).openConnection()
    conn.setConnectTimeout(5000); conn.setReadTimeout(45000)
    if (conn.responseCode == 200) raw = conn.inputStream.getText('UTF-8')
    else fetchError = 'Live PVR Data returned HTTP ' + conn.responseCode
} catch (SocketTimeoutException e) { fetchError = 'Live PVR Data timed out' }
  catch (Exception e) { fetchError = 'Could not reach Live PVR Data (' + e.class.simpleName + ')' }

// ---- parse: a heading is the line above a line of =====; event lines are "<event> <tab> <status>" ----
def sections = [:]           // heading -> list of lines, in feed order
if (raw) {
    def lines = raw.readLines()
    String cur = null
    lines.eachWithIndex { String line, int i ->
        String t = line.trim()
        if (!t || t ==~ /=+/) return
        if (i + 1 < lines.size() && lines[i + 1].trim() ==~ /=+/) { cur = t; sections[cur] = []; return }
        if (cur && !t.startsWith('No games')) sections[cur] << line
    }
}

def timeFmt = new SimpleDateFormat('h:mm a'); timeFmt.setTimeZone(tz)
def dayFmt = new SimpleDateFormat('EEE '); dayFmt.setTimeZone(tz)
def schedFmt = new SimpleDateFormat('yyyy MMM d HH:mm', Locale.US); schedFmt.setTimeZone(ET)
int year = Calendar.getInstance(tz).with { setTime(day); get(Calendar.YEAR) }
def initials = { String n -> n.replaceAll(/[()&.']/, ' ').tokenize(' ').findAll { it }.collect { it[0] }.join('').take(3).toUpperCase() }
def team = { String key, String nick ->
    String n = nick.trim()
    def m = key ? logos[key] : null
    String url = m ? (m[norm(n)] ?: m[norm(n.replaceAll(/\s*\(.*\)\s*/, ''))]) : null
    [name: esc(n), logo: url ? esc(url) : null, initials: esc(initials(n))]
}

def parseGame = { Map S, String line ->
    def parts = line.trim().split(/\t/, 2)
    String what = parts[0].trim(), status = parts.size() > 1 ? parts[1].trim() : ''
    def g = [:]
    if (what =~ / vs\. /) {
        def tm = what.split(/ vs\. /, 2)
        g.away = team(S.teams, tm[0]); g.home = team(S.teams, tm[1])
        g.search = (tm[0] + ' ' + tm[1]).toLowerCase()
    } else {
        g.event = esc(what); g.search = what.toLowerCase()      // races and other single events
    }
    def sm = (status =~ /^([A-Z][a-z]{2}) (\d{1,2}) (\d{1,2}):(\d{2}) ET$/)
    if (sm) {
        Date start = null
        try {
            String rest = "${sm[0][1]} ${sm[0][2]} ${sm[0][3]}:${sm[0][4]}"
            start = schedFmt.parse("${year} " + rest)
            long diff = start.time - day.time
            if (diff > 180L * 86400000L) start = schedFmt.parse("${year - 1} " + rest)
            else if (diff < -180L * 86400000L) start = schedFmt.parse("${year + 1} " + rest)
        } catch (Exception e) { }
        g.state = 'sched'
        g.label = start ? ((isoFmt.format(start) != dayIso ? dayFmt.format(start) : '') + timeFmt.format(start)) : status
        g.sortKey = '1' + (start ? String.format('%015d', start.time) : status)
    } else if (status =~ /(?i)final/) { g.state = 'final'; g.label = status; g.sortKey = '2' }
    else if (status =~ /(?i)cancel|postpon|suspend|delay|forfeit/) { g.state = 'off'; g.label = status; g.sortKey = '3' }
    else { g.state = 'live'; g.label = status ?: 'In progress'; g.sortKey = '0' }
    g.label = esc(g.label)
    g
}

// Known sports first in our order, then any other non-pro section the feed adds later
def order = SPORTS.collect { it.section } + sections.keySet().findAll { k -> !PRO.contains(k) && !SPORTS.any { it.section == k } }
def all = order.collect { String sec ->
    def S = SPORTS.find { it.section == sec } ?: [section: sec, name: titleCase(sec), short: initials(sec), id: 'other', logo: null, teams: 'ncaa']
    def games = (sections[sec] ?: []).collect { parseGame(S, it) }.sort { a, b -> a.sortKey <=> b.sortKey }
    [id: S.id, name: esc(S.name), short: esc(S.short), logo: S.logo, games: games, live: games.count { it.state == 'live' }, inFeed: sections.containsKey(sec)]
}.findAll { it.inFeed || it.games }
def active = all.findAll { it.games }
def empty = all.findAll { !it.games }

request.setAttribute('active', active)
request.setAttribute('empty', empty)
request.setAttribute('dayLabel', longFmt.format(day))
request.setAttribute('dayIso', dayIso)
request.setAttribute('isToday', dayIso == isoFmt.format(today))
request.setAttribute('prev', isoFmt.format(shift(day, -1)))
request.setAttribute('next', isoFmt.format(shift(day, 1)))
request.setAttribute('feedDate', feedFmt.format(day))
request.setAttribute('fetchError', esc(fetchError))
request.setAttribute('anyLive', active.any { it.live > 0 })
request.setAttribute('totalGames', active.sum { it.games.size() } ?: 0)
request.setAttribute('totalLive', active.sum { it.live } ?: 0)
request.setAttribute('asOf', timeFmt.format(new Date()))
request.setAttribute('tzLabel', tz.getID() == ET.getID() ? 'ET' : tz.getDisplayName(tz.inDaylightTime(day), TimeZone.SHORT, Locale.US))
request.getRequestDispatcher('other_sports.gsp').forward(request, response)
