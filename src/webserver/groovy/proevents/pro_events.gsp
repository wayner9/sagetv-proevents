<%
def leagues = request.getAttribute('leagues')
def dayLabel = request.getAttribute('dayLabel')
def dayIso = request.getAttribute('dayIso')
def isToday = request.getAttribute('isToday')
def prev = request.getAttribute('prev')
def next = request.getAttribute('next')
def feedDate = request.getAttribute('feedDate')
def fetchError = request.getAttribute('fetchError')
def anyLive = request.getAttribute('anyLive')
def asOf = request.getAttribute('asOf')
def tzLabel = request.getAttribute('tzLabel')
%><!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Pro Sports Events - ${dayLabel}</title>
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
.lh.nhl{background:linear-gradient(135deg,#000 0%,#2b2f36 100%)}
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
  <h1>Pro Sports Events</h1>
  <nav><a href="other_sports.groovy?date=${dayIso}">Other sports</a><a href="/livepvrdata/events.groovy?date=${feedDate}">All sports (text)</a><a href="/sage/Home">SageTV home</a></nav>
</header>
<main>
<div class="daybar">
  <h2>${dayLabel}</h2>
  <a class="nav big" href="pro_events.groovy?date=${prev}" title="Previous day">&lsaquo;</a>
  <input type="date" id="day" value="${dayIso}">
  <a class="nav big" href="pro_events.groovy?date=${next}" title="Next day">&rsaquo;</a>
  <% if (!isToday) { %><a class="nav" href="pro_events.groovy">Today</a><% } %>
  <div class="tools">
    <label><input type="checkbox" id="auto"${anyLive ? ' data-live="1"' : ''}> Refresh every 60s</label>
    <span>Updated ${asOf}</span>
  </div>
</div>
<% if (fetchError) { %><div class="err">${fetchError}. Try again in a minute.</div><% } %>

<div class="cols">
<% leagues.each { L -> %>
<section class="league">
  <div class="lh ${L.id}">
    <span class="badge"><img src="${L.logo}" alt="${L.name}"></span>
    <span class="ln">${L.name}</span>
    <span class="lc">${L.games.size()} game${L.games.size() == 1 ? '' : 's'}<% if (L.live) { %><br><b>${L.live} live</b><% } %></span>
  </div>
  <% if (!L.games) { %><div class="none">${fetchError ? 'Not available' : 'No games'}</div><% } %>
  <% L.games.each { g -> %>
  <div class="game ${g.state}">
    <div class="teams">
      <div class="tm"><% if (g.away.logo) { %><img src="${g.away.logo}" alt="" loading="lazy"><% } else { %><span class="mono">${g.away.initials}</span><% } %><span class="nm">${g.away.name}</span></div>
      <div class="tm"><% if (g.home.logo) { %><img src="${g.home.logo}" alt="" loading="lazy"><% } else { %><span class="mono">${g.home.initials}</span><% } %><span class="nm"><span class="at">@</span>${g.home.name}</span></div>
    </div>
    <div class="st">
      <% if (g.state == 'sched') { %><span class="time">${g.label}</span><span class="tz">${tzLabel}</span>
      <% } else if (g.state == 'live') { %><span class="pill live">LIVE</span><span class="clock">${g.label}</span>
      <% } else if (g.state == 'final') { %><span class="pill final">${g.label}</span>
      <% } else { %><span class="pill off">${g.label}</span><% } %>
    </div>
  </div>
  <% } %>
</section>
<% } %>
</div>
<div class="foot">Game data from Live PVR Data (the same source SageTV uses to extend live recordings). No scores are shown. Times in ${tzLabel}. Logos from ESPN. Pro Sports Events 1.1.0.</div>
</main>
<script>
(function(){
  var day = document.getElementById('day');
  day.onchange = function(){ if (day.value) location.href = 'pro_events.groovy?date=' + day.value; };
  var auto = document.getElementById('auto'), timer = null;
  function setAuto(on){ clearInterval(timer); if (on) timer = setInterval(function(){ location.reload(); }, 60000); }
  auto.onchange = function(){ setAuto(auto.checked); try { localStorage.setItem('peauto', auto.checked ? '1' : '0'); } catch (e) {} };
  var pref = null; try { pref = localStorage.getItem('peauto'); } catch (e) {}
  // default: on when games are live, unless the user switched it off
  if (pref === '1' || (pref === null && auto.getAttribute('data-live'))) { auto.checked = true; setAuto(true); }
})();
</script>
</body>
</html>
