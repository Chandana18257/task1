<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8" />
<meta name="viewport" content="width=device-width,initial-scale=1" />
<title>Savana — Single-file Clone</title>
<style>
  :root{
    --bg:#f6f7fb; --panel:#fff; --muted:#6b7280; --accent:#6c5ce7; --danger:#ef4444;
    --card-shadow: 0 6px 18px rgba(20,22,39,0.06);
    --radius:12px;
  }
  [data-theme="dark"]{
    --bg:#0b1020; --panel:#0f1724; --muted:#96a0b4; --accent:#7c6cff; --danger:#ff6b6b;
    color: #e6eef8;
  }
  html,body{height:100%; margin:0; font-family: Inter, ui-sans-serif, system-ui, -apple-system, "Segoe UI", Roboto, "Helvetica Neue", Arial; background:var(--bg); color: #0b1220;}
  .app{display:grid; grid-template-columns: 320px 1fr 420px; gap:20px; padding:20px; align-items:start; max-width:1400px; margin:20px auto;}
  .sidebar{background:var(--panel); border-radius:var(--radius); padding:16px; box-shadow:var(--card-shadow); height:calc(100vh - 80px); overflow:hidden; display:flex; flex-direction:column;}
  .header{display:flex; gap:8px; align-items:center; margin-bottom:12px;}
  .logo{width:36px; height:36px; border-radius:10px; background:linear-gradient(135deg,var(--accent),#4fb3ff); display:flex; align-items:center; justify-content:center; color:white; font-weight:700; font-size:14px;}
  .title{font-weight:700}
  .controls{margin-left:auto; display:flex; gap:8px;}
  button.icon{border:0; background:transparent; padding:8px; border-radius:8px; cursor:pointer;}
  .search{display:flex; gap:8px; padding:6px; background:rgba(0,0,0,0.03); border-radius:10px; margin-bottom:10px; align-items:center;}
  .search input{border:0; outline:0; background:transparent; width:100%;}
  .note-list{overflow:auto; flex:1; padding-right:6px;}
  .note-item{display:flex; gap:10px; padding:10px; border-radius:10px; cursor:pointer; align-items:flex-start;}
  .note-item:hover{background:rgba(0,0,0,0.02);}
  .note-item.active{background:linear-gradient(90deg, rgba(108,92,231,0.08), rgba(79,179,255,0.03)); box-shadow:inset 0 1px 0 rgba(255,255,255,0.02);}
  .note-title{font-weight:600;}
  .note-meta{font-size:12px; color:var(--muted);}
  .new-btn{display:block; width:100%; margin-top:10px; padding:10px; border-radius:10px; border:0; background:var(--accent); color:white; font-weight:600; cursor:pointer;}
  .center{display:flex; flex-direction:column; gap:10px;}
  .editor-panel{background:var(--panel); border-radius:var(--radius); padding:14px; box-shadow:var(--card-shadow); height:calc(100vh - 80px); display:flex; flex-direction:column;}
  .editor-top{display:flex; gap:8px; align-items:center; margin-bottom:8px;}
  .tags{display:flex; gap:6px; flex-wrap:wrap;}
  .tag{background:rgba(0,0,0,0.06); padding:6px 8px; border-radius:999px; font-size:13px;}
  input.title{width:100%; border:0; outline:0; font-size:18px; font-weight:700; background:transparent;}
  textarea.editor{flex:1; width:100%; border:0; outline:0; resize:none; padding:6px; font-family: ui-monospace, SFMono-Regular, Menlo, monospace; background:transparent;}
  .preview{overflow:auto; padding:14px; background:linear-gradient(180deg, rgba(255,255,255,0.02), transparent); border-radius:10px; height:100%;}
  .right-panel{background:var(--panel); border-radius:var(--radius); padding:16px; box-shadow:var(--card-shadow); height:calc(100vh - 80px); overflow:auto;}
  .small{font-size:13px; color:var(--muted);}
  .flex-row{display:flex; gap:8px; align-items:center;}
  .btn{padding:8px 12px; border-radius:8px; border:0; cursor:pointer; background:#e6eef8; font-weight:600;}
  .danger{background:var(--danger); color:white;}
  footer{font-size:13px; color:var(--muted); margin-top:12px;}
  .tag-input{display:flex; gap:6px; align-items:center;}
  .pill{padding:6px 8px; background:rgba(0,0,0,0.04); border-radius:999px; font-size:12px;}
  .empty-state{display:flex; flex-direction:column; gap:6px; align-items:center; justify-content:center; height:100%; color:var(--muted);}
  /* responsive */
  @media (max-width:1100px){
    .app{grid-template-columns: 1fr; padding:12px;}
    .sidebar,.right-panel{height:auto;}
    .editor-panel{height:70vh;}
  }
  /* markdown-ish styles */
  .preview h1{font-size:22px;margin:10px 0}
  .preview h2{font-size:18px;margin:8px 0}
  .preview p{margin:6px 0; line-height:1.45}
  .preview code{background:#0f1724;color:#e6eef8;padding:2px 6px;border-radius:6px}
  [data-theme="dark"] .preview code{background:#121826}
  .preview pre{background:#0b1220;color:#e6eef8;padding:10px;border-radius:8px; overflow:auto}
  .preview ul{padding-left:18px}
</style>
</head>
<body>
<div class="app" id="app" data-theme="light">
  <aside class="sidebar" aria-label="Sidebar">
    <div class="header">
      <div class="logo">Sv</div>
      <div>
        <div class="title">Savana</div>
        <div class="small">Your notes, simplified</div>
      </div>
      <div class="controls">
        <button class="icon" id="btn-theme" title="Toggle theme">🌓</button>
        <button class="icon" id="btn-export" title="Export JSON">⤓</button>
        <button class="icon" id="btn-import" title="Import JSON">⤒</button>
      </div>
    </div>

    <div class="search">
      <svg width="16" height="16" viewBox="0 0 24 24" fill="none"><path d="M21 21l-4.35-4.35" stroke="#6b7280" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/><circle cx="11" cy="11" r="6" stroke="#6b7280" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/></svg>
      <input id="search" placeholder="Search notes or tags..." />
    </div>

    <div class="note-list" id="note-list" tabindex="0"></div>

    <button class="new-btn" id="new-note">+ New Note</button>
    <footer><div class="small">Saved locally • <span id="stats">0 notes</span></div></footer>
    <input type="file" id="import-file" accept="application/json" style="display:none" />
  </aside>

  <main class="editor-panel" id="editor-panel">
    <div class="editor-top">
      <input class="title" id="note-title" placeholder="Untitled note" />
      <div style="margin-left:auto" class="flex-row">
        <div class="tags" id="tags-display"></div>
        <button class="btn" id="btn-save">Save</button>
        <button class="btn danger" id="btn-delete">Delete</button>
      </div>
    </div>

    <textarea class="editor" id="note-body" placeholder="Write your note here... (supports basic Markdown: #, ##, *, -, `)"></textarea>

    <div style="margin-top:8px; display:flex; gap:8px; align-items:center;">
      <div class="tag-input">
        <input id="tag-input" placeholder="Add tag and press Enter" />
        <button class="btn" id="add-tag">Add</button>
      </div>
      <div style="margin-left:auto" class="small">Autosave: <span id="autosave-status">on</span></div>
    </div>
  </main>

  <aside class="right-panel" aria-label="Details & preview">
    <div style="display:flex; justify-content:space-between; align-items:center;">
      <div>
        <div style="font-weight:700" id="meta-date">—</div>
        <div class="small" id="meta-id">—</div>
      </div>
      <div class="flex-row">
        <button class="btn" id="btn-preview">Toggle Preview</button>
        <button class="btn" id="btn-duplicate">Duplicate</button>
      </div>
    </div>

    <div id="preview-area" class="preview" style="margin-top:12px; display:none;">
      <!-- rendered markdown -->
    </div>

    <div style="margin-top:12px">
      <h4 style="margin:0 0 6px 0">All tags</h4>
      <div id="tags-list" style="display:flex; gap:6px; flex-wrap:wrap;"></div>
    </div>

    <div style="margin-top:12px">
      <h4 style="margin:0 0 6px 0">Actions</h4>
      <div style="display:flex; gap:8px; flex-wrap:wrap;">
        <button class="btn" id="export-note">Export note</button>
        <button class="btn" id="clear-all">Clear all notes</button>
      </div>
      <div style="margin-top:12px" class="small">This is a local-only demo. You can export your notes to JSON and re-import them later.</div>
    </div>
  </aside>
</div>

<script>
/*
  Savana Clone — Single-file app
  Features:
    - Create/edit notes (title, body)
    - Basic markdown-ish rendering (headers, bold, italic, inline code, lists)
    - Tags, search, filter
    - LocalStorage persistence
    - Export/import all notes as JSON; export single note as .md
    - Duplicate, delete, clear all
    - Autosave + manual save
    - Dark/light theme toggle
  Notes stored as:
    { id, title, body, tags:[], createdAt, updatedAt }
*/

(function(){
  // ---------- Utilities ----------
  const uid = (n=8)=>crypto.randomUUID ? crypto.randomUUID() : Math.random().toString(36).slice(2,n+2);
  const qs = s=>document.querySelector(s);
  const qsa = s=>Array.from(document.querySelectorAll(s));
  const nowISO = ()=>new Date().toISOString();

  // ---------- Storage ----------
  const LS_KEY = "savana.notes.v1";
  function loadNotes(){
    try{
      const raw = localStorage.getItem(LS_KEY);
      if(!raw) return [];
      return JSON.parse(raw);
    }catch(e){
      console.error("Failed to parse notes", e);
      return [];
    }
  }
  function saveNotes(notes){
    localStorage.setItem(LS_KEY, JSON.stringify(notes));
  }

  // ---------- App state ----------
  let notes = loadNotes();
  let selectedId = notes.length ? notes[0].id : null;
  let previewVisible = false;
  let autosave = true;

  // ---------- Elements ----------
  const noteListEl = qs('#note-list');
  const newBtn = qs('#new-note');
  const titleInput = qs('#note-title');
  const bodyInput = qs('#note-body');
  const btnSave = qs('#btn-save');
  const btnDelete = qs('#btn-delete');
  const stats = qs('#stats');
  const searchInput = qs('#search');
  const tagsDisplay = qs('#tags-display');
  const tagInput = qs('#tag-input');
  const addTagBtn = qs('#add-tag');
  const tagsList = qs('#tags-list');
  const metaDate = qs('#meta-date');
  const metaId = qs('#meta-id');
  const previewArea = qs('#preview-area');
  const btnPreview = qs('#btn-preview');
  const btnExportAll = qs('#btn-export');
  const btnImport = qs('#btn-import');
  const importFile = qs('#import-file');
  const btnTheme = qs('#btn-theme');
  const appRoot = qs('#app');
  const autosaveStatus = qs('#autosave-status');
  const btnDuplicate = qs('#btn-duplicate');
  const btnExportNote = qs('#export-note');
  const btnClearAll = qs('#clear-all');

  // ---------- Basic markdown-ish renderer ----------
  function renderMarkdown(text){
    if(!text) return '';
    // Escape HTML
    const esc = s=>s.replace(/[&<>"']/g, c=>({ '&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;', "'":'&#39;' }[c]));
    // Simple transformations:
    let out = esc(text);

    // Code blocks ``` ```
    out = out.replace(/```([\\s\\S]*?)```/g, (m,code)=>`<pre><code>${esc(code)}</code></pre>`);

    // inline code `code`
    out = out.replace(/`([^`]+)`/g, (m, c)=>`<code>${c}</code>`);

    // headers: #, ##
    out = out.replace(/^###### (.*$)/gim, '<h6>$1</h6>');
    out = out.replace(/^##### (.*$)/gim, '<h5>$1</h5>');
    out = out.replace(/^#### (.*$)/gim, '<h4>$1</h4>');
    out = out.replace(/^### (.*$)/gim, '<h3>$1</h3>');
    out = out.replace(/^## (.*$)/gim, '<h2>$1</h2>');
    out = out.replace(/^# (.*$)/gim, '<h1>$1</h1>');

    // bold **text** or __text__
    out = out.replace(/\*\*(.+?)\*\*/g, '<strong>$1</strong>');
    out = out.replace(/__(.+?)__/g, '<strong>$1</strong>');

    // italic *text* or _text_
    out = out.replace(/\*(.+?)\*/g, '<em>$1</em>');
    out = out.replace(/_(.+?)_/g, '<em>$1</em>');

    // links [text](url)
    out = out.replace(/\[([^\]]+)\]\(([^)]+)\)/g, '<a href="$2" target="_blank" rel="noopener">$1</a>');

    // unordered lists (- or *)
    out = out.replace(/(^|\n)[\t ]*[-\*] (.+)/g, (m, p1, p2)=> `${p1}<li>${p2}</li>`);
    // convert adjacent <li> to <ul>
    out = out.replace(/(<li>[\s\S]*?<\/li>)(\s*<li>)/g, (m)=>m); // noop to keep li
    // wrap successive lis
    out = out.replace(/((?:<li>[\s\S]*?<\/li>\s*)+)/g, (m)=>`<ul>${m}</ul>`);

    // paragraphs (lines separated by two newlines)
    out = out.split(/\n{2,}/).map(para=>{
      if(/^<h|^<ul|^<pre|^<h|^<li|^<blockquote/.test(para.trim())) return para;
      return '<p>'+para.replace(/\n/g,'<br/>')+'</p>';
    }).join('\n');

    return out;
  }

  // ---------- Rendering UI ----------
  function renderList(filterText=''){
    const q = filterText.trim().toLowerCase();
    noteListEl.innerHTML = '';
    const sorted = notes.slice().sort((a,b)=> new Date(b.updatedAt||b.createdAt) - new Date(a.updatedAt||a.createdAt));
    let visible = 0;
    for(const n of sorted){
      const matches = !q || n.title.toLowerCase().includes(q) || (n.body && n.body.toLowerCase().includes(q)) || n.tags.some(t=>t.toLowerCase().includes(q));
      if(!matches) continue;
      visible++;
      const el = document.createElement('div');
      el.className = 'note-item' + (n.id===selectedId ? ' active':'');
      el.dataset.id = n.id;
      el.innerHTML = `<div style="flex:1">
                        <div class="note-title">${escapeHtml(n.title||'Untitled')}</div>
                        <div class="note-meta">${n.tags.map(t=>`<span class="pill">${escapeHtml(t)}</span>`).join(' ')} · ${new Date(n.updatedAt||n.createdAt).toLocaleString()}</div>
                      </div>`;
      el.addEventListener('click', ()=>selectNote(n.id));
      noteListEl.appendChild(el);
    }
    if(visible===0){
      noteListEl.innerHTML = `<div class="empty-state"><div style="font-size:18px">No notes</div><div class="small">Create your first note</div></div>`;
    }
    stats.textContent = `${notes.length} notes`;
  }

  function renderNote(){
    const n = notes.find(x=>x.id===selectedId);
    if(!n){
      titleInput.value = '';
      bodyInput.value = '';
      tagsDisplay.innerHTML = '';
      metaDate.textContent = 'No note selected';
      metaId.textContent = '—';
      previewArea.innerHTML = '';
      return;
    }
    titleInput.value = n.title || '';
    bodyInput.value = n.body || '';
    renderTags(n.tags);
    metaDate.textContent = 'Updated: ' + new Date(n.updatedAt||n.createdAt).toLocaleString();
    metaId.textContent = 'ID: ' + n.id;
    if(previewVisible){
      previewArea.style.display = '';
      previewArea.innerHTML = renderMarkdown(n.body || '');
    } else {
      previewArea.style.display = 'none';
    }
    renderTagsList();
  }

  function renderTags(tags){
    tagsDisplay.innerHTML = '';
    for(const t of (tags||[])){
      const el = document.createElement('span');
      el.className = 'tag';
      el.textContent = t;
      el.title = 'Click to remove tag';
      el.addEventListener('click', ()=>removeTag(t));
      tagsDisplay.appendChild(el);
    }
  }

  function renderTagsList(){
    const all = getAllTags();
    tagsList.innerHTML = '';
    for(const t of all){
      const el = document.createElement('button');
      el.className = 'btn';
      el.textContent = t + ` (${countTag(t)})`;
      el.addEventListener('click', ()=>{
        searchInput.value = t;
        renderList(t);
      });
      tagsList.appendChild(el);
    }
  }

  // ---------- Helpers ----------
  function escapeHtml(s){ return (s||'').replace(/[&<>"']/g, c=>({ '&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;', "'":'&#39;' }[c])); }

  function getAllTags(){
    const set = new Set();
    for(const n of notes) for(const t of n.tags || []) set.add(t);
    return Array.from(set).sort();
  }
  function countTag(tag){ return notes.reduce((a,n)=> a + ((n.tags||[]).includes(tag)?1:0), 0); }

  // ---------- CRUD ----------
  function createNote({title='', body='', tags=[]} = {}){
    const n = {
      id: uid(),
      title: title || '',
      body: body || '',
      tags: tags||[],
      createdAt: nowISO(),
      updatedAt: nowISO()
    };
    notes.push(n);
    saveNotes(notes);
    selectedId = n.id;
    renderList(searchInput.value);
    renderNote();
    return n;
  }

  function updateNote(id, patch){
    const i = notes.findIndex(n=>n.id===id);
    if(i===-1) return null;
    notes[i] = {...notes[i], ...patch, updatedAt: nowISO()};
    saveNotes(notes);
    renderList(searchInput.value);
    renderNote();
    return notes[i];
  }

  function deleteNote(id){
    const i = notes.findIndex(n=>n.id===id);
    if(i===-1) return;
    notes.splice(i,1);
    saveNotes(notes);
    if(notes.length) selectedId = notes[0].id; else selectedId = null;
    renderList(searchInput.value);
    renderNote();
  }

  // ---------- Tag operations ----------
  function addTagToCurrent(tag){
    tag = (tag||'').trim();
    if(!tag) return;
    const n = notes.find(x=>x.id===selectedId);
    if(!n) return;
    if(!n.tags) n.tags = [];
    if(!n.tags.includes(tag)){
      n.tags.push(tag);
      updateNote(n.id, {tags:n.tags});
    }
  }
  function removeTag(tag){
    const n = notes.find(x=>x.id===selectedId);
    if(!n) return;
    n.tags = (n.tags||[]).filter(t=>t!==tag);
    updateNote(n.id, {tags:n.tags});
  }

  // ---------- Selection ----------
  function selectNote(id){
    selectedId = id;
    renderList(searchInput.value);
    renderNote();
  }

  // ---------- Autosave ----------
  let autosaveTimer = null;
  function scheduleAutosave(){
    if(!autosave) return;
    if(autosaveTimer) clearTimeout(autosaveTimer);
    autosaveTimer = setTimeout(()=>{
      const n = notes.find(x=>x.id===selectedId);
      if(!n) return;
      const title = titleInput.value;
      const body = bodyInput.value;
      updateNote(n.id, {title, body});
    }, 600);
  }

  // ---------- Exports / Imports ----------
  function exportAll(){
    const blob = new Blob([JSON.stringify(notes, null, 2)], {type:'application/json'});
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url;
    a.download = `savana-notes-${(new Date()).toISOString().slice(0,10)}.json`;
    a.click();
    URL.revokeObjectURL(url);
  }
  function importAllFile(file){
    const reader = new FileReader();
    reader.onload = ()=> {
      try{
        const incoming = JSON.parse(reader.result);
        if(!Array.isArray(incoming)) throw new Error('Invalid format');
        // merge: keep existing, append new (if id conflict, create new id)
        const existingIds = new Set(notes.map(n=>n.id));
        for(const item of incoming){
          if(!item.id || existingIds.has(item.id)) item.id = uid();
          // ensure minimal fields
          item.title = item.title || '';
          item.body = item.body || '';
          item.tags = item.tags || [];
          item.createdAt = item.createdAt || nowISO();
          item.updatedAt = item.updatedAt || nowISO();
          notes.push(item);
        }
        saveNotes(notes);
        renderList();
        alert('Imported ' + incoming.length + ' notes.');
      }catch(e){
        alert('Import failed: ' + e.message);
      }
    };
    reader.readAsText(file);
  }

  function exportNoteAsMarkdown(id){
    const n = notes.find(x=>x.id===id);
    if(!n) return;
    const md = `# ${n.title || 'Untitled'}\n\n${n.body || ''}\n\n---\nTags: ${n.tags.join(', ')}\nCreated: ${n.createdAt}\nUpdated: ${n.updatedAt}\n`;
    const blob = new Blob([md], {type:'text/markdown'});
    const a = document.createElement('a');
    a.href = URL.createObjectURL(blob);
    a.download = `${(n.title||'note').slice(0,40).replace(/\s+/g,'_') || n.id}.md`;
    a.click();
    URL.revokeObjectURL(a.href);
  }

  // ---------- UI wiring ----------
  newBtn.addEventListener('click', ()=>createNote());
  btnSave.addEventListener('click', ()=>{
    const n = notes.find(x=>x.id===selectedId);
    if(!n) return;
    updateNote(n.id, {title: titleInput.value, body: bodyInput.value});
    alert('Saved');
  });
  btnDelete.addEventListener('click', ()=>{
    if(!selectedId) return;
    if(!confirm('Delete this note?')) return;
    deleteNote(selectedId);
  });

  titleInput.addEventListener('input', scheduleAutosave);
  bodyInput.addEventListener('input', scheduleAutosave);
  searchInput.addEventListener('input', (e)=>renderList(e.target.value));
  addTagBtn.addEventListener('click', ()=>{ addTagToCurrent(tagInput.value); tagInput.value=''; });
  tagInput.addEventListener('keydown', (e)=>{ if(e.key==='Enter'){ addTagToCurrent(tagInput.value); tagInput.value=''; }});

  btnPreview.addEventListener('click', ()=>{
    previewVisible = !previewVisible;
    renderNote();
    btnPreview.textContent = previewVisible ? 'Hide Preview' : 'Toggle Preview';
  });

  btnExportAll.addEventListener('click', exportAll);
  btnImport.addEventListener('click', ()=>importFile.click());
  importFile.addEventListener('change', (e)=>{
    if(e.target.files && e.target.files[0]) importAllFile(e.target.files[0]);
    e.target.value = '';
  });

  btnTheme.addEventListener('click', ()=>{
    const cur = appRoot.getAttribute('data-theme');
    const next = cur === 'light' ? 'dark' : 'light';
    appRoot.setAttribute('data-theme', next);
  });

  btnDuplicate.addEventListener('click', ()=>{
    const n = notes.find(x=>x.id===selectedId);
    if(!n) return;
    createNote({title: n.title + ' (copy)', body: n.body, tags: [...n.tags]});
  });

  btnExportNote.addEventListener('click', ()=>{
    if(!selectedId) return;
    exportNoteAsMarkdown(selectedId);
  });

  btnClearAll.addEventListener('click', ()=>{
    if(!confirm('Clear all notes? This cannot be undone.')) return;
    notes = [];
    saveNotes(notes);
    selectedId = null;
    renderList();
    renderNote();
  });

  // keyboard: n = new, / focus search, ctrl+Enter save
  document.addEventListener('keydown', (e)=>{
    if(e.key==='n' && (e.ctrlKey||e.metaKey)) { e.preventDefault(); createNote(); }
    if(e.key==='/' && !e.metaKey && !e.ctrlKey){ e.preventDefault(); searchInput.focus(); }
    if(e.key === 'Enter' && (e.ctrlKey || e.metaKey)){
      btnSave.click();
    }
  });

  // Stats and initial render
  qs('#autosave-status').textContent = autosave ? 'on' : 'off';
  if(!selectedId && notes.length) selectedId = notes[0].id;
  renderList();
  renderNote();

  // expose quick debug in window (optional)
  window.Savana = {
    createNote, updateNote, deleteNote, get notes(){ return notes; }
  };

  // helpful: auto-create a sample note when first run
  if(notes.length===0){
    createNote({
      title: 'Welcome to Savana',
      body: [
        '# Quick tips',
        '',
        '• This demo stores notes in your browser (localStorage).',
        '• Use the search box to filter by text or tag.',
        '• Add tags with the box below the editor; click tags to remove them.',
        '• Export all notes (JSON) or a single note (Markdown).',
        '',
        'Try creating a note now! ✨'
      ].join('\n'),
      tags: ['welcome','tips']
    });
  }
})();
</script>
</body>
</html>
