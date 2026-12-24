// Search and tag filter shared by stats_page.py and report_page.py (inlined into both templates).
// Rows need `find` (lowercase text to search) and `tags` (upper case). Search: every word must appear
// (name, class, id, weapon, skills or tag); a leading - leaves out what matches. Picked tags must all match.
function makeFilter(all,onchange){
 const picked=new Set(),count={};
 all.forEach(r=>r.tags.forEach(t=>count[t]=(count[t]||0)+1));
 const names=Object.keys(count).sort((a,b)=>count[b]-count[a]||a.localeCompare(b));
 const box=document.getElementById("tagbox"),sum=document.createElement("summary"),chips=document.createElement("div");
 chips.className="tagchips";box.className="tagbox";
 const btns=names.map(t=>{const b=document.createElement("button"),n=document.createElement("b");
  b.append(t,n);n.textContent=count[t];b.setAttribute("aria-pressed","false");
  b.onclick=()=>{picked.has(t)?picked.delete(t):picked.add(t);sync();onchange()};chips.append(b);return[t,b]});
 function sync(){btns.forEach(([t,b])=>b.setAttribute("aria-pressed",picked.has(t)));
  sum.replaceChildren("Tags: ",Object.assign(document.createElement("span"),{className:picked.size?"on":"",textContent:picked.size?[...picked].join(" + "):"any (click to choose)"}))}
 box.replaceChildren(sum,chips);sync();
 document.getElementById("q").oninput=onchange;
 return{
  test(r){const terms=document.getElementById("q").value.trim().toLowerCase().split(/\s+/).filter(Boolean);
   for(const t of terms){const neg=t.length>1&&t[0]=="-",w=neg?t.slice(1):t;if((w=="male"?/\bmale\b/.test(r.find):r.find.includes(w))==neg)return false}
   for(const t of picked)if(!r.tags.includes(t))return false;return true},
  reset(){picked.clear();document.getElementById("q").value="";sync()}}}
