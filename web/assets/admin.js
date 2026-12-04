(() => {
  const labels = {posts:['Qu\u1ea3n l\u00fd b\u00e0i \u0111\u0103ng','Ki\u1ec3m duy\u1ec7t v\u00e0 qu\u1ea3n l\u00fd n\u1ed9i dung c\u00f4ng th\u1ee9c trong c\u1ed9ng \u0111\u1ed3ng.'],accounts:['Qu\u1ea3n l\u00fd t\u00e0i kho\u1ea3n','Theo d\u00f5i t\u00e0i kho\u1ea3n, ph\u00e2n quy\u1ec1n v\u00e0 tr\u1ea1ng th\u00e1i ho\u1ea1t \u0111\u1ed9ng.'],categories:['Qu\u1ea3n l\u00fd danh m\u1ee5c','S\u1eafp x\u1ebfp c\u00f4ng th\u1ee9c theo c\u00e1c nh\u00f3m m\u00f3n \u0103n ph\u00f9 h\u1ee3p.'],reports:['B\u00e1o c\u00e1o vi ph\u1ea1m','Ti\u1ebfp nh\u1eadn v\u00e0 x\u1eed l\u00fd ph\u1ea3n h\u1ed3i t\u1eeb c\u1ed9ng \u0111\u1ed3ng.'],logs:['Nh\u1eadt k\u00fd qu\u1ea3n tr\u1ecb','Theo d\u00f5i c\u00e1c thao t\u00e1c qu\u1ea3n l\u00fd v\u00e0 thay \u0111\u1ed5i g\u1ea7n \u0111\u00e2y.']};
  const sections = [...document.querySelectorAll('[data-admin-section]')];
  const links = [...document.querySelectorAll('[data-admin-nav]')];
  const show = id => {
    if (!labels[id]) id='posts';
    sections.forEach(s=>s.hidden=s.id!==id);
    links.forEach(a=>{a.classList.toggle('active',a.hash==='#'+id);a.setAttribute('aria-current',a.hash==='#'+id?'page':'false');});
    document.getElementById('page-title').textContent=labels[id][0];
    document.getElementById('page-description').textContent=labels[id][1];
    document.getElementById('current-section').textContent=labels[id][0];
    try{sessionStorage.setItem('cookAdminSection',id);}catch(e){}
  };
  window.addEventListener('hashchange',()=>show(location.hash.slice(1)));
  let saved;try{saved=sessionStorage.getItem('cookAdminSection');}catch(e){}
  show(location.hash.slice(1) || (location.search?'posts':saved) || 'posts');
  document.querySelectorAll('form[method="post"]').forEach(f=>f.addEventListener('submit',()=>{
    const section=f.closest('[data-admin-section]');
    try{if(section)sessionStorage.setItem('cookAdminSection',section.id);}catch(e){}
  }));
  document.querySelectorAll('[data-section-search]').forEach(input=>input.addEventListener('input',()=>{
    const q=input.value.trim().toLocaleLowerCase('vi');
    input.closest('section').querySelectorAll('[data-search-item]').forEach(row=>{const values=[...row.querySelectorAll('input:not([type=hidden]):not([type=password]),select')].map(el=>el.value).join(' ');row.hidden=!(row.textContent+' '+values).toLocaleLowerCase('vi').includes(q);});
  }));
})();
