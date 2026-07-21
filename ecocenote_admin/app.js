// ============================================================================
// EcoCenote — Panel de Administración
// Habla directo con el backend Python (ecocenote_api/) usando el header
// X-Admin-Key para las rutas de administración.
// ============================================================================

const STORAGE_KEYS = {
  baseUrl: 'ecocenote_admin_base_url',
  adminKey: 'ecocenote_admin_key',
};

let cenotesCache = [];

function getConfig() {
  return {
    baseUrl: localStorage.getItem(STORAGE_KEYS.baseUrl) || '',
    adminKey: localStorage.getItem(STORAGE_KEYS.adminKey) || '',
  };
}

function isConfigured() {
  const { baseUrl, adminKey } = getConfig();
  return Boolean(baseUrl && adminKey);
}

function updateConnectionBadge() {
  const badge = document.getElementById('connectionStatus');
  if (isConfigured()) {
    badge.textContent = 'Conectado';
    badge.className = 'badge text-bg-success';
  } else {
    badge.textContent = 'Sin configurar';
    badge.className = 'badge text-bg-light text-dark';
  }
}

function showAlert(message, type = 'danger') {
  const placeholder = document.getElementById('alertPlaceholder');
  const wrapper = document.createElement('div');
  wrapper.innerHTML = `
    <div class="alert alert-${type} alert-dismissible fade show" role="alert">
      ${message}
      <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
    </div>`;
  placeholder.append(wrapper);
  setTimeout(() => wrapper.remove(), 6000);
}

async function apiFetch(path, options = {}) {
  const { baseUrl, adminKey } = getConfig();
  if (!baseUrl || !adminKey) {
    showAlert('Primero configura la URL del API y el Admin Key (botón "Configuración").', 'warning');
    throw new Error('No configurado');
  }

  const response = await fetch(`${baseUrl}${path}`, {
    ...options,
    headers: {
      'Content-Type': 'application/json',
      'X-Admin-Key': adminKey,
      ...(options.headers || {}),
    },
  });

  if (!response.ok) {
    let detail = `HTTP ${response.status}`;
    try {
      const body = await response.json();
      detail = body.detail || detail;
    } catch (_) {
      // sin cuerpo JSON, se queda el status
    }
    throw new Error(detail);
  }

  if (response.status === 204) return null;
  return response.json();
}

// ----------------------------------------------------------------------------
// CONFIGURACIÓN
// ----------------------------------------------------------------------------
function loadSettingsIntoForm() {
  const { baseUrl, adminKey } = getConfig();
  document.getElementById('settingsBaseUrl').value = baseUrl;
  document.getElementById('settingsAdminKey').value = adminKey;
}

function saveSettings() {
  const baseUrl = document.getElementById('settingsBaseUrl').value.trim().replace(/\/$/, '');
  const adminKey = document.getElementById('settingsAdminKey').value.trim();

  if (!baseUrl || !adminKey) {
    showAlert('Completa ambos campos.', 'warning');
    return;
  }

  localStorage.setItem(STORAGE_KEYS.baseUrl, baseUrl);
  localStorage.setItem(STORAGE_KEYS.adminKey, adminKey);
  updateConnectionBadge();

  bootstrap.Modal.getInstance(document.getElementById('settingsModal')).hide();
  showAlert('Configuración guardada. Cargando datos...', 'success');

  loadCenotes();
  loadUsers();
}

// ----------------------------------------------------------------------------
// CENOTES
// ----------------------------------------------------------------------------
async function loadCenotes() {
  if (!isConfigured()) return;
  const loading = document.getElementById('cenotesLoading');
  const empty = document.getElementById('cenotesEmpty');
  const tbody = document.getElementById('cenotesTableBody');

  loading.classList.remove('d-none');
  empty.classList.add('d-none');
  tbody.innerHTML = '';

  try {
    // GET /cenotes es público, no necesita X-Admin-Key, pero usamos el
    // mismo helper por simplicidad (el backend lo ignora en esa ruta).
    const { baseUrl } = getConfig();
    const response = await fetch(`${baseUrl}/cenotes`);
    if (!response.ok) throw new Error(`HTTP ${response.status}`);
    cenotesCache = await response.json();
    renderCenotesTable();
  } catch (err) {
    showAlert(`Error al cargar cenotes: ${err.message}`);
  } finally {
    loading.classList.add('d-none');
  }
}

function renderCenotesTable() {
  const tbody = document.getElementById('cenotesTableBody');
  const empty = document.getElementById('cenotesEmpty');
  tbody.innerHTML = '';

  if (cenotesCache.length === 0) {
    empty.classList.remove('d-none');
    return;
  }
  empty.classList.add('d-none');

  for (const c of cenotesCache) {
    const tr = document.createElement('tr');
    const typeBadgeClass = c.type === 'Caverna' ? 'badge-cave' : 'badge-open';
    tr.innerHTML = `
      <td><img class="thumb" src="${c.img || ''}" onerror="this.style.visibility='hidden'"></td>
      <td>${c.name}</td>
      <td><span class="badge ${typeBadgeClass}">${c.type}</span></td>
      <td>${c.distance_km} km</td>
      <td>${c.history_visit}</td>
      <td>${c.kidsFriendly ? '<i class="bi bi-check-lg text-success"></i>' : '<i class="bi bi-dash text-muted"></i>'}</td>
      <td>${c.restaurant ? '<i class="bi bi-check-lg text-success"></i>' : '<i class="bi bi-dash text-muted"></i>'}</td>
      <td>${c.activity}</td>
      <td>${c.recommended ? '<i class="bi bi-star-fill" style="color:#f59e0b;"></i>' : ''}</td>
      <td class="text-end">
        <button class="btn btn-sm btn-outline-secondary" onclick='openCenoteModal(${JSON.stringify(c)})'>
          <i class="bi bi-pencil"></i>
        </button>
        <button class="btn btn-sm btn-outline-danger" onclick="deleteCenote('${c._id}', '${(c.name || '').replace(/'/g, "\\'")}')">
          <i class="bi bi-trash"></i>
        </button>
      </td>`;
    tbody.appendChild(tr);
  }
}

function openCenoteModal(cenote) {
  document.getElementById('cenoteModalTitle').innerHTML = cenote
    ? '<i class="bi bi-droplet"></i> Editar cenote'
    : '<i class="bi bi-droplet"></i> Nuevo cenote';

  document.getElementById('cenoteId').value = cenote ? cenote._id : '';
  document.getElementById('cenoteName').value = cenote ? cenote.name : '';
  document.getElementById('cenoteDistance').value = cenote ? cenote.distance_km : '';
  document.getElementById('cenoteType').value = cenote ? cenote.type : 'Abierto';
  document.getElementById('cenoteActivity').value = cenote ? cenote.activity : 'Nado';
  document.getElementById('cenoteHistoryVisit').value = cenote ? cenote.history_visit : '';
  document.getElementById('cenoteImg').value = cenote ? cenote.img : '';
  document.getElementById('cenoteKidsFriendly').checked = cenote ? Boolean(cenote.kidsFriendly) : false;
  document.getElementById('cenoteRestaurant').checked = cenote ? Boolean(cenote.restaurant) : false;
  document.getElementById('cenoteRecommended').checked = cenote ? Boolean(cenote.recommended) : false;
}

async function saveCenote() {
  const id = document.getElementById('cenoteId').value;
  const name = document.getElementById('cenoteName').value.trim();
  const distance = parseInt(document.getElementById('cenoteDistance').value, 10);
  const historyVisit = parseInt(document.getElementById('cenoteHistoryVisit').value, 10);

  if (!name || Number.isNaN(distance) || Number.isNaN(historyVisit)) {
    showAlert('Revisa los campos: nombre, distancia y visitas históricas son obligatorios y numéricos.', 'warning');
    return;
  }

  const payload = {
    name,
    distance_km: distance,
    type: document.getElementById('cenoteType').value,
    history_visit: historyVisit,
    kidsFriendly: document.getElementById('cenoteKidsFriendly').checked,
    restaurant: document.getElementById('cenoteRestaurant').checked,
    activity: document.getElementById('cenoteActivity').value,
    recommended: document.getElementById('cenoteRecommended').checked,
    img: document.getElementById('cenoteImg').value.trim(),
  };

  try {
    if (id) {
      await apiFetch(`/cenotes/${id}`, { method: 'PUT', body: JSON.stringify(payload) });
      showAlert('Cenote actualizado correctamente.', 'success');
    } else {
      await apiFetch('/cenotes', { method: 'POST', body: JSON.stringify(payload) });
      showAlert('Cenote creado correctamente.', 'success');
    }
    bootstrap.Modal.getInstance(document.getElementById('cenoteModal')).hide();
    loadCenotes();
  } catch (err) {
    showAlert(`Error al guardar: ${err.message}`);
  }
}

async function deleteCenote(id, name) {
  if (!confirm(`¿Borrar el cenote "${name}"? Esta acción no se puede deshacer.`)) return;
  try {
    await apiFetch(`/cenotes/${id}`, { method: 'DELETE' });
    showAlert('Cenote eliminado.', 'success');
    loadCenotes();
  } catch (err) {
    showAlert(`Error al eliminar: ${err.message}`);
  }
}

// ----------------------------------------------------------------------------
// USUARIOS
// ----------------------------------------------------------------------------
async function loadUsers() {
  if (!isConfigured()) return;
  const loading = document.getElementById('usersLoading');
  const empty = document.getElementById('usersEmpty');
  const tbody = document.getElementById('usersTableBody');

  loading.classList.remove('d-none');
  empty.classList.add('d-none');
  tbody.innerHTML = '';

  try {
    const users = await apiFetch('/admin/users');
    renderUsersTable(users);
  } catch (err) {
    showAlert(`Error al cargar usuarios: ${err.message}`);
  } finally {
    loading.classList.add('d-none');
  }
}

function renderUsersTable(users) {
  const tbody = document.getElementById('usersTableBody');
  const empty = document.getElementById('usersEmpty');
  tbody.innerHTML = '';

  if (!users || users.length === 0) {
    empty.classList.remove('d-none');
    return;
  }
  empty.classList.add('d-none');

  for (const u of users) {
    const tr = document.createElement('tr');
    const createdAt = u.createdAt ? new Date(u.createdAt).toLocaleDateString() : '—';
    tr.innerHTML = `
      <td>${u.email || '<span class="text-muted">Invitado</span>'}</td>
      <td><span class="badge" style="background-color:#ecfdf5;color:#059669;">${u.ecoPoints}</span></td>
      <td>${u.visitedCount}</td>
      <td>${u.favoritesCount}</td>
      <td>${createdAt}</td>
      <td class="text-end">
        <button class="btn btn-sm btn-outline-danger" onclick="deleteUser('${u.uid}', '${(u.email || 'este usuario').replace(/'/g, "\\'")}')">
          <i class="bi bi-trash"></i> Borrar
        </button>
      </td>`;
    tbody.appendChild(tr);
  }
}

async function deleteUser(uid, email) {
  if (!confirm(`¿Borrar la cuenta de "${email}"? Se eliminarán también sus favoritos. Esta acción no se puede deshacer.`)) return;
  try {
    await apiFetch(`/admin/users/${uid}`, { method: 'DELETE' });
    showAlert('Usuario eliminado.', 'success');
    loadUsers();
  } catch (err) {
    showAlert(`Error al eliminar usuario: ${err.message}`);
  }
}

// ----------------------------------------------------------------------------
// INICIO
// ----------------------------------------------------------------------------
document.addEventListener('DOMContentLoaded', () => {
  updateConnectionBadge();
  loadSettingsIntoForm();

  document.getElementById('settingsModal').addEventListener('show.bs.modal', loadSettingsIntoForm);

  if (isConfigured()) {
    loadCenotes();
    loadUsers();
  } else {
    showAlert('Configura la URL de tu API y tu Admin Key para empezar (botón "Configuración" arriba a la derecha).', 'warning');
  }
});
