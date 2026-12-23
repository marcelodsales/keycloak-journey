package main

import (
	"context"
	"crypto/tls"
	"database/sql"
	"encoding/json"
	"log"
	"net/http"
	"os"
	"strings"
	"time"

	"github.com/coreos/go-oidc/v3/oidc"
	_ "github.com/lib/pq"
)

var (
	verifier *oidc.IDTokenVerifier
	db       *sql.DB
)

func main() {
	issuer := envOrDefault("KEYCLOAK_ISSUER", "https://keycloak-dev.mediterranean.com/realms/mediterranean")
	clientID := envOrDefault("KEYCLOAK_CLIENT_ID", "med-insurance-backend")
	dbURL := envOrDefault("DATABASE_URL", "postgres://insurance:insurance@insurance-db:5432/policyholders?sslmode=disable")
	listenAddr := envOrDefault("LISTEN_ADDR", ":8080")

	httpClient := &http.Client{
		Transport: &http.Transport{
			TLSClientConfig: &tls.Config{InsecureSkipVerify: true},
		},
	}
	ctx := oidc.ClientContext(context.Background(), httpClient)

	provider, err := oidc.NewProvider(ctx, issuer)
	if err != nil {
		log.Fatalf("Failed to discover OIDC provider: %v", err)
	}

	verifier = provider.Verifier(&oidc.Config{ClientID: clientID})

	db, err = sql.Open("postgres", dbURL)
	if err != nil {
		log.Fatalf("Failed to connect to database: %v", err)
	}
	defer db.Close()

	if err := db.Ping(); err != nil {
		log.Printf("Warning: database not reachable: %v", err)
	}

	corsOrigin := envOrDefault("CORS_ORIGIN", "https://insurance-dev.mediterranean.com")

	corsMiddleware := func(next http.Handler) http.Handler {
		return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
			w.Header().Set("Access-Control-Allow-Origin", corsOrigin)
			w.Header().Set("Access-Control-Allow-Headers", "Authorization, Content-Type")
			w.Header().Set("Access-Control-Allow-Methods", "GET, POST, OPTIONS")
			if r.Method == "OPTIONS" {
				w.WriteHeader(http.StatusNoContent)
				return
			}
			next.ServeHTTP(w, r)
		})
	}

	mux := http.NewServeMux()
	mux.HandleFunc("/api/health", func(w http.ResponseWriter, r *http.Request) {
		writeJSON(w, map[string]any{"status": "ok"})
	})
	mux.HandleFunc("/api/userinfo", requireAuth(handleUserInfo))
	mux.HandleFunc("/api/policies", requireAuth(handlePolicies))
	mux.HandleFunc("/api/claims", requireAuth(handleClaims))
	log.Printf("Insurance backend listening on %s", listenAddr)
	log.Fatal(http.ListenAndServe(listenAddr, corsMiddleware(mux)))
}

func requireAuth(next http.HandlerFunc) http.HandlerFunc {
	return func(w http.ResponseWriter, r *http.Request) {
		authHeader := r.Header.Get("Authorization")
		if !strings.HasPrefix(authHeader, "Bearer ") {
			http.Error(w, "Missing bearer token", http.StatusUnauthorized)
			return
		}

		rawToken := strings.TrimPrefix(authHeader, "Bearer ")

		httpClient := &http.Client{
			Transport: &http.Transport{
				TLSClientConfig: &tls.Config{InsecureSkipVerify: true},
			},
		}
		ctx := oidc.ClientContext(r.Context(), httpClient)

		idToken, err := verifier.Verify(ctx, rawToken)
		if err != nil {
			http.Error(w, "Invalid token", http.StatusUnauthorized)
			return
		}

		var claims struct {
			Username string `json:"preferred_username"`
			Name     string `json:"name"`
			Email    string `json:"email"`
		}
		if err := idToken.Claims(&claims); err != nil {
			http.Error(w, "Failed to parse claims", http.StatusInternalServerError)
			return
		}

		ctx = context.WithValue(ctx, "username", claims.Username)
		ctx = context.WithValue(ctx, "name", claims.Name)
		ctx = context.WithValue(ctx, "email", claims.Email)
		next(w, r.WithContext(ctx))
	}
}

func handleUserInfo(w http.ResponseWriter, r *http.Request) {
	writeJSON(w, map[string]any{
		"preferred_username": r.Context().Value("username"),
		"name":              r.Context().Value("name"),
		"email":             r.Context().Value("email"),
	})
}

func handlePolicies(w http.ResponseWriter, r *http.Request) {
	username := r.Context().Value("username").(string)

	rows, err := db.Query(`
		SELECT policy_number, product_type, start_date, end_date, premium, status
		FROM policies
		WHERE UPPER(policy_number) = UPPER($1)
	`, username)
	if err != nil {
		writeJSON(w, map[string]any{"error": "Failed to query policies", "policies": []any{}})
		return
	}
	defer rows.Close()

	var policies []map[string]any
	for rows.Next() {
		var policyNumber, productType, status string
		var startDate, endDate time.Time
		var premium float64
		if err := rows.Scan(&policyNumber, &productType, &startDate, &endDate, &premium, &status); err != nil {
			continue
		}
		policies = append(policies, map[string]any{
			"policy_number": policyNumber,
			"product_type":  productType,
			"start_date":    startDate.Format("2006-01-02"),
			"end_date":      endDate.Format("2006-01-02"),
			"premium":       premium,
			"status":        status,
		})
	}
	if policies == nil {
		policies = []map[string]any{}
	}
	writeJSON(w, map[string]any{"policies": policies})
}

func handleClaims(w http.ResponseWriter, r *http.Request) {
	username := r.Context().Value("username").(string)

	rows, err := db.Query(`
		SELECT c.claim_number, c.claim_date, c.description, c.amount, c.status
		FROM claims c
		WHERE UPPER(c.policy_number) = UPPER($1)
	`, username)
	if err != nil {
		writeJSON(w, map[string]any{"error": "Failed to query claims", "claims": []any{}})
		return
	}
	defer rows.Close()

	var claims []map[string]any
	for rows.Next() {
		var claimNumber, description, status string
		var claimDate time.Time
		var amount float64
		if err := rows.Scan(&claimNumber, &claimDate, &description, &amount, &status); err != nil {
			continue
		}
		claims = append(claims, map[string]any{
			"claim_number": claimNumber,
			"claim_date":   claimDate.Format("2006-01-02"),
			"description":  description,
			"amount":       amount,
			"status":       status,
		})
	}
	if claims == nil {
		claims = []map[string]any{}
	}
	writeJSON(w, map[string]any{"claims": claims})
}

func writeJSON(w http.ResponseWriter, data any) {
	w.Header().Set("Content-Type", "application/json")
	json.NewEncoder(w).Encode(data)
}

func envOrDefault(key, fallback string) string {
	if val := os.Getenv(key); val != "" {
		return val
	}
	return fallback
}
