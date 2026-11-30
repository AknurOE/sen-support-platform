package integration

import (
	"context"
	"strings"
	"testing"

	"github.com/jackc/pgx/v5"
)

func TestApplicationRoleCannotTamperWithAuditRows(t *testing.T) {
	e := newEnv(t, nil)
	conn, err := pgx.Connect(context.Background(), e.dbURL)
	if err != nil {
		t.Fatal(err)
	}
	defer conn.Close(context.Background())
	if _, err := conn.Exec(context.Background(), `SET ROLE ssp_app`); err != nil {
		t.Fatal(err)
	}
	var canTruncate, canPrune bool
	err = conn.QueryRow(context.Background(), `SELECT has_table_privilege('audit_events', 'TRUNCATE'),
	has_function_privilege('prune_audit_events(timestamptz)', 'EXECUTE')`).Scan(&canTruncate, &canPrune)
	if err != nil || canTruncate || canPrune {
		t.Fatalf("audit maintenance permissions: truncate=%t prune=%t err=%v", canTruncate, canPrune, err)
	}
	for _, query := range []string{
		`UPDATE audit_events SET action='tampered'`,
		`DELETE FROM audit_events`,
	} {
		_, err := conn.Exec(context.Background(), query)
		if err == nil || !strings.Contains(err.Error(), "permission denied") {
			t.Errorf("%q: expected permission denied, got %v", query, err)
		}
	}
}
