import os
import json
import base64
from functools import wraps
from flask import Flask, abort, jsonify, redirect, request, session, url_for, render_template
from authlib.integrations.flask_client import OAuth
from werkzeug.middleware.proxy_fix import ProxyFix


def decode_token_payload(token_string):
    payload = token_string.split('.')[1]
    padding = 4 - len(payload) % 4
    payload += '=' * padding
    return json.loads(base64.urlsafe_b64decode(payload))


def get_scopes_from_request():
    auth_header = request.headers.get('Authorization', '')
    if auth_header.startswith('Bearer '):
        token = auth_header.split(' ', 1)[1]
        try:
            claims = decode_token_payload(token)
            return claims.get('scope', '').split()
        except (IndexError, Exception):
            return []
    return session.get('scopes', [])


def get_roles_from_request():
    auth_header = request.headers.get('Authorization', '')
    if auth_header.startswith('Bearer '):
        token = auth_header.split(' ', 1)[1]
        try:
            claims = decode_token_payload(token)
            return claims.get('resource_access', {}).get('med-finance', {}).get('roles', [])
        except (IndexError, Exception):
            return []
    return session.get('roles', [])


def require_scope(scope_name):
    def decorator(f):
        @wraps(f)
        def wrapper(*args, **kwargs):
            auth_header = request.headers.get('Authorization', '')
            if auth_header.startswith('Bearer '):
                scopes = get_scopes_from_request()
                if scope_name not in scopes:
                    abort(403)
            return f(*args, **kwargs)
        return wrapper
    return decorator


def require_role(role_name):
    def decorator(f):
        @wraps(f)
        def wrapper(*args, **kwargs):
            auth_header = request.headers.get('Authorization', '')
            if not auth_header.startswith('Bearer '):
                if role_name not in get_roles_from_request():
                    abort(403)
            return f(*args, **kwargs)
        return wrapper
    return decorator


app = Flask(__name__)
app.wsgi_app = ProxyFix(app.wsgi_app, x_for=1, x_proto=1, x_host=1)
app.config["PREFERRED_URL_SCHEME"] = os.environ.get("PREFERRED_URL_SCHEME", "http")
app.secret_key = os.environ.get("FLASK_SECRET_KEY", "finance-dev-secret-key")

keycloak_url = os.environ.get("KEYCLOAK_URL", "https://keycloak-dev.mediterranean.com")
keycloak_realm = os.environ.get("KEYCLOAK_REALM", "mediterranean")
client_id = os.environ.get("CLIENT_ID", "med-finance")
client_secret = os.environ.get("CLIENT_SECRET", "med-finance-secret")

oauth = OAuth(app)
oauth.register(
    name="keycloak",
    client_id=client_id,
    client_secret=client_secret,
    server_metadata_url=f"{keycloak_url}/realms/{keycloak_realm}/.well-known/openid-configuration",
    client_kwargs={"scope": "openid profile email", "verify": False},
)


@app.errorhandler(403)
def forbidden(e):
    return render_template("403.html"), 403


@app.route("/")
def index():
    user = session.get("user")
    return render_template("index.html", user=user)


@app.route("/login", methods=["GET", "POST"])
def login():
    redirect_uri = url_for("auth", _external=True)
    return oauth.keycloak.authorize_redirect(redirect_uri)


@app.route("/auth")
def auth():
    token = oauth.keycloak.authorize_access_token()
    access_claims = decode_token_payload(token['access_token'])
    session["user"] = token.get("userinfo")
    session["id_token"] = token.get("id_token")
    session["scopes"] = access_claims.get("scope", "").split()
    client_roles = access_claims.get('resource_access', {}).get('med-finance', {}).get('roles', [])
    session["roles"] = client_roles
    return redirect("/")


@app.route("/reports")
@require_scope("finance:reports:read")
@require_role("report-viewer")
def reports():
    data = [
        {"id": "FIN-2024-001", "description": "Q4 Revenue Summary", "status": "Final"},
        {"id": "FIN-2024-002", "description": "Annual Tax Filing", "status": "Draft"},
        {"id": "FIN-2024-003", "description": "Budget Forecast 2025", "status": "Under Review"},
    ]
    if request.headers.get("Authorization", "").startswith("Bearer "):
        return jsonify({"reports": data})
    user = session.get("user")
    if not user:
        return redirect(url_for("login"))
    return render_template("reports.html", user=user, reports=data)


@app.route("/logout", methods=["POST"])
def logout():
    id_token = session.pop("id_token", None)
    session.pop("user", None)
    session.pop("scopes", None)
    session.pop("roles", None)
    if id_token:
        metadata = oauth.keycloak.load_server_metadata()
        return redirect(
            metadata["end_session_endpoint"]
            + "?id_token_hint=" + id_token
            + "&post_logout_redirect_uri=" + url_for("index", _external=True)
        )
    return redirect("/")


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=int(os.environ.get("PORT", 5001)), debug=True)
