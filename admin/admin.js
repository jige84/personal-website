const loginPanel = document.querySelector('#loginPanel');
const appPanel = document.querySelector('#appPanel');
const logoutBtn = document.querySelector('#logoutBtn');
const workList = document.querySelector('#workList');
const editorPanel = document.querySelector('#editorPanel');
const worksTab = document.querySelector('#worksTab');
const siteTab = document.querySelector('#siteTab');
const workForm = document.querySelector('#workForm');
let dialysisOnly = false;
let creating = false;

async function api(path, options = {}) {
  const response = await fetch(path, { credentials: 'same-origin', ...options });
  const data = await response.json().catch(() => ({}));
  if (!response.ok) throw new Error(data.error || '请求失败');
  return data;
}

function showApp(authenticated) {
  loginPanel.hidden = authenticated;
  appPanel.hidden = !authenticated;
  logoutBtn.hidden = !authenticated;
}

function formValues(form) {
  const data = Object.fromEntries(new FormData(form).entries());
  for (const name of ['featured', 'aiGenerated', 'allowDownload', 'medicalScene', 'complianceConfirmed']) {
    data[name] = form.elements[name].checked;
  }
  data.previewImages = String(data.previewImages || '').split(/\r?\n/).map((item) => item.trim()).filter(Boolean);
  data.tags = String(data.tags || '');
  return data;
}

function fillWork(work) {
  creating = !work.slug || !work.title;
  document.querySelector('#editorTitle').textContent = creating ? '新建作品' : `编辑：${work.title}`;
  workForm.reset();
  for (const [key, value] of Object.entries(work)) {
    const field = workForm.elements[key];
    if (!field) continue;
    if (field.type === 'checkbox') field.checked = Boolean(value);
    else if (Array.isArray(value)) field.value = key === 'previewImages' ? value.join('\n') : value.join(', ');
    else field.value = value ?? '';
  }
  workForm.elements.slug.readOnly = !creating;
  worksTab.hidden = true;
  siteTab.hidden = true;
  editorPanel.hidden = false;
}

async function loadWorks() {
  const params = new URLSearchParams({
    q: document.querySelector('#searchInput').value.trim(),
    status: document.querySelector('#statusFilter').value,
  });
  if (dialysisOnly) params.set('dialysis', '1');
  const { works } = await api(`/api/works?${params}`);
  workList.innerHTML = works.map((work) => `
    <article class="item">
      <div>
        <strong>${work.title}</strong>
        <div class="hint">${work.slug} · ${work.category} · ${work.status}</div>
      </div>
      <button data-slug="${work.slug}">编辑 / 更换</button>
    </article>
  `).join('') || '<p class="hint">没有符合条件的作品。</p>';
}

async function uploadFile(kind, file, slug, replacePath) {
  const body = new FormData();
  body.set('kind', kind);
  body.set('slug', slug);
  if (replacePath) body.set('replacePath', replacePath);
  body.set('file', file);
  return api('/api/upload', { method: 'POST', body });
}

document.querySelector('#loginForm').addEventListener('submit', async (event) => {
  event.preventDefault();
  const error = document.querySelector('#loginError');
  try {
    await api('/api/login', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ password: document.querySelector('#password').value }),
    });
    error.hidden = true;
    showApp(true);
    await loadWorks();
  } catch (err) {
    error.hidden = false;
    error.textContent = err.message;
  }
});

logoutBtn.addEventListener('click', async () => {
  await api('/api/logout', { method: 'POST' });
  showApp(false);
});

document.querySelectorAll('.tab').forEach((button) => {
  button.addEventListener('click', async () => {
    document.querySelectorAll('.tab').forEach((item) => item.classList.toggle('active', item === button));
    const tab = button.dataset.tab;
    editorPanel.hidden = true;
    worksTab.hidden = tab === 'site';
    siteTab.hidden = tab !== 'site';
    dialysisOnly = tab === 'dialysis';
    if (tab !== 'site') await loadWorks();
    if (tab === 'site') {
      const { site } = await api('/api/site');
      for (const [key, value] of Object.entries(site)) {
        if (document.querySelector('#siteForm').elements[key]) document.querySelector('#siteForm').elements[key].value = value;
      }
    }
  });
});

document.querySelector('#searchInput').addEventListener('input', loadWorks);
document.querySelector('#statusFilter').addEventListener('change', loadWorks);
document.querySelector('#newWorkBtn').addEventListener('click', () => fillWork({
  status: 'draft', category: 'medical', kind: 'resource', mediaType: 'document', audience: 'professional', year: new Date().getFullYear(),
}));
document.querySelector('#cancelEditBtn').addEventListener('click', async () => {
  editorPanel.hidden = true;
  worksTab.hidden = false;
  await loadWorks();
});
document.querySelector('#rebuildBtn').addEventListener('click', async () => {
  await api('/api/rebuild', { method: 'POST' });
  alert('公开站已重新构建');
});

workList.addEventListener('click', async (event) => {
  const button = event.target.closest('button[data-slug]');
  if (!button) return;
  const { work } = await api(`/api/works/${button.dataset.slug}`);
  fillWork(work);
});

workForm.addEventListener('submit', async (event) => {
  event.preventDefault();
  const message = document.querySelector('#editorMessage');
  try {
    const slug = workForm.elements.slug.value.trim();
    if (document.querySelector('#coverFile').files[0]) {
      const uploaded = await uploadFile('cover', document.querySelector('#coverFile').files[0], slug, workForm.elements.cover.value);
      workForm.elements.cover.value = uploaded.url;
    }
    if (document.querySelector('#docFile').files[0]) {
      const uploaded = await uploadFile('document', document.querySelector('#docFile').files[0], slug, workForm.elements.fileUrl.value);
      workForm.elements.fileUrl.value = uploaded.url;
    }
    if (document.querySelector('#videoFile').files[0]) {
      const uploaded = await uploadFile('video', document.querySelector('#videoFile').files[0], slug, workForm.elements.videoUrl.value);
      workForm.elements.videoUrl.value = uploaded.url;
    }
    if (document.querySelector('#galleryFile').files[0]) {
      const uploaded = await uploadFile('gallery', document.querySelector('#galleryFile').files[0], slug);
      const current = workForm.elements.previewImages.value.trim();
      workForm.elements.previewImages.value = current ? `${current}\n${uploaded.url}` : uploaded.url;
    }
    const payload = { ...formValues(workForm), rebuild: true };
    if (creating) await api('/api/works', { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(payload) });
    else await api(`/api/works/${slug}`, { method: 'PUT', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(payload) });
    message.textContent = '已保存并重新构建公开站。';
  } catch (err) {
    message.textContent = err.message;
  }
});

document.querySelector('#siteForm').addEventListener('submit', async (event) => {
  event.preventDefault();
  const form = event.currentTarget;
  const message = document.querySelector('#siteMessage');
  try {
    if (document.querySelector('#avatarFile').files[0]) {
      const uploaded = await uploadFile('avatar', document.querySelector('#avatarFile').files[0], 'profile');
      form.elements.photo.value = uploaded.url;
    }
    if (document.querySelector('#resumeFile').files[0]) {
      const uploaded = await uploadFile('resume', document.querySelector('#resumeFile').files[0], 'resume');
      form.elements.resumePdf.value = uploaded.url;
    }
    await api('/api/site', {
      method: 'PUT',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        email: form.elements.email.value,
        github: form.elements.github.value,
        photo: form.elements.photo.value,
        resumePdf: form.elements.resumePdf.value,
        rebuild: true,
      }),
    });
    message.textContent = '站点资料已保存并重新构建。';
  } catch (err) {
    message.textContent = err.message;
  }
});

const session = await api('/api/session');
showApp(session.authenticated);
if (session.authenticated) await loadWorks();
