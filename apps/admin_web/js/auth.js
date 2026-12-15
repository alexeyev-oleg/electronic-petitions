async function initMockStore() {
  await GesherMockStore.loadSeed(assetPath('/mock/seed.json'));
  GesherMockStore.readData();
  // The demo data holds the administrator's default language: matters only without a personal choice.
  GesherI18n.refresh();
}

async function requireStaffSession() {
  await initMockStore();
  const session = GesherMockStore.getSession();
  if (!session) {
    window.location.href = pagePath('/index.html');
    return null;
  }
  return session;
}

async function signInStaff(email, password) {
  await initMockStore();
  const user = GesherMockStore.findStaffByCredentials(email, password);
  if (!user) {
    return { ok: false, error: 'invalid_credentials' };
  }
  GesherMockStore.setSession(user);
  return { ok: true, user };
}

function signOutStaff() {
  GesherMockStore.clearSession();
  window.location.href = pagePath('/index.html');
}

function roleLabel(role) {
  const keys = {
    moderator: 'roleModerator',
    operator: 'roleOperator',
    supervisor: 'roleSupervisor',
    municipality_staff: 'roleStaff',
    admin: 'roleAdmin',
  };
  return keys[role] ? t(keys[role]) : role;
}

function modulesForRole(role) {
  const all = [
    { id: 'petitions', label: t('moduleInitiatives'), roles: ['moderator', 'municipality_staff', 'admin', 'supervisor'] },
    { id: 'complaints', label: t('moduleComplaints'), roles: ['operator', 'supervisor', 'admin'] },
    { id: 'enforcement', label: t('moduleViolations'), roles: ['supervisor', 'admin'] },
    { id: 'admin', label: t('moduleAdmin'), roles: ['admin'] },
  ];
  return all.filter((item) => item.roles.includes(role));
}
