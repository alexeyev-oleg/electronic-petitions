document.addEventListener('DOMContentLoaded', async () => {
  renderLogo(document.getElementById('hero-logo'));
  GesherI18n.mountSwitcher(document.getElementById('locale-host'));

  const form = document.getElementById('login-form');
  const errorEl = document.getElementById('login-error');
  // An error written in one language is cleared when the language changes.
  GesherI18n.onChange(() => {
    errorEl.textContent = '';
  });

  try {
    await initMockStore();
  } catch (error) {
    console.error(error);
    errorEl.textContent = t('loginDataFailed');
    return;
  }

  let existing = null;
  try {
    existing = GesherMockStore.getSession();
  } catch (error) {
    console.error(error);
    GesherMockStore.clearSession();
  }

  if (existing) {
    window.location.href = pagePath('/dashboard.html');
    return;
  }

  form.addEventListener('submit', async (event) => {
    event.preventDefault();
    errorEl.textContent = '';

    const email = form.email.value;
    const password = form.password.value;

    try {
      const result = await signInStaff(email, password);

      if (!result.ok) {
        errorEl.textContent = t('loginBadCredentials');
        return;
      }

      window.location.href = pagePath('/dashboard.html');
    } catch (error) {
      console.error(error);
      errorEl.textContent = t('loginFailed');
    }
  });
});
