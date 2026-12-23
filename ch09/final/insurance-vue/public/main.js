import Keycloak from '/keycloak-js/keycloak.js';

const config = await fetch('/config').then(r => r.json());

const keycloak = new Keycloak({
  url: config.keycloakUrl,
  realm: config.keycloakRealm,
  clientId: config.keycloakClientId
});

await keycloak.init({
  onLoad: 'check-sso',
  silentCheckSsoRedirectUri: `${location.origin}/silent-check-sso.html`
});

const loginBtn = document.getElementById('loginBtn');
const logoutBtn = document.getElementById('logoutBtn');
const userinfoBtn = document.getElementById('userinfoBtn');
const greeting = document.getElementById('greeting');

if (keycloak.authenticated) {
  showDashboard();
}

loginBtn.addEventListener('click', () => keycloak.login());
logoutBtn.addEventListener('click', () => keycloak.logout());
userinfoBtn.addEventListener('click', showUserInfo);
document.getElementById('loadPoliciesBtn').addEventListener('click', loadPolicies);
document.getElementById('loadClaimsBtn').addEventListener('click', loadClaims);

function showDashboard() {
  greeting.textContent = 'Welcome, ' + keycloak.tokenParsed.name;
  greeting.classList.remove('d-none');
  loginBtn.classList.add('d-none');
  userinfoBtn.classList.remove('d-none');
  logoutBtn.classList.remove('d-none');
  document.getElementById('dashboardSection').classList.remove('d-none');
  document.getElementById('welcomeSection').classList.add('d-none');
}

async function apiCall(path) {
  await keycloak.updateToken(30);
  const resp = await fetch(config.backendUrl + path, {
    headers: { 'Authorization': 'Bearer ' + keycloak.token }
  });
  if (resp.status === 401) {
    keycloak.login();
    return null;
  }
  return resp.json();
}

async function loadPolicies() {
  const container = document.getElementById('policiesData');
  try {
    const data = await apiCall('/api/policies');
    if (!data || !data.policies || data.policies.length === 0) {
      container.innerHTML = '<div class="alert alert-info py-2">No policies found.</div>';
      return;
    }
    container.innerHTML = '<table class="table table-sm table-ins"><thead><tr><th>Policy</th><th>Type</th><th>Period</th><th>Premium</th><th>Status</th></tr></thead><tbody>'
      + data.policies.map(p => '<tr><td>' + p.policy_number + '</td><td>' + p.product_type + '</td><td>' + p.start_date + ' to ' + p.end_date + '</td><td>&euro; ' + p.premium.toFixed(2) + '</td><td><span class="badge badge-' + p.status.toLowerCase() + '">' + p.status + '</span></td></tr>').join('')
      + '</tbody></table>';
  } catch (e) {
    container.innerHTML = '<div class="alert alert-warning py-2">Failed to load policies</div>';
  }
}

async function loadClaims() {
  const container = document.getElementById('claimsData');
  try {
    const data = await apiCall('/api/claims');
    if (!data || !data.claims || data.claims.length === 0) {
      container.innerHTML = '<div class="alert alert-info py-2">No claims found.</div>';
      return;
    }
    container.innerHTML = '<table class="table table-sm table-ins"><thead><tr><th>Claim</th><th>Date</th><th>Description</th><th>Amount</th><th>Status</th></tr></thead><tbody>'
      + data.claims.map(c => '<tr><td>' + c.claim_number + '</td><td>' + c.claim_date + '</td><td>' + c.description + '</td><td>&euro; ' + c.amount.toFixed(2) + '</td><td><span class="badge badge-' + c.status.toLowerCase() + '">' + c.status + '</span></td></tr>').join('')
      + '</tbody></table>';
  } catch (e) {
    container.innerHTML = '<div class="alert alert-warning py-2">Failed to load claims</div>';
  }
}

function showUserInfo() {
  document.getElementById('userinfoContent').textContent = JSON.stringify(keycloak.tokenParsed, null, 2);
  new bootstrap.Modal(document.getElementById('userinfoModal')).show();
}
