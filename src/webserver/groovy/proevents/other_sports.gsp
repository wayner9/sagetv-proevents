<%
def active = request.getAttribute('active')
def empty = request.getAttribute('empty')
def dayLabel = request.getAttribute('dayLabel')
def dayIso = request.getAttribute('dayIso')
def isToday = request.getAttribute('isToday')
def prev = request.getAttribute('prev')
def next = request.getAttribute('next')
def feedDate = request.getAttribute('feedDate')
def fetchError = request.getAttribute('fetchError')
def anyLive = request.getAttribute('anyLive')
def totalGames = request.getAttribute('totalGames')
def totalLive = request.getAttribute('totalLive')
def asOf = request.getAttribute('asOf')
def tzLabel = request.getAttribute('tzLabel')
%><!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Other Sports - ${dayLabel}</title>
<link rel="icon" href="/sage/favicon.ico">
<style>
:root{--bg:#f4f5f7;--card:#fff;--ink:#1d2330;--muted:#6b7385;--line:#e3e6ec;--accent:#2563eb;--live:#dc2626;--livebg:#fee2e2;--off:#9aa1af;--offbg:#eef0f3;--warn:#b45309;--warnbg:#fef3c7}
@media (prefers-color-scheme:dark){:root{--bg:#11141a;--card:#1a1f28;--ink:#e6e9ef;--muted:#949cad;--line:#2a313d;--accent:#60a5fa;--live:#f87171;--livebg:#3b1717;--off:#7c8494;--offbg:#232933;--warn:#fbbf24;--warnbg:#3a2c0c}}
*{box-sizing:border-box}
body{margin:0;background:var(--bg);color:var(--ink);font:14px/1.45 system-ui,-apple-system,"Segoe UI",Roboto,sans-serif}
a{color:var(--accent);text-decoration:none}
a:hover{text-decoration:underline}
.top{display:flex;align-items:center;gap:16px;padding:10px 24px;background:#050505;color:#f2f4f7;border-bottom:1px solid #1e2430}
.top .brand{display:flex;line-height:0}
.top h1{font-size:18px;margin:0;font-weight:650;padding-left:16px;border-left:1px solid #2c3340}
.top nav{margin-left:auto;display:flex;gap:16px;font-size:13px}
.top nav a{color:#9fd36b}
@media (max-width:600px){.top{flex-wrap:wrap;padding:10px 16px}.top h1{font-size:16px;padding-left:12px}.top nav{width:100%;margin-left:0}}
main{max-width:1600px;margin:0 auto;padding:18px 24px 40px}
.daybar{display:flex;align-items:center;gap:10px;flex-wrap:wrap;margin-bottom:16px}
.daybar h2{margin:0 8px 0 0;font-size:20px;font-weight:650}
.nav{display:inline-grid;place-items:center;height:32px;min-width:32px;padding:0 10px;border:1px solid var(--line);border-radius:8px;background:var(--card);color:var(--ink);font-size:13px}
.nav:hover{border-color:var(--accent);text-decoration:none}
.nav.big{font-size:18px;padding:0}
.daybar input{height:32px;border:1px solid var(--line);background:var(--card);color:var(--ink);border-radius:8px;padding:0 8px;font:inherit}
.tools{margin-left:auto;display:flex;align-items:center;gap:14px;color:var(--muted);font-size:13px}
.tools label{display:flex;align-items:center;gap:6px}
.err{background:var(--livebg);color:var(--live);border-radius:10px;padding:10px 14px;margin-bottom:14px}
.cols{display:grid;gap:16px;grid-template-columns:repeat(4,minmax(0,1fr));align-items:start}
@media (max-width:1280px){.cols{grid-template-columns:repeat(2,minmax(0,1fr))}}
@media (max-width:680px){.cols{grid-template-columns:1fr}}
.league{background:var(--card);border:1px solid var(--line);border-radius:14px;overflow:hidden}
.lh{display:flex;align-items:center;gap:12px;padding:12px 16px;color:#fff;background:#333}
.lh.cfb{background:linear-gradient(135deg,#0b3d1a 0%,#1f6b35 100%);border-bottom:3px solid #c5a258}
.lh.mcb{background:linear-gradient(135deg,#00205b 0%,#0b4aa2 100%);border-bottom:3px solid #f58025}
.lh.wcb{background:linear-gradient(135deg,#3b1f6b 0%,#6a3fb0 100%);border-bottom:3px solid #f58025}
.lh.wnba{background:linear-gradient(135deg,#c2410c 0%,#ff671f 100%);border-bottom:3px solid #1d1d1d}
.lh.cbb{background:linear-gradient(135deg,#7f1d1d 0%,#b91c1c 100%);border-bottom:3px solid #f5f5f5}
.lh.csb{background:linear-gradient(135deg,#a16207 0%,#d39a10 100%);border-bottom:3px solid #1d1d1d}
.lh.f1{background:linear-gradient(135deg,#15151e 0%,#38383f 100%);border-bottom:3px solid #e10600}
.lh.nascar{background:linear-gradient(135deg,#000 0%,#2a2a2a 100%);border-bottom:3px solid #ffd659}
.lh.cfl{background:linear-gradient(135deg,#7f0000 0%,#c8102e 100%);border-bottom:3px solid #fff}
.lh.other{background:linear-gradient(135deg,#1f2937 0%,#475569 100%);border-bottom:3px solid #94a3b8}
.lh .badge .ab{font-weight:800;font-size:13px;color:#1d2330;letter-spacing:.02em}
.lh .ln{font-size:18px}
.lh .ln small{display:block;font-size:11px;font-weight:600;opacity:.75;letter-spacing:.06em}
.filters{display:flex;align-items:center;gap:10px;flex-wrap:wrap;margin:-4px 0 14px}
.filters input[type=search]{height:32px;border:1px solid var(--line);background:var(--card);color:var(--ink);border-radius:8px;padding:0 10px;font:inherit;min-width:240px}
.filters label{display:flex;align-items:center;gap:6px;color:var(--muted);font-size:13px}
.filters .sum{color:var(--muted);font-size:13px;margin-left:auto}
.quiet{background:var(--card);border:1px solid var(--line);border-radius:10px;padding:10px 14px;margin-bottom:14px;font-size:13px;color:var(--muted)}
.quiet b{color:var(--ink);font-weight:600}
.ev{font-weight:600}
.lh.nhl{background:#000}
.lh.nba{background:linear-gradient(135deg,#17408b 0%,#2f5cb4 100%)}
.lh.nfl{background:linear-gradient(135deg,#013369 0%,#0b4a8f 100%)}
.lh.mlb{background:linear-gradient(135deg,#041e42 0%,#0d3a7a 100%);border-bottom:3px solid #bf0d3e}
.lh.nhl{border-bottom:3px solid #a2aaad}
.lh.nba{border-bottom:3px solid #c9082a}
.lh.nfl{border-bottom:3px solid #d50a0a}
.lh .badge{width:52px;height:52px;flex:none;border-radius:50%;background:#fff;display:grid;place-items:center;box-shadow:0 1px 4px rgba(0,0,0,.35)}
.lh img{width:40px;height:40px;object-fit:contain}
.lh .ln{font-size:22px;font-weight:800;letter-spacing:.04em}
.lh .lc{margin-left:auto;font-size:12px;color:rgba(255,255,255,.8);text-align:right}
.lh .lc b{display:inline-block;margin-top:3px;background:#fff;color:#dc2626;border-radius:999px;padding:0 8px;font-size:11px}
.game{display:flex;align-items:center;gap:10px;padding:10px 16px;border-bottom:1px solid var(--line)}
.game:last-child{border-bottom:0}
.game.live{background:linear-gradient(90deg,var(--livebg),transparent 60%)}
.teams{flex:1;min-width:0;display:grid;gap:6px}
.tm{display:flex;align-items:center;gap:10px;min-width:0}
.tm img,.tm .mono{width:30px;height:30px;flex:none;object-fit:contain}
.tm .mono{display:grid;place-items:center;border-radius:50%;background:var(--offbg);color:var(--muted);font-size:10px;font-weight:700}
.tm .nm{font-weight:600;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.tm .at{font-size:11px;color:var(--muted);font-weight:400;margin-right:2px}
.st{flex:none;text-align:right;font-size:13px;min-width:86px}
.st .time{font-weight:650;font-size:15px}
.st .tz{display:block;font-size:11px;color:var(--muted)}
.pill{display:inline-flex;align-items:center;gap:5px;border-radius:999px;padding:2px 9px;font-size:12px;font-weight:700;white-space:nowrap}
.pill.live{background:var(--livebg);color:var(--live)}
.pill.live:before{content:"";width:7px;height:7px;border-radius:50%;background:currentColor;animation:blink 1.4s infinite}
.pill.final{background:var(--offbg);color:var(--muted)}
.pill.off{background:var(--warnbg);color:var(--warn)}
.clock{display:block;margin-top:3px;font-size:12px;color:var(--live);font-weight:600}
@keyframes blink{50%{opacity:.25}}
.none{padding:22px 16px;color:var(--muted);font-style:italic;text-align:center}
.foot{margin-top:16px;font-size:12px;color:var(--muted)}
</style>
</head>
<body>
<header class="top">
  <a class="brand" href="/sage/Home" title="SageTV home"><img src="/sage/sagelogo.gif" alt="SageTV" width="85" height="30"></a>
  <h1>Other Sports</h1>
  <nav><a href="pro_events.groovy?date=${dayIso}">Pro sports</a><a href="/livepvrdata/events.groovy?date=${feedDate}">All sports (text)</a><a href="/sage/Home">SageTV home</a></nav>
</header>
<main>
<div class="daybar">
  <h2>${dayLabel}</h2>
  <a class="nav big" href="other_sports.groovy?date=${prev}" title="Previous day">&lsaquo;</a>
  <input type="date" id="day" value="${dayIso}">
  <a class="nav big" href="other_sports.groovy?date=${next}" title="Next day">&rsaquo;</a>
  <% if (!isToday) { %><a class="nav" href="other_sports.groovy">Today</a><% } %>
  <div class="tools">
    <label><input type="checkbox" id="auto"${anyLive ? ' data-live="1"' : ''}> Refresh every 60s</label>
    <span>Updated ${asOf}</span>
  </div>
</div>
<% if (fetchError) { %><div class="err">${fetchError}. Try again in a minute.</div><% } %>
<% if (active) { %>
<div class="filters">
  <input type="search" id="q" placeholder="Find a team or event">
  <label><input type="checkbox" id="liveonly"> Live only</label>
  <span class="sum">${totalGames} game${totalGames == 1 ? '' : 's'}<% if (totalLive) { %>, ${totalLive} live<% } %></span>
</div>
<% } %>
<% if (empty) { %><div class="quiet">No games: <b>${empty.collect { it.name }.join('</b>, <b>')}</b></div><% } %>

<div class="cols">
<% active.each { L -> %>
<section class="league" data-league="${L.id}">
  <div class="lh ${L.id}">
    <span class="badge"><% if (L.logo) { %><img src="${L.logo}" alt="${L.short}" onerror="this.outerHTML='<span class=&quot;ab&quot;>${L.short}</span>'"><% } else { %><span class="ab">${L.short}</span><% } %></span>
    <span class="ln">${L.name}</span>
    <span class="lc"><span class="cnt">${L.games.size()} game${L.games.size() == 1 ? '' : 's'}</span><% if (L.live) { %><br><b>${L.live} live</b><% } %></span>
  </div>
  <% L.games.each { g -> %>
  <div class="game ${g.state}" data-s="${g.search}">
    <div class="teams">
    <% if (g.event) { %>
      <div class="tm"><span class="nm ev">${g.event}</span></div>
    <% } else { %>
      <div class="tm"><% if (g.away.logo) { %><img src="${g.away.logo}" alt="" loading="lazy"><% } else { %><span class="mono">${g.away.initials}</span><% } %><span class="nm">${g.away.name}</span></div>
      <div class="tm"><% if (g.home.logo) { %><img src="${g.home.logo}" alt="" loading="lazy"><% } else { %><span class="mono">${g.home.initials}</span><% } %><span class="nm"><span class="at">@</span>${g.home.name}</span></div>
    <% } %>
    </div>
    <div class="st">
      <% if (g.state == 'sched') { %><span class="time">${g.label}</span><span class="tz">${tzLabel}</span>
      <% } else if (g.state == 'live') { %><span class="pill live">LIVE</span><span class="clock">${g.label}</span>
      <% } else if (g.state == 'final') { %><span class="pill final">${g.label}</span>
      <% } else { %><span class="pill off">${g.label}</span><% } %>
    </div>
  </div>
  <% } %>
  <div class="none" style="display:none">No matches</div>
</section>
<% } %>
</div>
<% if (!active && !fetchError) { %><div class="none">No other sports on this day.</div><% } %>
<div class="foot">Game data from Live PVR Data (the same source SageTV uses to extend live recordings). No scores are shown. Times in ${tzLabel}. Logos from ESPN; teams outside ESPN's lists show their initials.</div>
</main>
<script>
(function(){
  var day = document.getElementById('day');
  day.onchange = function(){ if (day.value) location.href = 'other_sports.groovy?date=' + day.value; };
  var auto = document.getElementById('auto'), timer = null;
  function setAuto(on){ clearInterval(timer); if (on) timer = setInterval(function(){ location.reload(); }, 60000); }
  auto.onchange = function(){ setAuto(auto.checked); try { localStorage.setItem('osauto', auto.checked ? '1' : '0'); } catch (e) {} };
  var pref = null; try { pref = localStorage.getItem('osauto'); } catch (e) {}
  if (pref === '1' || (pref === null && auto.getAttribute('data-live'))) { auto.checked = true; setAuto(true); }

  var q = document.getElementById('q'), lo = document.getElementById('liveonly');
  if (!q) return;
  function apply(){
    var s = q.value.toLowerCase().trim(), live = lo.checked;
    var leagues = document.querySelectorAll('section.league');
    for (var i = 0; i < leagues.length; i++) {
      var games = leagues[i].querySelectorAll('.game'), shown = 0;
      for (var j = 0; j < games.length; j++) {
        var g = games[j];
        var ok = (!s || g.getAttribute('data-s').indexOf(s) !== -1) && (!live || g.className.indexOf(' live') !== -1);
        g.style.display = ok ? '' : 'none';
        if (ok) shown++;
      }
      leagues[i].querySelector('.none').style.display = shown ? 'none' : '';
      leagues[i].style.display = (shown || (!s && !live)) ? '' : 'none';
    }
    try { sessionStorage.setItem('osq', q.value); sessionStorage.setItem('oslive', live ? '1' : '0'); } catch (e) {}
  }
  q.oninput = apply; lo.onchange = apply;
  try { q.value = sessionStorage.getItem('osq') || ''; lo.checked = sessionStorage.getItem('oslive') === '1'; } catch (e) {}
  apply();
})();
</script>
</body>
</html>
