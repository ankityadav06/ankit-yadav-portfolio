(() => {
  'use strict';
  const grid = document.getElementById('tools-grid');
  const feedback = document.getElementById('tool-feedback');
  const source = document.getElementById('tool-source');
  if (!grid || !feedback || !source) return;
  const icons = {"python":{"color":"#3776ab","mark":"Py"},"postgresql":{"color":"#426a88","mark":"PG"},"powerbi":{"color":"#d39b18","mark":""},"apacheairflow":{"color":"#168b9b","mark":""},"docker":{"color":"#168ac6","mark":""},"github":{"color":"#343946","mark":""},"excel":{"color":"#21854d","mark":"X"},"sql":{"color":"#7d54bc","mark":"SQL"},"streamlit":{"color":"#ea5159","mark":""}};
  const paths = {"python":"<path d=\"M12 2c-5 0-5 2-5 5h6v1H4c-3 0-3 7 0 7h3v-3c0-2 2-3 4-3h5c3 0 4-2 4-4s-1-3-4-3h-4Zm-1 2a1 1 0 1 1 0 2 1 1 0 0 1 0-2Z\"/><path d=\"M12 22c5 0 5-2 5-5h-6v-1h9c3 0 3-7 0-7h-3v3c0 2-2 3-4 3H8c-3 0-4 2-4 4s1 3 4 3h4Zm1-2a1 1 0 1 1 0-2 1 1 0 0 1 0 2Z\"/>","postgresql":"<path d=\"M12 2C7 2 4 4 3 8l1 7 3-1 2-5 1 8c0 4 2 6 5 4l3-5-2-1-2 4V9l3 5 3-1 1-5c-1-4-4-6-9-6ZM8 7a1 1 0 1 1 0 2 1 1 0 0 1 0-2Zm8 0a1 1 0 1 1 0 2 1 1 0 0 1 0-2Z\"/>","sql":"<ellipse cx=\"12\" cy=\"5\" rx=\"9\" ry=\"3\"/><path d=\"M3 7v5c0 4 18 4 18 0V7c-3 4-15 4-18 0Zm0 7v5c0 4 18 4 18 0v-5c-3 4-15 4-18 0Z\"/>","powerbi":"<rect x=\"3\" y=\"10\" width=\"5\" height=\"11\" rx=\"1.3\"/><rect x=\"10\" y=\"6\" width=\"5\" height=\"15\" rx=\"1.3\"/><rect x=\"17\" y=\"2\" width=\"5\" height=\"19\" rx=\"1.3\"/>","apacheairflow":"<path d=\"M12 11 4 3l8 2 4 6-4 1Zm1 1 8-8-2 8-6 4-1-4Zm-1 1 8 8-8-2-4-6 4-1Zm-1-1-8 8 2-8 6-4 1 4Z\"/>","docker":"<path d=\"M2 12h3V9h3v3h1V6h3v6h1V8h3v4h3c1-2 3-2 4-1l-2 2c-1 5-5 7-10 7-5 0-8-2-9-8Z\"/>","github":"<path d=\"M12 2a10 10 0 0 0-3.2 19.5c.5.1.7-.2.7-.5v-1.9c-2.9.6-3.5-1.3-3.5-1.3-.4-1.1-1.1-1.4-1.1-1.4-1-.7.1-.7.1-.7 1.1.1 1.7 1.1 1.7 1.1.9 1.7 2.5 1.2 3 .9.1-.7.4-1.2.7-1.5-2.4-.3-4.9-1.2-4.9-5.3 0-1.2.4-2.1 1.1-2.9-.1-.3-.5-1.4.1-2.8 0 0 .9-.3 3 1.1a10.5 10.5 0 0 1 5.4 0c2.1-1.4 3-1.1 3-1.1.6 1.4.2 2.5.1 2.8.7.8 1.1 1.7 1.1 2.9 0 4.1-2.5 5-4.9 5.3.4.3.8 1 .8 2.1V21c0 .3.2.6.7.5A10 10 0 0 0 12 2Z\"/>","streamlit":"<path d=\"M2 3l20 16c1 1 .7 3-1 3H3c-2 0-2-1.5-1.5-3l4-8L2 3Zm8 7 12-7-4 12-8-5Z\"/>"};
  const svgNS = 'http://www.w3.org/2000/svg';
  const fallbackRows = [{"tool_name":"Python","icon_code":"python"},{"tool_name":"PostgreSQL","icon_code":"postgresql"},{"tool_name":"Power BI","icon_code":"powerbi"},{"tool_name":"Apache Airflow","icon_code":"apacheairflow"},{"tool_name":"Docker","icon_code":"docker"},{"tool_name":"GitHub","icon_code":"github"},{"tool_name":"Microsoft Excel","icon_code":"excel"},{"tool_name":"SQL","icon_code":"sql"},{"tool_name":"Streamlit","icon_code":"streamlit"}];
  function render(rows) {
    grid.replaceChildren();
    for (const row of rows.slice(0,9)) {
      if (typeof row.tool_name !== 'string' || !row.tool_name.trim() || typeof row.icon_code !== 'string') continue;
      const code = row.icon_code.trim().toLowerCase();
      const icon = Object.hasOwn(icons,code) ? icons[code] : {color:'#64748b',mark:'?'};
      const key = document.createElement('button');
      key.type='button'; key.className='tool-key'; key.style.setProperty('--key',icon.color);
      key.dataset.code=code; key.title=row.tool_name; key.setAttribute('aria-label',row.tool_name);
      const face=document.createElement('span'); face.className='key-face';
      if(Object.hasOwn(paths,code)){
        // Only trusted local SVG paths are used; the database value is never injected as HTML.
        const svg=document.createElementNS(svgNS,'svg');svg.setAttribute('viewBox','0 0 24 24');svg.setAttribute('fill','currentColor');svg.setAttribute('aria-hidden','true');
        svg.innerHTML=paths[code];face.append(svg);
      } else face.textContent=icon.mark;
      const label=document.createElement('span');label.className='key-label';label.textContent=row.tool_name;
      key.append(face,label);grid.append(key);
    }
  }
  grid.addEventListener('click',e=>{
    const key=e.target.closest('button.tool-key'); if(!key) return;
    feedback.textContent=key.getAttribute('aria-label');
    grid.querySelectorAll('.is-pressed').forEach(k=>k.classList.remove('is-pressed'));
    key.classList.add('is-pressed');
    setTimeout(()=>key.classList.remove('is-pressed'),160);
  });
  async function loadTools(){
    const cfg=window.PORTFOLIO_TOOLS_CONFIG || {};
    if(!cfg.url || !cfg.publishableKey) return;
    try{
      const url=new URL(cfg.url);
      if(url.protocol!=='https:')throw Error('HTTPS required');
      url.pathname='/rest/v1/tools';
      url.search='select=tool_name,icon_code&order=tool_name.asc&limit=9';
      const headers={apikey:cfg.publishableKey};
      if(cfg.publishableKey.startsWith('eyJ'))headers.Authorization='Bearer '+cfg.publishableKey;
      const timeout=new AbortController();
      const timer=setTimeout(()=>timeout.abort(),8000);
      let result;
      try{result=await fetch(url,{headers,signal:timeout.signal});}finally{clearTimeout(timer);}
      if(!result.ok)throw Error('Tools request failed');
      const data=await result.json();
      if(!Array.isArray(data))throw Error('Invalid tools response');
      const rows=data.filter(r=>typeof r.tool_name==='string' && r.tool_name.trim() && typeof r.icon_code==='string');
      render(rows);
      source.textContent=rows.length?'':'No tools configured';
      if(!rows.length)feedback.textContent='No tools available';
    }catch(err){
      render(fallbackRows);
      source.textContent='Preview tools · database unavailable';
    }
  }
  // Render the single local preview dataset until the database responds.
  render(fallbackRows);
  loadTools();
})();