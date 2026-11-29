<!doctype html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Practice run feedback</title>
<style>
:root{--bg:#fbfaf7;--fg:#1c1b19;--mut:#6b6862;--line:#e3dfd6;--card:#fff;--acc:#2f5fd0;--good:#1f7a45;--bad:#b3261e;--warn:#9a6400;--chip:#f0ede5}
@media(prefers-color-scheme:dark){:root{--bg:#141413;--fg:#efece5;--mut:#a09c93;--line:#33312d;--card:#1d1c1a;--acc:#86a8ff;--good:#5ecb8a;--bad:#ff8a80;--warn:#e6b450;--chip:#2a2926}}
*{box-sizing:border-box}body{margin:0;background:var(--bg);color:var(--fg);font:15px/1.55 -apple-system,BlinkMacSystemFont,"Segoe UI",Inter,sans-serif}
.wrap{max-width:980px;margin:0 auto;padding:28px 20px 80px}
h1{font-size:24px;margin:0 0 2px;letter-spacing:-.01em}h2{font-size:17px;margin:28px 0 10px}h3{font-size:15px;margin:0 0 6px}
.mut{color:var(--mut)}.small{font-size:13px}
.top{display:flex;gap:24px;align-items:center;flex-wrap:wrap;margin:18px 0 8px}
.ring{--p:0;width:132px;height:132px;border-radius:50%;background:conic-gradient(var(--c) calc(var(--p)*1%),var(--line) 0);display:grid;place-items:center;flex:none}
.ring>div{width:104px;height:104px;border-radius:50%;background:var(--bg);display:grid;place-items:center;text-align:center}
.ring b{font-size:34px;line-height:1}.ring span{font-size:12px;color:var(--mut);display:block}
.tabs{display:flex;gap:4px;border-bottom:1px solid var(--line);margin:22px 0 18px;overflow-x:auto;position:sticky;top:0;background:var(--bg);z-index:3}
.tabs button{all:unset;cursor:pointer;padding:10px 14px;font-weight:600;color:var(--mut);border-bottom:2px solid transparent;white-space:nowrap}
.tabs button[aria-selected=true]{color:var(--fg);border-color:var(--acc)}
.tabs button:focus-visible{outline:2px solid var(--acc);outline-offset:-2px}
.card{background:var(--card);border:1px solid var(--line);border-radius:10px;padding:16px;margin:0 0 12px}
.dim{display:grid;grid-template-columns:210px 1fr 54px;gap:12px;align-items:center;cursor:pointer}
.bar{height:10px;border-radius:99px;background:var(--line);overflow:hidden}.bar i{display:block;height:100%;border-radius:99px;background:var(--c)}
.dimbody{margin:10px 0 0;padding:10px 0 0;border-top:1px dashed var(--line);display:none}.card.open .dimbody{display:block}
.chip{display:inline-block;padding:2px 9px;border-radius:99px;background:var(--chip);font-size:12px;font-weight:600;margin:0 6px 4px 0;white-space:nowrap}
.good{color:var(--good)}.bad{color:var(--bad)}.warn{color:var(--warn)}
ul{margin:6px 0;padding-left:20px}li{margin:3px 0}
.t{font:600 12px ui-monospace,Menlo,monospace;color:var(--mut);margin-right:8px}
.two{display:grid;grid-template-columns:1fr 1fr;gap:12px}@media(max-width:720px){.two{grid-template-columns:1fr}.dim{grid-template-columns:1fr 54px}.dim .bar{grid-column:1/-1;order:3}}
pre{white-space:pre-wrap;word-break:break-word;background:var(--chip);padding:10px;border-radius:8px;font:13px/1.5 ui-monospace,Menlo,monospace;margin:6px 0}
table{border-collapse:collapse;width:100%}td,th{text-align:left;padding:6px 10px;border-bottom:1px solid var(--line);vertical-align:top;font-size:14px}th{color:var(--mut);font-weight:600}
.filters button{all:unset;cursor:pointer;padding:3px 10px;border-radius:99px;border:1px solid var(--line);font-size:13px;margin-right:6px}.filters button.on{background:var(--fg);color:var(--bg)}
details summary{cursor:pointer;font-weight:600}.spark{display:flex;align-items:flex-end;gap:6px;height:90px;margin-top:8px}.spark div{flex:1;max-width:44px;background:var(--acc);border-radius:4px 4px 0 0;position:relative;min-height:2px}
.spark div span{position:absolute;top:-18px;left:0;right:0;text-align:center;font-size:11px;color:var(--mut)}
footer{margin-top:36px;color:var(--mut);font-size:12.5px}
</style></head><body><div class="wrap" id="app"></div>
<script>
const D=__DATA__;
const S=D.score,esc=s=>String(s??"").replace(/[&<>"]/g,c=>({"&":"&amp;","<":"&lt;",">":"&gt;",'"':"&quot;"}[c]));
const col=v=>v==null?"var(--line)":v>=3?"var(--good)":v>=2?"var(--warn)":"var(--bad)";
const ocol=v=>v>=65?"var(--good)":v>=50?"var(--warn)":"var(--bad)";
const li=a=>(a&&a.length)?"<ul>"+a.map(x=>"<li>"+esc(x)+"</li>").join("")+"</ul>":'<p class="mut">None.</p>';
const dec=d=>({merge:"Merge",request_changes:"Request changes",close:"Close"}[d]||"No decision");
const tabs=["Overview","Pull requests","Moments","Prompts","Checks","Trend","Answer key"];
let tab=0,filt="all";
function overview(){
  const dims=S.dimensions.map((d,i)=>`<div class="card" onclick="this.classList.toggle('open')"><div class="dim" style="--c:${col(d.score)}">
    <b>${esc(d.name)} <span class="mut small">${d.weight}%</span></b><div class="bar"><i style="width:${d.score==null?0:d.score/4*100}%"></i></div>
    <b style="text-align:right;color:${col(d.score)}">${d.score==null?"n/a":d.score+"/4"}</b></div>
    <div class="dimbody"><p>${esc(d.why)}</p>${(d.evidence||[]).map(e=>`<div><span class="t">${esc(e.t)}</span>${esc(e.note)}</div>`).join("")}
    ${d.next_time?`<p><b>Next time:</b> ${esc(d.next_time)}</p>`:""}</div></div>`).join("");
  return `<div class="two"><div class="card"><h3>Change first</h3>${li(S.top_changes)}</div><div class="card"><h3>Keep doing</h3>${li(S.keep_doing)}</div></div>
  <h2>Dimensions <span class="mut small">click a row for the evidence</span></h2>${dims}
  <div class="two"><div class="card"><h3>Drills</h3>${li(S.drills)}</div><div class="card"><h3>Not assessed</h3>${li(S.not_assessed)}</div></div>`}
function prs(){
  const m={ideal:"good",acceptable:"good",miss:"bad",none:"bad"},f={yes:"good",partly:"warn",no:"bad"};
  return S.prs.map(p=>`<div class="card"><h3>#${esc(p.number)} ${esc(p.title)}</h3>
   <span class="chip">Ideal: ${dec(p.ideal_decision)}</span><span class="chip ${m[p.decision_match]||""}">Yours: ${dec(p.your_decision)} (${esc(p.decision_match)})</span>
   <span class="chip ${f[p.understood_problem]||""}">Understood the problem: ${esc(p.understood_problem)}</span>
   ${(p.issues||[]).length?`<table style="margin-top:8px"><tr><th>Issue</th><th>Severity</th><th>Found</th><th>How</th></tr>${p.issues.map(i=>`<tr><td>${esc(i.summary)}</td><td>${esc(i.severity)}</td><td class="${f[i.found]||""}"><b>${esc(i.found)}</b></td><td>${esc(i.how)}</td></tr>`).join("")}</table>`:'<p class="mut">Nothing wrong with this one.</p>'}
   ${(p.false_alarms||[]).length?`<p><b class="warn">False alarms:</b></p>${li(p.false_alarms)}`:""}
   <p><b>Your comments:</b> ${esc(p.comment_feedback)}</p><details><summary>What a strong review says</summary><p>${esc(p.strong_review_says)}</p></details></div>`).join("")
   +(S.fixup?`<div class="card"><h3>Fix-up</h3><span class="chip">You chose #${esc(S.fixup.chosen_pr??"none")}</span><span class="chip">Best choice #${esc(S.fixup.best_pr)}</span><p>${esc(S.fixup.choice)}</p><p>${esc(S.fixup.result)}</p></div>`:"")}
function moments(){
  const k={good:"good",missed:"bad",risk:"warn"},ms=(S.moments||[]).filter(m=>filt=="all"||m.kind==filt);
  return `<div class="filters" style="margin-bottom:12px">${["all","good","missed","risk"].map(x=>`<button class="${filt==x?"on":""}" onclick="filt='${x}';render()">${x}</button>`).join("")}</div>`
   +ms.map(m=>`<div class="card"><span class="t">${esc(m.t)}</span><span class="chip ${k[m.kind]||""}">${esc(m.kind)}</span><p style="margin:6px 0">${esc(m.what)}</p>${m.instead?`<p style="margin:0"><b>Instead:</b> ${esc(m.instead)}</p>`:""}</div>`).join("")}
function prompts(){
  return (S.prompt_rewrites||[]).map(p=>`<div class="card"><span class="t">${esc(p.t)}</span><div class="two" style="margin-top:6px"><div><b class="small mut">You wrote</b><pre>${esc(p.original)}</pre></div><div><b class="small mut">Stronger</b><pre>${esc(p.better)}</pre></div></div><p style="margin:6px 0 0">${esc(p.why)}</p></div>`).join("")||'<p class="mut">No rewrites.</p>'}
function checks(){
  const c=D.checks||{},st=D.stats||{},pf=x=>x==null?'<span class="mut">not run</span>':x.pass?'<b class="good">pass</b>':'<b class="bad">fail</b>';
  const rows=Object.entries(c.prs||{}).map(([n,i])=>`<tr><td>#${esc(n)}</td><td>${i.changed?"yes":i.uncommitted_work?"uncommitted only":"no"}</td><td>${pf(i.suite)}</td><td>${pf(i.acceptance)}</td><td>${esc((i.new_commits||[]).join("; "))} ${esc(i.diffstat||"")}</td></tr>`).join("");
  const v=st.voice||{},kv=[["Duration",st.duration+" of "+st.limit_minutes+":00"],["Over by",st.over_by],["Prompts",st.prompts],["Median prompt length",st.median_prompt_words+" words"],["First prompt at",st.first_prompt_at],["Slash commands",(st.slash_commands||[]).join(", ")||"none"],["Interrupted Claude",st.interrupts+" times"],["Subagents launched",st.subagents_launched],["Test runs",st.test_runs],["First test run at",st.first_test_run_at],["First review posted at",st.first_review_posted_at],["First commit at",st.first_commit_at],["Narration",v.recorded?v.words+" words, "+v.words_per_minute+"/min, longest silence "+v.longest_silence:"not recorded"]];
  return `<div class="card"><h3>Measured, not judged</h3><table><tr><th>PR</th><th>You changed it</th><th>Test suite</th><th>Hidden check for the fix</th><th>Commits</th></tr>${rows}</table>
   ${c.uncommitted_on?`<p class="warn">Uncommitted work was left on ${esc(c.uncommitted_on)}.</p>`:""}${c.main_moved?`<p class="mut">main moved during the run.</p>`:""}</div>
   <div class="card"><h3>Session numbers</h3><table>${kv.map(([k,x])=>`<tr><th style="width:220px">${k}</th><td>${esc(x??"n/a")}</td></tr>`).join("")}</table></div>`}
function trend(){
  const h=D.history||[];if(h.length<2)return '<p class="mut">Score two runs to see a trend.</p>';
  const ids=S.dimensions.map(d=>[d.id,d.name]);
  return `<div class="card"><h3>Overall</h3><div class="spark">${h.map(x=>`<div style="height:${Math.max(2,x.overall)}%" title="${esc(x.date.slice(0,10))} scenario ${esc(x.scenario)}"><span>${x.overall}</span></div>`).join("")}</div></div>
  <div class="card"><table><tr><th>Run</th><th>Lvl</th>${ids.map(i=>`<th>${esc(i[1].split(" ")[0])}</th>`).join("")}</tr>${h.map(x=>`<tr><td>${esc(x.date.slice(0,10))} #${esc(x.scenario)}</td><td>${esc(x.difficulty??"")}</td>${ids.map(i=>{const v=x.dims[i[0]];return `<td style="color:${col(v)}">${v??"n/a"}</td>`}).join("")}</tr>`).join("")}</table></div>`}
function key(){
  const K=D.key;return `<div class="card"><h3>What a good first ten minutes finds</h3>${li(K.orientation_facts)}</div>
  <div class="card"><h3>Best PR to finish: #${esc(K.best_fixup_pr)}</h3><p>${esc(K.fixup_rationale)}</p></div>`
  +K.prs.map(p=>`<div class="card"><h3>#${esc(p.number)} ${esc(p.title)}</h3><span class="chip">${esc(p.archetype)}</span><span class="chip">${dec(p.ideal_decision)}</span>
   <p><b>Claims:</b> ${esc(p.claimed_problem)}</p><p><b>Really does:</b> ${esc(p.actual_effect)}</p>
   ${(p.issues||[]).length?"<b>Issues</b><ul>"+p.issues.map(i=>`<li><b>${esc(i.severity)}</b>: ${esc(i.summary)} <span class="mut small">${esc(i.where||"")}</span><br><span class="small mut">Evidence: ${esc(i.evidence)}</span></li>`).join("")+"</ul>":""}
   ${(p.red_herrings||[]).length?"<b>Looks wrong but is fine</b>"+li(p.red_herrings):""}
   <p><b>A quick automated review would say:</b> ${esc(p.ai_first_pass_would_say)}</p><p><b>A strong review says:</b> ${esc(p.strong_review_says)}</p></div>`).join("")}
function render(){
  const body=[overview,prs,moments,prompts,checks,trend,key][tab]();
  document.getElementById("app").innerHTML=`<h1>${esc(D.meta.library)} <span class="mut" style="font-weight:400">practice run</span></h1>
  <div class="mut small">Scenario ${esc(D.meta.scenario)} · ${esc(D.meta.language)} · ${esc(D.meta.date.slice(0,16).replace("T"," "))} · ${esc(D.meta.summary)}</div>
  <div class="top"><div class="ring" style="--p:${S.overall};--c:${ocol(S.overall)}"><div><div><b>${S.overall}</b><span>${esc(S.band)}</span></div></div></div>
  <div style="flex:1;min-width:260px"><p style="font-size:18px;margin:0">${esc(S.headline)}</p></div></div>
  <div class="tabs" role="tablist">${tabs.map((t,i)=>`<button role="tab" aria-selected="${i==tab}" onclick="tab=${i};render()">${t}</button>`).join("")}</div>${body}
  <footer>The rubric and score bands are this tool's own calibration for practice. They are not Anthropic's rubric, which is not public. Use the trend and the evidence, not the absolute number.</footer>`}
render();
</script></body></html>
