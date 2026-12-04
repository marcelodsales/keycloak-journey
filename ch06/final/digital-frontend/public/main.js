import Keycloak from '/keycloak-js/keycloak.js';

const greetingElement = document.getElementById("greeting");
const loginBtn = document.getElementById("loginBtn");
const logoutBtn = document.getElementById("logoutBtn");
const productTable = document.getElementById("product-table");
const emptyState = document.getElementById("empty-state");

const config = await fetch('/config').then(r => r.json());

const categoryColors = {
  'Food': '#E8D5B7',
  'Home': '#C4B5A0',
  'Personal Care': '#D4E8D4',
  'Kitchen': '#D5C8E8',
  'Gifts': '#E8D4D4'
};

const categoryIcons = {
  'Food': 'bi-basket2-fill',
  'Home': 'bi-house-heart-fill',
  'Personal Care': 'bi-droplet-fill',
  'Kitchen': 'bi-cup-hot-fill',
  'Gifts': 'bi-gift-fill'
};

function renderProducts(products) {
  emptyState.style.display = 'none';
  productTable.innerHTML = `
    <div class="row g-3">
      ${products.map(p => `
        <div class="col-sm-6 col-md-4 col-lg-5th">
          <div class="product-card">
            <div class="product-img-placeholder" style="background-color: ${categoryColors[p.category] || '#e0e0e0'}">
              <i class="bi ${categoryIcons[p.category] || 'bi-box'}"></i>
            </div>
            <div class="card-body d-flex flex-column">
              <span class="badge bg-secondary mb-2 align-self-start">${p.category}</span>
              <div class="product-name">${p.name}</div>
              <div class="mt-auto pt-2 d-flex justify-content-between align-items-center">
                <span class="product-price">$${p.price.toFixed(2)}</span>
                <button class="btn btn-outline-secondary btn-sm edit-btn" style="display:none">
                  <i class="bi bi-pencil me-1"></i>Edit
                </button>
              </div>
            </div>
          </div>
        </div>
      `).join('')}
    </div>`;
}

function renderError(message) {
  emptyState.style.display = 'none';
  productTable.innerHTML = `<div class="alert alert-danger">${message}</div>`;
}

document
  .getElementById("loadProducts")
  .addEventListener("click", async () => {
    const headers = {};
    if (keycloak.authenticated) {
      await keycloak.updateToken(30);
      headers["Authorization"] = "Bearer " + keycloak.token;
    }
    const response = await fetch(config.backendUrl + "/products", { headers });
    if (response.ok) {
      renderProducts(await response.json());
      if (keycloak.tokenParsed.roles && keycloak.tokenParsed.roles.includes('catalog-manager')) {
        document.querySelectorAll('.edit-btn').forEach(btn => btn.style.display = 'inline');
      }
    } else {
      renderError("Failed to load products: " + response.status);
    }
  });

const keycloak = new Keycloak({
  url: config.keycloakUrl,
  realm: config.keycloakRealm,
  clientId: config.keycloakClientId
});

await keycloak.init({
  onLoad: 'check-sso',
  silentCheckSsoRedirectUri: `${location.origin}/silent-check-sso.html`
});

if (keycloak.authenticated) {
  greetingElement.textContent = keycloak.tokenParsed.name;
  loginBtn.style.display = 'none';
  logoutBtn.style.display = 'inline';

  if (keycloak.tokenParsed.roles && keycloak.tokenParsed.roles.includes('pricing-analyst')) {
    document.getElementById('pricingSection').style.display = 'block';
  }
}

loginBtn.addEventListener("click", () => keycloak.login());
logoutBtn.addEventListener("click", () => keycloak.logout());
